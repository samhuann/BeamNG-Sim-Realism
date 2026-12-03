#!/usr/bin/env python3
"""Offline test of manual_realism/.../manualRealism.lua under LuaJIT (lupa) with stubbed BeamNG globals,
including the driver aids (hill-start assist, rev-match, rev hang, anti-stall, launch control).

Also runs the game's own powertrain/frictionClutch.lua (read-only) to confirm capacity ~ clutchRatio^2,
and writes figures/data/clutch_capacity_curves.csv. Run with a Python that has lupa built on LuaJIT:
    python test_manual_realism.py        (or: pytest test_manual_realism.py)
"""
import csv
import math
import sys
import os
from pathlib import Path

HERE = Path(__file__).resolve().parent
MOD = HERE / "manual_realism/lua/vehicle/extensions/auto/manualRealism.lua"
CSV_OUT = HERE.parent / "figures/data/clutch_capacity_curves.csv"
def _game_dir():  # BEAMNG_DIR, else default Steam folder on Windows, else a CrossOver bottle on macOS
    for d in (os.environ.get("BEAMNG_DIR"), "C:/Program Files (x86)/Steam/steamapps/common/BeamNG.drive",
              str(Path.home() / "Library/Application Support/CrossOver/Bottles/Steam/drive_c/Program Files (x86)/Steam/steamapps/common/BeamNG.drive")):
        if d and (Path(d) / "lua").exists():
            return Path(d)
    return Path("/nonexistent")


GAME_CLUTCH = _game_dir() / "lua/vehicle/powertrain/frictionClutch.lua"
DT = 1 / 60
PEDALS = [i / 100 for i in range(101)]

# Stubs: just enough of the vehicle VM for the extension, plus emulation of the two things around it:
# controller.updateGFX in realistic mode with the assistant off (vehicleController L459-461, L549-551; shiftLogic L479)
# and the physics step (frictionClutch L84, L109). The engine stub only records what the mod writes to it
# (idle overrides, temp rev limiter); its rpm is set by the tests.
HARNESS = """
logs = {}
function log(level, tag, msg) logs[#logs + 1] = level .. "|" .. tag .. "|" .. msg end
playerInfo = {persona = nil}
settings = {getValue = function(k, d) if k == "autoClutch" then return OPTS.autoClutch end return d end}
electrics = {values = {clutchRatio = 1, clutch = 0, brake = 0, wheelspeed = 0, gearboxMode = OPTS.mode}}
input = {clutch = 0, throttle = 0, brake = 0}
v = {data = {model = OPTS.model, vehicleDirectory = "/vehicles/" .. OPTS.model .. "/"}}
RPM = math.pi / 30
SLOPE = 0      -- z of the forward unit vector = sin(pitch), + = nose up
obj = {getDirectionVector = function(self) return {x = 0, y = -math.sqrt(1 - SLOPE * SLOPE), z = SLOPE} end}
guihooks = {message = function(msg) logs[#logs + 1] = "msg|" .. msg end}
RATIOS = {[-1] = -3.4, [0] = 0, 3.66, 2.43, 1.69, 1.32, 1.00, 0.65, 0.55}
function makeDevices()
  engineDev = {type = "combustionEngine", idleAV = 800 * RPM, maxAV = 7000 * RPM, outputAV1 = 800 * RPM,
               idleAVOverwrite = 0, maxIdleThrottleOverwrite = 0, idleControllerP = 0.01,
               ignitionCoef = 1, isStalled = false, isDisabled = false}
  function engineDev:setTempRevLimiter(av) self.tempLimit = av end
  function engineDev:resetTempRevLimiter() self.tempLimit = nil end
  clutchDev = {type = OPTS.clutchType, electricsClutchRatioName = "clutchRatio", clutchRatio = 1, torqueDiff = 0, parent = engineDev}
  gb = {type = OPTS.gearboxType, parent = clutchDev, maxGearIndex = OPTS.gears, minGearIndex = -1, shiftMaxSynchroRate = {},
        gearIndex = 0, gearRatio = 0, outputAV1 = 0}
  for i = -1, OPTS.gears do gb.shiftMaxSynchroRate[i] = 5000 end
end
makeDevices()
function setGear(n) gb.gearIndex, gb.gearRatio = n, RATIOS[n] end  -- what an accepted shift does (manualGearbox L255-256)
powertrain = {getDevice = function(name) if name == "gearbox" then return gb elseif name == "mainEngine" then return engineDev end end}
shiftCalls = {}
controller = {mainController = {shiftToGearIndex = function(i) shiftCalls[#shiftCalls + 1] = i end}}
function frame(pedal, dt)
  input.clutch = pedal
  local r = 1 - (electrics.values.clutchOverride or math.min(math.max(input.clutch, 0), 1))
  electrics.values.clutch, electrics.values.clutchRatio = 1 - r, r
  electrics.values.brake = math.min(math.max(input.brake, 0), 1)  -- the controller rewrites brake every frame (L549)
  M.updateGFX(dt)
  clutchDev.clutchRatio = electrics.values[clutchDev.electricsClutchRatioName] or 1
  return electrics.values.clutchRatio
end
M = dofile(OPTS.path)
"""


