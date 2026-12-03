# BeamNG Sim Realism

Mods, settings and research for driving manual cars and racing a replay of your best run in BeamNG.drive with a **MOZA R5, ES rim, SRP Lite2 pedals with clutch, and HGP H-shifter**.

This fork has been used in-game on BeamNG.drive 0.39.4. The original project targets 0.40.6. The first-run checks below cover the clutch, shifting, steering and ghost.

## What's in it

| Mod (zip in `mods/`) | What it does |
|---|---|
| `hotlap_ghost.zip` | Lap timer with sectors and live delta. Race an opaque, pass-through physics car that replays your best drive and updates after a win. |
| `manual_realism.zip` | Real clutch bite point per car, clutch delay valve, H-gate lockout, factory driver aids (hill-start assist, rev-matching, rev hang, anti-stall, launch control), electric vs hydraulic steering feel, and strict shifting with shift grades. |
| `realcar_configs.zip` | Ready-to-spawn "RealCar" configs of stock cars with real gearing and steering lock (Mustang S650, Type R FL5, Civic Si FE1, Focus ST, Fiesta ST, Boxster S 986, S2000, MX-5 ND, GR86, Challenger), plus "(real ratios)" gearbox fixes for some stock cars. |

## Install on Windows

1. Run `git clone https://github.com/samhuann/BeamNG-Sim-Realism` or choose **Code → Download ZIP** and extract the folder.
2. Start BeamNG.drive once and quit (creates the user folder), if you have never run it.
3. Close BeamNG and double-click **`install_windows.bat`**. It copies the three mod zips into `%LOCALAPPDATA%\BeamNG\BeamNG.drive\current\mods` and offers to install the MOZA R5 + ES rim bindings (your current R5 bindings are backed up first).
4. After every `git pull`, run `install_windows.bat` again. To remove everything, run `uninstall_windows.bat`.

## First-time setup from a stock game (same hardware)

### 1. MOZA Pit House (Windows)

Wheelbase (these mirror the profile used on the original rig; Pit House slider names may differ slightly):

| Setting | Value |
|---|---|
| Steering angle (max rotation) | 1080° (must match the in-game angle) |
| Game FFB intensity | 100% |
| Max output torque limit | 100% |
| Natural damper | 20 |
| Natural friction | 5 |
| Natural inertia | 150 |
| Spring | 0 |
| Max wheel speed | 100% |
| Hands-off protection | On |

Pedals: calibrate throttle, brake and **clutch** (press each fully), leave every output curve **linear** and deadzones at 0 (the clutch mod draws the bite point itself). HGP shifter: run its calibration (reverse, 7th, reverse).

### 2. BeamNG options

| Where | Setting | Value |
|---|---|---|
| Options → Gameplay | Default gearbox behavior | Realistic |
| Options → Gameplay | Clutch assistant | **Off** (the clutch mod only works with it off) |
| Options → Gameplay | Throttle assistant | **Off** |
| Options → Gameplay | Gearbox safety assistant | Off |
| Options → Controls → MOZA R5 Base | Clutch | Bind by pressing the clutch pedal; deadzones 0, linearity 1 |
| Options → Controls → MOZA HGP | Gears | Game default (R + 1–7) is correct |
| Options → Controls → Steering | 1:1 steering angle | 1080 (same as Pit House) |
| Force feedback | Strength / smoothing | 280 / 100 (installed with the bindings) |
| Options → Camera | Cockpit field of view and seat | Keep your preferred driving position. |

### 3. Bind the mod controls (Options → Controls, search the name)

- **Hotlap Ghost:** start recording, stop and save, set a circuit line, add a sector, or toggle the visual replay.
- **Strict shifting:** cycle strictness (off / realistic / brutal), toggle grade messages, session summary.

## Using the ghost + lap timer

1. In Freeroam, press **Start recording** at the position where the race should begin. The timer starts immediately.
2. Drive the route, then press **Stop & save** at the finish. When **Rival ready** appears, your first drive is saved.
3. Cross the blue **START** in the recorded direction. A copy of your car starts beside you with working suspension, tires and drivetrain. It replays your steering, pedals and gear changes. You can drive through it. Follow the route through yellow **FINISH**.
   The replay settings also offer an AI driver and a lightweight position-only model. The latter is used automatically if BeamNG cannot spawn the physics car.
