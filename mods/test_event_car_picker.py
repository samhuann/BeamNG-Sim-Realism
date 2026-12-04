"""Exercise the event picker against BeamNG's installed mission manager with a simulated scene."""
import json
import os
import unittest
from pathlib import Path

from lupa.luajit21 import LuaRuntime

HERE = Path(__file__).resolve().parent
GAME = Path(os.environ["BEAMNG_DIR"])
EXTENSION = HERE / "event_car_picker/lua/ge/extensions/eventCarPicker.lua"
MANAGER = GAME / "lua/ge/extensions/gameplay/missions/missionManager.lua"
FLOW = GAME / "lua/ge/extensions/gameplay/missions/missionTypes/flowMission.lua"
SCREEN = GAME / "lua/ge/extensions/gameplay/missions/missionScreen.lua"

SCENE = """
function noop() end
log, dumps, dumpsz = noop, tostring, tostring
function deepcopy(x)
  if type(x) ~= "table" then return x end
  local y = {}; for k,v in pairs(x) do y[k] = deepcopy(v) end; return y
end
table.clear = function(t) for k in pairs(t) do t[k] = nil end end
function arrayConcat(a, b)
  for _, item in ipairs(b) do table.insert(a, item) end
  return a
end
function up(fn, key)
  for i = 1, 60 do
    local name, v = debug.getupvalue(fn, i)
    if name == key then return v end
    if not name then break end
  end
  error("missing game upvalue " .. key)
end
career_career = {isActive = function() return false end}
function jsonWriteFile(_, obj) saved = deepcopy(obj); return true end
function jsonReadFile() return deepcopy(saved) end
function jsonEncode() return "{}" end
guihooks = {message = function(msg) lastMessage = msg end}
ui_router = {getCurrent = function() return {request = {name = route, params = {mission = "test"}}} end,
  navigate = function(name, params) route = name; picker.onUiChangedState(name); lastParams = params end}
route = "mission.details"
ui_vehicleSelector_general = {openVehicleSelectorForChallenge = function(cb)
  catalogCallback = cb; ui_router.navigate("mission.control.vehicleSelector")
end}
FS = {fileExists = function(_, file) return file:match("%.pc$") ~= nil and not missing end}
extensions = {load = noop, hook = function(hook, ...) if picker and picker[hook] then picker[hook](...) end end}
be = {queueJS = noop}
function readFile() return "" end
vec3, quatFromDir = noop, noop
function car(id, model)
  return {JBeam = model, getID = function() return id end, getId = function() return id end,
    getActive = function() return true end, isReady = function() return true end,
    getPosition = noop, getDirectionVector = noop, getDirectionVectorUp = noop, queueLuaCommand = noop,
    getColorFTable = function() return {} end, getField = function() return "" end}
end
garage, opponent = car(11, "garage"), car(22, "opponent")
player = garage
objects = {[11] = garage, [22] = opponent}
function getObjectByID(id) return objects[id] end
function getPlayerVehicle() return player end
scenetree = {findClassObjects = function() return {11, 22} end, findObject = getObjectByID}
local models = {sport = {Name = "Sport", default_pc = "race", paints = {orange = "orange paint"}},
  supplied = {Name = "Supplied", paints = {}}, garage = {Name = "Garage car", paints = {}},
  graphcar = {Name = "Scenario", paints = {}}, opponent = {Name = "Opponent", paints = {}}}
core_vehicles = {getModel = function(k) return {model = models[k]} end,
  getConfig = function(m,k) return {Name = "Sport Race", pcFilename = "/vehicles/"..m.."/"..k..".pc"} end,
  spawnNewVehicle = function(m, options)
    spawnCount = (spawnCount or 0) + 1
    spawned = {model = m, options = options}
    player = car(33, m); objects[33] = player; return player
  end,
  replaceVehicle = function(m, options, target, whole)
    assert(target ~= garage and target ~= opponent and not whole)
    replacements = (replacements or 0) + 1
    target.JBeam = m; replaced = {target = target, options = options}; return target
  end}
core_vehicle_manager = {getVehicleData = function(id)
  return {config = {partsTree = {engine = "tuned"}, vars = {boost = 2}, paints = {"red"}}}
end}
core_vehicle_partmgmt = {partsTreeToPartsMap = deepcopy}
function sanitizeVehicleSpawnOptions(_, opts) return opts end
gameplay_vehiclePerformance = {getClassFromVehId = function(id)
  return {class = {name = id == 33 and "A" or "C"}, performanceIndex = 55}
end}
gameplay_missions_missionScreen = {isMissionStartOrEndScreenActive = function() return screen end}
function newMission(enabled)
  local cfg = {model = "supplied", configPath = "/vehicles/supplied/factory.pc", lockRearDiffs = true}
  local setup = {enabled = enabled, vehicles = {cfg}}
  return {id = "test", missionFolder = "test", startTrigger = {level = "test"},
    setupData = {stashedVehicles = {}}, setupModules = {vehicles = setup, traffic = {}, environment = {}},
    processUserSettings = function(self, settings)
      self:processCommonSettings(settings); self.userSettings = settings
    end,
    processCommonSettings = flow.processCommonSettings, getUserSettingsData = function() return {} end,
    opd = opponent}
end
function pickSport()
  picker.browse(); catalogCallback("sport", "race", {paint = "orange"})
end
function step(name)
  for _, s in ipairs(task.steps) do if s.name == name then s.processTask(s); return end end
  error("missing native mission step " .. name)
end
function start(name, enabled)
  m = newMission(enabled)
  original = m.setupModules.vehicles
  gameplay_missions_missionManager[name](m, {setupModuleVehicles = 1, lapCount = 6}, name == "startWithLoadingLevel" and "test" or nil)
  step("taskStartPreMissionHandling")
  step("taskStartVehicleStep")
  picker.onAnyMissionChanged("started", m)
end
"""