def runtime():
    try:
        from lupa.luajit21 import LuaRuntime
    except ImportError:
        from lupa import LuaRuntime
    rt = LuaRuntime(unpack_returned_tuples=True)
    assert rt.eval("jit ~= nil"), "this test must run on LuaJIT (lupa built against LuaJIT)"
    return rt


def load(model, gears=5, gearbox="manualGearbox", clutch="frictionClutch", mode="realistic", auto=False, synchro=None, pre=None):
    rt = runtime()
    g = rt.globals()
    g.OPTS = rt.table_from({"model": model, "gears": gears, "gearboxType": gearbox, "clutchType": clutch,
                            "mode": mode, "autoClutch": auto, "path": str(MOD)})
    rt.execute(HARNESS)
    if synchro:  # exercise the optional synchro override without changing the shipped defaults
        g.M.PROFILES["e36"]["synchroRate"] = synchro
    if pre:  # inject a profile tweak before load (exercises optional features without shipping them)
        rt.execute(pre)
    loaded = g.M.onExtensionLoaded()
    return rt, g, loaded


def ratio(g, pedal, name):
    return g.M.pedalToRatio(pedal, g.M.PROFILES[name])


def profiles(g):
    return sorted(k for k in g.M.PROFILES.keys())


PREFERENCE = """
  setup = {calibrationId="saved", pedalMidpoint=0.5, releaseAtFirstGrip=0.236, releaseAtFullGrip=0.556, directPedal=true}
  jsonReadFile = function() return setup end
  playerInfo.anyPlayerSeated = true
  reports = {}
  jsonWriteFile = function(path, report, pretty, precision, atomic)
    assert(path == "temp/clutch_viewer_ack.json" and not atomic)
    reports[#reports+1] = report
    return true
  end
"""


def test_saved_bite_controls_the_actual_clutch_in_named_and_unlisted_cars():
    for model, profile, delay in [
        ("BMW_E36", "e36", 6), ("sunburst2", "focus_st", None), ("sunburst", "default", None),
        ("MatE30", "e30", None), ("another_mod", "default", None),
    ]:
        rt, g, loaded = load(model, pre=PREFERENCE)
        cfg = g.M.cfg
        assert loaded is not False and g.M.clutchProfile == profile
        assert near(cfg.biteStart, .236) and near(cfg.biteWidth, .32) and cfg.cdvRate == delay
        assert g.reports[1].personal and near(g.reports[1].firstGripPedal, .764) and near(g.reports[1].fullGripPedal, .444)
        for pedal, capacity in [(1, 0), (.77, 0), (.70, .104), (.604, .5), (.44, 1), (0, 1)]:
            for _ in range(12):
                g.frame(pedal, DT)
            assert near(g.clutchDev.clutchRatio**2, capacity), (model, pedal)
        rt.execute('setup.pedalMidpoint = .72; setup.releaseAtFirstGrip = .3; setup.releaseAtFullGrip = .62; setup.calibrationId = "new"')
        rt.eval("frame(1, 0.6)")
        assert near(g.M.physicalPedal(.72), .5)
        assert near(cfg.biteStart, .3) and cfg.cdvRate == delay
        report = g.reports[2]
        assert report.profile == profile and report.personal
        assert near(g.M.pedalToRatio(report.firstGripPedal, cfg), 0)
        assert near(g.M.pedalToRatio(report.fullGripPedal, cfg), 1)
        assert g.frame(1., DT) == 0 and near(g.frame(0., DT), delay * DT if delay else 1)
        assert len(g.reports) == 2
        rt.execute('setup = {calibrationId="invalid", releaseAtFirstGrip=.9, releaseAtFullGrip=.2}; frame(1, .6)')
        stock = g.M.PROFILES[profile]
        assert not g.reports[3].personal and cfg.pedalMidpoint is None
        assert cfg.biteStart == stock.biteStart and cfg.biteWidth == stock.biteWidth


def test_r34_clutch_follows_the_fitted_transmission_and_has_free_travel():
    for part, profile in [("6M", "skyline_r34_gtr"), ("6M_race", "race"), ("6M_sq", "race"), ("5M", "default")]:
        pre = PREFERENCE + f'v.data.activeParts = {{}}; v.config = {{parts={{transmission="estr34_transmission_{part}"}}}}'
        rt, g, _ = load("estr34", gearbox="sequentialGearbox" if part == "6M_sq" else "manualGearbox", pre=pre)
        assert g.M.clutchProfile == profile and g.reports[1].personal
        assert near(g.frame(.70, DT)**2, .104)
        rt.execute('setup = {}; frame(1, .6)')
        if profile == "skyline_r34_gtr":
            for pedal, capacity in [(1, 0), (.60, 0), (.55, .15625), (.50, .5), (.45, .84375), (.40, 1), (0, 1)]:
                assert near(g.frame(pedal, DT) ** 2, capacity), pedal
            assert near(g.reports[2].firstGripPedal, .6) and near(g.reports[2].fullGripPedal, .4)


