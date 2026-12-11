# BeamNG Sim Realism

Mods, settings and research for driving manual cars and racing a replay of your best run in BeamNG.drive with a **MOZA R5, ES rim, SRP Lite2 pedals with clutch, and HGP H-shifter**.

This fork has been used in-game on BeamNG.drive 0.39.4. The original project targets 0.40.6. The first-run checks below cover the clutch, shifting, steering and ghost.

## What's in it

| Mod (zip in `mods/`) | What it does |
|---|---|
| `event_car_picker.zip` | Choose your player car for AI races and scenarios from BeamNG’s vehicle catalog, or race a copy of your current build. |
| `radio_reset_shuffle.zip` | With Roadwave installed, resetting your car reshuffles the upcoming songs in your local playlist. The current song keeps playing, and paused music stays paused. |
| `hotlap_ghost.zip` | Lap timer with sectors and live delta. Race an opaque, pass-through physics car that replays your best drive and updates after a win. |
| `local_wheel_glance.zip` | In cockpit or hood view, hold **FL** to pan left or **PL** to pan right on the ES rim. The view eases toward 65° over about three quarters of a second. Release or pull away from a stop to pan back to center. |
| `manual_realism.zip` | Real clutch bite point per car, clutch delay valve, H-gate lockout, factory driver aids (hill-start assist, rev-matching, rev hang, anti-stall, launch control), electric vs hydraulic steering feel, and strict shifting with shift grades. |
| `realcar_configs.zip` | Ready-to-spawn "RealCar" configs of stock cars with real gearing and steering lock (Mustang S650, Type R FL5, Civic Si FE1, Focus ST, Fiesta ST, Boxster S 986, S2000, MX-5 ND, GR86, Challenger), plus "(real ratios)" gearbox fixes for some stock cars. |

## Install on Windows

1. Run `git clone https://github.com/samhuann/BeamNG-Sim-Realism` or choose **Code → Download ZIP** and extract the folder.
2. Start BeamNG.drive once and quit (creates the user folder), if you have never run it.
3. Close BeamNG and double-click **`install_windows.bat`**. It copies the mod zips into `%LOCALAPPDATA%\BeamNG\BeamNG.drive\current\mods`. With an existing MOZA R5 profile, choose **Y** to update just FL and PL, **F** for the full wheel preset or **N** to skip wheel setup. A first-time install offers the full preset.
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

## Choose a car for an AI race or scenario

On the race or scenario selection screen, click **Event car** in the upper right. Choose **Browse cars…**, pick an installed vehicle and configuration, then click **Select Vehicle**. **Use my current build** saves a copy with your installed parts, tuning and paint. You can also bind **Choose event car** in Options → Controls to make this selection in freeroam.

Start the event normally. Your choice carries over to retries and other events until you choose **Use event default**. Changes made while driving take effect on the next event start. The picker changes the player’s vehicle. An objective that requires equipment such as a trailer hitch still needs a compatible build.

## Using the ghost + lap timer

1. In Freeroam, press **Start recording** at the position where the race should begin. The timer starts immediately.
2. Drive the route, then press **Stop & save** at the finish. When **Rival ready** appears, your first drive is saved.
3. Cross the blue **START** in the recorded direction. A copy of your car starts beside you with working suspension, tires and drivetrain. It replays your steering, pedals and gear changes. You can drive through it. Follow the route through yellow **FINISH**.
   The replay settings also offer an AI driver and a lightweight position-only model. The latter is used automatically if BeamNG cannot spawn the physics car.
4. The panel shows both times and the winning margin. Each faster valid drive automatically becomes the rival. Use **Record new route** only to define another run. For a circuit, choose **Set lap line here** or load a circuit under **Race settings & circuit timing**. Crossing its line finishes one lap and starts the next.
5. In an exterior camera, click **−** in the ghost panel header to collapse it to a translucent circle. Click **+** to reopen it. Click **◐** for a transparent panel background. The HUD remembers both choices and hides the whole app in cockpit and hood views. Recording, timing and ghost playback continue in all views.
6. Add **Hotlap Ghost** and **Clutch Coach** from the UI Apps editor. Clutch Coach shows one small correction after a shift.

