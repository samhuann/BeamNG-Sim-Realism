-- The mission manager owns loaner spawning, performance calculation and garage restoration.
-- Legacy prefabs and player vehicles spawned by flowgraphs keep their existing object ID.
local M = {dependencies = {"gameplay_missions_missionManager", "gameplay_missions_missionScreen", "core_vehicles"}}
local settingsFile = "settings/event_car_picker.json"
local selectorRoute = "mission.control.vehicleSelector"
local choice, active, legacy, armed, browser, returnTo
local installed = {}
local lastOptions, nativeOptions, queryOptions
local route, panelOpen, notice = "", false, nil
local script, uiDirty = nil, true
local eventRoutes = {
  ["menu.gameplay"] = true, ["menu.gameplay.type"] = true, ["menu.scenarios"] = true,
  ["mission.grid"] = true, ["mission.details"] = true, ["mission.control"] = true,
  ["bigmap"] = true, ["scenario.start"] = true, ["scenario.end"] = true,
  ["pause.career.missionDetails"] = true, ["pause.career.branch.missionDetails"] = true,
  ["quickraceWizard"] = true, ["lightRunnerWizard"] = true, ["busRouteWizard"] = true
}

local function currentRoute()
  local entry = ui_router and ui_router.getCurrent()
  return entry and entry.request or {name = "play"}
end

local function render()
  if not be then return end
  local visible = not browser and (eventRoutes[route] or panelOpen) or false
  if not visible and not script then return end
  script = script or readFile("/ui/modules/eventCarPicker/picker.js")
  if not script then return end
  local car = getPlayerVehicle(0)
  local state = {visible = visible, open = panelOpen, label = choice and choice.label or "Event default",
    hasCurrent = car ~= nil and car.JBeam ~= "unicycle", note = notice}
  be:queueJS("if (document.body) {" .. script .. ";window.beamngEventCarPicker.render(" .. jsonEncode(state) .. ");}")
end

local function tell(message)
  notice, uiDirty = message, true
  guihooks.message(message, 5, "eventCarPicker")
end

local function shallow(t)
  local copy = {}
  for k, v in pairs(t or {}) do copy[k] = v end
  return copy
end

local function available(pick)
  if not pick or type(pick.model) ~= "string" then return false end
  local model = core_vehicles.getModel(pick.model)
  if not (model and model.model) then return false end
  return type(pick.config) ~= "string" or FS:fileExists(pick.config)
end

local function attachStartingOptions()
  local screen = gameplay_missions_missionScreen
  nativeOptions = screen.requestStartingOptionsForUserSettings
  if not nativeOptions then return end
  queryOptions = function(id, settings)
    lastOptions = {id = id, settings = settings}
    local mission = choice and gameplay_missions_missions.getMissionById(id)
    local setup = mission and mission.setupModules and mission.setupModules.vehicles
    if not (setup and setup.enabled and available(choice)) then return nativeOptions(id, settings) end
    -- Tell the stock eligibility check this is a provided car. It otherwise
    -- checks the unrelated garage car for damage, walking mode and racing class.
    local own = rawget(mission, "getUserSettingsData")
    local original = mission.getUserSettingsData
    mission.getUserSettingsData = function(self, ...)
      local rows = shallow(original(self, ...))
      for i, row in ipairs(rows) do
        if row.key == "setupModuleVehicles" then
          local copy = shallow(row)
          copy.values = {}
          for k, option in pairs(row.values or {}) do
            local provided = shallow(option)
            provided.type, provided.viaUserSettingsKey = nil, nil
            copy.values[k] = provided
          end
          rows[i] = copy
        end
      end
      return rows
    end
    local ok, result = pcall(nativeOptions, id, settings)
    mission.getUserSettingsData = own
    if not ok then error(result, 0) end
    return result
  end
  screen.requestStartingOptionsForUserSettings = queryOptions
end

local function buildOf(car)
  if not car or car.JBeam == "unicycle" then return end
  local data = core_vehicle_manager.getVehicleData(car:getID())
  if not data or not data.config then return end
  local config = data.config
  local pc = {format = 2, model = car.JBeam, vars = deepcopy(config.vars), licenseName = config.licenseName}
  if config.partsTree and core_vehicle_partmgmt.partsTreeToPartsMap then
    pc.parts = core_vehicle_partmgmt.partsTreeToPartsMap(config.partsTree)
  else
    pc.parts, pc.partsTree = deepcopy(config.parts), deepcopy(config.partsTree)
  end
  local colors = car:getColorFTable()
  pc.paints = {}
  for i = 1, #colors do
    local c = colors[i]
    local metal = stringToTable(car:getField("metallicPaintData", i - 1))
    pc.paints[i] = createVehiclePaint({x = c.r, y = c.g, z = c.b, w = c.a}, metal)
  end
  if #pc.paints == 0 then pc.paints = deepcopy(config.paints) end
  local model = core_vehicles.getModel(car.JBeam).model or {}
  return {model = car.JBeam, config = pc, label = (model.Name or car.JBeam) .. " (current build)"}
