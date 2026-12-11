-- Momentary glances from the driver's seat or hood.
local M = {}
local active = {}
local angle = 80

local function yaw(s, direction)
  if s.mode == "driver" then
    s.camera.relativeYaw = direction * angle / 160
  else
    s.camera.camRot.x = direction * angle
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
    s = {camera = camera, mode = mode, id = veh:getID(), held = {}, parked = veh:getVelocity():squaredLength() < 0.36}
    active[player] = s
  end
  s.held[direction] = true
  s.direction = direction
  yaw(s, direction)
end

function M.release(player, direction)
  player = player or 0
  local s = active[player]
  if not s then return end
  s.held[direction] = nil
  if s.held[-direction] then
    s.direction = -direction
    yaw(s, s.direction)
  else
    finish(player)
  end
end

function M.onUpdate()
  for player, s in pairs(active) do
    local veh = be:getPlayerVehicle(player)
    if not veh or veh:getID() ~= s.id or core_camera.getActiveCamName(player) ~= s.mode
       or (s.parked and veh:getVelocity():squaredLength() >= 1) then
      finish(player)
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