def test_realcar_clutch_follows_the_fitted_gearbox_or_saved_build():
    import json
    expected = {
        "realcar_gr86": "gr86", "realcar_mx5_nd2": "miata_nd", "realcar_s2000_ap1": "s2000",
        "realcar_s650_gt": "mustang_s650", "realcar_986_boxster_s": "boxster_986",
        "realcar_fe1_civic_si": "civic_si_fe1", "realcar_fl5_type_r": "type_r_fl5",
        "realcar_focus_st": "focus_st", "realcar_fiesta_st": "fiesta_st",
        "realcar_challenger_rt": "default", "realcar_challenger_392": "default",
    }
    for pc in (HERE / "realcar_configs/vehicles").glob("*/realcar_*.pc"):
        profile = expected.pop(pc.stem)
        model = pc.parent.name
        pre = f'v.config = {{partConfigFilename="/vehicles/{model}/{pc.name}"}}'
        rt, g, _ = load(model, pre=PREFERENCE + pre)
        assert g.M.clutchProfile == profile, pc.name
        assert g.reports[1].personal and near(g.M.pedalToRatio(.70, g.M.cfg)**2, .104)
        if profile == "default":
            continue
        parts = json.loads(pc.read_text())["parts"]
        transmission = next(value for value in parts.values() if value.startswith("realcar_") and
                            ("transmission" in value or "transaxle" in value))
        for source in ("v.data.activeParts", "v.config.parts"):
            # Changing the fitted gearbox takes priority even when the car still has another build's filename.
            rt, g, _ = load(model, pre=PREFERENCE + 'v.config = {partConfigFilename="realcar_s650_gt.pc"}; '
                            + f'{source} = {{drivetrain="{transmission}"}}')
            assert g.M.clutchProfile == profile
            curve = g.M.PROFILES[profile]
            assert near(g.M.cfg.biteStart, .236) and g.M.cfg.cdvRate == curve.cdvRate
            rt.execute('setup = {}; frame(1, .6)')
            assert g.M.cfg.biteStart == curve.biteStart and g.M.cfg.biteWidth == curve.biteWidth
    assert not expected


def test_viewer_report_recovers_from_a_write_error_and_switching_back_to_the_car():
    rt, g, _ = load("BMW_E36", pre=PREFERENCE + """
      local write = jsonWriteFile
      jsonWriteFile = function(...) jsonWriteFile = write; error("write unavailable") end
    """)
    assert len(g.reports) == 0
    assert g.frame(1., DT) == 0 and len(g.reports) == 1
    assert near(g.frame(0., DT), 6 * DT)
    rt.execute("playerInfo.anyPlayerSeated=false; M.onPlayersChanged(false); frame(1, 1)")
    rt.execute("playerInfo.anyPlayerSeated=true; M.onPlayersChanged(true); frame(1, 0.1)")
    assert len(g.reports) == 2 and g.reports[2].profile == "e36"
    rt, g, _ = load("unlisted", pre=PREFERENCE + "setup = {}")
    assert not g.reports[1].personal and near(g.reports[1].firstGripPedal, .6)


def test_sequential_launch_clutch_preserves_the_transmission_controller():
    rt, g, loaded = load("fr04", gears=6, gearbox="sequentialGearbox", pre=PREFERENCE)
    assert loaded is not False and g.M.clutchProfile == "race"
    assert g.frame(1, DT) == 0 and near(g.frame(.70, DT)**2, .104) and g.frame(0, DT) == 1
    g.controller.mainController.shiftToGearIndex(7)
    assert g.shiftCalls[1] == 7
    rt.execute("input.clutch=0; electrics.values.clutchRatio=0.12; M.updateGFX(.016)")
    assert g.electrics["values"].clutchRatio == .12


def test_bite_curve_shape():
    rt, g, _ = load("covet")
    for name in profiles(g):
        p = g.M.PROFILES[name]
        bs, bw = p["biteStart"], p["biteWidth"]
        r = [ratio(g, x, name) for x in PEDALS]
        assert r[0] == 1.0 and r[-1] == 0.0, (name, r[0], r[-1])
        assert all(a >= b - 1e-12 for a, b in zip(r, r[1:])), f"{name} not monotonic"
        for x, rr in zip(PEDALS, r):
            if x >= 1 - bs + 1e-9:
                assert rr ** 2 < 1e-12, (name, x, rr)          # reserve: clutch fully free
            if x <= 1 - bs - bw - 1e-9:
                assert abs(rr ** 2 - 1) < 1e-12, (name, x, rr)  # top: fully locked


def test_frame_override_and_shift_check():
    rt, g, loaded = load("vivace", gears=6)                    # civic_si_fe1: biteStart 0.40, width 0.30
    assert loaded is not False
    assert any("car=vivace profile=civic_si_fe1" in s for s in g.logs.values())
    for x in (0.0, 0.3, 0.5, 0.7, 1.0):                        # pressing: CDV never binds
        got = rt.eval(f"frame({x}, {DT})")
        assert abs(got - ratio(g, x, "civic_si_fe1")) < 1e-12
    for x in (1.0, 0.5, 0.0):
        r = rt.eval(f"frame({x}, {DT})")
        assert g.clutchDev["clutchRatio"] == r == g.electrics["values"]["clutchRatio"]
        assert abs(g.electrics["values"]["clutch"] - (1 - r)) < 1e-12
    def ok(pedal):  # hold the pedal 0.5 s (lets the CDV settle), then the manualGearbox.lua L226 test
        for _ in range(30):
            rt.eval(f"frame({pedal}, {DT})")
        return 1 - g.clutchDev["clutchRatio"] >= 0.8
    assert not ok(0.45) and not ok(0.55) and ok(0.62) and ok(1.0)
    g.input["clutch"] = 0.0
    g.M.updateGFX(DT)                                          # no physics step yet: device already updated
    assert g.clutchDev["clutchRatio"] == g.electrics["values"]["clutchRatio"] > 0