end

local function installLoaner(mission, pick)
  local original = mission.setupModules.vehicles
  local setup = shallow(original)
  setup.vehicles = shallow(original.vehicles)
  local idx = original._selectionIdx
  local entry = shallow(idx and setup.vehicles[idx] or original.playerVehicleDiffs)
  if not idx or not setup.vehicles[idx] then idx = #setup.vehicles + 1 end
  entry.model, entry.config, entry.configPath, entry.customConfigPath = pick.model, pick.configKey, deepcopy(pick.config), nil
  entry.paintName, entry.paintName2, entry.paintName3 = pick.paintName, pick.paintName2, pick.paintName3
  setup.vehicles[idx] = entry
  setup._selectionIdx, setup.usePlayerVehicle, setup.useCustomConfig = idx, false, false
  setup.vehId, setup._customVehicle, setup._processed = nil, nil, nil
  mission.setupModules.vehicles = setup
  return setup
end

local function restoreSetup(session, unloading)
  if not (session and session.original and session.mission.setupModules.vehicles == session.loaner) then return end
  if unloading then
    -- Native stop still needs the temporary car's ID to remove it.
    session.original.vehId, session.original._processed = session.loaner.vehId, session.loaner._processed
  end
  session.mission.setupModules.vehicles = session.original
end

local function disarm()
  if not armed then return end
  if armed.mission.processUserSettings == armed.wrapper then
    armed.mission.processUserSettings = armed.ownMethod
  end
  armed = nil
end

local function arm(mission)
  if not mission or (armed and armed.mission == mission) then return end
  disarm()
  if not choice or type(mission.processUserSettings) ~= "function" then return end
  local originalMethod = mission.processUserSettings
  local ownMethod = rawget(mission, "processUserSettings")
  local function process(self, ...)
    disarm()
    local result = originalMethod(self, ...)
    if result or not choice then return result end
    if not available(choice) then
      tell("Your event car is unavailable. This event will use its default.")
      return result
    end
    local setup = self.setupModules and self.setupModules.vehicles
    active = {mission = self, goal = choice, pending = true}
    if setup and setup.enabled then
      active.original = setup
      active.loaner = installLoaner(self, choice)
      active.applied, active.pending = choice, false
    end
    return result
  end
  armed = {mission = mission, wrapper = process, ownMethod = ownMethod}
  mission.processUserSettings = process
end

local function attachStarts()
  local manager = gameplay_missions_missionManager
  -- Menu, map marker and cross-level starts have different public entry points. Their
  -- deferred pre-start step always calls the mission's real settings processor.
  for _, name in ipairs({"start", "startWithFade", "startAsScenario", "startWithLoadingLevel"}) do
    local original = manager[name]
    if original then
      local function start(mission, ...)
        local busy = manager.isCurrentlyProcessingStep()
        local result = original(mission, ...)
        if not busy and not result and manager.getCurrentTaskdataTypeOrNil() == "start" then arm(mission) end
        return result
      end
      installed[name] = {original = original, wrapper = start}
      manager[name] = start
    end
  end
  -- Instant transitions skip the vehicle stage entirely. Use the normal native
  -- handoff when a chosen car needs a loaner, including on chained events.
  for _, name in ipairs({"startFromWithinMission", "startInstant"}) do
    local original = manager[name]
    if original then
      local chained = name == "startFromWithinMission"
      local function start(mission, settings, option)
        local setup = mission and mission.setupModules and mission.setupModules.vehicles
        if choice and setup and setup.enabled then
          if not chained then return manager.startWithFade(mission, settings, option) end
          option = false
        end
        return original(mission, settings, option)
      end
      installed[name] = {original = original, wrapper = start}
      manager[name] = start
    end
  end
end

local function missionTarget(session)
  local mission = session.mission
  local car = getPlayerVehicle(0)
  if not car or car.JBeam == "unicycle" then return end
  local id = car:getID()
  if mission._startingInfo and mission._startingInfo.vehId == id then return end
  if mission.setupData and mission.setupData.stashedVehicles and mission.setupData.stashedVehicles[id] ~= nil then return end
  local setup = mission.setupModules.vehicles
  if setup.enabled then return setup.vehId == id and car or nil end
  if session.target then return session.target == id and car or nil end
  -- A prefab may create several vehicles before the graph enters its player car.
  -- Require the foreground graph to own the entered object, including prefab children.
  local vehicles = mission.mgr and mission.mgr.modules and mission.mgr.modules.vehicle
  if vehicles then
    local owned = vehicles:getVehicle(id)
    if not owned or owned.id ~= id then
      -- Script-spawned prefab players can have an explicit player name without
      -- an entry in the flowgraph's vehicle module.
      local name = car:getField("name", "")
      if name ~= "scenario_player0" and name ~= "player0" and name ~= "player" then return end
    end
  end
  return car
