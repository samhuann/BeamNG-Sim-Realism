#!/usr/bin/env python3
"""Offline test of manual_realism/.../strictShifting.lua under LuaJIT (lupa).

The harness runs the game's own (read-only) gearbox device lua/vehicle/powertrain/manualGearbox.lua and the game's
own shift logic lua/vehicle/controller/vehicleController/shiftLogic/manualGearbox.lua, driven the way
vehicleController.updateGFX drives them, plus a small clutch/engine model at physics rate. Only the extension
globals around them are stubbed. Run with a Python that has lupa built on LuaJIT:
    python test_strict_shifting.py        (or: pytest test_strict_shifting.py)
"""
import csv
import json
import math
import shutil
import sys
import tempfile
import traceback
import os
from pathlib import Path

HERE = Path(__file__).resolve().parent
AUTO = HERE / "manual_realism/lua/vehicle/extensions/auto"
SR = AUTO / "strictShifting.lua"
MR = AUTO / "manualRealism.lua"
ACTIONS = HERE / "manual_realism/lua/ge/extensions/core/input/actions/strictShifting.json"
def _game_dir():  # BEAMNG_DIR, else default Steam folder on Windows, else a CrossOver bottle on macOS
    for d in (os.environ.get("BEAMNG_DIR"), "C:/Program Files (x86)/Steam/steamapps/common/BeamNG.drive",
              str(Path.home() / "Library/Application Support/CrossOver/Bottles/Steam/drive_c/Program Files (x86)/Steam/steamapps/common/BeamNG.drive")):
        if d and (Path(d) / "lua").exists():
            return Path(d)
    return Path("/nonexistent")


GAME = _game_dir() / "lua"
GAME_GB = GAME / "vehicle/powertrain/manualGearbox.lua"
GAME_SL = GAME / "vehicle/controller/vehicleController/shiftLogic/manualGearbox.lua"
RPM = math.pi / 30
LIMIT = 7000 * RPM