def test_delay_valve_engagement_only():
    rt, g, _ = load("vivace", gears=6)                         # cdvRate 10/s
    assert rt.eval(f"frame(1, {DT})") == 0.0
    steps = [rt.eval(f"frame(0, {DT})") for _ in range(8)]     # snap release
    assert abs(steps[0] - 10 * DT) < 1e-12 and steps[4] < 1 and steps[6] == 1.0  # ~0.1 s to full lock
    assert all(b >= a for a, b in zip(steps, steps[1:]))
    assert rt.eval(f"frame(1, {DT})") == 0.0                   # pressing is instant
    rt, g, _ = load("bastion", gears=6)                        # mustang_s650: no CDV
    rt.eval(f"frame(1, {DT})")
    assert rt.eval(f"frame(0, {DT})") == 1.0


def test_gate_lockout_and_slot_map():
    def shifts(rt, g, slots):
        for s in slots:
            g.controller.mainController.shiftToGearIndex(s)
        return list(g.shiftCalls.values())
    rt, g, _ = load("covet", gears=5)
    assert shifts(rt, g, [6, 7, 5, 1, -1, 0]) == [0, 0, 5, 1, -1, 0]
    rt, g, _ = load("BMW_E36", gears=5)                        # real E36 5-speed: R top-left = HGP default
    assert shifts(rt, g, [6, -1, 7, 3, 0]) == [0, -1, 0, 3, 0]
    rt, g, _ = load("covet", gears=5, pre="M.PROFILES.fiesta_st.slotMap = {[5] = {[6] = -1, [-1] = 0}}")
    assert shifts(rt, g, [6, -1, 7, 3, 0]) == [-1, 0, 0, 3, 0]   # slot map: R below 5th = HGP slot 6
    rt, g, _ = load("BMW_E36", gears=6)                        # 6-speed: no remap, only the lockout
    assert shifts(rt, g, [6, 7, -1]) == [6, 0, -1]


def test_noop_when_not_applicable():
    for kw in ({"auto": True}, {"mode": "arcade"}):
        rt, g, loaded = load("vivace", gears=6, **kw)
        g.electrics["values"]["clutchRatio"], g.electrics["values"]["clutch"] = 0.37, 0.63
        g.M.updateGFX(DT)
        assert (g.electrics["values"]["clutchRatio"], g.electrics["values"]["clutch"]) == (0.37, 0.63), kw
    rt, g, loaded = load("vivace", gears=6)                    # assistant switched on mid-session
    g.OPTS["autoClutch"] = True
    g.M.onSettingsChanged()
    g.electrics["values"]["clutchRatio"] = 0.37
    g.M.updateGFX(DT)
    assert g.electrics["values"]["clutchRatio"] == 0.37
    rt, g, loaded = load("scintilla", gears=7, gearbox="dctGearbox", clutch="combustionEngine")
    assert loaded is False                                     # unloads itself
    g.electrics["values"]["clutchRatio"] = 0.37
    g.M.updateGFX(DT)
    g.controller.mainController.shiftToGearIndex(7)
    assert g.electrics["values"]["clutchRatio"] == 0.37 and list(g.shiftCalls.values()) == [7]


def test_synchro_override_and_reinit():
    rt, g, _ = load("BMW_E36", gears=5)
    assert all(g.gb["shiftMaxSynchroRate"][i] == 5000 for i in range(-1, 6))  # off by default
    rt, g, _ = load("BMW_E36", gears=5, synchro=1200)
    assert [g.gb["shiftMaxSynchroRate"][i] for i in (-1, 0, 1, 5)] == [5000, 5000, 1200, 1200]
    rt.execute("makeDevices()")                                # powertrain full re-init: new device tables
    rt.eval(f"frame(1, {DT})")
    assert g.gb["shiftMaxSynchroRate"][3] == 1200 and g.clutchDev["clutchRatio"] == 0.0