end

local function applyPending(session)
  if not session or not session.pending or (session.mission and not session.started) then return end
  local car
  if session.scenario then
    local id = session.scenario.focusSlot
    car = id and getObjectByID(id)
  else
    car = missionTarget(session)
  end
  if not car or not car:isReady() or car.JBeam == "unicycle" then return end
  local pick = session.goal or session.base
  if not pick then session.pending = false; return end
  session.base = session.base or buildOf(car)
  session.target, session.pending = car:getID(), false
  local paints = (core_vehicles.getModel(pick.model).model or {}).paints or {}
  local options = {config = deepcopy(pick.config), keepOtherVehRotation = true, canSpawnAnotherVehicleCheck = false,
    paint = paints[pick.paintName], paint2 = paints[pick.paintName2], paint3 = paints[pick.paintName3]}
  local replaced = core_vehicles.replaceVehicle(pick.model, options, car, false)
  if not replaced then tell("BeamNG could not load this event car."); return end
  session.applied = session.goal
  if session.scenario and (session.scenario.state == "pre-start" or session.scenario.state == "pre-running") then
    replaced:queueLuaCommand("controller.setFreeze(1)")
  end
end

local function startLegacy(scenario, retry)
  if not scenario then return end
  local same = legacy and legacy.scenario == scenario and legacy.target == scenario.focusSlot
  if not same then legacy = {scenario = scenario} end
  local goal = choice and available(choice) and choice or nil
  if choice and not goal then tell("Your event car is unavailable. This scenario will use its default.") end
  if retry or not same or legacy.goal ~= goal then
    legacy.goal, legacy.pending = goal, goal ~= nil or (legacy.applied ~= nil and legacy.base ~= nil)
  end
  applyPending(legacy)
end

M.onScenarioLoaded = function(scenario) startLegacy(scenario, false) end
M.onScenarioRestarted = function(scenario) startLegacy(scenario, true) end
M.onScenarioChange = function(scenario)
  if not scenario then legacy = nil end
end

M.onMissionStartWithFade = arm
M.startFromWithinMissionInstant = arm
M.onAnyMissionChanged = function(state, mission)
  if state == "started" then
    if not active or active.mission ~= mission then active = {mission = mission} end
    active.started = true
    applyPending(active)
  elseif state == "stopped" and active and active.mission == mission then
    restoreSetup(active)
    active = nil
  end
end

M.onMissionScreenReady = function(mode)
  if active and active.started then active.atResults = mode == "endScreen" end
end

M.onResetGameplay = function()
  if not (active and active.started) then return end
  local screen = gameplay_missions_missionScreen and gameplay_missions_missionScreen.isMissionStartOrEndScreenActive()
  if not active.atResults and screen ~= "endScreen" then return end
  -- Many flowgraphs implement Retry by resetting their nodes in place. A changed
  -- choice needs vehicle setup again. Prefab retries can also recreate a stock car.
  active.atResults = false
  if choice ~= active.applied or (choice and not active.mission.setupModules.vehicles.enabled) then
    active.restartForCar = true
  end
end

local function briefing()
  if legacy and (legacy.scenario.state == "pre-start" or legacy.scenario.state == "pre-running") then return legacy end
  if active and active.started and gameplay_missions_missionScreen then
    local mode = gameplay_missions_missionScreen.isMissionStartOrEndScreenActive()
    if mode == "startScreen" or mode == "start" then return active end
  end
end

local function choose(pick)
  if not jsonWriteFile(settingsFile, {choice = pick}, true, nil, true) then
    tell("Could not save the event car. Try again.")
    return
  end
  choice, panelOpen, uiDirty, notice = pick, false, true, nil
  local session = briefing()
  local label = pick and pick.label or "Event default"
  if session and session.applied ~= pick then
    session.goal = pick
    if session.mission and session.mission.setupModules.vehicles.enabled then
      -- Rebuild the grid so BeamNG calculates class and AI matchmaking for the new car.
      gameplay_missions_missionManager.startFromWithinMission(session.mission, session.mission.lastUserSettings, false)
    else
      session.pending = true
      applyPending(session)
    end
  end
  if route == "mission.details" and lastOptions and queryOptions then
    queryOptions(lastOptions.id, lastOptions.settings)
  end
  tell("Event car: " .. label .. ((active and active.started or legacy) and not session and " (next event start)." or "."))
end

M.useDefault = function() choose(nil) end
M.useCurrent = function()
  local pick = buildOf(getPlayerVehicle(0))
  if pick then choose(pick) else tell("Enter a vehicle to use your current build.") end