HARNESS = r"""
logs, messages, damage, sfx, broken, FILES = {}, {}, {}, {}, {}, {}
function log(level, tag, msg) logs[#logs + 1] = level .. "|" .. tag .. "|" .. msg end
playerInfo = {persona = nil, firstPlayerSeated = true}
settings = {getValue = function(k, d) if k == "autoClutch" then return OPTS.autoClutch end return d end}
electrics = {values = {clutchRatio = 1, clutch = 0, brake = 0, throttle = 0, wheelspeed = 0, gearboxMode = OPTS.mode, ignitionLevel = 2}}
input = {clutch = 0, throttle = 0, brake = 0}
v = {data = {model = OPTS.model, vehicleDirectory = "/vehicles/" .. OPTS.model .. "/"}}
RPM = math.pi / 30
SLOPE = 0
PLAYING = {}
obj = {getDirectionVector = function() return {x = 0, y = -1, z = SLOPE} end,
       playSFX = function(_, id) PLAYING[id] = true end, stopSFX = function(_, id) PLAYING[id] = false end,
       getSimulationTimeScale = function() return 1 end, addParticleByNodesRelative = function() end}
sounds = {engineNode = 0, playSoundOnceFollowNode = function(name) sfx[#sfx + 1] = name end}
bdebug = {setNodeDebugText = function() end}
guihooks = {
  message = function(msg, ttl, cat) if playerInfo.firstPlayerSeated then messages[#messages + 1] = {msg = type(msg) == "table" and msg.txt or msg, cat = cat or ""} end end,
  messageForSeatedPlayers = function(msg, ttl, cat) messages[#messages + 1] = {msg = type(msg) == "table" and msg.txt or msg, cat = cat or ""} end}
damageTracker = {setDamage = function(g, n, x) damage[g .. "." .. n] = x end, getDamage = function(g, n) return damage[g .. "." .. n] end,
                 setDamageTemporary = function(g, n, x) damage[g .. "." .. n] = x end}
local function deepcopy(t) if type(t) ~= "table" then return t end local r = {} for k, x in pairs(t) do r[k] = deepcopy(x) end return r end
function jsonReadFile(p) return deepcopy(FILES[p]) end
function jsonWriteFile(p, d) FILES[p] = deepcopy(d) return true end
function writeFile(p, s) local f = io.open(p, "w") if not f then return nil end f:write(s) f:close() return true end
nop = function() end
-- common/mathlib.lua L1185, L1202, L1236 (same formulas)
function sign(x) return math.max(math.min((x * 1e200) * 1e200, 1), -1) end
function clamp(x, a, b) return math.min(math.max(x, a), b) end
function linearScale(x, a, b, c, d) return c + math.min(math.max((x - a) / (b - a), 0), 1) * (d - c) end
function shallowcopy(t) local r = {} for k, x in pairs(t) do r[k] = x end return r end
function tableSize(t) local n = 0 for _ in pairs(t) do n = n + 1 end return n end
function tableFromHeaderTable() return {} end
function newExponentialSmoothing() return {get = function(_, x) return x end, reset = function() end} end
SIMTIME = 0
function HighPerfTimer() local t0 = SIMTIME return {reset = function() t0 = SIMTIME end, stop = function() return (SIMTIME - t0) * 1000 end} end

MG = dofile(OPTS.gbPath)            -- the game's gearbox device
function makeDevices()
  local ratios = {-3.4, 0, 3.66, 2.43, 1.69, 1.32, 1.00}
  if OPTS.gears == 6 then ratios[#ratios + 1] = 0.85 end
  engineDev = {type = "combustionEngine", name = "mainEngine", deviceCategories = {engine = true}, idleAV = 800 * RPM,
    maxAV = 7000 * RPM, maxRPM = 7000, idleRPM = 800, outputAV1 = 800 * RPM, inertia = 0.2, ignitionCoef = 1,
    isStalled = false, isDisabled = false, outputTorqueState = 1, maxOverRevDamage = 1500, overRevDamage = 0,
    maxPhysicalAV = 7350 * RPM, engineBlockNodes = {1, 2}, idleAVOverwrite = 0, maxIdleThrottleOverwrite = 0, idleControllerP = 0.01}
  function engineDev:getTorqueData() return {maxTorque = 400} end
  function engineDev:scaleOutputTorque(state, maxReduction)  -- combustionEngine.lua L258-262
    self.outputTorqueState = math.max(self.outputTorqueState * state, math.min(maxReduction or 0, self.outputTorqueState))
  end
  function engineDev:lockUp() self.outputTorqueState, self.isDisabled, self.isBroken, self.lockedUp = 0, true, true, true end
  function engineDev:setTempRevLimiter(av) self.tempLimit = av end
  function engineDev:resetTempRevLimiter() self.tempLimit = nil end
  clutchDev = {type = "frictionClutch", name = "clutch", deviceCategories = {clutch = true}, electricsClutchRatioName = "clutchRatio",
    clutchRatio = 1, torqueDiff = 0, outputTorque1 = 0, outputAV1 = 0, lockTorque = 600, damageLockTorqueCoef = 1,
    frictionLossPerUpdate = 0, parent = engineDev}
  gb = MG.new({name = "gearbox", type = "manualGearbox", gearRatios = ratios})
  gb.parent, gb.parentOutputAVName, gb.parentOutputTorqueName = clutchDev, "outputAV1", "outputTorque1"
  gb.children = {{cumulativeInertia = 0.5, cumulativeGearRatio = 4, maxCumulativeGearRatio = 4}}
  gb:validate()
  gb:calculateInertia()
  gb.gearGrindLoop = {obj = 1, vol = 0, pitch = 0, maxVol = 0,
    setVolumePitch = function(self, vol, p)  -- what is audible: volume of a playing loop
      self.vol, self.pitch = PLAYING[self.obj] and vol or 0, p
      if self.vol > self.maxVol then self.maxVol = self.vol end
    end}
  for _, k in ipairs({"InputTorque", "OutputTorque", "InputAV", "OutputAV"}) do gb["gearWhine" .. k .. "Smoother"] = newExponentialSmoothing() end
  VANILLA_SET, VANILLA_GRIND = gb.setGearIndex, gb.updateGrinding
  shafts = {{type = "shaft", name = "driveshaft", uiName = "Rear Driveshaft", breakTriggerBeam = {"driveshaft"}},
            {type = "shaft", name = "halfshaft_RL", uiName = "Rear Left Halfshaft", breakTriggerBeam = {"halfshaft_RL"}},
            {type = "shaft", name = "axle", uiName = "Axle"}}
end
makeDevices()
powertrain = {
  getDevice = function(n) if n == "gearbox" then return gb elseif n == "mainEngine" then return engineDev end end,
  calculateTreeInertia = function() gb:calculateInertia() end,
  getDevicesByType = function(t) local r = {} for _, d in ipairs(shafts) do if d.type == t then r[#r + 1] = d end end return r end,
  breakDevice = function(d) d.isBroken = true broken[#broken + 1] = d.name end}

SL = dofile(OPTS.slPath)            -- the game's H-pattern shift logic
timer = {shiftDelayTimer = 0, gearChangeDelayTimer = 0, neutralSelectionDelayTimer = 0}
SL.gearboxHandling = {behavior = "realistic", autoClutch = OPTS.autoClutch, autoThrottle = false, gearboxSafety = false}
SL.timer, SL.timerConstants = timer, {gearChangeDelay = 0.5, shiftDelay = 0.2}
SL.inputValues = {throttle = 0, brake = 0, clutch = 0}
SL.smoothedValues = {avgAV = 0, drivingAggression = 0}
SL.init({}, {updateAvgAVSingleDevice = function(n) local d = powertrain.getDevice(n) return d and d.outputAV1 or 0 end,
             getEnergyStorages = function() return {} end, warnCannotShiftSequential = nop, switchToRealisticBehavior = nop})
SL.gearboxBehaviorChanged("realistic")
ORIG_SHIFT = function(i) SL.shiftToGearIndex(i) end       -- vehicleController.lua L666-667
controller = {mainController = {shiftToGearIndex = ORIG_SHIFT}}
function vanilla() return gb.setGearIndex == VANILLA_SET and gb.updateGrinding == VANILLA_GRIND end
function shiftWrapped() return controller.mainController.shiftToGearIndex ~= ORIG_SHIFT end

FILES["settings/strictShifting.json"] = {preset = OPTS.preset, showGrades = true, overrides = OPTS.overrides}
PATHS = {strictShifting = OPTS.srPath, manualRealism = OPTS.mrPath}
HOOKS = {}
function startup()
  local mods = {}
  for _, name in ipairs(OPTS.loadOrder) do                -- extensions.lua L740-753: FS order, onExtensionLoaded per file
    local m = dofile(PATHS[name])
    if name == "manualRealism" and OPTS.mrSynchro then m.PROFILES.default.synchroRate = OPTS.mrSynchro end
    rawset(_G, name, m)                                    -- extensions.lua L464
    if m.onExtensionLoaded() == false then rawset(_G, name, nil) else mods[name] = m end
  end
  for _, name in ipairs(OPTS.hookOrder) do if mods[name] then HOOKS[#HOOKS + 1] = mods[name] end end
end
function unload(name)
  local m = rawget(_G, name)
  if m and m.onExtensionUnloaded then m.onExtensionUnloaded() end
  rawset(_G, name, nil)
  for k = #HOOKS, 1, -1 do if HOOKS[k] == m then table.remove(HOOKS, k) end end
end
startup()

KC, NSTEP, DT = 40, 32, 1 / 60
ENGINE = OPTS.engine                -- "fixed": tests set the rpm; "follow": clutch locked in gear = wheels drive it; "free": inertia only
function physStep(dt)
  clutchDev.clutchRatio = electrics.values.clutchRatio or 1                   -- frictionClutch.lua L84, L109
  gb.velocityUpdate(gb, dt)
  local cap = clutchDev.lockTorque * clutchDev.damageLockTorqueCoef * clutchDev.clutchRatio ^ 2
  local slip = engineDev.outputAV1 - gb.inputAV
  local k = gb.gearRatio == 0 and math.min(KC, 0.5 * gb.cumulativeInertia / dt) or KC  -- stable on the light neutral shaft
  local tc = clamp(k * slip, -cap, cap)
  clutchDev.outputTorque1, clutchDev.torqueDiff = tc, tc
  clutchDev.frictionLossPerUpdate = clutchDev.frictionLossPerUpdate + tc * slip * dt  -- L111
  gb.torqueUpdate(gb, dt)                                                      -- neutral: gb:updateGrinding(dt) first (L72)
  if ENGINE == "free" then
    engineDev.outputAV1 = engineDev.outputAV1 - tc / engineDev.inertia * dt
  elseif ENGINE == "follow" and gb.gearRatio ~= 0 and clutchDev.clutchRatio ^ 2 > 0.5 then
    engineDev.outputAV1 = gb.inputAV
  end
end
function frame(dt)
  dt = dt or DT
  SIMTIME = SIMTIME + dt
  timer.gearChangeDelayTimer = math.max(timer.gearChangeDelayTimer - dt, 0)  -- vehicleController.lua L466-468
  timer.shiftDelayTimer = math.max(timer.shiftDelayTimer - dt, 0)
  local iv = SL.inputValues                                                    -- L459-461
  iv.throttle, iv.brake = clamp(input.throttle or 0, 0, 1), clamp(input.brake or 0, 0, 1)
  iv.clutch = electrics.values.clutchOverride or clamp(input.clutch or 0, 0, 1)
  SL.smoothedValues.avgAV = gb.outputAV1
  SL.updateGearboxGFX(dt)                                                      -- L482
  electrics.values.throttle = SL.throttle                                      -- L549-551
  electrics.values.clutch, electrics.values.clutchRatio = 1 - SL.clutchRatio, SL.clutchRatio
  for _, m in ipairs(HOOKS) do if m.updateGFX then m.updateGFX(dt) end end    -- main.lua L99
  clutchDev.frictionLossPerUpdate = 0                                          -- L101 powertrain.updateGFX -> frictionClutch.lua L61
  for _ = 1, NSTEP do physStep(dt / NSTEP) end                                 -- physics until the next frame (~2 kHz)
end
function run(n, dt) for _ = 1, n do frame(dt) end end
function lever(slot) controller.mainController.shiftToGearIndex(slot) end    -- HGP: onDown n / onUp 0 (vehicle.json L16-24)
function settle(gear, outAV)          -- start in `gear` at gearbox output speed outAV, revs matched, record closed
  gb.outputAV1 = outAV
  electrics.values.wheelspeed = outAV * 0.09
  engineDev.outputAV1 = outAV * gb.gearRatios[gear]
  input.clutch, input.throttle = 0, 0
  run(10)
  input.clutch = 1 run(20)
  lever(gear) run(20)
  input.clutch = 0 run(150)
end
function engageWait(gear, maxFrames)  -- frames until gear `gear` is engaged (nil if not)
  for n = 1, maxFrames do frame() if gb.gearIndex == gear and not gb.isGrindingShift then return n end end
end
function msgs(prefix)
  local t = {}
  for _, m in ipairs(messages) do if prefix == nil or m.cat:sub(1, #prefix) == prefix then t[#t + 1] = m.msg end end
  return table.concat(t, "\n")
end
function setRandom(x) math.random = function() return x end end
"""


