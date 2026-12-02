#!/usr/bin/env python3
"""Offline test of manual_realism/.../steeringCharacter.lua under LuaJIT (lupa) with stubbed BeamNG globals.

Most tests emulate the hydros.lua lines around the hook (L463-470 call it, L213 turns the result into force).
test_real_hydros_* also runs the game's own lua/vehicle/hydros.lua + lua/common/filters.lua (read only) when
they are found (BEAMNG_DIR = game folder, else the default Steam folder on Windows or in a CrossOver bottle). Run with a Python whose lupa is
built on LuaJIT:   python test_steering_character.py      (or: pytest test_steering_character.py)
"""
import math
import os
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
MOD = HERE / "manual_realism/lua/vehicle/extensions/auto/steeringCharacter.lua"
STEAM_GAME = "Program Files (x86)/Steam/steamapps/common/BeamNG.drive"
GAME = next((d for d in (Path(os.environ.get("BEAMNG_DIR", "/nonexistent")), Path("C:/") / STEAM_GAME,
                         Path.home() / "Library/Application Support/CrossOver/Bottles/Steam/drive_c" / STEAM_GAME)
             if (d / "lua/vehicle/hydros.lua").exists()), Path("/nonexistent"))
TMAX = 5.5                    # N m at 100 % output (the stub's binding "Current torque")
K_PER_G = 15.0                # rim N m per g on centre: real ~20 N m/g x 0.757 rim scaling (notes Q2/Q5)

HARNESS = """
logs = {}
function log(level, tag, msg) logs[#logs + 1] = level .. "|" .. tag .. "|" .. msg end
playerInfo = {anyPlayerSeated = true}
AI = false
ai = {isDriving = function() return AI end}
electrics = {values = {wheelspeed = 0, airspeed = 0}}
v = {data = {model = OPTS.model, vehicleDirectory = "/vehicles/" .. OPTS.model .. "/",
             input = {FFBcoef = 9.5, steeringWheelLock = 540}}}
FFBID, EXT, EXTSETS, PS_RAMP = 0, 0, 0, nil
TMAX, KV, PHYS_DT = OPTS.tmax, 1.2 * 9.5, 0.0005
hydros = {wheelPowerSteeringCoef = OPTS.ps, wheelFFBForceCoefCurrent = 100, curForceLimit = 10, torqueCurrent = TMAX,
          enableFFB = true, enableVibration = false,
          setExternalForce = function(f) EXT = f; EXTSETS = EXTSETS + 1 end,
          getFFBID = function() return FFBID end}
-- hydros.lua L463-470: call the hook as update() does; L213: the force FFBcalc starts from, here in rim N m
-- (FFmax 10 = TMAX). nil if the hook told hydros to skip FFBcalc.
function physStep(simPos, hydroPos)
  local run = true
  if hydros.testHook then run = hydros.testHook(PHYS_DT, simPos, hydroPos) end
  if not run then return nil end
  return hydros.wheelFFBForceCoefCurrent * (KV * (simPos - hydroPos) * hydros.wheelPowerSteeringCoef + EXT) * TMAX / 10
end
-- `seconds` at `kmh`: rack load T(t) in vanilla rim N m, rim angle pos(t) in input units (1 = lock deg).
-- One frame every 33 physics steps (~60 Hz); a vanilla powerSteering controller may write PS_RAMP each frame.
function drive(seconds, kmh, T, pos)
  electrics.values.wheelspeed, electrics.values.airspeed = kmh / 3.6, kmh / 3.6
  local out, n = {}, math.floor(seconds / PHYS_DT + 0.5)
  local scale = 10 / (hydros.wheelFFBForceCoefCurrent * KV * TMAX)
  for i = 1, n do
    local t = (i - 1) * PHYS_DT
    if (i - 1) % 33 == 0 then
      if PS_RAMP then hydros.wheelPowerSteeringCoef = PS_RAMP end   -- powerSteering.lua L27, before L99
      M.updateGFX(33 * PHYS_DT)
    end
    local p = pos and pos(t) or 0
    out[i] = physStep(p, p - (T and T(t) or 0) * scale) or 0 / 0
  end
  return out
end
-- Hands-off rim: J dw/dt = -torque (positive force resists positive motion, hydros L253/L262-267) and the game
-- sees the angle `delay` s late. No rack load, so only the mod's drag acts. Returns rim speed in deg/s per step.
function handsOff(J, delay, w0, seconds, kmh)
  electrics.values.wheelspeed, electrics.values.airspeed = kmh / 3.6, kmh / 3.6
  local lock, nd = v.data.input.steeringWheelLock, math.floor(delay / PHYS_DT + 0.5)
  local hist, theta, w, ws = {}, 0, w0, {}
  for i = 1, math.floor(seconds / PHYS_DT + 0.5) do
    if (i - 1) % 33 == 0 then M.updateGFX(33 * PHYS_DT) end
    hist[i] = theta
    local seen = hist[math.max(1, i - nd)] / lock
    w = w - physStep(seen, seen) / J * PHYS_DT * 180 / math.pi
    theta = theta + w * PHYS_DT
    ws[i] = w
  end
  return ws
end
M = dofile(OPTS.path)
if OPTS.profile then M.CARS[OPTS.model:lower()] = OPTS.profile end
"""

