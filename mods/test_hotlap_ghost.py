#!/usr/bin/env python3
"""Offline tests for hotlap_ghost under LuaJIT (lupa) with stubbed BeamNG globals.

Three separate Lua states stand in for the game: the game-engine (GE) Lua running hotlapGhost/main.lua, and two
vehicle Lua VMs (player car, ghost car) running hotlapGhost/vehicle.lua. Commands queued with
veh:queueLuaCommand / obj:queueGameEngineLua are delivered between them once per frame, like the game does.
The game's own lua/common/mathlib.lua (read-only) provides vec3/quat. Run with the LuaJIT-linked python:
    python test_hotlap_ghost.py
"""
import json
import math
import re
import shutil
import sys
import tempfile
import os
from pathlib import Path

import lupa
from lupa import LuaRuntime

HERE = Path(__file__).resolve().parent
MOD = HERE / "hotlap_ghost"
GE_FILE = MOD / "lua/ge/extensions/hotlapGhost/main.lua"
VEH_FILE = MOD / "lua/vehicle/extensions/hotlapGhost/vehicle.lua"
def _game_dir():  # BEAMNG_DIR, else default Steam folder on Windows, else a CrossOver bottle on macOS
    for d in (os.environ.get("BEAMNG_DIR"), "C:/Program Files (x86)/Steam/steamapps/common/BeamNG.drive",
              str(Path.home() / "Library/Application Support/CrossOver/Bottles/Steam/drive_c/Program Files (x86)/Steam/steamapps/common/BeamNG.drive")):
        if d and (Path(d) / "lua").exists():
            return Path(d)
    return Path("/nonexistent")


GAME = _game_dir()
MATHLIB = GAME / "lua/common/mathlib.lua"
RACE_JSON = GAME / "gameplay/missions/gridmap_v2/timeTrial/001-Halfpipes/race.race.json"
TMP = Path(tempfile.mkdtemp(prefix="hlg_"))
DT = 1 / 60
R, V = 100.0, 50.0                      # circular test track: radius (m), speed (m/s)
LAP = 2 * math.pi * R / V               # 12.566 s


# ---------------------------------------------------------------- Lua <-> JSON on a temp "user folder"
def to_py(v):
    if lupa.lua_type(v) == "table":
        keys = list(v.keys())
        if not keys:
            return {}
        if all(isinstance(k, int) for k in keys) and set(keys) == set(range(1, len(keys) + 1)):
            return [to_py(v[i]) for i in range(1, len(keys) + 1)]
        return {str(k): to_py(v[k]) for k in keys}
    return v


def to_lua(rt, x):
    if isinstance(x, dict):
        t = rt.table()
        for k, val in x.items():
            t[k] = to_lua(rt, val)
        return t
    if isinstance(x, list):
        if all(isinstance(e, (int, float)) and not isinstance(e, bool) for e in x):
            return rt.table_from(x)
        return rt.table_from([to_lua(rt, e) for e in x])
    return x


def install_io(rt):
    g = rt.globals()

    def write(path, obj, pretty=None, *_):
        p = TMP / str(path).lstrip("/")
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(json.dumps(to_py(obj), indent=1 if pretty else None, separators=None if pretty else (",", ":")))
        return True

    def read(path):
        p = TMP / str(path).lstrip("/")
        return to_lua(rt, json.loads(p.read_text())) if p.exists() else None

    g.jsonWriteFile, g.jsonReadFile = write, read
    g.pyExists = lambda p: (TMP / str(p).lstrip("/")).exists()
    g.pyRemove = lambda p: (TMP / str(p).lstrip("/")).unlink(missing_ok=True)


def runtime():
    rt = LuaRuntime(unpack_returned_tuples=True)
    assert rt.eval("jit ~= nil"), "this test must run on LuaJIT (lupa built against LuaJIT)"
    rt.execute("table.clear = require('table.clear')")
    rt.globals().MATHLIB = str(MATHLIB)
    rt.execute("dofile(MATHLIB)")
    install_io(rt)
    return rt