def runtime():
    try:
        from lupa.luajit21 import LuaRuntime
    except ImportError:
        from lupa import LuaRuntime
    rt = LuaRuntime(unpack_returned_tuples=True)
    assert rt.eval("jit ~= nil"), "this test must run on LuaJIT (lupa built against LuaJIT)"
    return rt


def make(model="covet", gears=6, preset="realistic", mods=("strictShifting",), hooks=None, mode="realistic", auto=False,
         mr_synchro=None, overrides=None, engine="fixed", log_dir=None):
    rt = runtime()
    g = rt.globals()
    over = dict(overrides or {})
    over["logDir"] = str(log_dir or LOGROOT)
    g.OPTS = rt.table_from({
        "model": model, "gears": gears, "preset": preset, "mode": mode, "autoClutch": auto, "engine": engine,
        "srPath": str(SR), "mrPath": str(MR), "gbPath": str(GAME_GB), "slPath": str(GAME_SL),
        "loadOrder": rt.table_from(list(mods)), "hookOrder": rt.table_from(list(hooks or mods)),
        "mrSynchro": mr_synchro, "overrides": rt.table_from(over)})
    rt.execute(HARNESS)
    return rt, g


def run(rt, n, **kw):
    for k, x in kw.items():
        rt.execute(f"input.{k} = {x}")
    rt.execute(f"run({n})")


def py(t):
    try:
        from lupa.luajit21 import lua_type
    except ImportError:
        from lupa import lua_type
    return {k: py(x) for k, x in t.items()} if lua_type(t) == "table" else t