# Real hydros.lua: just enough of the vehicle VM for init(), onFFBConfigChanged(), updateGFX() and update().
REAL_HARNESS = """
local max, min, abs = math.max, math.min, math.abs        -- common/mathlib.lua L1180-1206, L1244; utils.lua L706
function sign2(x) return max(min(x * math.huge, 1), -1) end
function sign(x) return max(min((x * 1e200) * 1e200, 1), -1) end
function signApply(s, v) local absv = abs(v) return max(min((s * 1e200) * 1e200, absv), -absv) end
function clamp(x, lo, hi) return min(max(x, lo), hi) end
function square(a) return a * a end
function lerp(a, b, t) return a + (b - a) * t end
function tableSize(t) local n = 0 for _ in pairs(t) do n = n + 1 end return n end
function nop() end
function dumps(x) return tostring(x) end
function log() end
function BNG_LOG_ERR() end
CLOCK = 0
os.clockhp = function() return CLOCK end
physicsDt, lastDt = 0.0005, 33 * 0.0005
playerInfo = {anyPlayerSeated = true}
ai = {isDriving = function() return false end}
sensors = {gx = 0}
input = {state = {steering = {val = 0}}}
input_haptics = {initHaptics = nop, setFFBIDs = nop, setFFBPeriod = nop, vibrationUpdate = nop}
electrics = {values = {wheelspeed = 80 / 3.6, airspeed = 80 / 3.6, steering_input = 0}}
v = {data = {model = OPTS.model, vehicleDirectory = "/vehicles/" .. OPTS.model .. "/",
  input = {FFBcoef = 9.5, steeringWheelLock = 540},
  hydros = {{beamCID = 0, inputSource = "steering", inputCenter = 0, inputInLimit = -1, inputOutLimit = 1,
             inputFactor = 1, inLimit = 0.9, outLimit = 1.1, inRate = 50, outRate = 50}}}}
SENT, RATIO, STRETCH = {}, 1, 0
obj = {sendForceFeedback = function(_, id, f) SENT[#SENT + 1] = f end,
  beamIsBroken = function() return false end,
  getBeamLength = function() return RATIO - STRETCH end,   -- ref length 1; STRETCH = the tie-rod load
  setBeamLengthRefRatio = function(_, _, r) RATIO = r end,
  setBeamLengthRefDeformedRatio = function(_, _, r) RATIO = r end,
  getBeamRefLength = function() return 1 end,
  getRealdt = function() return 33 * physicsDt end,
  getId = function() return 1 end}
dofile(OPTS.game .. "/lua/common/filters.lua")
hydros = dofile(OPTS.game .. "/lua/vehicle/hydros.lua")
hydros.init()
hydros.onFFBConfigChanged({steering = {FFBID = 0, ffbSendms = 1, ffbParams = {forceCoef = 100, smoothing = 50,
  lowspeedCoef = true, torqueCurrent = 5.5, torqueDesired = 5.5, softlockForce = 0, gforceCoef = 0, frequency = 0}}})
if OPTS.mod then
  M = dofile(OPTS.mod)
  if OPTS.profile then M.CARS[OPTS.model:lower()] = OPTS.profile end
  if OPTS.identity then M.PROFILES.identity = {type = "manual", gPark = 1, v1 = 0, v2 = 0, gain = 1, knee = 1, lin = 1,
                                               fc = 0, h = 1, fric = 0, scrub = 0, vScrub = 15} end
  M.onExtensionLoaded()
end
-- 10 s of driving: frames in main.lua order (extensions updateGFX L99, then hydros.updateGFX L100), 33 physics
-- steps per frame (L80). Rim sweeps +-0.3; the tie-rod load starts at 8 s, after curForceLimit has ramped (L391).
function run()
  for f = 0, 605 do
    local t = f * 33 * physicsDt
    electrics.values.steering_input = 0.3 * math.sin(2 * math.pi * 0.5 * t)
    if M then M.updateGFX(33 * physicsDt) end
    hydros.updateGFX(33 * physicsDt)
    for s = 1, 33 do
      CLOCK = CLOCK + physicsDt
      local ts = t + s * physicsDt
      STRETCH = ts < 8 and 0 or 2.5e-4 * math.sin(2 * math.pi * 1.3 * ts) + 5e-5 * math.sin(2 * math.pi * 37 * ts)
      hydros.update(physicsDt)
    end
  end
  return SENT
end
"""