GE_HARNESS = """
OBJ, EVENTS, MSGS, HOOKS, SPAWNS, TELEPORTS = {}, {}, {}, {}, {}, {}
LEVEL, PLAYER_ID = 'testlevel', 1
log = function() end
function makeVeh(id, model, cfg, name)
  local v = {id = id, JBeam = model, partConfig = cfg, name = name or ('veh' .. id), cmds = {}, alpha = 1,
             pos = vec3(0, 0, 0), dir = vec3(0, 1, 0), up = vec3(0, 0, 1), vel = vec3(0, 0, 0)}
  function v:getID() return self.id end
  v.getId = v.getID
  function v:getName() return self.name end
  function v:getPosition() return vec3(self.pos) end
  function v:getDirectionVector() return vec3(self.dir) end
  function v:getDirectionVectorUp() return vec3(self.up) end
  function v:getVelocity() return vec3(self.vel) end
  function v:queueLuaCommand(s) self.cmds[#self.cmds + 1] = s end
  function v:setMeshAlpha(a) self.alpha = a end
  function v:delete() self.deleted = true; OBJ[self.id] = nil end
  function v:getMetallicPaintData() return {} end
  function v:getRefNodeId() return 0 end
  function v:resetBrokenFlexMesh() end
  function v:autoplace() end
  function v:setClusterPosRelRot(n, x, y, z, qx, qy, qz, qw) self.snap = {x, y, z, qx, qy, qz, qw} end
  function v:applyClusterVelocityScaleAdd(n, s, x, y, z) self.velAdd = {s, x, y, z} end
  OBJ[id] = v
  return v
end
function vehicleSetPositionRotation(id, x, y, z, qx, qy, qz, qw) TELEPORTS[#TELEPORTS + 1] = {id, x, y, z, qx, qy, qz, qw} end
function getPlayerVehicle() return OBJ[PLAYER_ID] end
function getObjectByID(id) return OBJ[id] end
guihooks = {trigger = function(n, d) EVENTS[#EVENTS + 1] = {name = n, data = d} end}
function ui_message(t) MSGS[#MSGS + 1] = t end
extensions = {hook = function(n, d) HOOKS[#HOOKS + 1] = n end}
function getCurrentLevelIdentifier() return LEVEL end
function createVehiclePaint() return {} end
function getSceneWaypointRadius() return 5 end
scenetree = {findObject = function() return nil end}
FS = {fileExists = function(_, p) return pyExists(p) end, removeFile = function(_, p) pyRemove(p) end,
      findFiles = function() return {} end}
core_vehicles = {spawnNewVehicle = function(model, opt)
  SPAWNS[#SPAWNS + 1] = opt
  return makeVeh(2, model, opt.config, opt.vehicleName)
end}
M = dofile(GE_PATH)
extensions.hotlapGhost_main = M
"""

VEH_HARNESS = """
SIM = {p = vec3(0, 0, 0), d = vec3(0, 1, 0), u = vec3(0, 0, 1), v = vec3(0, 0, 0), front = 2.0}
function setPose(px, py, pz, dx, dy, dz, vx, vy, vz)
  SIM.p, SIM.d, SIM.v = vec3(px, py, pz), vec3(dx, dy, dz), vec3(vx, vy, vz)
end
GE_QUEUE = {}
CALLS = {thrust = {}, input = {}, shift = {}, follow = {}, reset = 0, stopFollow = 0}
log = function() end
obj = {}
function obj:getPosition() return vec3(SIM.p) end
function obj:getDirectionVector() return vec3(SIM.d) end
function obj:getDirectionVectorUp() return vec3(SIM.u) end
function obj:getVelocity() return vec3(SIM.v) end
function obj:getFrontPosition() return SIM.p + SIM.d * SIM.front end
function obj:getId() return OBJ_ID end
function obj:queueGameEngineLua(s) GE_QUEUE[#GE_QUEUE + 1] = s end
function obj:requestReset() CALLS.reset = CALLS.reset + 1 end
function obj:setGhostEnabled(b) GHOSTED = b end
RESET_PHYSICS, FILTER_DIRECT = 1, 2
ghostOnReset, ghostOnTp = false, false
input = {throttle = 0, brake = 0, steering = 0, clutch = 0, parkingbrake = 0}
function input.event(name, val, filter) CALLS.input[name] = val; CALLS.filter = filter end
electrics = {values = {gearIndex = 3}}
controller = {mainController = {gearboxBehavior = 'realistic'}}
function controller.mainController.shiftToGearIndex(g) CALLS.shift[#CALLS.shift + 1] = g end
function controller.mainController.setGearboxMode(b) controller.mainController.gearboxBehavior = b end
thrusters = {applyAccel = function(a, dt, node, ang) CALLS.thrust[#CALLS.thrust + 1] = {a = vec3(a), ang = vec3(ang)} end}
ai = {startFollowing = function(script, _, _, loopType, ext) CALLS.follow[#CALLS.follow + 1] = {script = script, loopType = loopType, ext = ext} end,
      stopFollowing = function() CALLS.stopFollow = CALLS.stopFollow + 1 end,
      scriptState = function() return SCRIPT_STATE end}
M = dofile(VEH_PATH)
extensions = {load = function() end, hotlapGhost_vehicle = M}
"""