def st(g):
    return g.strictShifting.getState()


def wear(g, i):
    return g.gb["synchroWear"][i]


def msgs(rt, prefix=None):
    return rt.eval(f"msgs({json.dumps(prefix) if prefix else 'nil'})")


def session(g):
    return g.strictShifting.getSession()


OUT1 = 6000 * RPM / 3.66   # gearbox output speed for 6000 rpm in 1st (171.7 rad/s)


# ------------------------------------------------------------------------------------------------ source citations
def test_cited_game_lines_exist():
    """Check hook locations in the game source. Pairs give the 0.40.6 and 0.39.4 line numbers."""
    if not GAME.exists():
        print("SKIP game folder not found")
        return
    checks = {
        "vehicle/powertrain/manualGearbox.lua": {72: "device:updateGrinding(dt)", 117: "abs(avDifference) < 20",
            130: "gearGrindLoop:setVolumePitch(1", 211: "synchroWearCoef = linearScale", 226: "clutchPressedEnough",
            233: "shiftMaxSynchroRate", 268: "invMaxExpectedOutputTorque", 481: "device:setGearIndex(0)",
            536: "updateGrinding = updateGrinding", 537: "setGearIndex = setGearIndex", 629: "maxSynchroRate or 5000"},
        "vehicle/controller/vehicleController/shiftLogic/manualGearbox.lua": {(210, 208): 'shiftState == "gearGrind"',
            (211, 209): "gearbox:setGearIndex(0)", (520, 517): "gearbox:setGearIndex(0)", (552, 549): "availableSyncTime",
            (557, 554): "gearbox:setGearIndex(newDesiredGearIndex, availableSyncTime)", (573, 570): "not gearbox.isGrindingShift"},
        "vehicle/powertrain/combustionEngine.lua": {260: "outputTorqueState", 287: "local function lockUp",
            503: "overRevDamage", (1397, 1391): "overRevDamage = 0", (1773, 1767): "maxOverRevDamage", (1978, 1972): "device.maxAV = device.maxRPM"},
        "vehicle/powertrain/frictionClutch.lua": {61: "frictionLossPerUpdate = 0", 84: "electrics.values[device.electricsClutchRatioName]",
            96: "damageLockTorqueCoef", 109: "device.clutchRatio = clutchRatio", 111: "frictionLossPerUpdate"},
        "vehicle/powertrain.lua": {(798, 783): "local function breakDevice", (1142, 1124): "M.breakDevice"},
        "vehicle/main.lua": {(99, 90): 'extensions.hook("updateGFX"', (101, 92): "powertrain.updateGFX", (327, 314): "lua/vehicle/extensions/auto",
            (454, 441): 'extensions.hook("onReset"', (464, 451): "powertrain.reset()"},
        "common/extensions.lua": {464: "rawset(_G, extName, m)", 608: "onExtensionLoaded(", 721: "FS:findFiles",
            995: "onSerialize", (1062, 1060): "onDeserialize"},
        "vehicle/controller/vehicleController/vehicleController.lua": {(573, 569): "gearboxMode", (667, 663): "controlLogicModule.shiftToGearIndex",
            (762, 758): '"autoClutch"'},
        "common/guihooks.lua": {126: "local function message(msg, ttl, category"},
        "ge/extensions/core/input/actions.lua": {52: "lua/ge/extensions/core/input/actions/", 53: '"*.json"'},
        "ge/extensions/core/input/categories.lua": {9: "vehicle "},
    }
    for rel, lines in checks.items():
        text = (GAME / rel).read_text(errors="replace").splitlines()
        for location, needle in lines.items():
            candidates = location if isinstance(location, tuple) else (location,)
            assert any(n <= len(text) and needle in text[n - 1] for n in candidates), (rel, candidates, needle)


def test_0394_grind_notification_and_shift_coaching():
    rt, g = make()
    rt.execute("guihooks.messageForSeatedPlayers = nil")
    rt.execute("settle(2, 150); lever(0); run(5); lever(3); run(30)")
    assert session(g).clashes > 0 and "Return to neutral" in msgs(rt)
    for result in ("clash", "forced", "block", "clutchless_ok"):
        reason, correction = g.strictShifting.shiftLesson(rt.table_from({"from": 2, "to": 3, "result": result}))
        assert reason and correction


def test_input_actions_json():
    acts = json.loads(ACTIONS.read_text())
    rt, g = make()
    for name, a in acts.items():
        assert name.startswith("strictShifting_") and a["ctx"] == "vlua" and a["cat"] == "vehicle", name
        fn = a["onDown"].split("strictShifting.")[-1].split("(")[0]
        assert a["onDown"].startswith("if strictShifting then") and g.strictShifting[fn] is not None, name
    assert sorted(a["onDown"].split(".")[-1] for a in acts.values()) == ["cyclePreset() end", "summary() end", "toggleGrades() end"]