def test_game_clutch_capacity_is_ratio_squared():
    if not GAME_CLUTCH.exists():
        print("SKIP game frictionClutch.lua not found")
        return
    rt = runtime()
    rt.globals().FC_PATH = str(GAME_CLUTCH)
    rt.execute("""
      clamp = function(x, lo, hi) return math.min(math.max(x, lo), hi) end
      sign = function(x) return x > 0 and 1 or (x < 0 and -1 or 0) end
      shallowcopy = function(t) local r = {} for k, v in pairs(t) do r[k] = v end return r end
      newExponentialSmoothing = function() return {get = function(_, x) return x end, reset = function() end} end
      obj = {getEnvTemperature = function() return 293.15 end}
      electrics = {values = {}}
      powertrain = {stabilityCoef = 250}
      local FC = dofile(FC_PATH)
      dev = FC.new({name = "clutch", type = "frictionClutch", lockTorque = 500, lockDampRatio = 0})
      dev.parent = {inertia = 0.2}
      dev.children = {{cumulativeInertia = 0.05, cumulativeGearRatio = 1, maxCumulativeGearRatio = 1}}
      dev:calculateInertia()   -- lockSpring 3125 Nm/rad, lockTorque/lockSpring 0.16 <= 1: normal regime
      function capacity(r)     -- static (spring) torque capacity as a fraction of lockTorque
        electrics.values.clutchRatio = r
        dev.clutchAngle, dev.inputAV, dev.outputAV1 = 0, 50, 0
        for _ = 1, 400 do dev.torqueUpdate(dev, 0.0005) end
        assert(dev.clutchRatio == r)
        return dev.torqueDiff / dev.lockTorque
      end
    """)
    for r in (0.0, 0.1, 0.3, 0.5, 0.8, 1.0):
        assert abs(rt.eval(f"capacity({r})") - r * r) < 1e-9, r
    g = load("vivace", gears=6)[1]
    for x in PEDALS:                                           # end to end: pedal -> mod -> game clutch
        target = g.M.pedalToRatio(x, g.M.PROFILES["civic_si_fe1"]) ** 2
        assert abs(rt.eval(f"capacity({g.M.pedalToRatio(x, g.M.PROFILES['civic_si_fe1'])})") - target) < 1e-9


# ---------------------------------------------------------------- driver aids
RPM = math.pi / 30


def run(rt, g, n, pedal, **pedals):
    """n frames at clutch pedal `pedal`; throttle/brake given as keyword args persist until changed."""
    for k, x in pedals.items():
        g.input[k] = x
    for _ in range(n):
        rt.eval(f"frame({pedal}, {DT})")


def brake(g):
    return g.electrics["values"]["brake"]


def idle(g):
    e = g.engineDev
    return e["idleAVOverwrite"], e["maxIdleThrottleOverwrite"], e["idleControllerP"]


VANILLA_IDLE = (0, 0, 0.01)


def near(a, b, tol=1e-6):
    return abs(a - b) < tol


def hill(model="bastion", slope=0.1, gear=1, **kw):
    """Stopped on a slope in `gear`, clutch floored, brake 0.6 for 0.5 s."""
    rt, g, _ = load(model, gears=6, **kw)
    g.SLOPE = slope
    rt.execute(f"setGear({gear})")
    run(rt, g, 30, 1.0, brake=0.6, throttle=0.0)
    return rt, g


def test_hill_start_assist_holds_then_releases():
    rt, g = hill()                                             # mustang_s650: hsaTime 2 s, fade 0.3 s
    assert brake(g) == 0.6
    run(rt, g, 1, 1.0, brake=0.0)                              # foot off the brake: pressure kept
    assert brake(g) == 0.6
    run(rt, g, 113, 1.0)                                       # 1.9 s after release: still held
    assert brake(g) == 0.6
    run(rt, g, 16, 1.0)                                        # ~2.17 s: fading
    assert 0 < brake(g) < 0.6, brake(g)
    run(rt, g, 20, 1.0)
    assert brake(g) == 0.0
    run(rt, g, 120, 1.0)                                       # stays released (re-arming needs the brake again)
    assert brake(g) == 0.0

    rt, g = hill()                                             # drive torque through the clutch releases it early
    run(rt, g, 30, 1.0, brake=0.0)
    assert brake(g) == 0.6
    g.clutchDev["torqueDiff"] = 60.0                           # > hsaDriveTorque 40 N m
    run(rt, g, 6, 0.5)
    assert 0 < brake(g) < 0.6
    run(rt, g, 14, 0.5)                                        # 0.33 s after the pull: gone, at 0.83 s
    assert brake(g) == 0.0

    rt, g = hill()                                             # throttle alone, clutch still down: keeps holding
    run(rt, g, 30, 1.0, brake=0.0, throttle=0.5)
    assert brake(g) == 0.6
    run(rt, g, 1, 0.25)                                        # clutch biting + throttle: fade starts
    assert 0 < brake(g) < 0.6
    run(rt, g, 20, 0.25)
    assert brake(g) == 0.0

    rt, g = hill()                                             # hold level = the firmest press while stopped
    run(rt, g, 5, 1.0, brake=0.9)
    run(rt, g, 5, 1.0, brake=0.3)                              # easing off: pressure does not drop
    assert brake(g) == 0.9
    run(rt, g, 5, 1.0, brake=0.0)
    assert brake(g) == 0.9
    g.engineDev["outputAV1"] = 5000 * RPM                      # revved past hsaMaxRPM: cancelled at once
    run(rt, g, 1, 1.0)
    assert brake(g) == 0.0

    rt, g = hill(gear=-1, slope=-0.1)                          # reverse facing downhill: holds
    run(rt, g, 10, 1.0, brake=0.0)
    assert brake(g) == 0.6

    for model, slope, gear in (("bastion", 0.03, 1),           # too flat (< 4 deg)
                               ("bastion", -0.1, 1),           # 1st gear facing downhill
                               ("bastion", 0.1, 0),            # neutral
                               ("covet", 0.1, 1),              # fiesta_st: no HSA
                               ("bx", 0.1, 1)):                # s2000: no HSA
        rt, g = hill(model, slope, gear)
        run(rt, g, 10, 1.0, brake=0.0)
        assert brake(g) == 0.0, (model, slope, gear)
    rt, g, _ = load("bastion", gears=6)                        # rolling, not stopped: no hold
    g.SLOPE, g.electrics["values"]["wheelspeed"] = 0.1, 2.0
    rt.execute("setGear(1)")
    run(rt, g, 30, 1.0, brake=0.6)
    run(rt, g, 5, 1.0, brake=0.0)
    assert brake(g) == 0.0