class World:
    """GE + player VM + ghost VM, a car driving circles of radius R, commands delivered every frame."""

    def __init__(self, reset_files=True):
        if reset_files:
            shutil.rmtree(TMP, ignore_errors=True)
            TMP.mkdir(parents=True)
        self.ge = runtime()
        self.ge.globals().GE_PATH = str(GE_FILE)
        self.ge.execute(GE_HARNESS)
        self.M = self.ge.globals().M
        self.vm = {}
        for vid in (1, 2):
            rt = runtime()
            rt.globals().VEH_PATH, rt.globals().OBJ_ID = str(VEH_FILE), vid
            rt.execute(VEH_HARNESS)
            self.vm[vid] = rt
        self.player = self.ge.eval("makeVeh(1, 'testcar', 'vehicles/testcar/sport.pc')")
        self.M.onExtensionLoaded()
        self.theta, self.t, self.speed = 0.0, 0.0, V
        self.log = {1: [], 2: []}          # commands delivered to each vehicle
        self.ge_cmds = []                  # vehicle -> GE commands
        self.spawned = 0
        self.place(0.0)

    def place(self, theta):
        x, y = R * math.cos(theta), R * math.sin(theta)
        dx, dy = -math.sin(theta), math.cos(theta)
        self.player.pos = self.ge.eval(f"vec3({x}, {y}, 0)")
        self.player.dir = self.ge.eval(f"vec3({dx}, {dy}, 0)")
        vm = self.vm[1].globals()
        vm.setPose(x, y, 0, dx, dy, 0, dx * self.speed, dy * self.speed, 0)
        vm.input.throttle = 0.6 + 0.3 * math.sin(theta * 3)
        vm.input.steering = 0.12
        vm.electrics["values"]["gearIndex"] = 3 if (theta % (2 * math.pi)) < math.pi else 4

    def deliver(self):
        for vid, rt in self.vm.items():
            veh = self.ge.globals().OBJ[vid]
            if veh is not None:
                cmds = list(veh.cmds.values())
                veh.cmds = self.ge.table()
                for c in cmds:
                    self.log[vid].append(c)
                    rt.execute(c)
            q = list(rt.globals().GE_QUEUE.values())
            rt.globals().GE_QUEUE = rt.table()
            for c in q:
                self.ge_cmds.append(c)
                self.ge.execute(c)
        g = self.ge.globals()
        if len(list(g.SPAWNS.values())) > self.spawned:   # the game calls onVehicleSpawned once the car exists
            self.spawned += 1
            self.M.onVehicleSpawned(2, g.OBJ[2])

    def step(self, n=1):
        for _ in range(n):
            self.theta += self.speed / R * DT
            self.t += DT
            self.place(self.theta)
            self.vm[1].globals().M.updateGFX(DT)
            self.M.onUpdate(DT, DT)
            self.vm[2].globals().M.updateGFX(DT)
            self.deliver()

    def drive_to(self, theta):
        while self.theta < theta:
            self.step()

    def st(self):
        return self.M._state()

    def events(self, name):
        return [e.data for e in self.ge.globals().EVENTS.values() if e.name == name]