# ------------------------------------------------------------------------------------------------ synchros
def test_no_clutch_shift_never_engages_until_neutral():
    rt, g = make(engine="free")
    rt.execute("settle(2, 150)")                               # 2nd at 3481 rpm
    rt.execute("lever(0) run(10) lever(3) run(2)")             # clutch never touched
    assert st(g).pending.mode == "clash" and g.gb["isGrindingShift"]
    w0 = wear(g, 3)
    assert w0 > 0                                              # one-off clash sting
    for _ in range(18):                                        # lever held 3 s
        run(rt, 10)
        assert g.gb["gearIndex"] == 0 and g.gb["isGrindingShift"]
    assert g.gb["gearGrindLoop"]["vol"] == 1 and wear(g, 3) > w0 + 0.2   # loud, and it chews the synchro
    rt.execute("engineDev.outputAV1 = gb.outputAV1 * gb.gearRatios[3]")  # perfect rev-match while still pushing
    run(rt, 60)
    assert g.gb["gearIndex"] == 0
    run(rt, 60, clutch=1)                                      # clutch in while still pushing: still no
    assert g.gb["gearIndex"] == 0 and g.gb["isGrindingShift"]
    rt.execute("lever(0) run(2)")                              # lever back to N cancels the grind ([sl] L210-214)
    assert not g.gb["isGrindingShift"] and g.gb["gearIndex"] == 0 and st(g).pending is None
    w1 = wear(g, 3)
    rt.execute("run(20) lever(3)")                             # reselect with the clutch in: goes in
    assert rt.eval("engageWait(3, 30)") is not None
    assert wear(g, 3) == w1                                    # a clean re-selection adds no wear
    run(rt, 150, clutch=0)
    r = g.strictShifting.lastRecord
    assert r.result == "clash" and r.clashes == 1 and r.score <= 55, (r.result, r.score)

    rt, g = make(engine="free", preset="off")                  # vanilla: the same mistake grinds in by itself
    rt.execute("settle(2, 150)")
    rt.execute("lever(0) run(10) lever(3) run(2)")
    assert g.gb["isGrindingShift"]
    assert rt.eval("engageWait(3, 180)") is not None


def blocked_setup(gap, **kw):
    rt, g = make(**kw)
    rt.execute(f"settle(1, {OUT1})")                           # 1st at 6000 rpm
    rt.execute(f"input.clutch = 1 run(3) lever(0) run({gap}) lever(2) run(2)")
    return rt, g


def test_clutch_in_too_fast_is_blocked_then_engages():
    need = (6000 * RPM - OUT1 * 2.43) / 1200                   # 0.176 s at synchroRate 1200
    rt, g = blocked_setup(6)                                   # lever in after (6+1)/60 = 0.117 s >= 0.5 x need
    assert abs(g.gb["shiftMaxSynchroRate"][2] - 1200) < 1e-9
    p = st(g).pending
    assert p.mode == "block" and abs(p.need - need) < 0.01, (p.mode, p.need)
    assert g.gb["gearIndex"] == 0 and wear(g, 2) == 0 and g.gb["gearGrindLoop"]["maxVol"] == 0
    n = rt.eval("engageWait(2, 60)")
    assert n is not None and 0.6 * need <= n / 60 <= need + 0.1, n  # held until synced, then in
    assert wear(g, 2) == 0 and g.gb["gearGrindLoop"]["maxVol"] == 0  # silent, no damage
    rt.execute("engineDev.outputAV1 = gb.outputAV1 * gb.gearRatios[2]")
    run(rt, 150, clutch=0)
    r = g.strictShifting.lastRecord
    assert r.result == "block" and r.letter == "A" and r.score == 95, (r.result, r.score)

    rt, g = blocked_setup(3)                                   # 0.067 s < 0.5 x need: forced past the blocker
    assert st(g).pending.mode == "forced"
    n = rt.eval("engageWait(2, 120)")
    assert n is not None                                       # crunches, then goes in once synced
    assert g.gb["gearGrindLoop"]["maxVol"] == 1 and wear(g, 2) > 0.01 and st(g).dog[2] > 0

    rt, g = blocked_setup(12)                                  # 0.217 s >= need: clean, no delay
    assert g.gb["gearIndex"] == 2 and st(g).pending is None and wear(g, 2) == 0


def test_sync_time_counts_from_clutch_in():
    """Coasting in N with the clutch up, then clutch in and straight into gear: vanilla credits the whole neutral time."""
    def coast(**kw):
        rt, g = make(**kw)
        rt.execute("settle(3, 150)")
        rt.execute("input.clutch = 1 run(3) lever(0) run(3) input.clutch = 0 run(120)")  # 2 s in N, clutch up
        rt.execute("input.clutch = 1 run(2) lever(2) run(2)")
        return rt, g
    rt, g = coast()
    assert g.gb["gearIndex"] == 0 and st(g).pending.mode in ("block", "forced")
    assert rt.eval("engageWait(2, 60)") is not None
    rt, g = coast(overrides={"clutchSyncTime": False})
    assert g.gb["gearIndex"] == 2                              # vanilla rule: accepted at once


# ------------------------------------------------------------------------------------------------ over-rev
def overrev(peaks, rnd=0.0, dt=None, preset="realistic", **kw):
    """Hold each (ratio, frames) of `peaks` in 3rd gear, return the engine."""
    rt, g = make(preset=preset, **kw)
    rt.execute("settle(3, 150)")
    rt.execute(f"setRandom({rnd})")
    for ratio, frames in peaks:
        rt.execute(f"engineDev.outputAV1 = {ratio * LIMIT}")
        rt.execute(f"run({frames}, {dt or 'nil'})")
    rt.execute(f"engineDev.outputAV1 = {0.9 * LIMIT} run(3)")
    return rt, g, g.engineDev


