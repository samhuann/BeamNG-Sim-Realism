# Round 2: modern manual-car driver aids and drivetrain behaviours vs. BeamNG.drive 0.40

Scope and conventions. This round covers the electronic aids and ECU behaviours that sit around a modern manual gearbox: hill-start assist, anti-stall and idle-up, automatic rev-matching, launch control, no-lift shift, shift indicators, auto start-stop, rev hang, clutch-switch behaviours and dual-mass flywheels. For each one it asks two things: which of the user's cars have it, and whether BeamNG 0.40.6 simulates it. It does not repeat round 1 (clutch torque model, pedal curve, synchro grinding, FFB, FOV), which is in `beamng_clutch_model_and_settings.md` in this folder.

Source labels:
- **[OEM]** manufacturer press release or technology page.
- **[manual]** owner's manual (an official copy, or a mirror where stated).
- **[review]** press road test.
- **[forum]** owner or community forum (claims, not verified).
- **[mod]** BeamNG repository or forum mod page.
- **[src]** BeamNG Lua or jbeam read directly, with file and line. The game was not launched and nothing in the game or user folders was modified. Jbeams were read with Python `zipfile` from the read-only zips; scratch scripts are in the session scratchpad only.
- **[derived]** my arithmetic or logic on [src].
- **[inference]** my reasoning without a direct source.
- "via search summary" means I saw the claim only in a search-engine summary of that page, not in a full fetch.

[ce]: BeamNG.drive/lua/vehicle/powertrain/combustionEngine.lua
[mg]: BeamNG.drive/lua/vehicle/powertrain/manualGearbox.lua
[sl]: BeamNG.drive/lua/vehicle/controller/vehicleController/shiftLogic/manualGearbox.lua
[seq]: BeamNG.drive/lua/vehicle/controller/vehicleController/shiftLogic/sequentialGearbox.lua
[vc]: BeamNG.drive/lua/vehicle/controller/vehicleController/vehicleController.lua
[hpb]: BeamNG.drive/lua/vehicle/controller/braking/hydraulicPumpBrake.lua
[hce]: BeamNG.drive/lua/vehicle/controller/hydraulics/hydraulicsCombustionEngineControl.lua
[tsl]: BeamNG.drive/lua/vehicle/controller/twoStepLaunch.lua
[shl]: BeamNG.drive/lua/vehicle/controller/shiftLights.lua
[cc]: BeamNG.drive/lua/vehicle/extensions/cruiseControl.lua
[esc]: BeamNG.drive/lua/vehicle/controller/esc.lua
[whl]: BeamNG.drive/lua/vehicle/wheels.lua
[main]: BeamNG.drive/lua/vehicle/main.lua
[filt]: BeamNG.drive/lua/common/filters.lua
[fc]: BeamNG.drive/lua/vehicle/powertrain/frictionClutch.lua
[act]: BeamNG.drive/lua/ge/extensions/core/input/actions/vehicle.json
[vehzips]: BeamNG.drive/content/vehicles/

## 1. Which aids do the user's real cars have, and what do they feel like?

### Takeaway
The three newest cars carry the most electronics:
- The S650 Mustang GT manual has downshift rev-matching, launch control, an adjustable shift light and hill start assist.
- The Civic Type R FL5 has Honda Rev Match Control, which also holds revs on slow upshifts, plus hill start assist.
- The Civic Si FE1 got the Type R rev-matching for 2022, plus auto idle stop.

The Focus ST and Fiesta ST, MX-5 ND and GR86 have hill-start assist but no rev-matching. Every drive-by-wire car in the list suffers some emissions-driven "rev hang". The pre-2000s cars (AE86, E30, E36, 986, S2000 AP1, cable-throttle K20 swaps) predate these aids; that is an inference, because I found no per-car source.