def runtime():
    try:
        from lupa.luajit21 import LuaRuntime
    except ImportError:
        from lupa import LuaRuntime
    rt = LuaRuntime(unpack_returned_tuples=True)
    assert rt.eval("jit ~= nil"), "this test must run on LuaJIT (lupa built against LuaJIT)"
    return rt


def load(model="testcar", profile=None, ps=1.0):
    rt = runtime()
    g = rt.globals()
    g.OPTS = rt.table_from({"model": model, "profile": profile, "ps": ps, "tmax": TMAX, "path": str(MOD)})
    rt.execute(HARNESS)
    return rt, g, g.M.onExtensionLoaded()


def profiles(kind=None):
    g = load("bastion")[1]
    return sorted(k for k, p in g.M.PROFILES.items() if p["type"] != "vanilla" and kind in (None, p["type"]))


_KINDS = {}


def kinds():
    if not _KINDS:
        _KINDS.update((k, p["type"]) for k, p in load("bastion")[1].M.PROFILES.items())
    return _KINDS


def drive(rt, g, seconds, kmh, T="0", pos=None):
    f = rt.eval(f"function(t) return {T} end")
    p = rt.eval(f"function(t) return {pos} end") if pos else None
    out = list(g.drive(seconds, kmh, f, p).values())
    assert len(out) == round(seconds / 0.0005) and not any(x != x for x in out), "hook stopped FFBcalc"
    return out


def steady(rt, g, kmh, T):
    return drive(rt, g, 0.6, kmh, repr(T))[-1]


def test_output_never_exceeds_limit():
    rough = "25 * math.sin(2 * math.pi * 3 * t) + 10 * math.sin(2 * math.pi * 41 * t)"
    for name in profiles():
        for lim in (10, 5, 1, 0):            # full, Safety torque at half, spike-preventer ramp, no intact hydro
            for kmh in (0, 120):
                rt, g, _ = load(profile=name)
                g.hydros.curForceLimit = lim
                out = drive(rt, g, 1.0, kmh, rough, "0.8 * math.sin(2 * math.pi * 2 * t)")  # up to ~5400 deg/s
                assert max(map(abs, out)) <= lim * TMAX / 10 + 1e-12, (name, lim, kmh, max(map(abs, out)))


def test_epas_lighter_at_parking_than_highway():
    swing = {}
    for name in profiles():
        rt, g, _ = load(profile=name)
        park, hwy = steady(rt, g, 0, 0.5) / 0.5, steady(rt, g, 100, 0.5) / 0.5    # output per unit rack load
        swing[name] = hwy - park
        gp = g.M.PROFILES[name]["gPark"]
        assert abs(park / hwy - gp) < 0.01, (name, park, hwy, gp)
    t = kinds()
    epas = [swing[n] for n in swing if t[n] == "epas"]
    hyd = [swing[n] for n in swing if t[n] == "hydraulic"]
    assert min(epas) > 0.35 and max(hyd) < 0.2 and min(hyd) > 0 and swing["ae86"] == 0, swing


def test_on_centre_gradient_steeper_below_0p1g():
    for name in profiles():
        rt, g, _ = load(profile=name)
        o0, o1, o3 = (steady(rt, g, 100, K_PER_G * gg) for gg in (0.0, 0.1, 0.3))
        lo, hi = (o1 - o0) / 0.1, (o3 - o1) / 0.2
        if kinds()[name] == "manual":
            assert abs(hi / lo - 1) < 1e-6, (name, lo, hi)                  # no assist knee
        else:
            assert lo > 1.1 * hi, (name, lo, hi)
        print(f"  {name:13s} gradient 0-0.1 g {lo:5.1f}, 0.1-0.3 g {hi:5.1f} N m/g (native {K_PER_G})")