def laps(w):
    return [e for e in w.events("HotlapGhostLap")]


# ---------------------------------------------------------------- pure-logic tests (GE)
def test_crossing_interpolation_and_direction():
    w = World()
    P = w.M.P
    g = P.makeGate(0, 0, 0, 1, 0, 10)            # line x=0, forward = +x
    f = w.ge.eval("function(P, g, ...) return {P.crossGate(g, ...)} end")
    r = list(f(P, g, -1, 2, 0, 3, 2, 0).values())
    assert r[0] == 1 and abs(r[1] - 0.25) < 1e-12        # crossing at a quarter of the frame
    t0, t1 = 10.0, 10.0 + DT
    assert abs((t0 + r[1] * (t1 - t0)) - (10 + DT / 4)) < 1e-12
    path = [(-3 + 0.37 * i, 1.5, 0) for i in range(20)]   # 20 frames forward, one ends exactly on the line
    path[8] = (0.0, 1.5, 0)
    hits = [list(f(P, g, *a, *b).values()) for a, b in zip(path, path[1:])]
    assert sum(1 for h in hits if h and h[0] == 1) == 1, hits
    back = [list(f(P, g, *b, *a).values()) for a, b in zip(path, path[1:])]
    assert sum(1 for h in back if h and h[0] == 1) == 0 and sum(1 for h in back if h and h[0] == -1) == 1
    assert not list(f(P, g, -1, 11, 0, 1, 11, 0).values())     # outside the 20 m line
    assert not list(f(P, g, -1, 0, 9, 1, 0, 9).values())       # bridge above the gate


def test_sectors_in_order_and_policy():
    w = World()
    P = w.M.P
    T = P.newTimer(2)
    assert P.timerCrossSF(T, 0) is None                        # first crossing starts lap 1
    assert P.timerCrossSector(T, 2, 5) is None                 # out of order: ignored
    s1 = P.timerCrossSector(T, 1, 4)
    s2 = P.timerCrossSector(T, 2, 9)
    assert (s1.split, s2.split, s2.sectorTime) == (4, 9, 5)
    r = P.timerCrossSF(T, 15)
    assert r.valid and r.lapTime == 15
    P.timerCrossSector(T, 1, 20)                               # lap 2 misses sector 2
    r = P.timerCrossSF(T, 30)
    assert not r.valid and "missed sector 2" in r.reason
    opts = w.ge.table_from({"record": True, "evolve": True})
    assert P.shouldReplace(opts, 60, None) and P.shouldReplace(opts, 59, 60) and not P.shouldReplace(opts, 61, 60)
    opts.evolve = False
    assert P.shouldReplace(opts, 61, 60)                       # evolve off: last valid lap becomes the ghost
    opts.record = False
    assert not P.shouldReplace(opts, 10, 60)


def test_layout_import():
    w = World()
    P = w.M.P
    race = {"startNode": 1, "classification": {"closed": True},
            "pathnodes": [{"oldId": i, "pos": [p[0], p[1], 0], "radius": 7, "normal": n}
                          for i, p, n in [(1, (0, 0), [1, 0, 0]), (2, (50, 50), None), (3, (0, 100), [-1, 0, 0])]],
            "segments": [{"from": 1, "to": 2}, {"from": 2, "to": 3}, {"from": 3, "to": 1}]}
    nodes = P.orderRaceNodes(to_lua(w.ge, race))
    gates = P.gatesFromNodes(nodes, 6)
    assert (gates.sf.x, gates.sf.nx, gates.sf.hw) == (0, 1, 7)
    secs = list(gates.sectors.values())
    assert len(secs) == 2 and abs(secs[0].ny - 1) < 1e-9       # no normal: direction from neighbours
    race["segments"].pop()                                      # open course: no laps
    assert P.orderRaceNodes(to_lua(w.ge, race)) is None
    if RACE_JSON.exists():                                      # a real game layout (read-only)
        real = P.gatesFromNodes(P.orderRaceNodes(to_lua(w.ge, json.loads(RACE_JSON.read_text()))), 6)
        assert real.sf is not None and len(list(real.sectors.values())) == 5