class EventCarPicker(unittest.TestCase):
    def setUp(self):
        self.lua = LuaRuntime(unpack_returned_tuples=True)
        self.run_lua = self.lua.execute
        self.run_lua(SCENE)
        self.lua.globals().flowBuilder = self.run_lua(FLOW.read_text(encoding="utf-8"))
        self.lua.globals().gameplay_missions_missionManager = self.run_lua(MANAGER.read_text(encoding="utf-8"))
        self.run_lua('flow = up(flowBuilder, "C"); task = up(gameplay_missions_missionManager.startAsScenario, "taskData")')
        self.lua.globals().picker = self.run_lua(EXTENSION.read_text(encoding="utf-8"))
        self.run_lua("picker.onExtensionLoaded()")

    def test_native_start_entries_and_return(self):
        for name in ("start", "startWithFade", "startAsScenario", "startWithLoadingLevel", "startInstant"):
            with self.subTest(entry=name):
                self.run_lua(f"""
                    pickSport(); start("{name}", true)
                    assert(spawned.model == "sport" and spawned.options.config == "/vehicles/sport/race.pc")
                    assert(spawned.options.paint == "orange paint" and spawned.options.autoEnterVehicle)
                    assert(m.setupData.stashedVehicles[11] == false and m.setupData.stashedVehicles[22] == false)
                    assert(m.setupModules.vehicles.vehId == 33 and m._startingInfo.vehicleClass == "A")
                    assert(m.userSettings.lapCount == 6 and original.vehicles[1].model == "supplied")
                    assert(opponent.JBeam == "opponent" and not replacements)
                    picker.onAnyMissionChanged("stopped", m)
                    assert(m.setupModules.vehicles == original and garage.JBeam == "garage")
                    player = garage; task.active = false
                """)

    def test_default_and_missing_mod_use_native_car(self):
        self.run_lua("""
          start("startAsScenario", true); assert(m.setupModules.vehicles == original and spawned.model == "supplied")
          picker.onAnyMissionChanged("stopped", m); player = garage; task.active = false
          pickSport(); missing = true; start("startAsScenario", true)
          assert(m.setupModules.vehicles == original and spawned.model == "supplied" and lastMessage:find("unavailable"))
        """)

    def test_tuned_snapshot_persists(self):
        self.run_lua("picker.useCurrent(); assert(saved.choice.config.parts.engine == 'tuned'); picker.onExtensionUnloaded()")
        self.lua.globals().picker = self.run_lua(EXTENSION.read_text(encoding="utf-8"))
        self.run_lua("""
          picker.onExtensionLoaded(); start("startAsScenario", true)
          assert(spawned.model == "garage" and spawned.options.config.vars.boost == 2)
          assert(spawned.options.config.paints[1] == "red" and spawned.options.config.parts.engine == "tuned")
          assert(player ~= garage)
        """)

    def test_native_start_button_checks_the_event_car(self):
        self.run_lua("picker.onExtensionUnloaded()")
        self.lua.globals().gameplay_missions_missionScreen = self.run_lua(SCREEN.read_text(encoding="utf-8"))
        self.lua.globals().picker = self.run_lua(EXTENSION.read_text(encoding="utf-8"))
        self.run_lua("""
          local s = gameplay_missions_missionScreen
          m = newMission(true); local row = {key = "setupModuleVehicles", values = {{type = "player", v = 1}}}
          m.getUserSettingsData = function() return {row} end
          m.missionTypeData = {}
          gameplay_missions_missions = {getMissionById = function() return m end}
          gameplay_missions_unlocks = {isMissionStartable = function() return not locked end,
            getStartableDetails = function() return {met=false, label="progression locked"} end}
          gameplay_walk = {isWalking = function() return true end}
          guihooks.trigger = function(event, payload) lastOption = payload.options[1] end
          picker.onExtensionLoaded()
          local settings = {{key = "setupModuleVehicles", value = 1}}
          s.requestStartingOptionsForUserSettings(m.id, settings); assert(not lastOption.enabled)
          pickSport(); s.requestStartingOptionsForUserSettings(m.id, settings); assert(lastOption.enabled)
          assert(row.values[1].type == "player" and m._lastUserSettingsOutsideOfMission == settings)
          locked = true; s.requestStartingOptionsForUserSettings(m.id, settings)
          assert(not lastOption.enabled and lastOption.label == "progression locked")
          locked = false; picker.useDefault(); assert(not lastOption.enabled)
        """)

    def test_graph_waits_for_player_owned_car(self):
        self.run_lua("""
          pickSport(); start("startAsScenario", false); assert(not spawned and not replacements)
          m.mgr = {modules = {vehicle = {getVehicle = function(_, id) return id == 44 and {id = id} or {} end}}}
          player = opponent; picker.onUpdate(); assert(not replacements)
          player = car(45, "opponent"); picker.onUpdate(); assert(not replacements)
          player = car(44, "graphcar"); objects[44] = player; picker.onUpdate()
          assert(replacements == 1 and replaced.target == player and player.JBeam == "sport")
          player = opponent; picker.onUpdate(); assert(replacements == 1)
          picker.onAnyMissionChanged("stopped", m); assert(not spawned and opponent.JBeam == "opponent")
        """)

    def test_legacy_prefab_retries_and_event_default(self):
        self.run_lua("""
          pickSport(); player = car(51, "graphcar"); objects[51] = player
          local s = {focusSlot = 51, state = "pre-start"}
          picker.onScenarioLoaded(s); picker.onUpdate()
          assert(replacements == 1 and replaced.target == objects[51] and player.JBeam == "sport")
          picker.onScenarioRestarted(s); assert(replacements == 2)
          s.state = "running"; picker.useDefault(); assert(player.JBeam == "sport")
          s.state = "pre-start"; picker.onScenarioRestarted(s)
          assert(player.JBeam == "graphcar" and replacements == 3 and saved.choice == nil)
        """)

    def test_picker_cancel_and_no_mid_race_swap(self):
        self.run_lua("""
          picker.browse(); catalogCallback(nil); assert(route == "mission.details" and lastParams.mission == "test" and not saved)
          picker.browse(); ui_router.navigate("play"); picker.onUpdate(); assert(route == "mission.details" and not saved)
          start("startAsScenario", true); pickSport()
          assert(spawnCount == 1 and spawned.model == "supplied" and not replacements and saved.choice.model == "sport")
        """)

    def test_replacing_selection_on_briefing_rebuilds_grid(self):
        self.run_lua("""
          start("startAsScenario", true); screen = "startScreen"
          gameplay_missions_missionManager.startFromWithinMission = function(mission, settings, instant)
            assert(mission == m and not instant); rebuilt = true
          end
          pickSport(); assert(rebuilt and not replacements)
        """)

    def test_results_retry_rebuilds_with_a_new_choice(self):
        self.run_lua("""
          start("startAsScenario", true); screen = "endScreen"; picker.onMissionScreenReady(screen)
          pickSport(); assert(not replacements and spawnCount == 1)
          local manager = gameplay_missions_missionManager
          manager.getForegroundMissionId = function() return m.id end
          manager.isCurrentlyProcessingStep = function() return false end
          manager.startFromWithinMission = function(mission) assert(mission == m); retried = (retried or 0) + 1 end
          picker.onResetGameplay(); picker.onUpdate(); picker.onUpdate()
          assert(retried == 1 and not replacements)
        """)

    def test_installed_stock_ai_race_setups(self):
        races = sorted((GAME / "gameplay/missions").glob("*/aiRace/*/info.json"))
        self.assertTrue(races)
        self.run_lua("pickSport()")
        for path in races:
            with self.subTest(race=path.parent):
                data = json.loads(path.read_text(encoding="utf-8-sig"))
                veh = data["setupModules"]["vehicles"]
                self.assertTrue(veh["enabled"])
                self.lua.globals().sourceSetup = self.lua.table_from(veh, recursive=True)
                self.run_lua("""
                    m = newMission(true); m.setupModules.vehicles = sourceSetup
                    gameplay_missions_missionManager.startAsScenario(m, {setupModuleVehicles = 1})
                    step("taskStartPreMissionHandling"); step("taskStartVehicleStep")
                    assert(spawned.model == "sport" and m.setupModules.vehicles.vehId == 33)
                    picker.onAnyMissionChanged("stopped", m); assert(m.setupModules.vehicles == sourceSetup)
                    task.active = false; player = garage
                """)


if __name__ == "__main__":
    unittest.main()