def test_epas_filters_30hz_road_detail():
    def gain(name, hz):
        rt, g, _ = load(profile=name)
        out = drive(rt, g, 2.0, 100, f"0.2 * math.sin(2 * math.pi * {hz} * t)")[2000:]
        return (max(out) - min(out)) / 2 / 0.2
    t = kinds()
    g30 = {n: gain(n, 30) for n in profiles()}
    passive = min(g30[n] for n in g30 if t[n] != "epas")
    assert passive > 0.97, g30
    for n in g30:
        if t[n] == "epas":
            assert g30[n] < 0.65 * passive and gain(n, 1) > 0.95, (n, g30[n], passive)  # detail cut, SAT kept
    epas = [g30[n] for n in g30 if t[n] == "epas"]
    assert sum(epas) / len(epas) < 0.5 * passive, g30
    print("  30 Hz gain: " + ", ".join(f"{n} {g30[n]:.2f}" for n in sorted(g30, key=g30.get)))


def test_friction_cannot_oscillate():
    for name in profiles():
        for kmh in (0, 100):
            rt, g, _ = load(profile=name)
            # held positions of either sign (zero velocity) give exactly zero; it only acts while moving
            out = drive(rt, g, 0.5, kmh, "0", "(math.floor(t * 2000 + 0.5) % 100 < 50) and 0.2 or -0.2")
            pos = [0.2 if i % 100 < 50 else -0.2 for i in range(len(out))]
            assert all(o == 0 for i, o in enumerate(out) if i and pos[i] == pos[i - 1]), name
            # while moving it always opposes the motion (dissipative)
            out = drive(rt, g, 2.0, kmh, "0", "0.05 * math.sin(2 * math.pi * 0.5 * t)")
            pos = [0.05 * math.sin(2 * math.pi * 0.5 * (i * 0.0005)) for i in range(len(out))]
            assert all(o * (pos[i] - pos[i - 1]) >= 0 for i, o in enumerate(out) if i), name
            assert max(out) > 0.05, name
            # closed loop, hands off: 0.015 kg m^2 rim + rotor, 30 ms game/USB delay, flicked at 200 deg/s.
            # The drag must not sustain an oscillation: each 0.25 s window peaks lower, ending near rest.
            ws = list(g.handsOff(0.015, 0.03, 200, 3.0, kmh).values())
            peaks = [max(map(abs, ws[i:i + 500])) for i in range(0, len(ws), 500)]
            assert all(b <= a + 1e-9 for a, b in zip(peaks, peaks[1:])) and peaks[-1] < 4, (name, kmh, peaks)
    # the check has teeth: a 3x lighter rim (below the documented bound) does keep ringing
    rt, g, _ = load(profile="ae86")
    ws = list(g.handsOff(0.005, 0.03, 200, 3.0, 0).values())
    assert max(map(abs, ws[-500:])) > 20, "closed-loop check cannot detect an oscillation"


def test_unknown_car_and_ai_leave_vanilla_untouched():
    rt, g, loaded = load("scintilla", ps=0.8)          # no profile
    assert loaded is False and g.hydros.testHook is None
    g.M.onExtensionUnloaded()                          # what the loader does after `false` (extensions.lua L240-241)
    rt.execute("M = {updateGFX = function() end}")     # ...and it is gone: nothing of ours runs any more
    out = drive(rt, g, 0.3, 60, "1.0", "0.1 * math.sin(10 * t)")
    assert g.EXTSETS == 0 and g.hydros.wheelPowerSteeringCoef == 0.8 and max(abs(o - 0.8) for o in out) < 1e-12
    for setup in ("AI = true", "FFBID = -1", "playerInfo.anyPlayerSeated = false", "EnvyFFB = {}"):
        rt, g, _ = load("bastion", ps=0.8)
        rt.execute(setup)                              # from the start: never touches anything
        out = drive(rt, g, 0.3, 60, "1.0", "0.1 * math.sin(10 * t)")
        assert g.EXTSETS == 0 and g.hydros.wheelPowerSteeringCoef == 0.8, setup
        if setup.startswith("AI") or setup.startswith("Envy"):
            assert max(abs(o - 0.8) for o in out) < 1e-12, setup
    rt, g, _ = load("bastion", ps=0.8)
    drive(rt, g, 0.3, 60, "1.0")
    assert g.hydros.wheelPowerSteeringCoef == 0 and g.EXTSETS > 0     # active: vanilla gain off
    g.AI = True                                                       # AI takes over mid-drive
    out = drive(rt, g, 0.3, 60, "1.0")
    assert g.hydros.wheelPowerSteeringCoef == 0.8 and g.EXT == 0 and max(abs(o - 0.8) for o in out) < 1e-12
    n = g.EXTSETS
    drive(rt, g, 0.3, 60, "1.0")
    assert g.EXTSETS == n
    rt, g, _ = load("bastion")
    rt.execute("EnvyFFB = {}")
    drive(rt, g, 0.1, 60)
    drive(rt, g, 0.1, 60)
    assert sum("EnvyFFB" in s for s in g.logs.values()) == 1           # logged once, not every frame