def test_delta_by_distance():
    w = World()
    P = w.M.P
    tr = w.ge.table()
    for i in range(0, 315):                                    # reference lap sampled at 25 Hz
        t = i * 0.04
        a = V * t / R
        P.traceAppend(tr, R * math.cos(a), R * math.sin(a), 0, t)
    ref = P.prepTrace(tr)
    da = w.ge.eval("function(P, ref, cur, x, y, t) local d, c = P.deltaAt(ref, cur, x, y, 0, t) return d, c end")
    cur, worst = 1, 0
    for i in range(1, 700):                                    # same lap, other sampling phase
        t = i * DT
        d, cur = da(P, ref, cur, R * math.cos(V * t / R), R * math.sin(V * t / R), t)
        worst = max(worst, abs(d))
    assert worst < 2e-3, worst
    cur, ds = 1, []
    for i in range(1, 700):                                    # 4 % slower lap on the same line
        t = i * DT
        a = 0.96 * V * t / R
        d, cur = da(P, ref, cur, R * math.cos(a), R * math.sin(a), t)
        ds.append(d)
    assert all(d > 0 for d in ds[5:]) and ds[-1] > ds[100] > ds[10]
    assert abs(ds[-1] - (699 * DT - 0.96 * 699 * DT)) < 0.01   # = time lost at that distance


# ---------------------------------------------------------------- full loop: GE + player VM + ghost VM
def test_gates_roundtrip_and_laps():
    w = World()
    w.M.ui("setSF")                                            # car at theta=0, heading +y
    w.drive_to(2 * math.pi / 3); w.M.ui("addSector")
    w.drive_to(4 * math.pi / 3); w.M.ui("addSector")
    saved = json.loads((TMP / "settings/hotlap_ghost/testlevel.json").read_text())
    assert saved["sf"]["ny"] == 1 and len(saved["sectors"]) == 2
    w2 = World(reset_files=False)                              # map reload reads the gates back
    gs = w2.st().gates
    assert abs(gs.sf.x - R) < 1e-9 and len(list(gs.sectors.values())) == 2
    assert abs(list(gs.sectors.values())[1].x - saved["sectors"][1]["x"]) < 1e-9


def run_laps(w, n):
    w.M.ui("setSF")
    w.speed = V
    w.drive_to(2 * math.pi * (n + 1) + 0.5)


def test_lap_times_recording_and_ghost_b():
    w = World()
    run_laps(w, 2)                                             # lap 1 starts after one loop
    L = laps(w)
    assert len(L) == 2 and all(abs(l.lapTime - LAP) < 1e-3 for l in L), [l.lapTime for l in L]
    st = w.st()
    assert abs(st.ref.lapTime - L[0].lapTime) < 1e-9           # lap 2 (same time) did not replace lap 1
    base = next((TMP / "settings/hotlap_ghost/testlevel").glob("*.replay.json"))
    rec = json.loads(base.read_text())
    d, S = rec["d"], rec["stride"]
    n = len(d) // S
    assert 0 <= d[0] <= DT and abs(d[(n - 1) * S] - rec["lapTime"]) <= 1e-4   # line to line (t stored at 0.1 ms)
    assert abs(n - rec["lapTime"] * rec["rate"]) <= 3
    assert abs(d[1] - R) < 0.05 and abs(d[2]) < 0.05 and abs(d[(n - 1) * S + 1] - R) < 0.05
    assert rec["gearbox"] == "realistic" and abs(rec["front"][0] - 2.0) < 1e-9
    per_min = base.stat().st_size / rec["lapTime"] * 60
    ref_min = Path(str(base).replace(".replay.json", ".json")).stat().st_size / rec["lapTime"] * 60
    print(f"   replay {per_min / 1024:.0f} KiB/min at {rec['rate']} Hz, reference trace {ref_min / 1024:.0f} KiB/min")
    assert per_min < 400 * 1024
    # interpolation between quantised samples stays on the circle (chord error only)
    vm = w.vm[2].globals().M.P
    rec_l = to_lua(w.vm[2], d)
    worst = 0
    for k in range(0, 600):
        s, _ = vm.sampleAt(rec_l, k * 0.0137, None)               # returns (sample, index)
        worst = max(worst, abs(math.hypot(s[2], s[3]) - R))
    assert worst < 0.01, worst
    # ghost: spawned at lap 1 end, exact-replay mode, snapped to the recorded pose and then pose-locked
    assert st.ghostReady and w.ge.globals().OBJ[2].playerUsable is False
    assert w.vm[2].globals().GHOSTED is True and w.vm[2].globals().ghostOnReset is True
    snap = w.ge.globals().OBJ[2].snap
    assert snap is not None
    assert any("go(" in c for c in w.log[2]) and any("load(" in c for c in w.log[2])
    calls = w.vm[2].globals().CALLS
    assert calls.filter == 2 and abs(calls.input["steering"] - 0.12) < 1e-3
    assert 4 in list(calls.shift.values()) or 3 in list(calls.shift.values())