4. The panel shows both times and the winning margin. Each faster valid drive automatically becomes the rival. Use **Record new route** only to define another run. For a circuit, choose **Set lap line here** or load a circuit under **Race settings & circuit timing**. Crossing its line finishes one lap and starts the next.
5. In an exterior camera, click **−** in the ghost panel header to collapse it to a translucent circle. Click **+** to reopen it. Click **◐** for a transparent panel background. The HUD remembers both choices and hides the whole app in cockpit and hood views. Recording, timing and ghost playback continue in all views.
6. Add **Hotlap Ghost** and **Clutch Coach** from the UI Apps editor. Clutch Coach shows one small correction after a shift.

## What the other mods change

- **Clutch.** Supported manual cars automatically use their own estimated bite range and delay valve where applicable. RealCar builds sharing the same BeamNG chassis are identified by their gearbox or saved configuration. Stock BeamNG cars use their mapped real-world analogue. On the BMW E36 M3, for example, easing off the floor starts engagement around 50% pressed and reaches full grip around 30% pressed.
- **Skyline R34.** The stock six-speed GT-R starts to grip at 60% pressed, reaches half capacity at 50%, and locks at 40%. These are simulator estimates. Nissan specifies pedal free play and release height in millimetres. The mod's race six-speed and sequential gearboxes use the race clutch profile. [Nissan R34 service supplement, SD-5](https://www.yariksteel.ru/manual/R34/R34_Service_supplement_1.pdf#page=192)
- **Personal bite preference.** Open `clutch_viewer.pyw` on Windows to see the MOZA pedal and the last manual car's grip range. The blue band shows the car's engagement range. To set the fallback for a manual car without a profile, hold the pedal where you want to feel a light pull and click **Save preferred bite here**. The gold mark shows that preference.
- **Sequential launch clutches.** A sequential gearbox with a driver-operated friction clutch also uses its profile when you use the pedal. The Carbonworks F4 uses the estimated race clutch, centered at 40% pressed. Its gearbox handles paddle shifts.
- **Driver aids** (per car, like the real ones): hill-start assist (~2 s), downshift rev-matching (S650, Type R, Si), rev hang on upshifts, anti-stall idle-up, Mustang launch control (off by default).
- **Steering feel:** electric racks (Mustang, Hondas, Fords, GR86, MX-5) get speed-sensitive assist, firm on-centre build-up and filtered road detail; hydraulic racks (986, BMWs) get full road detail; the AE86 gets a heavy unassisted rack. Keep Pit House friction around 5%.
- **Strict shifting** ("realistic" by default): no-clutch shifts grind and never engage until you go back to neutral; shifting faster than the synchros allow is blocked; money shifts damage the engine by peak over-rev (1.10× / 1.20× / 1.35× limiter); forced gears can pop out; every shift gets a score and letter grade on screen and in a CSV log.
- **H-gate:** slots 6/7 in a 5-speed give neutral instead of top gear.

## First-run test checklist (please report what fails)

1. Spawn **RealCar: 2024+ Mustang GT 6MT (S650)** (Gavril Bastion). Ease off the floor in first gear on level ground. Its clutch starts engaging around 40% pressed and reaches full grip around 20% pressed.
2. Shift 2→3 without the clutch: it should grind and stay in neutral until you go back to N.
3. Downshift with the clutch in: the engine should blip (rev-match).
4. Steering: parked, the wheel should resist only while turning and never pull by itself; let go after a flick and it should settle, not shake. If it shakes, open the console (`~`, vehicle context) and run `steeringCharacter.setEnabled(false)`.
5. Ghost: set start/finish, drive two laps, turn the ghost on, check it launches beside you and can be driven through; reset mid-lap and check it resets too.
6. Watch the replay in a corner and check that it follows the saved position and heading.

## Research

`research_notes/` holds all the sourced research behind the mods: real clutch pedal forces and curves, how BeamNG simulates the clutch and gearbox (with game-source line references), per-car steering, shifter and gearing data, driver aids, steering/FFB realism, real shift patterns, stock-car real-world counterparts, and ghost/lap-timer design. A written report with plots is coming.

## Tests

`mods/test_*.py` are offline tests. The Lua tests need Python with `lupa` built against LuaJIT; some also read the game's own Lua (set `BEAMNG_DIR` to your BeamNG.drive folder). `python mods/test_realcar_configs.py` only needs the game folder.

## License

MIT for the code in this repository. BeamNG.drive and its content belong to BeamNG GmbH; the RealCar configs copy small stock parts and change only the stated values.