end

local function fromCatalog(modelKey, configKey, extra)
  local info = core_vehicles.getModel(modelKey)
  if not (info and info.model) then return end
  local model = info.model
  local key = configKey or model.default_pc
  local config = key and core_vehicles.getConfig(modelKey, key)
  local filename = config and config.pcFilename or (key and "/vehicles/" .. modelKey .. "/" .. key .. ".pc")
  if filename and not FS:fileExists(filename) then
    if configKey and key ~= model.default_pc then return end
    filename = nil
  end
  extra = extra or {}
  return {model = modelKey, config = filename, configKey = key, label = config and config.Name or model.Name or modelKey,
    paintName = extra.paint, paintName2 = extra.paint2, paintName3 = extra.paint3}
end

M.browse = function()
  if browser then return end
  extensions.load("ui_vehicleSelector_general")
  if not (ui_vehicleSelector_general and ui_vehicleSelector_general.openVehicleSelectorForChallenge) then
    tell("This BeamNG version could not open its vehicle catalog. Use my current build is available.")
    return
  end
  local origin = currentRoute()
  local from = {name = origin.name, params = deepcopy(origin.params)}
  if from.name == "mission.details" and lastOptions then
    gameplay_missions_missionScreen.setPreselectedMissionId(lastOptions.id)
  end
  browser = from
  panelOpen, uiDirty = false, true
  ui_vehicleSelector_general.openVehicleSelectorForChallenge(function(model, config, extra)
    if browser ~= from then return end
    browser = nil
    if model then
      local pick = fromCatalog(model, config, extra)
      if pick then choose(pick) else tell("This configuration is no longer available.") end
    end
    if currentRoute().name == selectorRoute then ui_router.navigate(from.name, from.params) end
    uiDirty = true
  end)
end

M.open = function() panelOpen, uiDirty, notice = true, true, nil end
M.close = function() panelOpen, uiDirty = false, true end
M.toggle = function() if panelOpen then M.close() else M.open() end end

M.onUiChangedState = function(newRoute)
  if type(newRoute) ~= "string" then return end
  if browser and route == selectorRoute and newRoute ~= selectorRoute then
    -- The catalog's Escape/back handler ordinarily returns to play or mission.control.
    -- Put a canceled browse back on the exact screen it was opened from.
    if newRoute == "play" or newRoute == "mission.control" then returnTo = browser end
    browser = nil
  end
  route, panelOpen, uiDirty, notice = newRoute, false, true, nil
end
M.onUiReady = function() route, uiDirty = currentRoute().name, true end
M.onVehicleSwitched = function(_, _, player)
  if player == 0 and panelOpen then uiDirty = true end
end

M.onUpdate = function()
  if returnTo then
    local dest = returnTo
    returnTo = nil
    if route ~= dest.name then ui_router.navigate(dest.name, dest.params) end
  end
  if active and active.restartForCar then
    active.restartForCar = nil
    local manager = gameplay_missions_missionManager
    if manager.getForegroundMissionId() == active.mission.id and not manager.isCurrentlyProcessingStep() then
      manager.startFromWithinMission(active.mission, active.mission.lastUserSettings, false)
    end
  end
  applyPending(active)
  applyPending(legacy)
  if uiDirty then uiDirty = false; render() end
end

M.onClientEndMission = function()
  restoreSetup(active, true)
  lastOptions = nil
  legacy, active, browser, returnTo, panelOpen, uiDirty = nil, nil, nil, nil, false, true
end

M.onExtensionLoaded = function()
  local saved = jsonReadFile(settingsFile)
  local v = type(saved) == "table" and saved.choice
  if type(v) == "table" and type(v.model) == "string" and type(v.label) == "string" then choice = v end
  route = currentRoute().name
  attachStarts()
  attachStartingOptions()
  local manager = gameplay_missions_missionManager
  local id = manager.getForegroundMissionId()
  local running = id and gameplay_missions_missions and gameplay_missions_missions.getMissionById(id)
  if running then active = {mission = running, started = true} end
  local scenario = scenario_scenarios and scenario_scenarios.getScenario()
  if scenario then legacy = {scenario = scenario} end
end

M.onExtensionUnloaded = function()
  disarm()
  restoreSetup(active, true)
  for name, fn in pairs(installed) do
    if gameplay_missions_missionManager[name] == fn.wrapper then gameplay_missions_missionManager[name] = fn.original end
  end
  if queryOptions and gameplay_missions_missionScreen.requestStartingOptionsForUserSettings == queryOptions then
    gameplay_missions_missionScreen.requestStartingOptionsForUserSettings = nativeOptions
  end
  if be then be:queueJS("window.beamngEventCarPicker && window.beamngEventCarPicker.destroy()") end
end

return M