def test_snap_math_and_pose_lock():
    w = World()
    run_laps(w, 1)
    g = w.ge.globals()
    ghost = g.OBJ[2]
    ghost.dir = w.ge.eval("vec3(1, 0, 0)")
    w.M.snapGhost(2, 1, 2, 3, 0, 1, 0, 0, 0, 1, 5, 0, 0)       # target heading +y from current +x
    q = ghost.snap
    rot = w.ge.eval("function(q) local d = quat(q[4], q[5], q[6], q[7]) * vec3(1, 0, 0) return d.x, d.y, d.z end")(q)
    assert abs(rot[1] - 1) < 1e-9 and abs(rot[0]) < 1e-9 and list(q.values())[:3] == [1, 2, 3]
    assert list(ghost.velAdd.values()) == [1, 5, 0, 0]
    vm = w.vm[2].globals()
    P = vm.M.P
    tg = w.vm[2].table_from({"px": 0, "py": 0, "pz": 0, "vx": 0, "vy": 20, "vz": 0, "dx": 0, "dy": 1, "dz": 0,
                             "ux": 0, "uy": 0, "uz": 1})
    a = math.radians(5)                                        # ghost 0.4 m right of target, yawed 5 deg right
    cur = w.vm[2].table_from({"px": 0.4, "py": 0, "pz": 0, "vx": 0, "vy": 20, "vz": 0, "dx": math.sin(a),
                              "dy": math.cos(a), "dz": 0, "ux": 0, "uy": 0, "uz": 1})
    ax, ay, az, alpha, perr, snap = P.control(tg, cur, 1)
    assert ax < 0 and abs(ay) < 1e-9 and alpha > 0 and not snap and abs(perr - 0.4) < 1e-12
    cur.px = 3.5
    assert P.control(tg, cur, 1)[5] is True                     # far off: hard snap instead of a push


def test_reset_sync_and_evolve():
    w = World()
    run_laps(w, 1)                                             # reference = lap 1
    ref1 = w.st().ref.lapTime
    w.drive_to(w.theta + 2.0)                                  # mid lap 2
    w.M.onVehicleResetted(1)
    w.deliver()
    st = w.st()
    assert st.timer.valid is False and st.recOn is False
    assert w.log[1][-1].endswith("recStop()") and w.log[2][-1].endswith("park()")
    vm2 = w.vm[2].globals()
    assert vm2.M.getStatus().state == "parked" and vm2.CALLS.reset >= 1
    assert any(t[1] == 2 for t in w.ge.globals().TELEPORTS.values())   # placed at the start line
    n_go = sum("go(" in c for c in w.log[2])
    w.drive_to(2 * math.pi * 3 + 0.2)                          # next crossing: lap invalid, new lap, ghost restarts
    assert sum("go(" in c for c in w.log[2]) == n_go + 1 and any("recArm(" in c for c in w.log[1][-6:])
    assert laps(w)[-1].valid is False
    w.speed = V * 1.05                                         # evolve on: faster lap replaces the ghost
    w.drive_to(2 * math.pi * 4 + 0.2)
    assert laps(w)[-1].replaced and w.st().ref.lapTime < ref1
    fast = w.st().ref.lapTime
    w.speed = V * 0.95                                         # slower: kept
    w.drive_to(2 * math.pi * 5 + 0.2)
    assert not laps(w)[-1].replaced and w.st().ref.lapTime == fast
    w.M.ui("evolve")                                           # evolve off: the slower lap becomes the ghost
    w.drive_to(2 * math.pi * 6 + 0.2)
    assert laps(w)[-1].replaced and w.st().ref.lapTime > fast
    w.M.ui("record")                                           # record off: nothing replaces it
    keep = w.st().ref.lapTime
    w.speed = V * 1.2
    w.drive_to(2 * math.pi * 8 + 0.2)
    assert w.st().ref.lapTime == keep and w.st().recOn is False


