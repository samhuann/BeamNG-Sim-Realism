"""Exercise the packaged ES bindings and their press/release commands in LuaJIT."""
import json
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path
from zipfile import ZipFile

from lupa.luajit21 import LuaRuntime


MODS = Path(__file__).resolve().parent
MOD = MODS / "local_wheel_glance"
LUA = "lua/ge/extensions/localWheelGlance.lua"
ACTIONS = "lua/ge/extensions/core/input/actions/localWheelGlance.json"


class WheelGlanceTest(unittest.TestCase):
    def setUp(self):
        self.lua = LuaRuntime()
        self.lua.execute("""
            mode, speed = 'driver', 0
            cams = {driver = {relativeYaw = 0}, orbit = {camRot = {x = 12}}}
            for _, m in ipairs({'onboard.driver','onboard.rider','onboard.hood'}) do
                cams[m] = {camRot = {x = 0}}
            end
            vehicle = {
                getID = function() return 7 end,
                getVelocity = function() return {squaredLength = function() return speed * speed end} end
            }
            be = {getPlayerVehicle = function() return vehicle end}
            core_camera = {getActiveCamName = function() return mode end,
                           getCameraDataById = function() return cams end}
            extensions = {load = function(name) extensions[name] = glance end}
            PLAYER = 0
        """)
        with ZipFile(MOD.with_suffix(".zip")) as archive:
            self.lua.globals().glance = self.lua.execute(archive.read(LUA).decode())
            self.actions = json.loads(archive.read(ACTIONS))

    def button(self, side, event):
        self.lua.execute(self.actions[f"wheel_glance_{side}"][event])

    def test_es_buttons_and_shipped_files(self):
        profile = json.loads((MODS.parent / "settings/inputmaps/0004346e.diff").read_bytes())
        # MOZA numbers the ES FL and PL buttons 21 and 34. BeamNG starts at zero.
        assigned = [(b["control"], b["action"]) for b in profile["bindings"]
                    if b["control"] in ("button20", "button33") or b["action"] in self.actions]
        self.assertCountEqual(assigned, [("button20", "wheel_glance_left"), ("button33", "wheel_glance_right")])
        with ZipFile(MOD.with_suffix(".zip")) as archive:
            for path in (LUA, ACTIONS):
                self.assertEqual(archive.read(path), (MOD / path).read_bytes())

    def test_driver_hood_and_rider(self):
        for mode in ("driver", "onboard.driver", "onboard.hood", "onboard.rider"):
            with self.subTest(mode=mode):
                self.lua.globals().mode = mode
                degrees = "cams.driver.relativeYaw * 160" if mode == "driver" else "cams[mode].camRot.x"
                for side, angle in (("left", -80), ("right", 80)):
                    self.button(side, "onDown")
                    self.assertEqual(self.lua.eval(degrees), angle)
                    self.button(side, "onUp")
                    self.assertEqual(self.lua.eval(degrees), 0)

    def test_pull_away_and_pressing_both_buttons(self):
        self.button("left", "onDown")
        self.lua.execute("speed = 1.2; glance.onUpdate()")
        self.assertEqual(self.lua.eval("cams.driver.relativeYaw"), 0)
        self.button("left", "onUp")
        self.button("right", "onDown")
        self.button("left", "onDown")
        self.button("left", "onUp")
        self.assertEqual(self.lua.eval("cams.driver.relativeYaw * 160"), 80)
        self.lua.execute("glance.onVehicleResetted(7)")
        self.assertEqual(self.lua.eval("cams.driver.relativeYaw"), 0)

    def test_orbit(self):
        self.lua.globals().mode = "orbit"
        self.button("left", "onDown")
        self.button("left", "onUp")
        self.assertEqual(self.lua.eval("cams.orbit.camRot.x"), 12)


@unittest.skipUnless(shutil.which("powershell.exe"), "the binding installer uses Windows PowerShell")
class WheelProfileInstallerTest(unittest.TestCase):
    def test_upgrading_and_removing_preserves_custom_controls(self):
        script = MODS.parent / "settings/Update-WheelBindings.ps1"
        radio = {"control": "button18", "action": "rw_radio_prev"}
        steering = {"control": "xaxis", "action": "steering", "ffb": {"forceCoef": 215}}
        old_left = {"control": "button20", "action": "toggle_minimap"}
        old_right = {"control": "button33", "action": "toggleBigMap"}
        extra = {"control": "button24", "action": "horn"}
        with tempfile.TemporaryDirectory() as temp:
            wheel = Path(temp, "0004346e.diff")
            args = ["powershell.exe", "-NoProfile", "-ExecutionPolicy", "Bypass",
                    "-File", str(script), "-ProfilePath", str(wheel), "-Mode"]
            wheel.write_text(json.dumps({"bindings": [radio, steering, old_left, old_right], "removed": []}))
            subprocess.run([*args, "Glances"], check=True)
            first = wheel.read_bytes()
            subprocess.run([*args, "Glances"], check=True)
            self.assertEqual(first, wheel.read_bytes())
            data = json.loads(first)
            pairs = {(b["control"], b["action"]) for b in data["bindings"]}
            self.assertEqual(pairs, {("button20", "wheel_glance_left"), ("button33", "wheel_glance_right"),
                                     ("button18", "rw_radio_prev"), ("xaxis", "steering")})
            data["bindings"].append(extra)
            wheel.write_text(json.dumps(data))
            subprocess.run([*args, "Remove"], check=True)
            restored = json.loads(wheel.read_bytes())
            self.assertCountEqual(restored["bindings"], [radio, steering, old_left, old_right, extra])
            self.assertEqual(restored["removed"], [])


if __name__ == "__main__":
    unittest.main()