def test_disable_restores_vanilla():
    rt, g, _ = load("bastion", ps=0.75)                # bastion "Power Steering" part: constant 0.75
    assert any("car=bastion profile=mustang_s650" in s for s in g.logs.values())
    drive(rt, g, 0.3, 50, "1.0")
    assert g.hydros.wheelPowerSteeringCoef == 0 and g.EXT != 0
    g.PS_RAMP = 0.6                                    # an adaptive part rewrites the gain every frame
    drive(rt, g, 0.1, 50, "1.0")
    g.M.setEnabled(False)
    assert g.hydros.wheelPowerSteeringCoef == 0.6 and g.EXT == 0 and g.hydros.testHook is None
    n = g.EXTSETS
    out = drive(rt, g, 0.3, 50, "1.0", "0.1 * math.sin(10 * t)")
    assert g.EXTSETS == n and max(abs(o - 0.6) for o in out) < 1e-12  # exactly vanilla
    g.M.setEnabled(True)
    drive(rt, g, 0.05, 50, "1.0")
    assert g.hydros.testHook is not None and g.hydros.wheelPowerSteeringCoef == 0
    g.M.onExtensionUnloaded()                          # unload restores too
    assert g.hydros.wheelPowerSteeringCoef == 0.6 and g.EXT == 0 and g.hydros.testHook is None
    # BeamNG's latency tests take the hook (inputTests.lua L475): step aside, re-hook once it is freed (L478)
    rt, g, _ = load("bastion", ps=0.75)
    drive(rt, g, 0.1, 50, "1.0")
    rt.execute("OTHER = function(dt, s, h) return true, h end; hydros.testHook = OTHER")
    g.M.updateGFX(1 / 60)
    assert g.hydros.wheelPowerSteeringCoef == 0.75 and g.EXT == 0 and rt.eval("hydros.testHook == OTHER")
    g.hydros.testHook = None
    g.M.updateGFX(1 / 60)
    assert g.hydros.testHook is not None
    # watchdog: FFB on but the hook never called (changed hydros.lua) -> one warning, no spam
    for _ in range(300):
        g.M.updateGFX(1 / 60)
    assert sum("not being called" in s for s in g.logs.values()) == 1


def real_run(**kw):
    rt = runtime()
    g = rt.globals()
    g.OPTS = rt.table_from(dict(model="bastion", game=str(GAME), **kw))
    rt.execute(REAL_HARNESS)
    return list(g.run().values()), g


def test_real_hydros_identity_and_limit():
    if not (GAME / "lua/vehicle/hydros.lua").exists():
        print("  SKIP game hydros.lua not found (set BEAMNG_DIR)")
        return
    vanilla, gv = real_run()
    ident, gi = real_run(mod=str(MOD), profile="identity", identity=True)
    assert len(vanilla) == len(ident) > 1000 and gi.hydros.testHook is not None
    assert gi.hydros.wheelPowerSteeringCoef == 0                       # the mod really owned the force
    assert max(map(abs, vanilla)) > 1, "test load too small"
    assert max(abs(a - b) for a, b in zip(vanilla, ident)) < 1e-9      # hook args == wheelDispl, units exact
    shaped, gs = real_run(mod=str(MOD))                                # bastion -> mustang_s650
    lim = gs.hydros.curForceLimit
    assert max(map(abs, shaped)) <= lim + 1e-12
    assert max(abs(a - b) for a, b in zip(vanilla, shaped)) > 0.1      # and it does change the feel
    print(f"  real hydros.lua: identity profile == vanilla over {len(vanilla)} FFB sends; "
          f"mustang_s650 peak {max(map(abs, shaped)) / 10 * TMAX:.2f} vs vanilla {max(map(abs, vanilla)) / 10 * TMAX:.2f} N m")


if __name__ == "__main__":
    tests = [(k, fn) for k, fn in globals().items() if k.startswith("test_") and callable(fn)]
    failed = 0
    for name, fn in tests:
        try:
            fn()
            print(f"PASS {name}")
        except AssertionError as e:
            failed += 1
            print(f"FAIL {name}: {e!r}")
    print(f"{len(tests) - failed}/{len(tests)} passed on {runtime().eval('jit.version')}")
    sys.exit(1 if failed else 0)