def downshift(model="bastion", old=4, new=3, out=200.0, revs_before=None):
    """Cruise in `old`, clutch in, through neutral, select `new` with the clutch still floored."""
    rt, g, _ = load(model, gears=6)
    g.electrics["values"]["wheelspeed"] = 25.0
    g.gb["outputAV1"] = out
    rt.execute(f"setGear({old})")
    g.engineDev["outputAV1"] = out * g.RATIOS[old]
    run(rt, g, 5, 0.0, throttle=0.0)
    run(rt, g, 5, 1.0)
    rt.execute("setGear(0)")
    run(rt, g, 10, 1.0)
    g.engineDev["outputAV1"] = revs_before if revs_before is not None else 230.0  # revs fell in neutral
    rt.execute(f"setGear({new})")
    run(rt, g, 1, 1.0)
    return rt, g


def test_rev_match_downshift():
    rt, g = downshift()                                        # 4 -> 3 at 200 rad/s gearbox output
    assert near(idle(g)[0], 200 * 1.69) and idle(g)[1:] == (1, 0.03), idle(g)
    g.gb["outputAV1"] = 190.0                                  # braking: target tracks road speed
    run(rt, g, 1, 1.0)
    assert near(idle(g)[0], 190 * 1.69)
    run(rt, g, 1, 0.0)                                         # clutch up (S650: no CDV, ratio 1): hand back
    assert idle(g) == VANILLA_IDLE

    rt, g = downshift()
    run(rt, g, 5, 1.0, throttle=0.05)                          # light foot below aidThrottle: blip continues
    assert near(idle(g)[0], 200 * 1.69)
    run(rt, g, 1, 1.0, throttle=0.15)                          # driver's own throttle: aid stands down
    assert idle(g) == VANILLA_IDLE
    run(rt, g, 5, 1.0, throttle=0.0)                           # and does not come back for this shift
    assert idle(g) == VANILLA_IDLE

    rt, g = downshift()                                        # a real heel-toe blip (> 0.2) then lift, clutch in:
    run(rt, g, 3, 1.0, throttle=0.6)                           # rev-match off, rev hang floor from the current revs
    run(rt, g, 1, 1.0, throttle=0.0)
    assert idle(g)[0] < 230.0 and idle(g)[1] == 0.3

    rt, g = downshift(model="vivace", old=3, new=2, out=150.0, revs_before=200.0)  # civic_si_fe1, CDV
    assert near(idle(g)[0], 150 * 2.43)
    run(rt, g, 1, 0.0)                                         # CDV: ratio 1/6 after one frame, still blipping
    assert near(idle(g)[0], 150 * 2.43)
    run(rt, g, 3, 0.0)                                         # ratio >= 0.5: done
    assert idle(g) == VANILLA_IDLE

    rt, g = downshift()                                        # clutch held down too long: times out (rmTime 1.5 s)
    run(rt, g, 85, 1.0)
    assert near(idle(g)[0], 200 * 1.69)
    run(rt, g, 10, 1.0)
    assert idle(g) == VANILLA_IDLE

    rt, g = downshift(new=5, revs_before=230.0)                # upshift 4 -> 5 (sync 200 < revs 230): no blip
    assert idle(g) == VANILLA_IDLE
    rt, g = downshift(new=3, revs_before=200 * 1.69 - 10)      # already within rmMargin of the target: no blip
    assert idle(g) == VANILLA_IDLE
    rt, g = downshift(model="sunburst2")                       # focus_st: no rev-match
    assert idle(g) == VANILLA_IDLE

    rt, g = downshift(old=3, new=2, out=320.0, revs_before=250.0)  # 320 x 2.43 > 7000 rpm: capped at maxAV
    assert near(idle(g)[0], 7000 * RPM)

    rt, g, _ = load("bastion", gears=6)                        # session toggle (real cars can switch it off)
    assert g.M.toggleRevMatch() is False and any("rev-match off" in x for x in g.logs.values())
    g.electrics["values"]["wheelspeed"], g.gb["outputAV1"] = 25.0, 200.0
    rt.execute("setGear(0)")
    run(rt, g, 5, 1.0)
    g.engineDev["outputAV1"] = 230.0
    rt.execute("setGear(3)")
    run(rt, g, 1, 1.0)
    assert idle(g) == VANILLA_IDLE
    assert g.M.toggleRevMatch() is True

    rt, g = downshift()                                        # vehicle reset mid-blip restores the engine
    g.M.onReset()
    assert idle(g) == VANILLA_IDLE


