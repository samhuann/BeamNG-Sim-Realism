-- Momentary glances from the driver's seat or hood.
local M = {}
local active = {}
local angle = 65
local panRate, returnRate = 6.5, 7.5

local function yaw(s, degrees)
  if s.mode == "driver" then
    s.camera.relativeYaw = degrees / 160
  else
    s.camera.camRot.x = degrees
  end
end

local function finish(player)
  local s = active[player]
  if s then
    yaw(s, 0)
    active[player] = nil
  end
end

local function supportsGlance(mode)
  return mode == "driver" or mode == "onboard.driver" or mode == "onboard.rider" or mode == "onboard.hood"
end

function M.press(player, direction)
  player = player or 0
  local veh = be:getPlayerVehicle(player)
  local mode = core_camera.getActiveCamName(player)
  if not veh or not supportsGlance(mode) then return end
  local cams = core_camera.getCameraDataById(veh:getID())
  local camera = cams and cams[mode]
  if not camera or (mode ~= "driver" and not camera.camRot) then return end
  local s = active[player]
  if not s or s.camera ~= camera then
    finish(player)
    local currentYaw = mode == "driver" and (camera.relativeYaw or 0) * 160 or camera.camRot.x
    s = {camera = camera, mode = mode, id = veh:getID(), held = {}, parked = false,
         position = currentYaw, velocity = 0, target = currentYaw}
    active[player] = s
  end
  if not next(s.held) then s.parked = veh:getVelocity():squaredLength() < 0.36 end
  s.held[direction] = true
  s.target = direction * angle
end

function M.release(player, direction)
  player = player or 0
  local s = active[player]
  if not s then return end
  s.held[direction] = nil
  s.target = s.held[-direction] and -direction * angle or 0
end

function M.onUpdate(dtReal)
  local dt = math.min(dtReal or 0, 0.08)
  for player, s in pairs(active) do
    local veh = be:getPlayerVehicle(player)
    if not veh or veh:getID() ~= s.id or core_camera.getActiveCamName(player) ~= s.mode then
      finish(player)
    else
      if s.parked and veh:getVelocity():squaredLength() >= 1 then
        s.parked, s.held, s.target = false, {}, 0
      end
      -- A critically damped spring keeps angular velocity continuous on release and reversal.
      local rate = s.target == 0 and returnRate or panRate
      local offset = s.position - s.target
      local slope = s.velocity + rate * offset
      local decay = math.exp(-rate * dt)
      s.position = s.target + (offset + slope * dt) * decay
      s.velocity = (s.velocity - rate * slope * dt) * decay
      if s.target == 0 and math.abs(s.position) < 0.1 and math.abs(s.velocity) < 0.7 then
        finish(player)
      else
        yaw(s, s.position)
      end
    end
  end
end

function M.onVehicleSwitched(oldId, newId, player) finish(player or 0) end
function M.onVehicleResetted(id)
  for player, s in pairs(active) do
    if s.id == id then finish(player) end
  end
end
function M.onClientEndMission()
  for player in pairs(active) do finish(player) end
end
M.onExtensionUnloaded = M.onClientEndMission
return M
