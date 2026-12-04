local M = {}
local liveHook
local warnedRadio

-- Roadwave's public shuffle command writes a saved preference. Its current-path
-- accessor identifies the active queue independently of that setting.
local function upvalue(fn, key)
  if type(fn) ~= "function" or not debug or not debug.getupvalue then return end
  local i = 1
  while true do
    local name, value = debug.getupvalue(fn, i)
    if not name then return end
    if name == key then return i, value end
    i = i + 1
  end
end

local function detachLiveHook()
  if not liveHook then return end
  local h = liveHook
  liveHook = nil
  local _, current = debug.getupvalue(h.owner, h.slot)
  if current == h.wrapper then debug.setupvalue(h.owner, h.slot, h.original) end
end

-- A local Live playlist has a clock. When retuned, Roadwave rebuilds its
-- queue and uses the clock's index. Keep the reset order for that rebuild.
local function liveOrders(radio, shuffle)
  if not liveHook or liveHook.radio ~= radio then
    detachLiveHook()
    local owner = radio.setShuffle
    local slot, original = upvalue(owner, "buildQueue")
    local shuffleSlot = upvalue(owner, "shuffle")
    if type(original) ~= "function" or not shuffleSlot then return end
    local h = {radio = radio, owner = owner, slot = slot, original = original,
      orders = setmetatable({}, {__mode = "k"}), shuffle = shuffle}
    h.wrapper = function(packId)
      local count = original(packId)
      if liveHook ~= h then return count end
      local _, setting = debug.getupvalue(owner, shuffleSlot)
      if h.shuffle ~= setting then
        h.shuffle, h.orders = setting, setmetatable({}, {__mode = "k"})
      end
      local _, fresh = upvalue(radio.currentPath, "queue")
      local pack = packId and fresh and fresh[1] and fresh[1].pack
      local order = h.orders[pack]
      if order and #order == #fresh and radio.liveState(packId).live then
        local byTrack = {}
        for _, entry in ipairs(fresh) do byTrack[entry.ti] = entry end
        for _, ti in ipairs(order) do
          if not byTrack[ti] then h.orders[pack] = nil; return count end
        end
        for i, ti in ipairs(order) do fresh[i] = byTrack[ti] end
      end
      return count
    end
    liveHook = h
    debug.setupvalue(owner, slot, h.wrapper)
  end
  return liveHook.orders
end

local function shuffle(queue, index, head)
  local count, current = #queue, queue[index]
  local oldNext = queue[index % count + 1]
  local upcoming = {}
  for i, entry in ipairs(queue) do
    if i ~= index then upcoming[#upcoming + 1] = entry end
  end
  for i = #upcoming, 2, -1 do
    local j = math.random(i)
    upcoming[i], upcoming[j] = upcoming[j], upcoming[i]
  end
  -- With at least two alternatives, another reset always changes what's next.
  if #upcoming > 1 and upcoming[1] == oldNext then
    local j = math.random(2, #upcoming)
    upcoming[1], upcoming[j] = upcoming[j], upcoming[1]
  end
  queue[head] = current
  for i, entry in ipairs(upcoming) do queue[(head + i - 1) % count + 1] = entry end
end

local function incompatible(radio)
  if warnedRadio ~= radio then
    warnedRadio = radio
    log("W", "radioResetShuffle", "Could not identify this version of Roadwave's playback queue.")
  end
end

function M.onVehicleResetted(id)
  if type(id) ~= "number" or id < 0 or not be or id ~= be:getPlayerVehicleID(0) then return end
  local radio = extensions.isExtensionLoaded("rw_radio") and extensions.rw_radio
  if liveHook and liveHook.radio ~= radio then detachLiveHook() end
  if not radio then return end
  local _, queue = upvalue(radio.currentPath, "queue")
  local slot, index = upvalue(radio.currentPath, "queueIndex")
  if type(queue) ~= "table" or type(index) ~= "number" or not debug.setupvalue or not radio.getState or not radio.liveState then
    incompatible(radio)
    return
  end
  -- Stopped music and broadcast/desktop audio have no active local track.
  if not queue[index] or #queue < 2 then return end
  local state = radio.getState()
  local live = state.filter and radio.liveState(state.filter)
  local station = live and live.live
  -- Keep the slot for a Live clock or an in-flight jingle. An ordinary
  -- playlist gets a full new cycle even if it was on its final track.
  local head = (station or state.jingle) and index or 1
  local orders = station and liveOrders(radio, state.shuffle)
  if station and not orders then incompatible(radio); return end
  shuffle(queue, index, head)
  if head ~= index then debug.setupvalue(radio.currentPath, slot, head) end
  if orders then
    local order = {}
    for i, entry in ipairs(queue) do order[i] = entry.ti end
    orders[queue[head].pack] = order
  end
end

M.onExtensionUnloaded = detachLiveHook
return M