def test_money_shift_damage_bands():
    for peak in (1.04, 1.07, 1.0999):                          # below floatRatio: never damage, even with the worst roll
        rt, g, e = overrev([(peak, 12)], rnd=0.0)
        assert e["outputTorqueState"] == 1 and not e["lockedUp"], peak
        assert (peak >= 1.05) == ("no damage" in msgs(rt, "strictShifting.damage")), peak
    rt, g, e = overrev([(1.11, 6)], rnd=0.0)                   # float band, roll hits (p = 0.05)
    assert abs(e["outputTorqueState"] - 0.92) < 1e-12 and g.damage["engine.mildOverrevDamage"]
    rt, g, e = overrev([(1.11, 6)], rnd=0.99)                  # float band, roll misses
    assert e["outputTorqueState"] == 1 and "no contact" in msgs(rt)
    rt, g, e = overrev([(1.19, 1)], rnd=0.0, dt=1 / 120)       # 8 ms above 1.10 < floatDwell 20 ms
    assert e["outputTorqueState"] == 1
    rt, g, e = overrev([(1.15, 3), (1.25, 3), (1.18, 3)], rnd=0.99)  # judged once, by the peak
    assert abs(e["outputTorqueState"] - 0.75) < 1e-12, e["outputTorqueState"]
    rt, g, e = overrev([(1.36, 2)])                            # lock-up
    assert e["lockedUp"] and g.damage["engine.catastrophicOverrevDamage"] and "engine_explode" in g.sfx[1]
    assert e["maxOverRevDamage"] == 1e9                        # vanilla's time accumulator parked: no double count
    rt, g, e = overrev([(1.25, 6)], preset="off")              # off: nothing from the mod, vanilla field untouched
    assert e["outputTorqueState"] == 1 and e["maxOverRevDamage"] == 1500


def test_money_shift_through_the_lever():
    rt, g = make(engine="follow")
    out = 4753 * RPM / 1.32                                    # 4th at 4753 rpm -> 2nd = 8750 rpm = 1.25x limiter
    rt.execute(f"settle(4, {out})")
    rt.execute("setRandom(0.99) input.clutch = 1 run(3) lever(0) run(20) lever(2) run(20)")
    assert g.gb["gearIndex"] == 2                              # enough time with the clutch in: it goes in
    rt.execute("input.clutch = 0 run(12)")                     # dump it: the wheels drive the engine to 8750 rpm
    rt.execute("ENGINE = 'fixed' engineDev.outputAV1 = 5000 * RPM run(150)")  # driver brakes, revs drop
    assert abs(g.engineDev["outputTorqueState"] - 0.75) < 1e-3
    r = g.strictShifting.lastRecord
    assert r["from"] == 4 and r.to == 2 and r.letter == "F" and 1.24 < r.peakRatio < 1.26 and "bent" in r.damage


# ------------------------------------------------------------------------------------------------ pop-out
def reversals(rt, n):
    """n load reversals in the current gear: engine 5 rad/s above / below the input shaft (drive / overrun)."""
    for k in range(n):
        rt.execute(f"engineDev.outputAV1 = gb.inputAV {'+' if k % 2 == 0 else '-'} 5 run(10)")


def test_pop_out_only_after_forced_gear_and_load_reversal():
    rt, g = make()
    rt.execute("settle(3, 150) setRandom(0)")                  # clean 3rd, every roll would hit
    reversals(rt, 12)
    assert g.gb["gearIndex"] == 3 and session(g).popouts == 0  # never ground: never pops
    rt.execute("settle(2, 150)")
    rt.execute("lever(0) run(10) lever(3) run(30) lever(0) run(2)")  # clutchless clash into 3rd, back to N
    rt.execute("input.clutch = 1 engineDev.outputAV1 = gb.outputAV1 * gb.gearRatios[3] run(20) lever(3) run(10)")
    rt.execute("input.clutch = 0 run(5)")
    assert g.gb["gearIndex"] == 3 and st(g).dog[3] > 0
    rt.execute("engineDev.outputAV1 = gb.inputAV + 5 run(300)")  # 5 s of steady drive: no pop
    assert g.gb["gearIndex"] == 3 and session(g).popouts == 0
    rt.execute("engineDev.outputAV1 = gb.inputAV - 5 run(3)")    # lift: load reversal
    assert g.gb["gearIndex"] == 0 and session(g).popouts == 1
    assert "popped out" in msgs(rt, "strictShifting.damage")
    rt.execute("run(30) lever(0) input.clutch = 1 run(20) lever(3) run(10)")  # lever through N and back: re-engages
    assert g.gb["gearIndex"] == 3


# ------------------------------------------------------------------------------------------------ grading
def test_grades():
    rt, g = make(engine="follow")
    rt.execute("settle(3, 150)")                                                  # 3rd at 2421 rpm
    rt.execute("input.clutch = 1 run(3) lever(0) run(24) lever(2) run(10)")       # unhurried 3->2
    assert g.gb["gearIndex"] == 2
    rt.execute("engineDev.outputAV1 = gb.outputAV1 * gb.gearRatios[2] + 3")      # blipped to match (+29 rpm)
    run(rt, 150, clutch=0)
    r = g.strictShifting.lastRecord
    assert r["from"] == 3 and r.to == 2 and r.result == "ok" and r.letter == "A" and r.score >= 98, (r.result, r.score)
    assert abs(r.revErr) < 60 and "A 9" in msgs(rt, "strictShifting.grade").splitlines()[-1]

    rt.execute("input.clutch = 1 run(3) lever(0) run(24) lever(3) run(10)")       # 2->3, revs left 1100 rpm high
    rt.execute("engineDev.outputAV1 = gb.outputAV1 * gb.gearRatios[3] + 1100 * RPM")
    run(rt, 150, clutch=0)
    r = g.strictShifting.lastRecord
    assert r.letter == "A" and r.score == 94 and 1050 < r.revErr < 1150, (r.letter, r.score, r.revErr)  # upshift: 800 rpm free

    rt.execute("input.clutch = 1 run(3) lever(0) run(24) lever(2) run(10)")       # 3->2, no blip: 1060 rpm low
    run(rt, 150, clutch=0)
    r = g.strictShifting.lastRecord
    assert r.letter == "B" and r.score == 79 and -1100 < r.revErr < -1000, (r.letter, r.score, r.revErr)

    G = g.strictShifting.GRADE
    lua_rec = lambda **f: rt.table_from(dict({"from": 3, "to": 2, "result": "ok", "clashes": 0, "slipJ": 0, "peakRatio": 0.9,
                                              "shockSF": 1, "tOut": 0, "engagedAt": 0.5, "revErr": 0}, **f))
    grade = lambda **f: g.strictShifting.gradeRecord(lua_rec(**f))
    assert grade()[1] == "A"
    assert grade(result="clash", clashes=1)[0] == 100 - G.clash                   # 55, D
    assert grade(result="clash", clashes=2)[1] in ("D", "F")
    assert grade(result="forced", clashes=1)[0] == 75
    assert grade(revErr=-1500)[0] == 70                                           # downshift 1500 rpm low: -30
    assert grade(peakRatio=1.06)[0] == 75 and grade(peakRatio=1.03)[0] == 90
    assert grade(peakRatio=1.12)[1] == "F" and grade(peakRatio=1.12)[0] <= 39     # money shift is always F
    assert grade(lug=True, ride=True)[0] == 80
    assert grade(**{"from": 2, "to": 3, "revErr": 1300})[0] == 90                 # upshift: 800 rpm free, then 1/50