### Taking turns in the same car

Open **Switch driver**, enter a name, and click **Add driver**. Click the person's name when they take the wheel. The panel shows who is driving and whose ghost is on the grid.

**Main** owns your existing best runs. A new driver starts against Main's ghost for the same car and course. Their first valid finish saves their own rival, even if Main wins. From then on, only a faster valid finish replaces that driver's ghost. Resetting the car discards an unfinished attempt. Select **Main** after the reset to race Main's best again. Each driver can also record their own route.

## What the other mods change

- **One bite point for all cars.** Open `clutch_viewer.pyw` on Windows, hold the pedal where you want to feel a light pull, and click **Use this bite for every car**. That preference applies to the current car and carries over to other manuals, including mod cars and sequential launch clutches. The gold mark shows your chosen bite and the blue band shows the full engagement range. At a saved 70% pressed, the clutch starts picking up load at 76.4%, gives a light pull at 70%, and locks at 44.4% as you lift.
- **Car profiles.** Until you save a preference, the fitted gearbox or vehicle profile supplies the estimated bite range. For example, the stock Skyline R34 GT-R six-speed starts gripping at 60% pressed and locks at 40%. Nissan specifies pedal free play and release height in millimetres. Each car still supplies its own clutch delay valve and driver aids. Sequential gearboxes handle their own paddle shifts. [Nissan R34 service supplement, SD-5](https://www.yariksteel.ru/manual/R34/R34_Service_supplement_1.pdf#page=192)
- **Driver aids** (per car, like the real ones): hill-start assist (~2 s), downshift rev-matching (S650, Type R, Si), rev hang on upshifts, anti-stall idle-up, Mustang launch control (off by default).
- **Steering feel:** electric racks (Mustang, Hondas, Fords, GR86, MX-5) get speed-sensitive assist, firm on-centre build-up and filtered road detail; hydraulic racks (986, BMWs) get full road detail; the AE86 gets a heavy unassisted rack. Keep Pit House friction around 5%.
- **Strict shifting** ("realistic" by default): no-clutch shifts grind and never engage until you go back to neutral; shifting faster than the synchros allow is blocked; money shifts damage the engine by peak over-rev (1.10× / 1.20× / 1.35× limiter); forced gears can pop out; every shift gets a score and letter grade on screen and in a CSV log.
- **H-gate:** slots 6/7 in a 5-speed give neutral instead of top gear.

## First-run test checklist (please report what fails)

1. Spawn **RealCar: 2024+ Mustang GT 6MT (S650)** (Gavril Bastion). Ease off the floor in first gear on level ground. Check for a light pull at your saved pedal mark. With the factory profile, the engagement band runs from 40% to 20% pressed.
2. Shift 2→3 without the clutch: it should grind and stay in neutral until you go back to N.
3. Downshift with the clutch in: the engine should blip (rev-match).
4. Steering: parked, the wheel should resist only while turning and never pull by itself; let go after a flick and it should settle, not shake. If it shakes, open the console (`~`, vehicle context) and run `steeringCharacter.setEnabled(false)`.
5. Ghost: set start/finish, drive two laps, turn the ghost on, check it launches beside you and can be driven through; reset mid-lap and check it resets too.
6. Watch the replay in a corner and check that it follows the saved position and heading.

## Research

`research_notes/` holds all the sourced research behind the mods: real clutch pedal forces and curves, how BeamNG simulates the clutch and gearbox (with game-source line references), per-car steering, shifter and gearing data, driver aids, steering/FFB realism, real shift patterns, stock-car real-world counterparts, and ghost/lap-timer design. A written report with plots is coming.

## Tests

`mods/test_*.py` are offline tests. The Lua tests need Python with `lupa` built against LuaJIT; some also read the game's own Lua (set `BEAMNG_DIR` to your BeamNG.drive folder). `python mods/test_realcar_configs.py` only needs the game folder.

`python mods/test_radio_reset_shuffle.py` uses your installed Roadwave archive. Set `ROADWAVE_ZIP` if that archive is in a custom location.

## License

MIT for the code in this repository. BeamNG.drive and its content belong to BeamNG GmbH; the RealCar configs copy small stock parts and change only the stated values.