def test_rev_hang_only_after_a_lift_with_clutch_in():
    def pull(model="bastion"):
        rt, g, _ = load(model, gears=6)
        g.electrics["values"]["wheelspeed"] = 20.0
        rt.execute("setGear(2)")
        g.engineDev["outputAV1"] = 6000 * RPM
        run(rt, g, 10, 0.0, throttle=0.8)                      # pulling in 2nd
        assert idle(g) == VANILLA_IDLE                         # never while on the throttle
        return rt, g

    rt, g = pull()                                             # mustang_s650: hangRate 1500 rpm/s, 0.8 s
    run(rt, g, 1, 0.0, throttle=0.0)                           # lift, clutch still out: nothing to slow
    assert idle(g) == VANILLA_IDLE
    run(rt, g, 1, 1.0)                                         # clutch in: floor = lift revs - 1500 rpm/s * t
    assert near(idle(g)[0], (6000 - 1500 * 2 * DT) * RPM) and idle(g)[1:] == (0.3, 0.03), idle(g)
    run(rt, g, 29, 1.0)
    assert near(idle(g)[0], (6000 - 1500 * 31 * DT) * RPM)
    run(rt, g, 20, 1.0)                                        # > hangTime: back to vanilla
    assert idle(g) == VANILLA_IDLE

    rt, g = pull()                                             # lift then clutch out again (in gear): no floor
    run(rt, g, 1, 1.0, throttle=0.0)
    assert idle(g)[0] > 0
    run(rt, g, 1, 0.0)
    assert idle(g) == VANILLA_IDLE

    rt, g = pull()                                             # back on the throttle mid-hang: ends at once
    run(rt, g, 5, 1.0, throttle=0.0)
    assert idle(g)[0] > 0
    run(rt, g, 1, 1.0, throttle=0.5)
    assert idle(g) == VANILLA_IDLE

    rt, g = pull()                                             # partial lift (0.8 -> 0.15) is not a lift
    run(rt, g, 10, 1.0, throttle=0.15)
    assert idle(g) == VANILLA_IDLE

    rt, g, _ = load("bastion", gears=6)                        # clutch in without any prior throttle: nothing
    g.electrics["values"]["wheelspeed"] = 20.0
    rt.execute("setGear(2)")
    g.engineDev["outputAV1"] = 3000 * RPM
    run(rt, g, 30, 1.0)
    assert idle(g) == VANILLA_IDLE

    rt, g = pull("bx")                                         # s2000 (cable throttle era): no hang
    run(rt, g, 10, 1.0, throttle=0.0)
    assert idle(g) == VANILLA_IDLE


def test_anti_stall_only_in_window():
    rt, g, _ = load("sunburst2", gears=6)                      # focus_st: +150 rpm, cap 0.3; bite pedal 0.14-0.26
    g.electrics["values"]["wheelspeed"] = 1.0
    rt.execute("setGear(1)")
    target = 800 * RPM + 150 * RPM
    run(rt, g, 5, 0.2)                                         # clutch biting, crawling, no throttle
    assert near(idle(g)[0], target) and idle(g)[1:] == (0.3, 0.01), idle(g)   # game P kept
    run(rt, g, 5, 0.0)                                         # clutch fully out, still crawling
    assert near(idle(g)[0], target)
    run(rt, g, 5, 0.2, throttle=0.05)                          # light throttle below the threshold
    assert near(idle(g)[0], target)
    for setup in ("input.throttle = 0.3",                      # driver on the throttle
                  "input.clutch = 1",                          # clutch floored (placeholder, frame sets it)
                  "setGear(0)",                                # neutral
                  "electrics.values.wheelspeed = 5",           # above idleUpSpeed
                  "engineDev.isStalled = true"):               # stalled
        rt2, g2, _ = load("sunburst2", gears=6)
        g2.electrics["values"]["wheelspeed"] = 1.0
        rt2.execute("setGear(1)")
        run(rt2, g2, 5, 0.2)
        assert idle(g2)[0] > 0
        rt2.execute(setup)
        run(rt2, g2, 2, 1.0 if "clutch" in setup else 0.2)
        assert idle(g2) == VANILLA_IDLE, setup
    rt, g, _ = load("vivace", gears=6)                         # civic_si_fe1: no idle-up
    g.electrics["values"]["wheelspeed"] = 1.0
    rt.execute("setGear(1)")
    run(rt, g, 5, 0.3, throttle=0.0)
    assert idle(g) == VANILLA_IDLE