# ------------------------------------------------------------------------------------------------ vanilla when off
SCRIPT = ["settle(2, 150)", "lever(0) run(10) lever(3) run(90)", "lever(0) run(5) input.clutch = 1 run(10) lever(3) run(30)",
          "input.clutch = 0 run(60)", f"input.clutch = 1 run(3) lever(0) run(3) lever(4) run(40)", "input.clutch = 0 run(60)"]


def trace(rt, g):
    out = []
    for step in SCRIPT:
        rt.execute(step)
        out.append((g.gb["gearIndex"], bool(g.gb["isGrindingShift"]), round(wear(g, 3), 12), round(wear(g, 4), 12),
                    round(g.gb["inputAV"], 9), round(g.engineDev["outputAV1"], 9)))
    return out


def test_off_preset_is_vanilla():
    rt0, g0 = make(engine="free", mods=())                     # no strictShifting at all
    ref = trace(rt0, g0)
    rt, g = make(engine="free", preset="off")
    assert trace(rt, g) == ref
    assert rt.eval("vanilla()")
    assert all(g.gb["shiftMaxSynchroRate"][i] == 5000 for i in range(-1, 7)) and g.engineDev["maxOverRevDamage"] == 1500
    assert "strictShifting" not in msgs(rt) and session(g).shifts == 0
    rt, g = make(engine="free")                                # realistic differs (sanity check of the comparison)
    assert trace(rt, g) != ref
    assert g.strictShifting.setPreset("off") == "off"          # switching off at runtime restores everything
    assert rt.eval("vanilla()")
    assert all(g.gb["shiftMaxSynchroRate"][i] == 5000 for i in range(-1, 7)) and g.engineDev["maxOverRevDamage"] == 1500
    for kw in ({"auto": True}, {"mode": "arcade"}):            # clutch assistant / arcade: pass-through
        rt, g = make(**kw)
        rt.execute("run(5)")
        assert not st(g).live and g.gb["shiftMaxSynchroRate"][2] == 5000 and g.engineDev["maxOverRevDamage"] == 1500


# ------------------------------------------------------------------------------------------------ manualRealism chain
def test_chains_with_manual_realism_in_both_load_orders():
    both = ("manualRealism", "strictShifting")
    for order in (both, both[::-1]):
        for hooks in (both, both[::-1]):
            for mr_syn in (None, 1500):
                rt, g = make(model="bastion", mods=order, hooks=hooks, mr_synchro=mr_syn, log_dir=LOGROOT / "chain")
                assert g.manualRealism is not None and g.strictShifting is not None
                assert rt.eval("shiftWrapped()")                # manualRealism's wrapper is on
                assert not rt.eval("vanilla()")                 # ours is on the device
                rt.execute("settle(2, 150)")
                want = mr_syn or 1200                                         # one owner of the synchro rate
                assert all(g.gb["shiftMaxSynchroRate"][i] == want for i in range(1, 7)), (order, mr_syn)
                s0 = session(g).shifts
                rt.execute("input.clutch = 1 run(3) lever(0) run(20) lever(7) run(250)")  # slot 7: manualRealism -> N
                assert g.gb["gearIndex"] == 0 and session(g).shifts == s0     # nothing selected, nothing graded
                rt.execute("lever(0) lever(3) run(10)")
                rt.execute("engineDev.outputAV1 = gb.outputAV1 * gb.gearRatios[3] input.clutch = 0 run(150)")
                assert g.gb["gearIndex"] == 3 and session(g).shifts == s0 + 1  # counted exactly once
                c0 = session(g).clashes
                rt.execute("lever(0) run(10) lever(2) run(30)")              # clutchless clash, classified once
                assert session(g).clashes == c0 + 1 and g.gb["gearIndex"] == 0
                rt.execute("lever(0) run(2)")
                for name in order[::-1] if mr_syn else order:                 # unload in either order
                    rt.execute(f"unload('{name}')")
                assert not rt.eval("shiftWrapped()")
                assert rt.eval("vanilla()")
                assert g.gb["shiftMaxSynchroRate"][2] == (mr_syn or 5000)     # never clobbered manualRealism's value
                assert g.engineDev["maxOverRevDamage"] == 1500


def test_someone_wrapping_on_top_of_us():
    rt, g = make()
    rt.execute("run(2) local inner = gb.setGearIndex outerCalls = 0 "
               "gb.setGearIndex = function(d, i, t) outerCalls = outerCalls + 1 return inner(d, i, t) end")
    rt.execute("settle(2, 150)")
    assert g.outerCalls > 0 and session(g).shifts == 1
    rt.execute("unload('strictShifting')")                     # cannot unwrap from below: ours turns into pass-through
    rt.execute("lever(0) run(10) lever(3) run(5)")
    assert g.outerCalls > 0 and g.gb["isGrindingShift"] and g.strictShifting is None