### Cited Findings
**Ford Mustang S650 GT (MT-82 6MT)**
- Downshift rev matching and a shift light are both controlled through Track Apps. The shift light can be set anywhere from 4,000 to 7,200 rpm — [review: Motor Authority 2024 Mustang GT](https://www.motorauthority.com/news/1140297_2024-ford-mustang-gt-test-drive-review) (via search summary).
- Ford's announcement put rev-matching as standard on the manual GT: "The rev-matching between gears helps hold engine RPM when the clutch is engaged" — [Ford Muscle, reporting Ford's 2022 reveal](https://www.fordmuscle.com/news/ford-preserves-the-manual-transmission-in-2024-s650-mustang-gt/) (via search summary). The wording does not say whether this covers upshifts.
- Launch control is listed for the manual transmission only. Launch control and electronic line-lock are described as for track use only — [OEM: ford.com 2024 Mustang features](https://ford.com/cars/mustang/2024/features/technology) (via search summary).
- No-lift shift is unconfirmed. One owner says MT-82 GTs have it with no on/off button; another says it is not the same as rev matching — [forum: mustang7g "space age manual transmission"](https://www.mustang7g.com/forums/threads/space-age-manual-transmission.162626/page-2). I found no Ford source.
- Hill Start Assist:
  - An owner quoting the owner's manual (p. 194) says the car holds "a few seconds" after brake release. Another reports it timing out after about 2 s. It is on by default and can be switched off in the driver-assistance menu — [forum: mustang6g "question for the manual guys"](https://www.mustang6g.com/forums/threads/question-for-the-manual-guys.203724/); [forum: mustang7g "what happened to hill start assist"](https://www.mustang7g.com/forums/threads/what-happened-to-hill-start-assist.163421/).
  - Hill start assist has been on manual Mustangs since 2013 — [CJ Pony Parts explainer](https://www.cjponyparts.com/resources/ford-hill-start-assist).
- Rev hang: owners call it factory programming, "something to do with emissions". One PCMtec user (2015 GT, S550) found nothing safe to change in the calibration to remove it — [forum: mustang6g](https://www.mustang6g.com/forums/goto/post?id=4200565). HP Tuners announced S650 support, including the 2026 GT, but nothing specific to rev hang — [vendor: HP Tuners](https://www.hptuners.com/?p=1690345) (via search summary).

**Honda Rev Match Control (FK8 Type R onward, carried into FL5 and the 2022+ Si)**
- It "uses data from the clutch pedal's stroke sensor, the transmission's neutral position sensor and transmission rev sensor", and "automatically calculates the optimum engine revs and 'blips' when the driver downshifts".
- On 3rd/4th/5th **upshifts** it also stops revs dropping when the driver is slow to engage the clutch, by matching revs to the higher gear.
- The blip is "more direct and immediate" in +R and smoother in Sport/Comfort.
- It "can be turned completely off by the driver". It was first introduced on the 2017 Civic Type R.
- Source: [OEM: Honda Rev Match Control System](https://global.honda/en/tech/Rev_Match_Control_System).

**Civic Type R FL5**
- Hill Start Assist is standard, alongside an electric parking brake with automatic brake hold — [OEM: 2024 Civic Type R specifications](https://hondanews.com/en-US/honda-automobiles/releases/release-ce25b2bdc6167d48c9de61f4f90554fa-2024-honda-civic-type-r-specifications-features) (via search summary); [OEM: Honda South Africa 2023 Type R spec sheet](https://cdn.honda.co.za/main-03/general/cars/civic-type-r/Honda-Type-R-2023-Specification-Sheet.pdf) (via search summary).
- An owner says the US manual calls it "hill assist", that it is separate from auto brake hold, and that it apparently cannot be disabled — [forum: civicxi](https://www.civicxi.com/forum/threads/advice-on-driving-the-type-r.57002/latest).
- Honda manuals describe HSA only as keeping the brake engaged "briefly" while the foot moves from brake to accelerator. The manual-gearbox procedure is: depress the clutch, select 1 (uphill) or R (downhill), then release the brake. It does not operate on small inclines — [manual mirror: 2014 Civic Coupe / Sedan / Hybrid](https://www.manualowl.com/am/Honda/2014-Civic/Manual/8869?page=303).

**Civic Si FE1 (2022+)**
- "For the first time, Civic Si features a rev-matching system directly from the Civic Type R". It "will 'blip' the throttle when it detects a downshift" and can be switched on or off (Individual mode) — [OEM: Honda press release, 2022 Civic Si](https://hondanews.com/en-US/releases/all-new-2022-honda-civic-si-brings-the-passionsets-new-benchmark-for-sport-compact-sedans).
- "A new single-mass flywheel is 26 percent lighter than the dual-mass unit used in the previous Si", with a "30 percent reduction in inertia" — same source.
- "Sport mode ... deactivates the idle stop system", so the FE1 has auto idle stop with the manual — same source.
- Rev hang is still present but reduced, and the rev-matching "mitigates the worst of the rev hang" — [review: Jalopnik](https://jalopnik.com/the-2022-honda-civic-si-a-good-compromise-leaves-every-1848132697) (via search summary).
- For 2025 Honda extended rev-matching to the 2→1 downshift. JD Power saw a few 2→1 shifts not register — [review: JD Power 2022 Si update](https://www.jdpower.com/cars/expert-reviews/2022-honda-civic-si-review-update) (via search summary; the 2025 detail is from the summary).
- Reviewers liked it: Edmunds said the blip makes you feel like "a hot-lap hero", and Autoblog said it makes most sense in commuting — [review: Edmunds first drive](https://www.edmunds.com/car-news/first-drive-the-2022-honda-civic-si-is-down-on-power-but-still-a-blast-to-drive.html) (via search summary).

**Ford Focus ST Mk3 / Fiesta ST Mk7 (Ford HSA and the "anti-stall" folklore)**
- Mk3 Focus manual: "the vehicle will remain stationary on the slope for two to three seconds after you release the brake pedal". The brakes release automatically once the engine has enough drive, and "If the engine is revved excessively ... the hill start assist feature will be deactivated" — [manual mirror: 2014 Ford Focus](https://www.manualsdir.com/manuals/602018/ford-2014-focus-v1.html?page=170).
- A 2012 Focus manual adds that it activates on slopes "greater than four degrees" and that the hold is extended while you are driving off — [manual mirror: 2012 Focus](https://www.manualsdir.com/manuals/602109/ford-2012-focus-v4.html?page=277) (via search summary).
- The ST supplement says not to hold the car on a hill with the clutch — [manual: 2016 Focus RS/ST](https://www.fordservicecontent.com/Ford_Content/Catalog/owner_information/2016_Focus_RS_ST.pdf) (via search summary). I did not confirm that the ST section repeats the 2–3 s figure.
- On "anti-stall" I found **no Ford document**. The evidence is owner reports only:
  - A Focus "has an anti stall, that's how you can pull away with no gas applied in first gear".
  - A Fiesta logged a 750 rpm idle with the clutch out, rising to about 900 rpm when the clutch is pressed.
  - Others dispute both.
  - Sources: [forum: fordownersclub "what's anti stall"](https://www.fordownersclub.com/forums/topic/69829-whats-anti-stall/); [forum: fiestastforum](https://www.fiestastforum.com/goto/post?id=75911) (via search summary).
- The Focus RS (not the ST) has "Stall Recovery", which restarts the engine after a stall rather than preventing it — [Ford Authority](https://fordauthority.com/2015/10/the-ford-focus-rs-can-restart-automatically-after-stalling-feature-spotlight) (via search summary).

**Mazda MX-5 ND**
- Hill Launch Assist:
  - "The system only operates for about 2 seconds".
  - It does not operate if the parking brake is applied, the car has not fully stopped, or **the clutch pedal is released**.
  - Uphill it works in any gear except R; downhill it works in R.
  - It does not work on gentle slopes, and DSC OFF does not disable it.
  - "The vehicle could still roll depending on how the clutch pedal or the accelerator pedal is operated."
  - Source: [manual: Mazda USA 2023 MX-5, HLA](https://www.mazdausa.com/static/manuals/2023/mx-5/contents/05050300.html).

**Toyota GR86 (ZN8)**
- The owner's manual lists Hill-start Assist Control (HAC) — [manual: Toyota OM](https://assets.sia.toyota.com/publications/en/om-s/OM2372QRG/pdf/OM2372QRG.pdf) (via search summary; I did not confirm which model year this document is).
- The **automatic** gets rev-matching blips in Sport mode. Reviewers of the manual describe heel-toe as easy and say "you don't need rev-matching", which implies the manual has none — [review: JD Power](https://www.jdpower.com/cars/expert-reviews/2022-toyota-gr86-review); [review: Motor Authority](https://www.motorauthority.com/news/1131809_2022-toyota-86-price-specs-review-photos-info) (both via search summary).
- The manual lacks the EyeSight suite — [review: Motor1](https://www.motor1.com/reviews/597481/2022-toyota-gr86-review/) (via search summary).

**Toyota iMT, as a reference for a factory anti-stall (GR Corolla / GR Yaris, not one of the user's cars)**
- iMT "automatically adjust[s] engine rotations when changing gears" — [OEM: Toyota TNGA 6MT](https://global.toyota/en/mobility/tnga/powertrain2018/6mt/).
- A Japanese explainer lists stall prevention at take-off as an iMT function, and says GR models need the iMT button pressed after each start — [car-me.jp](https://car-me.jp/articles/8259) (via search summary).

**Rev hang in general**
- Rev hang is "a result of pairing manual transmissions with electronic throttle bodies". The throttles are "usually programmed to cut fuel and delay throttle closure when the driver lifts". Revs "stay elevated even after the driver has let off the throttle and slowly drop off", and "putting the clutch in abruptly drops the revs, causing a jerking motion". The engineer Fenske attributes it to emissions — [review/news: Motor Authority, S. Edelstein, 19 Jul 2020](https://www.motorauthority.com/news/1128840_modern-manual-transmissions-have-a-problem).
- Car Throttle repeats the emissions explanation and adds a crankcase-pressure claim. Owner workarounds: lift to half throttle and pause briefly before the shift, or feather the clutch more — [Car Throttle](https://www.carthrottle.com/post/rev-hang-explained-and-why-petrolheads-hate-it/) (via search summary; the comment-section workarounds are forum-grade).

### Inferences
- **How each aid feels and why it matters** ([inference] from the sources above):
  - **Hill start assist:** with a ~2 s hold, a hill start becomes a flat-ground start. Release the brake, bring in clutch and throttle within 2 s, no handbrake. Without it (BeamNG today), the driver either needs the handbrake or a fast heel-and-toe-style launch.
  - **Rev-match:** downshifts become clutch-in, lever, clutch-out with no blip and no lurch. Honda's upshift rev-hold also hides a slow clutch on upshifts.
  - **Rev hang:** quick upshifts lurch forward (revs still high when the clutch bites). Drivers learn to pause, or to slip the clutch to absorb it. This is the main "modern manual" feel BeamNG lacks entirely.
  - **Anti-stall idle-up:** pulling away in 1st without throttle, or crawling in traffic, is forgiving. Dumping the clutch still stalls the car.
- **Per-car matrix** (Y = sourced, N = sourced absence or strong review inference, ? = not found; older cars are inference only):

  | Car | HSA | Rev-match | Rev hang | Launch ctrl | Idle stop |
  |---|---|---|---|---|---|
  | Mustang S650 GT 6MT | Y (~2–3 s) | Y (downshift, toggle) | Y (forum) | Y | ? |
  | Civic Type R FL5 | Y | Y (+upshift hold) | ? | ? | ? |
  | Civic Si FE1 | ? (Civic family Y) | Y (toggle; 2→1 from 2025) | Y, reduced | ? | Y |
  | Focus ST Mk3 | likely (Focus 2–3 s) | N | ? | ? | ? |
  | Fiesta ST Mk7 | ? | N | ? | ? | ? |
  | MX-5 ND | Y (~2 s, clutch in) | N | ? | N | ? |
  | GR86 | Y (HAC) | N (manual) | ? | ? | ? |
  | 986 Boxster S, S2000, E30/E36, AE86, K20 swap | N (inference) | N | low (inference) | N | N |

- The K20 swap depends on the engine and ECU. A cable-throttle K20A2/Z1 on a Hondata-type ECU has no e-throttle rev hang, but a drive-by-wire K20Z3 (2006–11 Si) would. This is [inference] and unverified.

### Gaps
- No primary source for S650 rev-matching details (whether there is an upshift hold, and how it is enabled) or for a no-lift shift.
- No source for HSA hold times on the FL5, FE1, GR86 or Fiesta ST.
- No measured rev-hang rates (rpm/s or hang duration) for any of these cars. Forums describe it only qualitatively.
- I found no Honda or Toyota (GR86) document describing a clutch-release idle-up or anti-stall. The Ford anti-stall evidence is forum-only.
- No per-car idle rpm figures were sourced. The only one is the Fiesta forum's 750 rpm, rising to about 900 with the clutch in.
- Dual-mass flywheels: only the FE1 single-mass versus previous-Si dual-mass change is sourced. S650, FL5, 986 and others are unknown.
- Older cars (986, S2000 AP1/AP2, E30/E36, AE86) were not researched against primary sources. Their "none" entries are inferences.
- Clutch-switch behaviours (cruise cancel on clutch press, torque reduction while clutching) were not found in any source for these cars.

## 2. What does BeamNG 0.40 vanilla simulate? (source reading)

### Takeaway
Vanilla has **no** hill-start assist, rev hang, automatic start-stop, engine-side anti-stall idle-up, or clutch-armed launch control for passenger cars.

The engine's idle controller is a weak proportional-only controller with a 15% throttle cap, and throttle closes in about 33 ms. So rpm falls purely by friction and inertia, roughly 3,000+ rpm/s on a Covet.

The "Throttle assistant" does **not** behave like factory rev-matching with an H-shifter and a real clutch pedal. Its blip only fires if the clutch was fully engaged at the instant the new gear is selected, so with the pedal pressed it never blips. Its upshift throttle cut lasts only a frame or two.

Vanilla does have usable pieces:
- A temporary rev limiter (launch control and two-step).
- An idle-rpm override, which the vanilla raised-idle controller already uses.
- Driver input overrides for throttle, brake and clutch.
- Shift lights.

### Cited Findings
**Keyword sweep [src]**
- `grep -rni` over `lua/vehicle` for `hillStart`, `hillHold`, `antiStall`, `revMatch`, `startStop`, `flatShift`, `noLift` and `idleUp`:
  - `revMatch` appears only in the shift logics (manual and DCT).
  - `startStop` appears only as an AI data-log function (`ai.lua` L217).
  - "hill" appears only in the heavy-machinery brake controller.
  - None of the others appear at all.

**Hill hold [src]**
- The only "hill assist" is in `hydraulicPumpBrake.lua`, whose purpose line reads "engine-driven hydraulic braking behavior for heavy machinery". A manually set coefficient (0–1, changed with a key) adds up to 0.8 rear brake whenever throttle input is 0 ([hpb] L17, L43-45, L94-112). It is not a timed hill-start assist and is not on cars.
- **Arcade mode only:** with ignition below 2 and speed below 1 m/s, the smart parking brake is applied ([vc] L521-524). It is released on throttle ([vc] L526-528). Nothing like this exists in realistic mode.
- Brakes reach the wheels as `electrics.values[wd.brakeElectricsName]` (default `brake`) ([whl] L646, L669). The controller writes `electrics.values.brake = M.brake` ([vc] L549), and an override hook exists: `inputValues.brake = electrics.values.brakeOverride or input.brake` ([vc] L460). The same pattern exists for `throttleOverride` (L459) and `clutchOverride` (L461), and vanilla cruise control uses `throttleOverride` ([cc] L54, L67, L100).

**Idle controller, stall and anti-stall [src]**
- Fixed-step (physics-rate) idle control ([ce] L704-719):
  ```lua
  local idleAV = max(device.idleAV, device.idleAVOverwrite)
  local maxIdleThrottle = min(max(device.maxIdleThrottle, device.maxIdleThrottleOverwrite), 1)
  local idleAVError = max(idleAV - engineAV + device.idleAVReadError + device.idleAVStartOffset, 0)
  device.idleThrottleTarget = min(idleAVError * device.idleControllerP, maxIdleThrottle)
  ```
  The defaults are `idleControllerP = 0.01` per rad/s, `maxIdleThrottle = 0.15`, `idleUpdateFrequency = 100` Hz and `idleSmoothingDown/Up = 100` ([ce] L1714-1720). The engine then uses `max(idleThrottle, driverThrottle)` ([ce] L735).
- A full scan of every vehicle zip found `maxIdleThrottle` overridden only by `dumptruck` (1), `wl40` (1) and `autobello` (0.1). `idleControllerP` and the idle smoothing values are overridden by none ([src] scan of [vehzips]). The user's analogue cars (covet, sunburst2, bastion, bx, sbr, vivace, etk) all use the defaults.
- Torque is zeroed below 0.3×idle rpm, "to help stalling" ([ce] L2002-2005).
- The engine is flagged `isStalled` when AV stays below 0.8 × `starterMaxAV` (default 0.7 × idle) for 1 s ([ce] L488-496, L1725).
- In realistic mode a stall only produces a UI message offering "clutch" and "starter" ([vc] L327-345). There is no automatic restart.
- **The clutch assistant's anti-stall is clutch-side, not engine-side.** With `autoClutch` on, "always prevent stalling" forces `clutchRatio = 0` whenever engine AV is below idle ([sl] L458-461). That behaves like an automated clutch, not like a Ford/Honda idle-up.
- **The raised-idle precedent:** `hydraulicsCombustionEngineControl.lua` raises idle by writing `controlledEngine.idleAVOverwrite = raisedIdleAV` and `controlledEngine.maxIdleThrottleOverwrite = 1`, and clears both to 0 afterwards ([hce] L37-43). It disables its auto-raise above 2 m/s ([hce] L33-35).

**Throttle response and rev drop (rev hang) [src]**
- Final engine throttle: `throttle = device.throttleSmoother:getUncapped(throttle, dt)` ([ce] L740), with `throttleSmoother = newTemporalSmoothing(30, 15)` ([ce] L1751).
- `newTemporalSmoothing(inRate, outRate)` uses `inRate` when moving toward 0 and `outRate` when moving away ([filt] L5-28). So the throttle **closes at 30/s (33 ms full to shut)** and opens at 15/s (67 ms).
- Engine deceleration with the clutch open is `(friction + dynamicFriction·ω + engineBrakeTorque·(1−load)) / inertia` ([ce] L776-792). `engineBrakeTorque` defaults to 2×friction ([ce] L1864).
- Flywheel and clutch `additionalEngineInertia` is added to the engine's inertia ([ce] L936).
- Covet base engine: `inertia 0.07`, `friction 10`, `dynamicFriction 0.022`, `engineBrakeTorque 33`, `idleRPM 800` (covet.zip `covet_engine.jbeam` "mainEngine"). The stock flywheel adds +0.08 (round 1).
- No code path delays throttle closure or holds rpm after a lift. That is, there is no rev hang.

**The Throttle assistant (`autoThrottle`) with an H-shifter [src]**
- **Upshift cut.** While shifting, `M.throttle = (abs(gearbox.gearIndex) <= 1 and abs(newDesiredGearIndex) <= 1) and input or 0` ([sl] L489-491).
- **Downshift blip.** In the `"shift"` state:
  ```lua
  if M.gearboxHandling.autoThrottle and targetAV > engine.outputAV1 and not clutchHandling.didRevMatch
     and clutchHandling.preShiftClutchRatio >= 1 and isEngineRunning and clutchHandling.revMatchThrottle > 0 then
    M.throttle = clutchHandling.revMatchThrottle
    canShift = engine.outputAV1 >= targetAV or targetAV > engine.maxAV
  ```
  ([sl] L542-546). `revMatchThrottle` defaults to 0.5 and is set per engine: covet 0.2/0.35, bx 0.15, sbr 0.2–0.3 ([sl] L672; [src] jbeam scan).
- `preShiftClutchRatio` is captured inside `shiftToGearIndex` at the moment the H-shifter reports the new gear ([sl] L185-209, L204). The H-pattern action calls `shiftToGearIndex(n)` on press and `shiftToGearIndex(0)` on release (round 1, [act] L16-25).

**Launch control [src]**
- `twoStepLaunch.lua` ("Holds a configurable launch RPM") arms when wheelspeed ≤ 0.5 m/s, **throttle ≥ 0.8 and brake ≥ 0.8** (wheel and pedal input; the keyboard thresholds are 2 m/s and 0.2) ([tsl] L60-67). When armed it calls `engine:setTempRevLimiter(tempRevLimiterAV)` and disarms when brake or throttle reaches 0 ([tsl] L69-75).
- It is fitted on these parts: covet `covet_engine`/`covet_engine_2.0`, sunburst2 `sunburst2_dse`, bx i4 engines, sbr `sbr_dse` and vivace `vivace_dse`. I found none on bastion ([src] jbeam scan).
- The engine API exposes `setTempRevLimiter`, `resetTempRevLimiter` and `cutIgnition(time)` ([ce] L641-652, L1015-1017, L1826-1829). Only the sequential, DCT and automatic logics use `cutIgnition` ([seq] L319, L400).

**Other aids [src]**
- **Shift indicator.** `shiftLights.lua` sets `electrics.values.shouldShift` once rpm passes the configured max and flashes the LEDs. It also flashes when the engine is stalled ([shl] L38-41). It is fitted on shift-light or race-interior parts of covet, sunburst2, bastion, bx, sbr, vivace and etkc ([src] scan).
- **Cruise control and the clutch.** Braking disables cruise. Pressing the clutch or throttle only suspends it, passing the driver's throttle through ([cc] L45-55).
- **ESC/TCS.** `esc.lua` ("Helps prevent skids and wheelspin through stability and traction control") and the `drivingDynamics` CMU supervisors exist. Of the cars scanned, sunburst2 has ESC parts. I did not analyse them further; they are not manual-specific.
- **Post-crash braking** (`postCrashBrake.lua`, "stops and holds the vehicle after a detected crash") is fitted on bastion, sbr, vivace and ETK DSE parts ([src] scan).
- **Frame order:** `input.updateGFX` → `electrics.updateGFX` → `controller.updateGFX` → `electrics.updateGFXSecondStep` → extensions `updateGFX` → `powertrain.updateGFX` ([main] L95-101). An auto-extension therefore runs after the controller has written electrics, so it can post-process them that frame.
- The manual gearbox device reports `inputAV = outputAV1 * gearRatio * lockCoef` when in gear ([mg] L48). That is the engine speed the clutch is about to demand.

### Inferences
- **[derived] The idle controller is weak.** It reaches its 15% cap only when rpm falls 15 rad/s (about 143 rpm) below idle. As the clutch drags rpm down, the engine adds at most 15% throttle, then lugs down to the 0.3×idle torque cut. A real Ford/Toyota-style idle-up (+100–150 rpm and more authority while the clutch engages) is absent. Stalling in vanilla therefore comes a little "early" compared with an anti-stall car, and about right for a car without one.
- **[derived] Rev drop with the clutch in (Covet, stock flywheel, total inertia 0.15 kg·m²):**
  - At 6,000 rpm the drag torque is about 10 + 0.022·628 + 33 ≈ 57 N·m. That gives about 379 rad/s², or about 3,600 rpm/s.
  - At 3,000 rpm it is about 50 N·m, or about 3,200 rpm/s.
  - So a 1→2 upshift's ~2,500 rpm drop completes in roughly 0.7–0.8 s with no hang. This is a crisp, cable-throttle-era feel.
  - It is a single-car estimate. Other engines differ by their inertia and friction.
- **[derived] The Throttle assistant is almost inert with an H-shifter and a pedal clutch.**
  - **Downshift.** If the driver has the clutch pressed when the lever reaches the new gate (any normal shift), `M.clutchRatio < 1`, so `preShiftClutchRatio < 1` and the blip condition at [sl] L542 is false. **No blip.**
  - With the clutch assistant on, the assistant has already pulled `clutchRatio` to 0 during the neutral phase, so again no blip.
  - The blip can only fire on a clutchless lever move, or after sitting in neutral for more than 2 s once the state machine has returned to "in gear" ([sl] L534-536). It is really designed for sequential up/down buttons ([sl] L136, L169, L397).
  - **Upshift cut.** The throttle is forced to 0 only on the frame the gear is left and the frame or two around the new selection. In between, while the gearbox is in neutral with no pending gear, the driver's throttle passes through. It is also forced to 0 while a shift grinds (state `gearGrind`).
  - **Consequence:** keeping the Throttle assistant on does **not** give factory rev-matching on this rig, and turning it off costs almost nothing. A mod is needed for rev-match, and none needs to "split" the assistant.
  - This is untested in-game. The check is to watch `electrics.values.throttle` in the vehicle console during a clutch-in downshift with `autoThrottle` on.
- **[derived] Vanilla launch control is unusable as a manual-car launch control.** It needs brake ≥ 0.8 **and** throttle ≥ 0.8 with the car stationary, which means three feet with the clutch down. Real manual launch control (S650) arms with the clutch pedal pressed. The temporary-rev-limiter API makes a clutch-armed version trivial.
- **[inference] Engine-side hooks exist for every missing aid.** The idle-target pair `idleAVOverwrite` / `maxIdleThrottleOverwrite` is a closed-loop "hold at least this rpm" input. It is read at 100 Hz in the physics step, and vanilla already uses it ([hce] L37-43). Rev-match, rev hang, Honda's upshift hold and anti-stall can all be built as different rpm-target policies on that one hook. That is better than writing `electrics.values.throttle` at graphics rate.

### Gaps
- Nothing was executed in-game. The "no blip with the pedal pressed" conclusion is from code reading of [sl] L185-209 and L485-576 only.
- I did not trace whether `electrics.values.brake`, written by an extension after the controller, is seen by the physics substeps of the same frame or the next. Either way, the one-frame difference (16–33 ms) is harmless. Using `brakeOverride` gives a guaranteed one-frame-late path.
- Engine friction and inertia for bastion (S650-like) and sbr (986-like) were not extracted. Their engines live in other files, possibly `common.zip`. The rev-drop estimate covers the Covet only.
- I did not analyse `esc.lua` or the drivingDynamics traction control in depth, nor whether any of the user's analogue cars fit them by default.
- There is no dual-mass flywheel model. The only torsional compliance between engine and gearbox is the clutch's lock spring and damper (round 1, [fc] L86-104). I did not check whether `torsionReactor.lua` could serve as a DMF.

## 3. Existing community mods for the missing aids

### Takeaway
For hill hold and start-stop there is a current, manual-aware mod (RicoX "Driver Assist: Start-Stop & Hold", July 2026). It is an auto-hold rather than a timed 2-second hill-start assist. I found nothing for H-pattern rev-matching, rev hang, engine-side anti-stall or clutch-armed launch control. The transmission mods that do blip are for automatics or sequentials, or exclude H-shifters.

### Cited Findings
- **Driver Assist: Start-Stop & Hold** (RicoX):
  - Version 0.3.1 Beta, hotfix dated 21 Jul 2026.
  - AutoHold: stop, press the brake firmly, and the brakes are held. It releases on accelerator, or on clutch when AutoHold is on.
  - Start & Stop: works when oil is above 45 °C, with an adjustable delay in the in-game UI.
  - Manual-aware: the engine will not stop with the clutch pressed, it works mainly in neutral, and pressing the clutch restarts the engine instantly.
  - Steering or reverse triggers a "maneuver mode" until the car exceeds 6 km/h.
  - No config files are needed. The page does not state the game version or the install mechanism.
  - Source: [mod: BeamNG resource 36537](https://www.beamng.com/resources/driver-assist-start-stop-hold.36537/).
- A Pessima L15CA engine-swap mod includes a "Honda-style ABH [auto brake hold] ... based on what Honda did on the 11th gen Civic Si" — [mod: resource 35575](https://beamng.com/resources/auto-brake-hold-for-new-pessima-l15ca-engine-swap.35575) (via search summary). It is tied to that one swap.
- **Updated Shiftlogic Automatic Transmissions 4.37**: hill hold via the brake when rolling back, "coasting" throttle on upshifts, and rev-match blips on downshifts. It is for automatics. Its H mode reportedly works only with the mod's own 8AT — [forum/mod thread](https://beamng.com/threads/updated-shiftlogic-automatic-transmissions.77431) (via search summary).
- **Proper Manual Transmission Shift Logic 1.08** does not support H-shifters (round 1) — [mod: resource 26620](https://www.beamng.com/resources/26620/).
- A forum thread discusses automatic throttle blips for racing **sequential** boxes. It is discussion, not a mod — [forum](https://beamng.com/posts/1482371) (via search summary).
- I found no anti-stall, rev-hang or H-pattern rev-match mod in searches of the BeamNG repository or forum (search-engine coverage only).

### Inferences
- For hill-start behaviour on the user's rig, RicoX's AutoHold is a usable stopgap. It does differ from the real feature:
  - The real cars hold about 2–3 s **only on a slope**, need no extra brake press, and need the clutch in (Mazda).
  - AutoHold holds indefinitely on any surface after a firm press.
  - It also adds start-stop, which only the Civic Si FE1 among the user's cars is confirmed to have.
- Installing RicoX's mod alongside a custom extension that also writes brake values could conflict. Use one or the other for brake hold.

### Gaps
- I did not read the RicoX mod's code or confirm that it works with the H-shifter on 0.40.6.
- Repository search through a web search engine is incomplete. A manual browse of the "Scripts" category could still find something.

## 4. How to implement the missing aids as a small vehicle-Lua extension

### Takeaway
One auto-extension (`lua/vehicle/extensions/auto/my_factoryAids.lua`) with a per-car JSON can add all the missing aids. It needs two output hooks:
- **(1) A brake floor** (`brakeOverride`, or writing `electrics.values.brake`) for hill-start assist.
- **(2) An engine rpm floor** (`engine.idleAVOverwrite` plus `engine.maxIdleThrottleOverwrite`) for rev-match, the Honda upshift hold, rev hang and anti-stall.

Launch control uses `engine:setTempRevLimiter` armed by the clutch. Each aid is a small state machine reading `input.clutch/brake/throttle`, `electrics.values.clutchRatio/wheelspeed`, the gearbox's `gearIndex`/`gearRatio`/`outputAV1` and `obj:getDirectionVector()` for slope.

### Cited Findings
- **Hooks and where they are read:**
  - `idleAVOverwrite` and `maxIdleThrottleOverwrite` are read in the 100 Hz fixed step ([ce] L712-715). Vanilla uses them for raised idle ([hce] L37-43).
  - The `idleControllerP` gain is a plain device field ([ce] L1719).
  - Including the idle throttle in `requestedThrottle` when the override is set ([ce] L733) also spools turbos during a blip.
  - `brakeOverride`, `throttleOverride` and `clutchOverride` are read at [vc] L459-461.
  - Wheels read `electrics.values.brake` ([whl] L646, L669).
  - `engine:setTempRevLimiter(av)` and `resetTempRevLimiter()` are at [ce] L641-652; vanilla's two-step and ESC use them ([tsl] L71, [esc] L543).
  - Gearbox `inputAV = outputAV1*gearRatio*lockCoef` ([mg] L48) gives the rev-match target.
  - `obj:getDirectionVector()` is used in vehicle Lua ([src] `recovery.lua` L69, `scriptai.lua` L379).
  - Auto-extensions load for every vehicle and run after the controller ([main] L95-101, round-1 [main] L326-327).
- **Real-car parameters to copy:**

  | Parameter | Value | Source |
  |---|---|---|
  | HSA hold | ~2 s; needs clutch in; fully stopped; not on gentle slopes | Mazda [manual] |
  | HSA hold (Ford) | 2–3 s; >4° slope; extended while driving off; cancelled by excessive revs | Ford [manual] |
  | Honda rev-match | downshift blip; also holds revs on slow 3rd/4th/5th upshifts; mode-dependent aggressiveness; switchable | Honda [OEM] |
  | Ford idle-up | ~750 → ~900 rpm on clutch press | Fiesta [forum] |

### Inferences
This is an **untested sketch** written from the source. Units: AV is in rad/s, and rpm × 0.10472 = rad/s. Load per-car `cfg` from a JSON file the same way as the round-1 clutch mod.

```lua
-- lua/vehicle/extensions/auto/my_factoryAids.lua   (UNTESTED SKETCH)
local M = {}
local RPM = 0.10472
local cfg = {
  hsa = true,  hsaTime = 2.0, hsaMinSlope = 0.07, hsaMaxRPM = 4500, -- 0.07 ~ sin(4 deg) (Ford); 2 s (Mazda)
  revMatch = false, rmOvershoot = 1.03, rmTimeout = 0.8, rmP = 0.03, -- FL5 / FE1 / S650
  upshiftHold = false,                                              -- FL5 only (Honda 3rd/4th/5th)
  revHang = false, hangRPMps = 1500, hangTime = 0.8,                -- placeholders, no measured data
  antiStall = false, asBoostRPM = 150, asAuthority = 0.3,           -- Ford-forum ~+150 rpm
  launchRPM = 0,                                                    -- e.g. 4000 for S650; 0 = off
}
local engine, gearbox, origP
local hsa = {armed = false, t = 0, level = 0, out = 1}
local rm  = {active = false, t = 0, lastGear = 0, up = false}
local hang = {t = 0, av = 0, lastThr = 0}
local launchArmed = false

local function onExtensionLoaded()
  engine  = powertrain.getDevice("mainEngine")
  gearbox = powertrain.getDevice("gearbox")
  local clutch = powertrain.getDevice("clutch")
  if not (engine and engine.idleAVOverwrite and gearbox and gearbox.type == "manualGearbox"
          and clutch and clutch.type == "frictionClutch") then M.updateGFX = nop return end
  origP = engine.idleControllerP
  -- merge per-car cfg from my_factoryAids/cars.json here (see round-1 sketch)
end

local function updateGFX(dt)
  local ev = electrics.values
  if ev.gearboxMode ~= "realistic" then return end
  local gear, clutchIn = gearbox.gearIndex, (input.clutch or 0)
  local thr, brk, speed = input.throttle or 0, input.brake or 0, ev.wheelspeed or 0
  local targetAV, authority, p = 0, 0, origP

  -- 1) Hill-start assist: arm when stopped on a slope, in gear, clutch down, brake on
  if cfg.hsa then
    local z = obj:getDirectionVector().z                   -- sin(pitch); verify sign in game
    local onHill = (gear > 0 and z > cfg.hsaMinSlope) or (gear < 0 and z < -cfg.hsaMinSlope)
    if speed < 0.05 and brk > 0.2 and clutchIn > 0.5 and onHill then
      hsa.armed, hsa.t, hsa.level, hsa.out = true, 0, math.max(brk, 0.4), 1
    elseif hsa.armed and brk < 0.05 then
      hsa.t = hsa.t + dt
      if ev.clutchRatio > 0.2 and thr > 0.05 then hsa.out = math.max(hsa.out - dt / 0.3, 0) end -- "enough drive": ramp out
      if hsa.t > cfg.hsaTime or hsa.out <= 0 or speed > 1 or engine.outputAV1 > cfg.hsaMaxRPM * RPM then
        hsa.armed = false; ev.brakeOverride = nil
      else
        ev.brakeOverride = math.max(brk, hsa.level * hsa.out)    -- read by controller next frame ([vc] L460)
      end
    elseif not hsa.armed then ev.brakeOverride = nil end
  end

  -- 2) Rev-match (downshift) and Honda upshift hold: trigger on a gear change made with the clutch down
  if gear ~= 0 then
    if gear > 0 and rm.lastGear > 0 and gear ~= rm.lastGear and clutchIn > 0.5 then
      local down = gear < rm.lastGear
      if (down and cfg.revMatch) or ((not down) and cfg.upshiftHold) then rm.active, rm.t, rm.up = true, 0, not down end
    end
    rm.lastGear = gear
  end
  if rm.active then
    rm.t = rm.t + dt
    local syncAV = gearbox.outputAV1 * gearbox.gearRatio                -- = gearbox.inputAV in gear ([mg] L48)
    targetAV = math.max(targetAV, syncAV * (rm.up and 1 or cfg.rmOvershoot))
    authority, p = 1, cfg.rmP
    if ev.clutchRatio > 0.8 or rm.t > cfg.rmTimeout or thr > 0.3 then rm.active = false end
  end

  -- 3) Rev hang: after a lift from >30% throttle, floor rpm on a decaying ramp while declutched
  if cfg.revHang then
    if hang.lastThr > 0.3 and thr < 0.05 and engine.outputAV1 > engine.idleAV * 2 then
      hang.t, hang.av = cfg.hangTime, engine.outputAV1
    end
    hang.lastThr = thr
    if hang.t > 0 then
      hang.t = hang.t - dt
      hang.av = hang.av - cfg.hangRPMps * RPM * dt
      if ev.clutchRatio < 0.3 or gear == 0 then targetAV = math.max(targetAV, hang.av); authority = math.max(authority, 0.25) end
    end
  end

  -- 4) Anti-stall idle-up while the clutch is engaging at low speed with no throttle
  if cfg.antiStall and gear ~= 0 and ev.clutchRatio > 0.02 and ev.clutchRatio < 0.95 and thr < 0.05 and speed < 3 then
    targetAV = math.max(targetAV, engine.idleAV + cfg.asBoostRPM * RPM)
    authority = math.max(authority, cfg.asAuthority)
  end

  engine.idleAVOverwrite, engine.maxIdleThrottleOverwrite, engine.idleControllerP = targetAV, authority, p

  -- 5) Clutch-armed launch control (S650-style)
  if cfg.launchRPM > 0 then
    if speed < 0.5 and clutchIn > 0.9 and thr > 0.8 then engine:setTempRevLimiter(cfg.launchRPM * RPM); launchArmed = true
    elseif launchArmed and (clutchIn < 0.3 or speed > 5) then engine:resetTempRevLimiter(); launchArmed = false end
  end
end

M.onExtensionLoaded = onExtensionLoaded
M.updateGFX = updateGFX
M.onReset = function()
  if engine then engine.idleAVOverwrite, engine.maxIdleThrottleOverwrite, engine.idleControllerP = 0, 0, origP end
  hsa.armed, rm.active, hang.t, launchArmed = false, false, 0, false
  electrics.values.brakeOverride = nil
end
return M
```

- **Design notes** ([inference]):
  - **Why idle overrides rather than writing throttle.**
    - The idle controller runs at physics rate (100 Hz) and is closed-loop on engine AV.
    - It only ever adds torque when the engine is below target, so a rev-hang ramp slower than the natural ~3,000 rpm/s decay matters, and a faster one does nothing.
    - It goes through the engine's own throttle smoother (15/s opening), so blips have a believable rise time.
    - With P = 0.01, steady-state error is large: 100 rad/s of error is needed for full throttle. So the rev-match raises P to about 0.03 temporarily and restores it.
    - Vanilla's own raised-idle controller ([hce]) writes the same fields. None of the user's analogue cars carry it, so there is no conflict.
  - **The rev-match timing difference.** Honda detects the downshift from the neutral-position and clutch-stroke sensors before the gear engages. BeamNG only learns the target gear when the HGP button closes, and by then the gear is already engaged with the clutch open. Blipping after engagement but before clutch release is still physically right: the engine is decoupled until the pedal comes up. The only difference is that the blip starts about 100–200 ms later than a real system. A predictive variant could pre-blip toward "current gear − 1" while the lever is in neutral with the clutch down.
  - **The "Honda 2→1 not rev-matched before 2025" detail** can be reproduced with a per-car `minGear = 2` option.
  - **Rev-hang numbers are placeholders.** No source gave real rates. Start with `hangRPMps` 1,000–1,500 and `hangTime` 0.6–1.0 s and tune against an onboard video of the real car (for example an S650 or FE1 upshift video, rpm versus time).
  - **Keep anti-stall authority small** (0.2–0.35), so that dumping the clutch still stalls, as in the real cars ([forum] Ford owners say it "won't stop you stalling" if you are careless). The clutch assistant must stay **off**, otherwise its clutch-side anti-stall ([sl] L458-461) masks everything.
  - **HSA slope sign.** Check `obj:getDirectionVector().z` on a known uphill in the vehicle console. If the car's forward vector points the other way, flip the sign.
  - **The brake-override caveat.** `brakeOverride` **replaces** the pedal, so the sketch passes `max(pedal, hold)`, the same approach as vanilla cruise control with throttle ([cc] L54). The override must be cleared (`nil`) whenever HSA is not holding.
  - **Other small additions:**
    - **Cruise cancel on clutch:** call `extensions.cruiseControl.setEnabled(false)` when `input.clutch > 0.5`, if the user wants Ford/Honda-style behaviour, which is unsourced (see Gaps).
    - **A shift-light/GSI threshold** can be retuned per car through the shiftLights jbeam part or via the user's `moza_revlights.py` reading OutGauge rpm (round 1).
    - **No-lift shift:** while throttle > 0.9 and the clutch goes down above 3,000 rpm, call `engine:setTempRevLimiter(engine.outputAV1)` until the clutch comes back up. This holds revs at the shift point. It is low priority because it is unconfirmed on the S650.
  - **Packaging, reload and validation** follow round 1: develop in `mods/unpacked/<name>/` and use Ctrl+R. Watch `electrics.values.throttle`, `engine.idleThrottle` and `brakeOverride` in the vehicle Lua console.

### Gaps
- None of this has been run. The specific risks:
  - Whether `idleAVReadError`/`idleAVStartOffset` noise ([ce] L620-621) makes the rev-match target jittery.
  - Whether writing `idleControllerP` at graphics rate interacts badly with the 100 Hz fixed step.
  - Whether `brakeOverride` affects ABS or brake-light electrics as expected.
- The `gearbox.gearRatio` field is the current gear's ratio ([mg] L48). Its sign in reverse was not checked.
- No source tells how fast real rev-matching reaches its target or how much it overshoots. `rmOvershoot` 1.03 is a guess.

## 5. Synthesis: behaviour vs. the user's cars vs. BeamNG vanilla vs. fix

### Takeaway
To make BeamNG feel like the user's S650 (and the FL5/FE1/Focus ST), the biggest gaps are:
- Hill-start assist (present on nearly every modern car in the list, absent in vanilla).
- Factory downshift rev-matching. Vanilla's Throttle assistant does not provide it with an H-shifter and a pedal clutch.
- Rev hang. Vanilla throttle snaps shut in 33 ms.

All three fit in one small auto-extension. A clutch-armed launch control and a gentle anti-stall idle-up are second-tier. Start-stop, cruise-clutch cancel, no-lift shift and DMF are cosmetic or unconfirmed.

### Cited Findings
- Every row below cites sections 1–4. The car columns use section 1's sources, the BeamNG column section 2's [src], and the fix column sections 3–4.

### Inferences
| Behaviour | User's cars with it | BeamNG vanilla? | Fix | Priority |
|---|---|---|---|---|
| Hill-start assist (~2–3 s hold) | S650, FL5, FE1 (Civic family), Focus ST (Focus manual), ND, GR86; not the older cars | No (only a heavy-machinery rear-brake bias; arcade-only parking brake) | New mod (`brakeOverride` hold) or RicoX AutoHold as a stopgap | High |
| Downshift rev-match | S650 (switchable), FL5, FE1 (switchable; 2→1 from 2025); not GR86, ND, ST, older cars | Effectively no: Throttle assistant never blips with the pedal pressed | New mod (idle-target blip to gearbox inputAV); keep Throttle assistant off | High (S650/FL5/FE1) |
| Honda upshift rev-hold | FL5 (3rd/4th/5th) | No | Same mod, `upshiftHold` flag | Low–medium |
| Rev hang (slow throttle close) | S650, FE1 (reduced), other DBW cars likely; not cable-throttle cars | No (throttle closes in 33 ms; ~3,000+ rpm/s fall on Covet) | New mod (decaying idle-target floor while declutched); tune from video | Medium–high |
| Anti-stall / idle-up on clutch | Ford (forum only); Toyota iMT (not owned); Honda unknown | No (P-only idle, 15% cap; clutch-side anti-stall only with autoClutch) | New mod (+~150 rpm, authority 0.2–0.35); keep clutch assistant off | Medium |
| Launch control | S650 (manual only) | Partial: two-step needs brake+throttle, unusable with H-pattern clutch; not on bastion | New mod: clutch-armed `setTempRevLimiter` | Low–medium |
| No-lift / flat shift | S650 unconfirmed (forum conflict) | No (ignition cut only in sequential/DCT/auto) | Optional mod: temp rev limiter at clutch-in under full throttle | Low |
| Upshift indicator / shift light | S650 (4,000–7,200 rpm adjustable), FL5 (likely); GSI on others unverified | Yes on shift-light/race parts (`shouldShift`, LEDs) | Setting/part choice, or R5 rev LEDs via OutGauge (round 1) | Low |
| Auto start-stop with manual | FE1 (idle stop); others unverified | No | Existing mod (RicoX Start-Stop & Hold) | Low |
| Cruise cancel on clutch | Common in real cars (unsourced here) | Clutch only suspends; brake cancels | One-line mod hook | Low |
| Torque cut / engine-braking control on downshift | Not found for these cars | No (manual) | Not needed | Low |
| Dual-mass flywheel smoothing | Previous-gen Si had DMF; FE1 single-mass; others unverified | No DMF model (clutch spring is the only compliance) | None practical; flywheel inertia part choice | Low |
| Idle speed | Fiesta ~750 rpm (forum); others not sourced | Per-engine `idleRPM` (covet 800; bx 650–750; sbr 950–1050; sunburst2 800–1150) | Jbeam engine part, if a match is wanted | Low |
| Stall recovery (auto restart) | Focus RS only (not owned) | No (message prompting clutch + starter) | Not needed | Low |

### Gaps
- The priority ratings are my judgement of feel impact for an S650-centric driver, not sourced.
- The S650 rows are the least primary-sourced (forums plus review summaries). Checking the S650 owner's manual (HSA p. 194, rev-matching, launch control) would firm them up.
