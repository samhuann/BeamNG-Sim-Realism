# BeamNG Sim Realism

Mods, settings and research that make BeamNG.drive (0.40.6) drive like real manual cars on a **MOZA R5 + ES rim + SRP Lite2 pedals (with clutch) + HGP H-shifter**. Everything is software: no hardware mods needed.

> **Status: every mod passes offline tests (57 tests, run on LuaJIT against the game's own Lua), but none has been driven in-game yet.** Use the checklist at the bottom on first run, and if something misbehaves, remove that one zip from your `mods` folder.

## What's in it

| Mod (zip in `mods/`) | What it does |
|---|---|
| `hotlap_ghost.zip` | Lap timer (start/finish + sectors on any map, live delta) and a **physical ghost of your best lap**: a real copy of your car with full physics, in two modes (AI driver / exact replay). Includes an in-game control panel. |
| `manual_realism.zip` | Real clutch bite point per car, clutch delay valve, H-gate lockout, factory driver aids (hill-start assist, rev-matching, rev hang, anti-stall, launch control), electric vs hydraulic steering feel, and strict shifting with shift grades. |
| `realcar_configs.zip` | Ready-to-spawn "RealCar" configs of stock cars with real gearing and steering lock (Mustang S650, Type R FL5, Civic Si FE1, Focus ST, Fiesta ST, Boxster S 986, S2000, MX-5 ND, GR86, Challenger), plus "(real ratios)" gearbox fixes for some stock cars. |

## Install on Windows

1. Get the files: `git clone https://github.com/superchessmachine/BeamNG-Sim-Realism` (later: `git pull`), or **Code → Download ZIP** and extract it.
2. Start BeamNG.drive once and quit (creates the user folder), if you have never run it.
3. Double-click **`install_windows.bat`**. It copies the three mod zips into `%LOCALAPPDATA%\BeamNG\BeamNG.drive\current\mods` and offers to install the MOZA R5 + ES rim bindings (your current R5 bindings are backed up first).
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
| Options → Camera | Field of view | Real geometry is about 20–28° (default 55° is far too wide); turn on "Allow seat adjustments" |

### 3. Bind the mod controls (Options → Controls, search the name)

- **Hotlap Ghost:** set start/finish, add sector, clear gates, ghost on/off, ghost mode.
- **Strict shifting:** cycle strictness (off / realistic / brutal), toggle grade messages, session summary.

## Using the ghost + lap timer

1. Open the UI apps editor (Esc menu → **UI Apps**) and add the **Hotlap Ghost** app. It is the control panel: gates, record, evolve, ghost on/off, mode, assist strength, delete best, and a live readout (lap, last, best, delta, sectors).
2. Stop on the main straight and press **Set start/finish** (or load the map's own quick-race layout from the panel). Add sector gates as you go round, if you want splits.
3. Drive laps. Your best lap is recorded; with **Evolve** on, every faster lap replaces it automatically.
4. Turn the ghost on. Each time you cross the line, a real copy of your car starts your best lap next to you. It does not collide with you.
   - **AI driver** mode: BeamNG's path-following AI drives your recorded line and timing. It shifts as an automatic.
   - **Exact replay** mode: replays your exact throttle, brake, steering, clutch and H-pattern gear inputs with forces that hold it to your recorded line (snaps back if it drifts over 3 m). If it wobbles, set the pose-lock slider to 0.
5. Reset your car mid-lap and the lap is voided, the ghost returns to the line, and both restart on your next crossing.

## What the other mods change

- **Clutch:** stock BeamNG only grips in a narrow band near the floor (creep at about 80% pedal, top of the travel dead). The mod gives each car a real bite position and band, plus a clutch delay valve on cars that have one (Hondas, GR86, E36 M3).
- **Driver aids** (per car, like the real ones): hill-start assist (~2 s), downshift rev-matching (S650, Type R, Si), rev hang on upshifts, anti-stall idle-up, Mustang launch control (off by default).
- **Steering feel:** electric racks (Mustang, Hondas, Fords, GR86, MX-5) get speed-sensitive assist, firm on-centre build-up and filtered road detail; hydraulic racks (986, BMWs) get full road detail; the AE86 gets a heavy unassisted rack. Keep Pit House friction around 5%.
- **Strict shifting** ("realistic" by default): no-clutch shifts grind and never engage until you go back to neutral; shifting faster than the synchros allow is blocked; money shifts damage the engine by peak over-rev (1.10× / 1.20× / 1.35× limiter); forced gears can pop out; every shift gets a score and letter grade on screen and in a CSV log.
- **H-gate:** slots 6/7 in a 5-speed give neutral instead of top gear.

## First-run test checklist (please report what fails)

1. Spawn **RealCar: 2024+ Mustang GT 6MT (S650)** (Gavril Bastion). Creep should start around half pedal, not at the floor.
2. Shift 2→3 without the clutch: it should grind and stay in neutral until you go back to N.
3. Downshift with the clutch in: the engine should blip (rev-match).
4. Steering: parked, the wheel should resist only while turning and never pull by itself; let go after a flick and it should settle, not shake. If it shakes, open the console (`~`, vehicle context) and run `steeringCharacter.setEnabled(false)`.
5. Ghost: set start/finish, drive two laps, turn the ghost on, check it launches from the line and passes through you; reset mid-lap and check it resets too.
6. Watch the frame rate with the ghost running (it is a second full physics car).

## Research

`research_notes/` holds all the sourced research behind the mods: real clutch pedal forces and curves, how BeamNG simulates the clutch and gearbox (with game-source line references), per-car steering, shifter and gearing data, driver aids, steering/FFB realism, real shift patterns, stock-car real-world counterparts, and ghost/lap-timer design. A written report with plots is coming.

## Tests

`mods/test_*.py` are offline tests. The Lua tests need Python with `lupa` built against LuaJIT; some also read the game's own Lua (set `BEAMNG_DIR` to your BeamNG.drive folder). `python mods/test_realcar_configs.py` only needs the game folder.

## License

MIT for the code in this repository. BeamNG.drive and its content belong to BeamNG GmbH; the RealCar configs copy small stock parts and change only the stated values.