def test_launch_control_clutch_armed():
    rt, g, _ = load("bastion", gears=6)                        # mustang_s650: launchRPM 4000, off until toggled
    rt.execute("setGear(1)")
    run(rt, g, 5, 1.0, throttle=1.0)
    assert g.engineDev["tempLimit"] is None
    assert g.M.toggleLaunch() is True
    run(rt, g, 1, 1.0)
    assert near(g.engineDev["tempLimit"], 4000 * RPM)
    run(rt, g, 5, 0.3)                                         # clutch slipping (ratio ~0.7): still pinned
    assert near(g.engineDev["tempLimit"], 4000 * RPM)
    run(rt, g, 1, 0.0)                                         # clutch locked: limiter cleared
    assert g.engineDev["tempLimit"] is None
    run(rt, g, 5, 1.0, throttle=1.0)                           # re-arm, then lift: cleared
    assert g.engineDev["tempLimit"] is not None
    run(rt, g, 1, 1.0, throttle=0.0)
    assert g.engineDev["tempLimit"] is None
    run(rt, g, 5, 1.0, throttle=1.0)                           # toggled off while armed: cleared
    assert g.M.toggleLaunch() is False
    run(rt, g, 1, 1.0)
    assert g.engineDev["tempLimit"] is None
    rt, g, _ = load("vivace", gears=6)                         # no launchRPM in the profile
    g.M.toggleLaunch()
    rt.execute("setGear(1)")
    run(rt, g, 5, 1.0, throttle=1.0)
    assert g.engineDev["tempLimit"] is None


def test_aids_inert_without_realistic_clutch():
    def everything(rt, g):
        """Try to trigger every aid; return what reached the engine and the brake."""
        g.M.toggleLaunch()
        g.SLOPE = 0.1
        rt.execute("setGear(1)")
        run(rt, g, 30, 1.0, brake=0.6, throttle=1.0)          # launch + HSA arming
        lim = g.engineDev["tempLimit"]
        run(rt, g, 10, 1.0, brake=0.0, throttle=0.0)          # HSA hold + rev hang
        b = brake(g)
        run(rt, g, 5, 0.3)                                     # anti-stall window (S650 bite)
        g.electrics["values"]["wheelspeed"], g.gb["outputAV1"] = 25.0, 200.0
        rt.execute("setGear(0)")
        run(rt, g, 5, 1.0)
        g.engineDev["outputAV1"] = 230.0
        rt.execute("setGear(3)")
        run(rt, g, 1, 1.0)                                     # rev-match
        return lim, b, idle(g)

    rt, g, _ = load("bastion", gears=6)                        # control: realistic, assistant off -> active
    lim, b, _ = everything(rt, g)
    assert lim is not None and b == 0.6 and idle(g)[0] > 0
    for kw in ({"auto": True}, {"mode": "arcade"}):
        rt, g, _ = load("bastion", gears=6, **kw)
        assert everything(rt, g) == (None, 0.0, VANILLA_IDLE), kw

    rt, g = downshift()                                        # assistant switched on mid-blip: released next frame
    g.OPTS["autoClutch"] = True
    g.M.onSettingsChanged()
    run(rt, g, 1, 1.0)
    assert idle(g) == VANILLA_IDLE
    rt, g = downshift()                                        # arcade mid-blip
    g.electrics["values"]["gearboxMode"] = "arcade"
    run(rt, g, 1, 1.0)
    assert idle(g) == VANILLA_IDLE
    rt, g = hill()                                             # mid-hold switch: the controller's brake wins
    run(rt, g, 5, 1.0, brake=0.0)
    assert brake(g) == 0.6
    g.electrics["values"]["gearboxMode"] = "arcade"
    run(rt, g, 1, 1.0)
    assert brake(g) == 0.0

    rt, g, loaded = load("scintilla", gears=7, gearbox="dctGearbox", clutch="combustionEngine")  # DCT: unloads
    assert loaded is False
    g.SLOPE = 0.1
    rt.execute("setGear(1)")
    run(rt, g, 30, 1.0, brake=0.6)
    run(rt, g, 5, 1.0, brake=0.0)
    assert brake(g) == 0.0 and idle(g) == VANILLA_IDLE

    rt, g = downshift()                                        # full powertrain re-init mid-blip: old engine released
    old = g.engineDev
    rt.execute("makeDevices()")
    run(rt, g, 1, 1.0)
    assert (old["idleAVOverwrite"], old["maxIdleThrottleOverwrite"], old["idleControllerP"]) == VANILLA_IDLE
    assert idle(g) == VANILLA_IDLE


def write_csv():
    rt, g, _ = load("covet")
    names = ["default"] + [n for n in profiles(g) if n != "default"]
    CSV_OUT.parent.mkdir(parents=True, exist_ok=True)
    with open(CSV_OUT, "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["pedal_pressed", "vanilla_linear"] + names)
        for x in PEDALS:
            w.writerow([f"{x:.2f}", f"{(1 - x) ** 2:.5f}"] + [f"{ratio(g, x, n) ** 2:.5f}" for n in names])
    print(f"wrote {CSV_OUT}")
    # manualGearbox.lua L226 accepts a clutch shift when 1 - ratio >= 0.8, i.e. capacity <= 4%
    print("  shift accepted from pedal: vanilla 0.80, " + ", ".join(
        f"{n} {min(x for x in PEDALS if 1 - ratio(g, x, n) >= 0.8):.2f}" for n in names))


if __name__ == "__main__":
    tests = [(k, fn) for k, fn in sorted(globals().items()) if k.startswith("test_") and callable(fn)]
    failed = 0
    for name, fn in tests:
        try:
            fn()
            print(f"PASS {name}")
        except AssertionError as e:
            failed += 1
            print(f"FAIL {name}: {e!r}")
    print(f"{len(tests) - failed}/{len(tests)} passed on {runtime().eval('jit.version')}")
    if not failed:
        write_csv()
    sys.exit(1 if failed else 0)