def test_ai_driver_mode():
    w = World()
    w.M.ui("mode", "A")
    run_laps(w, 2)
    vm = w.vm[2].globals()
    f = list(vm.CALLS.follow.values())
    assert f and f[-1].loopType == "alwaysReset" and abs(f[-1].ext - 0.5) < 1e-9
    sc = f[-1].script.path
    p1 = sc[1]
    assert p1.t > 0 and p1.dir is not None and abs(p1.forceSpeed - V) < 0.05
    assert all(sc[i].v is None for i in (1, 2, 3)) and all(sc[i + 1].t > sc[i].t for i in range(1, 50))
    assert abs(math.hypot(p1.x, p1.y) - math.hypot(R, 2.0)) < 0.05   # front point = ref + 2 m forward
    vm.SCRIPT_STATE = to_lua(w.vm[2], {"status": "following", "time": 0.0, "posError": 0.0})
    vm.M.go(0, "A", 0.5)                                       # (re)start at the line; the stub AI then reports drift
    f = list(vm.CALLS.follow.values())
    vm.SCRIPT_STATE = to_lua(w.vm[2], {"status": "following", "time": 3.0, "posError": 6.5})
    vm.M.updateGFX(DT)                                         # left the line: snap-back restart further on
    f2 = list(vm.CALLS.follow.values())
    assert len(f2) == len(f) + 1 and vm.M.getStatus().snaps == 1
    s1, s2 = f2[-1].script.path[1], f[-1].script.path[1]
    assert math.atan2(s1.y, s1.x) > math.atan2(s2.y, s2.x) + 0.5   # restarted ~3 s further round the lap


def test_static_files():
    strip = lambda s: re.sub(r"^\s*//.*$", "", s, flags=re.M)
    acts = json.loads(strip((MOD / "lua/ge/extensions/core/input/actions/hotlapGhost.json").read_text()))
    assert len(acts) == 7 and all(a["ctx"] == "tlua" and a["cat"] == "gameplay" for a in acts.values())
    app = json.loads((MOD / "ui/modules/apps/HotlapGhost/app.json").read_text())
    vue = (MOD / "ui/modules/apps/HotlapGhost/app.vue").read_text()
    assert app["vue"] is True and "HotlapGhostState" in vue and "HotlapGhostTick" in vue
    assert 'setExtensionUnloadMode("hotlapGhost_main", "manual")' in (MOD / "scripts/hotlap_ghost/modScript.lua").read_text()


if __name__ == "__main__":
    if not MATHLIB.exists():
        print(f"SKIP: game mathlib not found at {MATHLIB}")
        sys.exit(0)
    tests = [(k, fn) for k, fn in sorted(globals().items()) if k.startswith("test_") and callable(fn)]
    failed = 0
    for name, fn in tests:
        try:
            fn()
            print(f"PASS {name}")
        except Exception as e:  # noqa: BLE001
            failed += 1
            import traceback
            print(f"FAIL {name}: {e!r}")
            traceback.print_exc()
    print(f"{len(tests) - failed}/{len(tests)} passed on {runtime().eval('jit.version')}")
    shutil.rmtree(TMP, ignore_errors=True)
    sys.exit(1 if failed else 0)