# ------------------------------------------------------------------------------------------------ reset, session, CSV, controls
def test_session_survives_reset_and_lua_reload():
    rt, g = make()
    rt.execute("settle(2, 150) lever(0) run(10) lever(3) run(30) lever(0) run(200)")  # one clean, one clash (timed out)
    s = session(g)
    assert s.shifts == 2 and s.clashes == 1 and st(g).dog[3] > 0
    rt.execute("strictShifting.onReset() gb:reset({}) run(3)")  # R: hook first, then the device reset ([main] L454, L464)
    assert session(g).shifts == 2 and st(g).dog[3] is None and wear(g, 3) == 0 and st(g).rec is None
    assert "Session (realistic): 2 shifts" in msgs(rt, "strictShifting.summary")
    data = py(g.strictShifting.onSerialize("reload"))  # Ctrl+R: a new Lua VM gets the serialized data
    rt2, g2 = make()
    g2.strictShifting.onDeserialize(rt2.table_from(data, recursive=True))
    assert session(g2).shifts == 2 and session(g2).grades["D"] == 1


def test_csv_log():
    d = Path(tempfile.mkdtemp(dir=LOGROOT))
    rt, g = make(model="vivace", log_dir=d)
    rt.execute("settle(2, 150) input.clutch = 1 run(3) lever(0) run(20) lever(3) run(10) input.clutch = 0 run(150)")
    files = list(d.glob("vivace_*.csv"))
    assert len(files) == 1
    rows = list(csv.reader(files[0].open()))
    assert rows[0][0] == "time" and "revErr_rpm" in rows[0] and len(rows) == 3
    assert all(len(r) == len(rows[0]) for r in rows), [len(r) for r in rows]
    hdr = rows[0]
    assert rows[2][hdr.index("from")] == "2" and rows[2][hdr.index("to")] == "3" and rows[2][hdr.index("grade")] in "ABCDF"


def test_controls_and_settings_persist():
    rt, g = make()
    rt.execute("run(2)")
    ss = g.strictShifting
    assert ss.cyclePreset() == "brutal" and g.gb["shiftMaxSynchroRate"][3] == 1000 and ss.C.boomRatio == 1.28
    assert g.FILES["settings/strictShifting.json"]["preset"] == "brutal"
    assert ss.cyclePreset() == "off" and rt.eval("vanilla()") and g.gb["shiftMaxSynchroRate"][3] == 5000
    assert ss.cyclePreset() == "realistic" and g.gb["shiftMaxSynchroRate"][3] == 1200
    assert ss.toggleGrades() is False and g.FILES["settings/strictShifting.json"]["showGrades"] is False
    rt.execute("settle(2, 150)")
    assert "strictShifting.grade" not in [m["cat"] for m in g.messages.values()] and session(g).shifts == 1
    assert ss.set("floatRatio", 1.12) == 1.12 and g.FILES["settings/strictShifting.json"]["overrides"]["floatRatio"] == 1.12
    rt2, g2 = make(preset="brutal", overrides={"floatRatio": 1.12})  # a new car reads the saved file
    assert g2.strictShifting.C.floatRatio == 1.12 and g2.strictShifting.C.synchroRate == 1000


def test_dump_riding_lugging():
    rt, g = make(overrides={"breakage": True, "shockBreak": 1.0})
    rt.execute("settle(1, 0.0001) electrics.values.wheelspeed = 0 engineDev.outputAV1 = 4000 * RPM")
    rt.execute("input.clutch = 1 run(5) setRandom(0) input.clutch = 0 run(40)")     # side-step at 4000 rpm
    assert session(g).dumps == 1 and session(g).maxShock > 1.4 and list(g.broken.values()) == ["halfshaft_RL"]
    assert g.clutchDev["damageLockTorqueCoef"] < 1                                  # slip wore the lining a little
    rt, g = make()                                                                  # breakage off by default
    rt.execute("settle(1, 0.0001) electrics.values.wheelspeed = 0 engineDev.outputAV1 = 4000 * RPM")
    rt.execute("input.clutch = 1 run(5) setRandom(0) input.clutch = 0 run(40)")
    assert session(g).dumps == 1 and len(g.broken) == 0
    rt, g = make()
    rt.execute("settle(4, 1200 * RPM / 1.32) input.throttle = 1 run(120)")          # 1200 rpm in 4th, floored
    assert session(g).lugs == 1 and "Lugging" in msgs(rt)
    rt, g = make()
    rt.execute("settle(3, 150) electrics.values.wheelspeed = 15 input.clutch = 0.3 run(200)")  # 49% capacity at speed
    assert session(g).rides == 1 and "Riding" in msgs(rt)


LOGROOT = Path(tempfile.mkdtemp(prefix="strictShifting_test_"))

if __name__ == "__main__":
    tests = [(k, fn) for k, fn in globals().items() if k.startswith("test_") and callable(fn)]
    failed = 0
    for name, fn in tests:
        try:
            fn()
            print(f"PASS {name}")
        except Exception as e:  # noqa: BLE001
            failed += 1
            line = traceback.extract_tb(e.__traceback__)[-1].lineno
            print(f"FAIL {name} (line {line}): {e!r}")
    print(f"{len(tests) - failed}/{len(tests)} passed on {runtime().eval('jit.version')}")
    shutil.rmtree(LOGROOT, ignore_errors=True)
    sys.exit(1 if failed else 0)
