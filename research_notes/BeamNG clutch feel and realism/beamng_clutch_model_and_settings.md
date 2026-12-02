# BeamNG.drive 0.40.6 clutch, H-shifter and controls realism (MOZA R5 + HGP + pedals)

Scope and conventions. Game build read: 0.40.6.0.312033 (from `lastVersion` in the user settings file, [uset]). "GAME" = the Steam install under CrossOver, "USER" = `AppData/Local/BeamNG/BeamNG.drive/current`. Everything marked **[src]** was read directly in the local Lua/JSON/Vue source with the file and line numbers given; **[doc]** = official BeamNG documentation or blog; **[forum]** = community or staff forum posts (claims, not verified); **[derived]** = my arithmetic on the verified source formulas. Nothing in GAME or USER was modified; scratch work is in the session scratchpad only.

## 1. How frictionClutch maps pedal input to clutch torque capacity

### Takeaway
There is no pedal "curve" parameter in the clutch device. The pedal maps linearly to a `clutchRatio` (1 = engaged), and that ratio scales the travel of a torsional spring whose torque is quadratic in travel. So in the normal regime the static torque capacity is about `lockTorque × clutchRatio²`, plus a slip-speed damping term that is linear in `clutchRatio`. With a linear pedal, the car starts to creep at about 80% pedal depression and locks up under light load at about 55%. That matches the "bites near the floor, top of the travel does nothing" complaint. `clutchFreePlay` is driveline lash in radians, not pedal free play.

### Cited Findings
- **[src] Signal path, pedal to clutch.**
  - The vehicle controller reads the pedal as `inputValues.clutch = electrics.values.clutchOverride or min(max(input.clutch or 0, 0), 1)` ([vc] L461).
  - In "realistic" mode with the clutch assistant off, the shift logic sets `M.clutchRatio = 1 - M.inputValues.clutch` ([sl] L479, repeated at L509, L528, L548, L571 and L589 during shifts). That is a purely linear mapping.
  - The controller publishes `electrics.values.clutch = 1 - M.clutchRatio` and `electrics.values.clutchRatio = M.clutchRatio` ([vc] L550-551).
  - The clutch device reads it each physics step with `local clutchRatio = electrics.values[device.electricsClutchRatioName] or 1` ([fc] L84). The electric's name can be changed per vehicle with the jbeam key `electricsClutchRatioName`, default `"clutchRatio"` ([fc] L265).
- **[src] Torque law** ([fc] L86-104):
  ```lua
  local avDiff = device.inputAV - device.outputAV1
  local clutchFreePlay = device.clutchFreePlay * device.damageClutchFreePlayCoef * device.wearClutchFreePlayCoef
  local clutchAngle = clamp(device.clutchAngle + avDiff * dt * device.clutchStiffness, -maxClutchAngle * clutchRatio - clutchFreePlay, maxClutchAngle * clutchRatio + clutchFreePlay)
  clutchAngle = device.clutchAngleSmoother:get(clutchAngle)
  local absFreeClutchAngle = max(abs(clutchAngle) - clutchFreePlay, 0)
  local lockTorque = device.lockTorque * device.thermalEfficiency * device.damageLockTorqueCoef * device.wearLockTorqueCoef
  lockDampAV = device.lockDampAVSmoother:get(lockDampAV)
  --squared to linear clutch
  local torqueDiff = (clamp(min(1, absFreeClutchAngle) * absFreeClutchAngle * sign(clutchAngle) * device.lockSpring + lockDampAV * device.lockDamp * clutchRatio, -lockTorque, lockTorque))
  ```
  A commented-out "linear clutch" variant sits at L101-102.
- **[src] Spring and damper constants** ([fc] L189-194):
  - `cumulativeInertia = min(outputInertia, parent.inertia * 0.5)`.
  - `lockSpring = lockSpringBase or (powertrain.stabilityCoef^2 * cumulativeInertia * lockSpringCoef)`.
  - `lockDamp = lockDampRatio * sqrt(lockSpring * cumulativeInertia)`.
  - `maxClutchAngle = sqrt(lockTorque/lockSpring) + max(lockTorque/lockSpring - 1, 0)`.
  - `powertrain.stabilityCoef = 250` ([pt] L10).
- **[src] Defaults** ([fc] L266-296):

  | Key | Default |
  |---|---|
  | lockDampRatio | 0.15 ("1 is critically damped") |
  | lockDampSmoothing | 0 |
  | clutchAngleSmoothing | 0 |
  | clutchStiffness | 1 |
  | clutchFreePlay | 0.125 |
  | lockSpringCoef | 1 |
  | lockTorque | nil (computed) |
  | lockSpring | nil (computed) |
  | thermalsEnabled | true |
  | coolingCoef | 1 |
  | maxClutchTemp | 500 °C |
  | warningTemp | 200 °C |
  | maxSafeClutchTemp | 300 °C |
  | clutchOverheatRange | 100 |
  | clutchMass | 10 kg |
  | clutchSpecificHeat | 490 |

  If lockTorque is not set, it is computed at validation as `torqueData.maxTorque * 1.25 + maxRPM * inertia * pi/30` ([fc] L174).
- **[src] Thermals** ([fc] L19-60):
  - Heat into the clutch is slip power (`frictionLossPerUpdate += torqueDiff*avDiff*dt`, L111).
  - Cooling to the bell housing is `(T - Tenv) * 30 * coolingCoef * dt`.
  - `thermalEfficiency` falls linearly from 1 at 300 °C to 0.5 at 400 °C, and is fixed at 0.25 once permanently damaged.
  - Permanent damage happens at 500 °C. The game shows the messages "High clutch temperature...", "Clutch overheating..." and "Clutch permanently damaged!", and emits smoke particles while overheating.
- **[src] Wear and damage** ([fc] L123-146):
  - Odometer wear scales `lockTorque` from ×1 to ×0.7 and `clutchFreePlay` from ×1 to ×10, linearly between odometer 30,000,000 and 500,000,000 (the `linearScale` units are the part-condition odometer).
  - Integrity 0 means free play ×20 and lock torque ×0.5.
  - Deform-group damage adds free play and lowers lock torque, with a floor of 0.2.
- **[src] The clutch damper is also wired to shifting.** `setLock()` zeroes the thermal input ([fc] L119-121).
- **[src] Update rate.** `electrics.values.clutchRatio` is written in the graphics-rate `updateGFX` chain: input, then electrics, then controller ([main] L95-98). `frictionClutch.updateTorque` runs at the physics rate and reads whatever value the last frame left.
- **[src] Scanned vanilla clutch parts never set lockTorque, lockSpring or lockDampRatio.**
  - They set only `clutchMass`, `additionalEngineInertia` and occasionally `clutchFreePlay` / `lockSpringCoef` (see section 5 for values).
  - Example: covet flywheel `{"clutchMass":4, "additionalEngineInertia":0.08}` (covet.zip `covet_transaxle.jbeam` L832-836).
  - Example: covet race 6M `"clutch": {"clutchFreePlay":0.2}` (L603-605).
- **[doc]** The official shift-logic page documents only `clutchLaunchStartRPM` (2000), `clutchLaunchTargetRPM` (3000), `clutchInRate` (15), `clutchOutRate` (10) and `revMatchThrottle` (0.5). It does not document frictionClutch or synchronizer keys — [BeamNG docs: Shift Logic - Manual Gearbox](https://documentation.beamng.com/modding/vehicle/vehicle_system/controller/main/vehiclecontroller/shiftlogic-manualgearbox/). The local source disagrees on the rates: `clutchInRate`/`clutchOutRate` default to **25**/**25** ([sl] L669-670). The docs are stale.
- **[forum, staff]** A BeamNG team member (iskren_rusimov, 16 Dec 2025) wrote: "The bite point of our cars often happens to be at a high clutch percentage input". He said clutch response depends on engine torque and gear ratios and recommended disabling assists. He added: "We do not officially recommend specific settings", and that he personally uses some deadzone on each side with linearity 1. The user's follow-up (24 Dec 2025) said linearity and deadzone changes "does not create a wider modulation band", and staff had not answered that — [forum.beamng.tech thread](https://forum.beamng.tech/t/low-speed-clutch-modulation-at-idle-feels-too-abrupt-hard-to-hold-stable-walking-speed-without-throttle/436).
- **[forum]** "most clutches in this game seem to bite around 90% and finish engaging around 60% or so" (SebastianJDM, Jan 2019) — [Quest for more realistic clutch](https://www.beamng.com/threads/quest-for-more-realistic-clutch.60227/). Also: "the clutch axis is pretty linear" (Sithhy, Sep 2019) — [bite points thread](https://www.beamng.com/posts/1069164/).

### Inferences
- **[derived] Capacity versus pedal.**
  - When `lockTorque/lockSpring ≤ 1`, the clamped travel is `maxClutchAngle·r = sqrt(T/k)·r`, so the spring term saturates at `k·(sqrt(T/k)·r)² = T_lock·r²`.
  - Rough inertia numbers suggest this is the normal regime for road cars: `cumulativeInertia ≤ 0.5·I_engine` and `k = 62,500·I_cum`. The ratio could exceed 1 for low `lockSpringCoef` (0.25–0.3 sequential parts) in low gears. Then capacity is r² only up to `maxClutchAngle·r = 1` and linear above that.
  - The `±lockTorque` clamp is **not** scaled by r. The damper adds `lockDamp·Δω·r` during slip, so at high slip speed the effective bite comes a little earlier (higher pedal) than the spring term alone suggests. I did not compute exact per-car k or c, because cumulative inertia changes per gear (gear changes call `powertrain.calculateTreeInertia()`, [mg] L270-272).
- **[derived] Linear pedal (vanilla), spring term only, as a fraction of T_lock:**

  | Pedal pressed | Capacity |
  |---|---|
  | 0.0 | 1.00 |
  | 0.2 | 0.64 |
  | 0.3 | 0.49 |
  | 0.5 | 0.25 |
  | 0.7 | 0.09 |
  | 0.8 | 0.04 |
  | 0.9 | 0.01 |
  | 1.0 | 0 |

  - T_lock is at least 1.25 × peak torque, so even full-throttle lock-up needs only r ≈ 0.8–0.9. The top 10–20% of pedal travel is effectively dead.
  - Creep (a few % of capacity) arrives at roughly 78–86% pedal.
  - Light-load lock-up (about 20%) is around 55% pedal.
  - This reproduces the forum's "bite ≈ 90%, engaged ≈ 60%" observation from the code itself.
- Because the shape is r², a power-law axis curve (the only shaping the binding offers, section 2) cannot make capacity linear in pedal travel. The exponent needed varies from about 1.8 to 10 along the travel. A Lua remap that sets `clutchRatio = sqrt(desiredCapacityFraction)` can (section 7).
- Raising `clutchMass` slows heating. Lowering `coolingCoef` makes slipping cook the clutch faster. Both are per-car jbeam levers if launches feel too forgiving.

### Gaps
- I did not compute absolute N·m capacities per car: no runtime dump, no game launch. In-game, `dump(powertrain.getDevice("clutch"))` in the vehicle Lua console would give `lockTorque`, `lockSpring`, `lockDamp` and `maxClutchAngle` per gear.
- Whether 0.40 changed the clutch since 0.30 is not documented in any changelog I could fetch (SteamDB returned 403).

## 2. From device to powertrain: binding curve, filters, smoothing, rate limits

### Takeaway
The pedal axis is shaped in C++ by `deadzoneResting`, `deadzoneEnd`, `linearity` and `isInverted`. The UI preview shows the exact formula. In vehicle Lua it then passes through one of four filters. With the "Direct" filter (wheels and pedals) the clutch is not smoothed at all. With the "Gamepad" filter it is rate-limited to 10 units/s (0.1 s for full travel) in both directions, which works as a crude symmetric clutch delay. The user's clutch binding is the game default for the R5 base (`slider` axis) with no curve keys, so it is linear with no deadzones.

### Cited Findings
- **[src] Binding JSON keys and defaults** ([bind] L28-84):

  | Key | Default |
  |---|---|
  | deadzoneResting | 0 |
  | deadzoneEnd | 0 |
  | linearity | 1 |
  | isInverted | false |
  | isForceEnabled | false |
  | angle | 0 |
  | lockType | 3 |
  | ffb.forceCoef | 100 |
  | ffb.smoothing | 150 |
  | ffb.updateType | 0 |
  | ffb.frequency | 0 |
  | ffb.gforceCoef | 0 |
  | ffb.responseCurve | [[0,0],[1,1]] |
  | ffb.responseCorrected | false |
  | ffb.lowspeedCoef | true |
  | ffb.softlockForce | 0.5 (clamped 0–1) |

  - Deprecated keys are migrated: `deadzone.end` becomes `deadzoneResting`, and `forceLimit` is folded into `forceCoef`.
  - The values go to C++ via `am:bind(devname, action, control, isCentered, deadzoneResting, deadzoneEnd, linearity, angle, lockType, isInverted, isForceEnabled, ..., filterType, ...)` ([bind] L158).
- **[src] Axis-shaping formula.** This is the UI preview, commented as "similar to the one in options.js" ([axisui] L334-361):
  ```js
  if (filter.isInverted) { x = 1.0 - x; value = 1.0 - value }
  if (isCentered) value = value * 2.0 - 1.0
  if (|value| <= deadzoneResting) value = 0
  else value = (value - deadzoneResting) / (1.0 - deadzoneResting - deadzoneEnd)
  value = sign * Math.min(1, Math.pow(Math.abs(value), linearity))   // linearity clamped >= 0.1
  ```
  - "Deadzone (rest)" is a dead band at the released end of the pedal.
  - "Deadzone (end)" makes the last part of travel saturate at 1.
  - linearity > 1 is convex (finer near rest); < 1 is concave.
- **[src] UI labels and tooltips** ([loc]):
  - "Deadzone (rest)": "For pedals, you shouldn't normally need any deadzone...".
  - "Deadzone (end)": "Use when you cannot reach all the axis travel range...".
  - "Linearity": "Greater values mean finer grained response in the center... Use 1 for steering wheels."
- **[src] Filter IDs** ([if] L6-17): `FILTER_KBD=0`, `FILTER_PAD=1` ("Gamepad"), `FILTER_DIRECT=2` ("Direct"), `FILTER_KBD2=3`. "A filter value of -1 can be used by C++ side: it's automatically guessed".
- **[src] Clutch action** ([act] L8): `"onChange":"input.event('clutch', VALUE, FILTERTYPE)"`. The binding's `filterType` decides the vehicle-Lua filter.
- **[src] Vehicle-Lua clutch smoothers** ([inp] L123-130): `smootherKBD = newTemporalSmoothing(10, 20, 20, 0)` and `smootherPAD = newTemporalSmoothing(10, 10, nil, 0)`.
  - With `FILTER_DIRECT`, non-steering inputs bypass all smoothing ([inp] L591-612) and are only clamped to [0,1] (L668).
  - With PAD/KBD the value goes through `smootherPAD:getCapped` / `smootherKBD:getCapped` (L615-641).
- **[src] Temporal smoothing semantics** ([filt] L390-424).
  - `newTemporalSmoothing(inRate, outRate, autoCenterRate, start)` picks `outRate` when the value moves away from 0 (`dif*state >= 0`, i.e. pressing the clutch) and `inRate` when it moves toward 0 (releasing).
  - The step is limited to `rate*dt`. So PAD clutch = 10/s each way.
  - KBD clutch = 20/s press, 10/s release, with 20/s autocenter when the key is released.
- **[src] Assist rate limits for an automatic clutch.** With the clutch assistant on, the shift logic ramps `clutchRatio` at `clutchInRate`/`clutchOutRate` (default 25/s, jbeam-overridable, [sl] L500, L583, L669-670). It also forces `clutchRatio = 0` below idle ("always prevent stalling", [sl] L458-461).
- **[src] Physics-side smoothing.** `clutchAngleSmoothing` and `lockDampSmoothing` are exponential-smoothing windows, default 0 = off ([fc] L268-269), settable per vehicle in jbeam.
- **[src] Injection hooks.**
  - `electrics.values.clutchOverride` replaces the pedal before the shift logic ([vc] L461).
  - `input.setAllowedInputSource(itype, source, enabled)` can gate input sources ([inp] L834-843).
  - The post-filter pedal value is exposed as `input.clutch` and `electrics.values.clutch_input` ([inp] L683-686).
- **[src] The user's current binding.**
  - `USER/settings/inputmaps/0004346e.diff` contains only steering plus buttons ([udiff]). The clutch therefore comes from the game default `GAME/settings/inputmaps/0004346e.json` ("MOZA R5 Base"): `{"control":"slider","action":"clutch"}`, `{"control":"rzaxis","action":"brake"}`, `{"control":"zaxis","action":"accelerate"}`, with no deadzone, linearity or filterType keys ([r5map]).
  - The standalone SR-P pedal map uses `rzaxis` for the clutch ([srpmap]). Pedals plugged into the R5 base appear on the base device.
- **[forum]**
  - fufsgfen (Jan 2019) used a start deadzone for the bite, linearity to concentrate engagement, and an end deadzone. He also set the rest deadzone by resting a foot on the pedal — [Quest for more realistic clutch](https://www.beamng.com/threads/quest-for-more-realistic-clutch.60227/).
  - Staff advice (Dec 2025): "some deadzone on each side, linearity 1" — [forum.beamng.tech](https://forum.beamng.tech/t/low-speed-clutch-modulation-at-idle-feels-too-abrupt-hard-to-hold-stable-walking-speed-without-throttle/436).

### Inferences
- **[derived] Moving the bite toward mid-travel** (bite band = creep at 4% capacity to light-load lock at 20%):

  | Rest DZ | End DZ | Linearity | Creep at pedal | Light-load lock | Full-load lock | Band |
  |---|---|---|---|---|---|---|
  | 0 | 0 | 1 (now) | 0.80 | 0.55 | 0.20 | 0.25 |
  | 0.05 | 0.15 | 1 | 0.69 | 0.49 | 0.21 | 0.20 |
  | 0.05 | 0.15 | 0.65 | 0.62 | 0.37 | 0.12 | 0.25 |
  | 0.05 | 0.15 | 0.5 | 0.56 | 0.29 | 0.08 | 0.27 |

  - An end deadzone of 0.10–0.20 gives a realistic "floor reserve" (the clutch is fully free before the pedal bottoms).
  - Linearity 0.5–0.7 slides the bite toward mid-travel.
  - None of these widens the band much. That needs the section-7 Lua remap, consistent with the Dec 2025 user report.
- The `requiredClutchInput` shift check (section 3) is evaluated on the clutch device's ratio after the binding curve. An end deadzone therefore makes "clutch pressed enough to shift" easier to reach.
- **Clutch delay valve without code.** Setting `"filterType": 1` on the clutch binding in the `.diff` would apply the 10/s PAD limiter (0.1 s for full travel) in both directions. A real clutch delay valve slows only engagement, so a small Lua mod that swaps `input.state.clutch.smootherPAD` for `newTemporalSmoothing(releaseRate, pressRate)` is the clean version (section 7). This is untested, and the UI may not expose filterType for pedals.
- Because `clutchRatio` only updates once per graphics frame, at 30–60 fps under CrossOver the engagement moves in 16–33 ms steps. A delay valve also masks that stepping.

### Gaps
- The C++ binding code was not readable. The formula above comes from the UI preview, which says it is "similar to" the engine's. I assume it is identical.
- I did not confirm which filterType C++ auto-assigns to the base's pedal axes (−1 guessed). If it ever picked PAD, there would be a hidden 0.1 s clutch lag; checking `electrics.values.clutch_input` versus the raw axis in-game would settle it.

## 3. H-shifter realism: modes, clutch requirement, grinding, synchronizers, binding

### Takeaway
Vanilla 0.40 already simulates the key behaviours. With the clutch assistant off, an H-shifter shift into a gear whose speed differs by more than 50 rpm needs at least 80% clutch. It must also have spent enough time in neutral for the synchronizer. Otherwise the gearbox stays in neutral and grinds (sound plus synchro wear), and only drops in once the speeds come within about 190 rpm. At 100% wear that gear is lost. The user still has the clutch and throttle assistants on (game defaults), and that hides most of this. The default synchronizer is very forgiving: a 1→2 shift at 6000 rpm in a Covet only needs about 56 ms in neutral.

### Cited Findings
- **[src] Gearbox behaviours** ([vc] L29-44):
  - Only two exist: `behaviors = {"arcade", "realistic"}`, with `autoClutch = true`, `autoThrottle = true` and `gearboxSafety = true`.
  - Settings are read from `autoClutch`, `autoThrottle`, `gearboxSafety` and `defaultGearboxBehavior` ([vc] L761-770).
  - In arcade mode, using an H-shifter calls `sharedFunctions.switchToRealisticBehavior` ([sl] L649, [vc] L229-231).
  - Switching to realistic with the clutch assistant off while in 1st or reverse drops to neutral ([sl] L103-105).
  - There is no separate "requires clutch" toggle; it is exactly "Clutch assistant" off.
- **[src] UI names** ([loc]):
  - "Default gearbox behavior".
  - "Clutch assistant (manual transmission)": "If enabled, the clutch is automatically controlled in realistic mode. Launches cars nicely, prevents stalling and makes sure to not break gears when shifting."
  - "Throttle assistant (manual transmission)": "cut the throttle on up-shifting and use rev-matching".
  - "Gearbox safety assistant": "deny shifts that might cause damage...".
- **[src] Defaults versus the user.**
  - `defaults.json`: `defaultGearboxBehavior "arcade"`, `autoClutch true`, `autoThrottle true`, `gearboxSafety true` ([defs] L133-138).
  - User cloud settings: `"defaultGearboxBehavior":"realistic"`, `"gearboxSafety":false`. `autoClutch` and `autoThrottle` are absent, so they are still **true** ([ucloud]).
- **[src] Shift sequence with an H-shifter.**
  - Gear actions call `shiftToGearIndex(n)` on press and `shiftToGearIndex(0)` on release; `gearN` selects neutral ([act] L16-25).
  - In realistic mode the neutral state starts `shiftIntoGearTimer` ([sl] L519-524).
  - When the new gear is selected, `availableSyncTime = shiftIntoGearTimer:stop()*0.001*obj:getSimulationTimeScale()` is passed to `gearbox:setGearIndex(newDesiredGearIndex, availableSyncTime)` ([sl] L551-557). That is the time the lever spent in neutral, and slow motion is accounted for.
  - A grinding shift puts the logic in state `"gearGrind"` until the grind resolves ([sl] L563-576). Moving the lever to neutral cancels it ([sl] L210-214, [mg] L249-251).
- **[src] Shift acceptance** ([mg] L196-264, abridged):
  ```lua
  local avDifference = (device.outputAV1 * device.gearRatios[newDesiredIndex]) - device.inputAV
  local synchroWearCoef = linearScale(device.synchroWear[newDesiredIndex], 0.1, 1, 1, 0.4)
  if absAVDifference <= device.shiftAllowedNonClutchAVDifference[i] * synchroWearCoef or ignoreSynchroHandling then -- ok, clutchless allowed
  elseif absAVDifference > device.shiftMaxSynchroAVCapability[i] * synchroWearCoef then grind (maxGrindingTorque = 50)
  elseif not ((1 - device.parent.clutchRatio) >= device.shiftRequiredClutchInput[i]) then grind
  elseif availableSyncTime * device.shiftMaxSynchroRate[i] * synchroWearCoef < absAVDifference then grind
  else ok end
  ```
  With no `availableSyncTime` (for example a sequential paddle), the synchro checks are skipped ([mg] L203-204).
- **[src] Per-gear `synchronizerSettings` defaults** ([mg] L608-641):

  | Key | Default |
  |---|---|
  | maxClutchRPMDifference | 50 rpm (clutchless shift allowed below this) |
  | requiredClutchInput | 0.8 |
  | maxSynchroRPMDifference | infinite |
  | maxSynchroRate | 5000 (rad/s per s) |
  | synchroWearCoef | 0.000005 |

  If a gearbox has no `synchronizerSettings` table at all, forward gears get infinite sync capability and reverse gets 100 rpm (a non-synchro reverse: grinding into R while rolling). The header-table format, from nine.zip:
  ```
  "synchronizerSettings": [
    ["gearIndex","maxSynchroRate","maxSynchroRPMDifference","synchroWearCoef","maxClutchRPMDifference","requiredClutchInput"]
    [-1, false, 300, false, false, false]
    [ 1, false, 300, false, false, false]
  ]
  ```
  `false` falls back to the default through `or`.
- **[src] Grinding physics** ([mg] L71-80, L99-148):
  - While grinding, the gearbox runs its neutral update. A grinding torque of `linearScale(avDiff, 1, 1000, 50, 5)` N·m tries to pull the input shaft to the target gear's speed, with the reaction applied to the output.
  - Wear accumulates as `|avDiff * grindingTorque * synchroWearCoef * dt|`, and the message "Synchronizer damage (Gear %g): %d%%" is shown.
  - The gear engages once `abs(avDifference) < 20` rad/s (≈191 rpm).
  - At 100% wear, `device.gearRatios[gearIndex] = 0`: the gear is gone until reset ([mg] L109-113).
  - The sound is `gearGrindEvent`, default `"event:>Vehicle>Transmission>grind>transmissionGrindTest"`, with pitch equal to the speed difference in rpm ([mg] L404-406, L130).
  - A gear pop-out feature exists but is commented out ([mg] L182-193).
- **[src] Assist side effects.**
  - With autoClutch on, the logic drives `clutchRatio` to 0 itself before the shift ([sl] L499-507). The "not enough clutch" grind therefore never triggers; only the sync-time grind can.
  - With autoThrottle on, it cuts throttle during shifts and blips to `revMatchThrottle` on downshifts ([sl] L489-494, L542-546).
  - Gearbox safety refuses a gear whose speed would exceed engine max AV ([sl] L189-194). The user already has it off.
  - `shiftToGearIndex` clamps the index to `maxGearIndex` ([sl] L187), so pulling the HGP into "6" or "7" in a 5-speed selects 5th. There is no lockout.
- **[src] HGP binding.**
  - The game ships `GAME/settings/inputmaps/001e346e.json` ("MOZA HGP Shifter"): `button4→gearR`, `button5..11→gear1..gear7` ([hgpmap]). Neutral comes from button release.
  - The user has no `.diff` for the HGP, so these defaults apply.
  - BeamNG button N corresponds to MOZA button N+1 (project memory).
- **[doc]** BeamNG v0.30 blog: "We've heavily revamped how manual transmissions function under 'Realistic Mode'... Attempting to shift faster than the transmission supports will lead to audible gear grinding noises... damage to the synchronizers... the time you need to physically move the lever is also measured and used" — [BeamNG v0.30 blog](https://beamng.com/game/news/blog/beamng-drive-v0-30/).
- **[forum]**
  - A BeamNG Vehicle Systems Lead was quoted as saying that with the assist off "you will get mis-shifts with gear grinding (without the clutch hold)" — [forum post (search snippet only)](https://beamng.com/goto/post?id=1575510).
  - Players report synchro damage messages even with assists — [Steam discussion](https://steamcommunity.com/app/284160/discussions/0/3882723431876833778).
  - A SteamDB patch note snippet says an older bug let shifts need "only a brief clutch input... even if the clutch assist feature was turned off" and that it was fixed. I could not fetch the version (403) — [SteamDB 10926112](https://steamdb.info/patchnotes/10926112).
- **[src] Only three vanilla vehicles define `synchronizerSettings`:** md_series, nine and us_semi. None of the target cars do (my scan of every `content/vehicles/*.zip`).

### Inferences
- **[derived]** With the default `maxSynchroRate = 5000`:
  - Covet 5M at 6000 rpm, 1→2: Δω = 280 rad/s (2676 rpm), needing only **56 ms** in neutral.
  - Covet 5M, 2→3: needs 37 ms.
  - Practically only a slammed, near-instant shift grinds.
  - At `maxSynchroRate ≈ 1200`, the same shifts need 234 ms and 152 ms, closer to real synchro times. That is a per-car jbeam change (section 7).
- Turning off "Clutch assistant" and "Throttle assistant" is the single biggest realism step. It enables the 80% clutch requirement, real stalls (no anti-stall at [sl] L458-461) and manual rev-matching.
- Real cars refuse a crunchy shift (the lever is blocked) rather than "grind until synced, then drop in". Vanilla's 20 rad/s auto-engage is generous. A mod could hold neutral until the lever is re-selected with the clutch in.

### Gaps
- I found no official doc for `synchronizerSettings`; the key meanings come from the source alone.
- The game's on-screen messages were not observed in-game.

## 4. Force feedback, steering angle and 1:1 rotation

### Takeaway
BeamNG does soft-lock at each car's real lock automatically, provided the binding angle equals the wheel's hardware rotation. The default lock behaviour ("Disabled if needed") only uses 1:1 when the car's full lock fits inside the physical rotation. At the user's 1080°, the Covet (1080), Sunburst (1020), Bastion (990), SBR (940) and Scintilla (828) are 1:1. The ETK-like Vivace (1120), BX (1100) and Moonhawk/Barstow (1140) fall back to non-1:1 mapping. Strength scales to one tenth when parked and ramps to full by 5 km/h. "Side acceleration strength" is an artificial lateral force and is off.

### Cited Findings
- **[src] Car lock source.** The steering hydro's jbeam `steeringWheelLock` (half-range, degrees) sets `vehicleSteeringWheelLock` ([inp] L148-183); 450 if absent (L43).
- **[src] 1:1 mapping** ([inp] L587-612):
  ```lua
  if angle > 0 and k == "steering" then filter = FILTER_DIRECT end
  local lockType = (angle <= 0) and 0 or e.lockType -- 0 Disabled, 1 Normal, 2 Faster if needed, 3 Disabled if needed
  local vehicleAngle = vehicleSteeringWheelLock * 2
  local relation = angle / vehicleAngle
  if (lockType == 0) or (lockType == 3 and relation < 1) then -- don't match
  elseif (lockType == 1) or (lockType == 3 and relation >= 1) then ival = clamp(ival * relation, -1, 1)
  elseif lockType == 2 then ival = ival * relation + sign(ival) * square(2 * max(0.5, abs(ival)) - 1) * max(0, 1 - relation)
  ```
  - Labels: "1:1 steering angle" and "1:1 behaviour", with options Disabled / Normal / Faster if needed / Disabled if needed ([loc]).
  - The default lockType is 3 ([bind] L84). The user's diff sets `"angle": 1080` with no lockType, so it is 3 ([udiff]).
- **[src] Soft lock** ([hyd] L65, L259-270).
  - `softlockDegrees = 40`, `softlockThreshold = 0.5*clamp(softlockDegrees / steeringWheelLock, ...)`, and the lock force ramps to the full force limit at `|wheelPos| = 1`.
  - `wheelPos` comes from `electrics.values.steering_input` after the 1:1 mapping ([hyd] L368). The wall therefore sits at the car's lock when 1:1 is active, ramping over its last ~20°.
  - It is blended as `(1-softlockForce)*force + softlockForce*lockForce` ("Steering lock strength").
- **[src] FFB pipeline** ([hyd] L211-286, L513-597):
  - Force = `wheelFFBForceCoefCurrent * (vehicleFFBForceCoef * wheelDispl * powerSteeringCoef + externalForce)`.
  - It passes through a windowed smoother (`smoothing*0.7`, second window automatic, L23, L551).
  - `- GforceVelCoef*sensors.gx*GforceCoef` is the side-acceleration term, faded when the wheel is moving (L223, L390).
  - Soft compression starts at 90% of the force limit (L18, L229-232), followed by the optional response-correction curve (L235), a model-based damping term (L237-257), the soft lock, and a clamp to the force limit.
  - FFB drops to zero while the AI drives (L396-398) and when the steering is broken (L401-403).
- **[src] Reduce strength while parked.** When enabled, the low-speed coefficient is `forceCoef/10` (L550). It lerps to full by `ffbSpeedFast = 5/3.6` m/s (L40, L393-394).
- **[src] Update rate.**
  - `frequency 0` = automatic = half the measured driver rate, clamped to 30–400 Hz ("safe freq").
  - A manual rate is clamped to 30–2000 and then capped at the safe rate (L567-584).
  - UI: "Update rate limit: Automatic"; "Update type: Fast / Full (slow fallback)" ([loc]).
- **[src] Steering assists.** Stabilisation, understeer reduction, slowdown and limit apply only to non-Direct filters unless their `*Direct` settings are enabled ([inp] L488-499, L783-832). The user has them off ([uset]).
- **[src] User FFB versus game default** ([udiff], [r5map]):

  | Setting | User | Game default |
  |---|---|---|
  | angle | 1080 | 720 |
  | forceCoef | 280 | 350 |
  | smoothing | 100 | 50 |
  | softlockForce | 0.5 | — |
  | lowspeedCoef | true | true |
  | gforceCoef | 0 | 0 |
  | responseCorrected | false | false |
  | frequency | 0 (auto) | 0 |
  | filterType | 2 | — |

  Project memory says the R5 hardware rotation is also set to 1080 by `moza_base.py`.
- **[doc]**
  - "Pick the highest possible steering angle and set the same angle in-game".
  - Smoothing: start at the maximum and reduce while driving.
  - "Reduce strength at low speeds" reduces parked oscillation.
  - The response-correction curve is advanced; curve files live in `settings/inputmaps/wheel.*`.
  - Recommends removing or reducing the wheel driver's own filters (spring, damper, inertia, friction).
  - Source: [BeamNG Steering Wheel Setup](https://documentation.beamng.com/support/hardware/steering_wheel_setup/).
- **[doc, MOZA]** "BeamNG.drive's Force Feedback does not require configuration to support it" — [MOZA support: BeamNG.drive](https://support.mozaracing.com/en/support/solutions/articles/70000628282-beamng-drive).
- **[forum]** A developer says 1:N ignores the angle and is a constant-speed mapping — [forum (snippet)](https://www.beamng.com/goto/post?id=1318910).

### Inferences
- Setting the R5 rotation and the BeamNG angle to **1200°** (both must match) would make every passenger car in section 5 run 1:1, with the soft wall at each car's real lock (max 1140° for Moonhawk/Barstow). Trucks would still fall back under lockType 3, which is fine. Check that the R5's Pit House or serial range allows 1200; `moza_base.py` writes rotation as raw = deg/2.
- Soft-lock force is capped by the FFB force limit. On a 5.5 N·m R5, a "Steering lock strength" of about 0.8–1.0 gives a firmer, more car-like stop than 0.5. This is judgment, not sourced.
- Keep side acceleration strength at 0 (it adds a non-physical force), automatic update rate, and reduce-while-parked on (consistent with the user's earlier jitter tuning).
- **Per-car hardware rotation is possible with an untested design.** A vehicle-Lua `onVehicleLoaded` hook could write `2*v.data.input.steeringWheelLock` to a file. The Mac-side `moza_base.py` daemon, which already watches files for macradio, would then set the R5 rotation over serial. That turns the physical end stop into the car's lock. It is not needed for 1:1, because soft lock already does that.

### Gaps
- The exact meaning of `updateType` (Fast versus Full) is not visible in Lua.
- I did not verify the R5's maximum rotation from a primary MOZA spec page.

## 5. Vanilla cars resembling the user's cars: clutch, gearbox and steering data

### Takeaway
None of these cars define synchronizer settings or clutch torque constants, so they share the defaults above. They differ in gear ratios, flywheel and clutch mass, and steering lock. Race and sequential parts add driveline lash (`clutchFreePlay` 0.2–0.75) and softer springs (`lockSpringCoef` 0.25–0.3).

### Cited Findings
**[src]** Extracted from `GAME/content/vehicles/<car>.zip` jbeams with a read-only script (`unzip`/`zipfile`, no extraction into the game folder).
- "Lock" is `steeringWheelLock` (half range, degrees). Full physical rotation for 1:1 = 2 × lock.
- "1:1 @1080" uses lockType 3 at the user's current 1080°.

| Car (resembles) | Manual gearbox ratios (R, 1st…top) | Clutch/flywheel parts | Steering lock (half) → full | 1:1 @1080 |
|---|---|---|---|---|
| covet (Fiesta/Civic) | 4M −3.545/3.727,2.048,1.321,0.903; 5M −3.546/3.365,1.864,1.322,0.967,0.795; 5M sport …1.029,0.821; Race 6M vars 3.27,2.13,1.52,1.15,0.92,0.74 R3.58 (`clutchFreePlay` 0.2, `transmissionShiftDelay` 0.12) | flywheel clutchMass 4 / inertia +0.08; light 3.4/0.04; race 3/0.01 | stock 540 → 1080; MR 480; quick 450; race 400; rally 360 | yes (stock exact) |
| sunburst2 (WRX/Focus ST) | 5M slots: 3.45,1.947,1.296,0.972,0.738, R3.545 (per-gear ratio parts); also 6DCT and 6SQ (`clutchFreePlay` 0.75, `lockSpringCoef` 0.25) | clutchMass 5.25/+0.11; light 4.6/0.08; race 3.8/0.04 | stock 510 → 1020; race/drift 430; rally 270 | yes |
| bx (240SX) | 5M −3.35/3.32,1.90,1.31,1.00,0.84; Race 6M 3.20,2.00,1.45,1.10,0.90,0.74 R3.05 (`clutchFreePlay` 0.3, shift delay 0.14) | 4.5/+0.10; light 4/0.05; race 3.25/0.02 | stock 550 → 1100; sport 520; drift 450; race 300 | no (1:N) |
| moonhawk (Mustang, classic) | 3M −2.95/2.85,1.68,1.0; 4M −2.71/2.67,1.84,1.33,1.0; 5M sport …0.81; Race 6M 2.66…0.55 (`clutchFreePlay` 0.35) | 6.2/+0.15; light 5.3/0.09; race 4.5/0.03 | box 570 → 1140; quick 480; drift 450 | no |
| barstow (Mustang/muscle) | 4M/5M as moonhawk; Race 6M 2.66…0.55 (`clutchFreePlay` 0.35) | 6/+0.15; light 5/0.09; race 4/0.03 | box 570 → 1140; quick/drift 450 | no |
| bastion (S550/S650-like) | 6M −2.9/2.97,2.10,1.46,1.0,0.74,0.50; Race 6M 3.20…0.74 (`clutchFreePlay` 0.3) | 5/+0.10; heavy 6/0.12; sport 4.25/0.07; race 3.5/0.02 | stock 495 → 990; GT sport/drift 450; race 360 | yes |
| sbr (Porsche-like) | 6M −3.21/3.91,2.32,1.61,1.28,1.03,0.78; Race 6M (`clutchFreePlay` 0.2); 7DCT; 6SQ | 5.25/+0.07; light 4.6/0.04; race 3.8/0.02 | stock 470 → 940; quick 400; drift 360 | yes |
| scintilla (supercar) | no H-pattern manual: 7DCT (3.08…0.69) or 6SQ | — | 414 → 828 | yes |
| vivace (Golf/ETK-like, user drives it) | 6M −4.86/4.45,2.59,1.63,1.11,0.81,0.62; sport 6M 2.559…0.714; i3 6M; diesel 6M | 4.3/+0.10; light 3.8/0.05; race 3.2/0.02 | stock 560 → 1120; quick 470; race 360; rally 270 | no |

- Example source lines:
  - covet `covet_transaxle.jbeam` L104-149 (4M part) and L603-607 (race clutch block).
  - covet `covet_suspension_F.jbeam` L1432 `{"factor":-0.098,"steeringWheelLock":540,...}`.
  - sunburst2 `sunburst2_transaxle_manual.jbeam` "gearRatios" from `$components.gearRatios` with slot defaults `sunburst2_gearRatio_1_3_45` … `R_3_545`.
- Launch-assist RPMs vary by engine. Examples: covet engines `clutchLaunchStartRPM` 1600–2200 and `revMatchThrottle` 0.2–0.35; sunburst2 5M `clutchLaunchStartRPM` 2500 / target 3000. They matter only with the clutch assistant on.

### Inferences
- With assists off, these cars differ in clutch feel mainly through engine and flywheel inertia (which feeds `lockTorque` and the spring constant) and engine torque, not through any clutch-curve data. That is why a per-car engagement-curve mod is the only way to get per-car pedal feel.

### Gaps
- I did not extract engine torque or inertia per car, so `lockTorque` in N·m per car was not computed.
- I did not scan midsize/etk800/etkc for BMW-like references.

## 6. Existing community mods and telemetry programs

### Takeaway
I found no maintained mod for a clutch delay valve, a per-car clutch curve or stricter synchros. The best-known transmission mod explicitly does not support H-shifters. FFB mods exist but mostly re-tune strength or target drifting. For telemetry, BeamNG's built-in OutGauge (an LFS-format dashboard feed) and MotionSim UDP feed SimHub, dashboards and rev-light tools. MOZA's own software does not drive rev LEDs for BeamNG.

### Cited Findings
- **Proper Manual Transmission Shift Logic 1.08** by motoxalex (first released Jul 5 2023, latest titled "Update for 0.39"). It releases the clutch when revs match; "DOES NOT SUPPORT H-Shifters"; needs both assistants on. Universal install = overwrite `lua/vehicle/controller/vehicleController/shiftLogic/manualGearbox.lua` — [BeamNG resource 26620](https://www.beamng.com/resources/26620/). Not useful for this rig.
- **More Features Mod**: old clutch/gear overhaul with H-shifter fixes. Outdated (0.11 era) — [forum thread](https://www.beamng.com/threads/more-features-mod-10-9-beamng-drive-0-9-0-5-english-only.18246/page-6).
- **T-Series H-pattern Shift Logic 12M**: truck-only, uses the 7th-gear slot as a range switch — [forum](https://www.beamng.com/threads/t-series-h-pattern-shift-logic-12m-1-0.69876/).
- **Clutch Two-Step** (plck93), listed updated Oct 7 2026. Its content is unknown (search snippet only) — [author page](https://beamng.com/resources/authors/plck93.837899/).
- **FFB mods**
  - EnvyFFB – Drift Force Feedback 1.0 (experimental). It advises lowering in-game strength 1.5–2× and minimal smoothing — [resource 40147](https://beamng.com/resources/envyffb-drift-force-feedback.40147/).
  - Force Feedback Mod 1.0: a pause-menu 0–200% strength slider, 0.39+ — [resource 39163](https://beamng.com/resources/force-feedback-mod.39163/).
  - WIP "More immersive FFB", which scales steering weight with longitudinal acceleration — [forum](https://beamng.com/goto/post?id=1809851).
  - WIP "FFB Oscillation Fix" — [forum](https://www.beamng.com/posts/1915289/).
  - "Advanced Steering" targets pad and keyboard, not wheels — [resource](https://beamng.com/resources/advanced-steering.24284).
  - All of these are from search summaries; only the 26620 page was fetched in full.
- **Already installed in the user's mods folder** ([umods]): `ck_tires_repo.zip` (a tire pack), plus car and track mods. No clutch, gearbox or FFB mods.
- **[src] OutGauge** ([og] L19-127):
  - LFS struct with gear (R=0, N=1), speed, rpm, turbo, engTemp, fuel, oilTemp, dash lights (shift light only if the car has a `shiftLights` controller), throttle, brake and `clutch = electrics.values.clutch`.
  - Runs on the graphics step.
  - Defaults: `protocols_outgauge_enabled false`, `127.0.0.1:4444`, `maxUpdateRate 60` ([defs] L271-274).
  - MotionSim defaults are also `4444`, at 200 Hz ([defs] L275-278), so the two collide unless the ports differ.
- **[doc] Protocols.** OutGauge and MotionSim ("BNG1" header) are enabled in Options > Other > Protocols. Custom protocols go in `mods/unpacked/<name>/lua/vehicle/protocols/<name>.lua` and are reloaded with Ctrl+R — [BeamNG protocols doc](https://documentation.beamng.com/modding/protocols/).
- **SimHub** reads OutGauge; port 63392 is commonly used. This comes from third-party pages: [Simucube docs](https://docs.simucube.com/TunerSoftware/games/BeamNG.html) and [xsimulator post](https://xsimulator.net/community/goto/post?id=258822). I could not confirm it against SimHub's own docs.
- **MOZA**: "Set the IP to 127.0.0.1 and the port to 4444" and "This game does not support LED tachometer telemetry for game reasons, only dashboard telemetry is supported" — [MOZA support](https://support.mozaracing.com/en/support/solutions/articles/70000628282-beamng-drive). FanaLEDs plus OutGauge is a community rev-light route — [forum (snippet)](https://www.beamng.com/posts/1726620/).

### Inferences
- The user's existing `moza_revlights.py` (OutGauge on 127.0.0.1:4444 to the R5 serial port, per project memory) is the right path. Any SimHub or MotionSim use needs a different port.
- For the clutch delay valve, the bite curve and stricter synchros, writing a small mod (section 7) is necessary; nothing suitable exists.

### Gaps
- BeamNG repository search is weak through the web tools. A manual browse of the "Mods of Mods" and "Scripts" categories may still find something.
- I did not check sound mods (gearbox whine and grind).

## 7. How to write our own mods (minimal structure and three concrete designs)

### Takeaway
Vehicle-Lua files placed under `lua/vehicle/extensions/auto/` in a mod zip load for every vehicle after the jbeam is parsed. Their `updateGFX` runs after the vehicle controller has written `electrics.values.clutchRatio` and before the powertrain physics consumes it. So one roughly 40-line extension can remap engagement per car and rate-limit it (a delay valve) without touching vanilla files. Stricter synchros and gear lockout need either a jbeam part with `synchronizerSettings` or a small wrapper around `controller.mainController.shiftToGearIndex`.

### Cited Findings
- **[src] Load points.**
  - `extensions.loadModulesInDirectory(path .. "/lua", {"controller", "powertrain", "energyStorage"})` loads a vehicle-folder Lua for one car ([main] L220).
  - `extensions.loadModulesInDirectory("lua/vehicle/extensions/auto")` loads for all vehicles, after the jbeam is parsed ([main] L326-327).
- **[src] Per-frame order** ([main] L91-107): `sensors → wheels → ai → input.updateGFX → electrics → controller.updateGFX → electrics.updateGFXSecondStep → extensions.hook("updateGFX") → hydros → powertrain.updateGFX → ...`.
- **[src] Usable handles.**
  - `input.clutch` (post-binding pedal, [inp] L683).
  - `electrics.values.clutchOverride` ([vc] L461).
  - `electrics.values.clutchRatio` / `.clutch` ([vc] L550-551).
  - `electrics.values.gearboxMode` ([vc] L573).
  - `powertrain.getDevice("clutch"|"gearbox")` (used in [sl] L607-608).
  - `gearbox:setGearIndex(i, t)` and `gearbox:setGearGrinding(active, idx, torque)` ([mg] L150-176, L196).
  - `controller.mainController.shiftToGearIndex` is a stable wrapper ([vc] L666-667, L1249).
  - `v.data.vehicleDirectory` identifies the car ([hyd] L588).
  - `jsonReadFile` exists in common utils ([utils] L484).
  - `settings.getValue("autoClutch")` is readable from vehicle Lua ([vc] L762).
  - The controller template has `M.type = "auxiliary"`, `init(jbeamData)` and `updateGFX(dt)` ([tmpl] L8-99).
- **[src] Per-vehicle jbeam alternative.** `frictionClutch` honours `electricsClutchRatioName`, so a custom controller can publish e.g. `clutchRatioCustom` and the clutch device reads that instead ([fc] L265, L84).
- **[doc]** Vehicle Lua runs in its own Lua VM per vehicle; dump electrics with `dump(electrics)` in the vehicle console — [electrics doc](https://documentation.beamng.com/modding/vehicle/vehicle_system/electrics/), [First Vehicle Lua Mod blog](https://beamng.com/game/news/blog/first-vehicle-lua-mod).
- **[doc] Packaging.** Develop in `USER/mods/unpacked/<name>/` and reload with Ctrl+R. Pack to a zip in `USER/mods/` and do not extract it there — [protocols doc](https://documentation.beamng.com/modding/protocols/).

### Inferences
These designs are untested sketches: I wrote them from the source but did not run them in-game.

- **Mod layout.**
  ```
  my_clutchRealism.zip
    lua/vehicle/extensions/auto/my_clutchRealism.lua
    my_clutchRealism/cars.json        -- {"default":{...},"covet":{...},"bx":{...}}
  ```
  I assume the zip root mounts at the game root, which is common BeamNG practice but not verified here.

- **Designs (1) clutch delay valve and (2) per-car bite curve, in one extension.** It works in `clutchRatio` space, after the controller and before physics.
  ```lua
  -- lua/vehicle/extensions/auto/my_clutchRealism.lua
  local M = {}
  local cfg = {biteStart = 0.30, biteWidth = 0.35, dvRate = 3.0}  -- release fraction where bite starts, width to full, max engage rate (ratio/s)
  local active, lastRatio = false, 1
  local function smoothstep(x) x = math.min(math.max(x, 0), 1) return x * x * (3 - 2 * x) end
  local function onExtensionLoaded()
    local clutch = powertrain.getDevice("clutch")
    active = clutch ~= nil and clutch.type == "frictionClutch"          -- skip DCT/auto/EV
    local car = (v.data.vehicleDirectory or ""):match("vehicles/([^/]+)/") or ""
    local all = jsonReadFile("my_clutchRealism/cars.json") or {}
    for k, val in pairs(all.default or {}) do cfg[k] = val end
    for k, val in pairs(all[car] or {}) do cfg[k] = val end
  end
  local function updateGFX(dt)
    if not active or electrics.values.gearboxMode ~= "realistic" or settings.getValue("autoClutch") then return end
    local released = 1 - (input.clutch or 0)                            -- post-binding pedal
    local capacity = smoothstep((released - cfg.biteStart) / cfg.biteWidth)  -- desired torque-capacity fraction
    local ratio = math.sqrt(capacity)                                   -- invert frictionClutch r^2 regime (L104, L194)
    if ratio > lastRatio then ratio = math.min(ratio, lastRatio + cfg.dvRate * dt) end  -- delay valve: engagement only
    lastRatio = ratio
    electrics.values.clutchRatio = ratio                                -- consumed by frictionClutch.updateTorque this frame
    electrics.values.clutch = 1 - ratio                                 -- keep OutGauge/UI consistent
  end
  M.onExtensionLoaded = onExtensionLoaded
  M.updateGFX = updateGFX
  M.onReset = function() lastRatio = 1 end
  return M
  ```
  - Using a smoothstep in capacity space gives a real top free-play zone (released > biteStart + biteWidth means fully locked), a bite band of chosen width, and a floor reserve.
  - The shift check `(1 - clutch.clutchRatio) >= 0.8` then means "less than or equal to 4% capacity", which is sensible.
  - Suggested starting values: road cars `biteStart 0.30`, `biteWidth 0.35`, `dvRate 2–4/s` (a CDV-equipped car such as a Mustang S650: about 1.5–2/s). Race clutch: `biteWidth 0.15`, no delay valve (`dvRate` 50).
  - Combine with the binding's linearity 1 and zero deadzones so the mod owns the curve.
  - **Code-free delay-valve variant:** in `onExtensionLoaded` do `input.state.clutch.smootherPAD = newTemporalSmoothing(releaseRate, 100, nil, 0)` and set the clutch binding `"filterType": 1`. Releasing is then rate-limited and pressing is instant ([inp] L123-130, [filt] L390-424).

- **Design (3a): stricter synchros per car, data only.** Ship a jbeam part in the same `slotType` (e.g. a `covet_transmission_5M_realsync` copy of `covet_transmission_5M`) that adds to `"gearbox"`:
  ```
  "synchronizerSettings": [
    ["gearIndex","maxSynchroRate","maxSynchroRPMDifference","synchroWearCoef","maxClutchRPMDifference","requiredClutchInput"]
    [-1, 300,  80,  0.00001, 30, 0.9]
    [ 1, 1000, 4000, 0.000008, 30, 0.9]
    [ 2, 1200, 4000, 0.000008, 30, 0.9]
    [ 3, 1400, 4000, 0.000008, 30, 0.9]
    [ 4, 1500, 4000, 0.000008, 30, 0.9]
    [ 5, 1500, 4000, 0.000008, 30, 0.9]
  ]
  ```
  A new part name is safer than overwriting the vanilla jbeam path, which breaks on game updates. The numbers are my proposal for roughly 0.15–0.25 s fast-shift sync times, not BeamNG data.

- **Design (3b): gate lockout and "refuse until the clutch is in".** A wrapper extension:
  ```lua
  local function onExtensionLoaded()
    local mc = controller.mainController
    if not mc or not mc.shiftToGearIndex then return end
    local orig = mc.shiftToGearIndex
    mc.shiftToGearIndex = function(idx)
      local gb = powertrain.getDevice("gearbox")
      if gb and gb.type == "manualGearbox" and idx > gb.maxGearIndex then idx = 0 end   -- HGP slot 6/7 in a 5-speed = neutral, not top gear ([sl] L187)
      return orig(idx)
    end
  end
  ```
  A stricter variant could, in `updateGFX`, watch `gearbox.isGrindingShift` and force `gearbox:setGearIndex(0)` (keeping the grind sound) until the lever leaves and re-enters with `input.clutch >= 0.9`. That replaces vanilla's "auto-engage within 20 rad/s" ([mg] L117).

- **Per-car steering rotation**: see the design in section 4. Data source: `v.data.input.steeringWheelLock` ([inp] L176-183).

### Gaps
- None of the mod code was executed. Validate with Ctrl+R in `mods/unpacked`, then watch `electrics.values.clutchRatio` in the vehicle Lua console or the UI's "Electrics debug" app.
- I did not verify that `v.data.vehicleDirectory` has the `vehicles/<car>/` form in 0.40 at runtime; it is only seen in a log format string.

## 8. Field of view and seat position

### Takeaway
BeamNG's driver-camera FOV is a **vertical** FOV. The code says so explicitly, which settles the forum disagreement. The default is 55° for all vehicles, with a range of 10–120°. Geometrically correct FOV is `vFOV = 2·atan(H / 2D)`, where H is the visible image height and D the eye-to-screen distance. For a laptop or desk monitor that comes out around 18–28°, far below the default 55°. Seat position is saved per vehicle, but only if "allow seat adjustments" is turned on.

### Cited Findings
- **[src]** "Camera modes choose the base vertical FOV" ([gecam] L19).
- **[src] Driver FOV.** `cameraDriverFov` default 55 ([defs] L107), applied via `manualzoom:init(settings.getValue('cameraDriverFov'), ...)` ([occ] L131). The zoom range is `fovMin 10`, `fovMax 120` ([mz] L11-13). UI text: "Field of view adjusted to {{degrees}} deg for all vehicles" ([loc]).
- **[src] Seat adjustment.**
  - `cameraDriverAllowSeatAdjustments` defaults to false ([defs] L114).
  - When true, the camera move keys (forward/back, up/down, left/right) shift the seat and rotate it ([occ] L394-405).
  - The result is saved per vehicle and seat in `cameraDriverVehicleConfigs` as `{rotation, y, z}` under `"<jbeam>::<seat>"`; the FOV is saved globally ([occ] L426-439).
  - Related defaults: `cameraDriverPhysics 100`, `cameraDriverStableHorizon 0`, `cameraDriverLookAheadAngle 10`, `cameraDriverAutocenter false` ([defs] L108-113).
- **[src] User's current values.** Their settings files do not override `cameraDriverFov` (so it is 55). The render resolution is "1710 1090" ([uset]).
- **[forum/third-party]** Calculators disagree about vertical versus horizontal; a team member answered "Vertical IIRC" — [West Games calculator](https://west-games.com/beamng-field-of-view-calculator/), [forum (snippet)](https://beamng.com/goto/post?id=1465641), [simracingcockpit calculator](https://simracingcockpit.gg/fov-calculator/).

### Inferences
- **[derived] Formula:** `H = diagonal / sqrt(1 + aspect²)`, then `vFOV = 2·atan(H / (2·D))`:

  | Screen | Eye distance | Image height | Vertical FOV |
  |---|---|---|---|
  | MacBook Air 13.6" | 50 cm | 18.8 cm | 21.3° |
  | MacBook Air 13.6" | 60 cm | 18.8 cm | 17.8° |
  | MacBook Air 15.3" | 60 cm | 21.1 cm | 20.0° |
  | 24" 16:9 | 65 cm | 29.9 cm | 25.9° |
  | 27" 16:9 | 70 cm | 33.6 cm | 27.0° |
  | 32" 16:9 | 80 cm | 39.8 cm | 28.0° |
  | 34" 21:9 | 75 cm | 34.0 cm | 25.6° |

  If the game runs windowed, use the window's physical height.
- A true-to-geometry FOV on a laptop shows little of the cabin. Many users settle a few degrees above it, but the geometric value is the one that makes speed and distance perception correct. Set it with the zoom keys in the driver camera (the change applies to all vehicles), then enable seat adjustments and move the eye point per car (saved per car).

### Gaps
- I did not determine which display the user actually plays on, so the exact recommended FOV depends on a measurement they need to take.

## 9. Settings and mods to change (synthesis table)

### Takeaway
In order of impact: turn off the clutch and throttle assistants; reshape or remap the clutch engagement; match wheel rotation and angle at 1200° for 1:1 on every car; set FOV from geometry; then optionally add the delay-valve, bite-curve and synchro mods.

### Cited Findings
- Current values come from [ucloud], [uset], [udiff], [r5map] and [hgpmap]. Defaults come from [defs], [bind] and the source lines in sections 1–8.

### Inferences
| What | Where | Current (user files) | Recommended | Why |
|---|---|---|---|---|
| Clutch assistant | Options > Gameplay ("Clutch assistant (manual transmission)"), key `autoClutch` | not set, so **true** (default) | **Off** | Enables the 80%-clutch shift requirement, the "not enough clutch" grind, real stalls and launch control ([sl] L435-480, [mg] L226) |
| Throttle assistant | Options > Gameplay, `autoThrottle` | not set, so **true** | **Off** | Stops automatic throttle cuts and rev-match blips (`revMatchThrottle`) |
| Gearbox safety assistant | Options > Gameplay, `gearboxSafety` | false | keep false | Allows money-shifts and over-rev, as in a real car |
| Default gearbox behavior | Options > Gameplay | realistic | keep | Arcade auto-switches anyway when the HGP is used |
| Clutch axis curve | Controls > MOZA R5 Base > Clutch (`slider`): Deadzone (rest), Deadzone (end), Linearity | none set (0/0/1) | Without a mod: rest 0.03–0.05, end 0.10–0.20, linearity 0.6–0.7. With the bite-curve mod: 0/0/1 | Moves the bite from about 80% to about 55–60% pedal and adds a floor reserve (section 2 table) |
| Clutch filterType | same binding (`.diff` key `filterType`) | not set (auto, presumably Direct) | 2 (Direct); 1 only for the crude symmetric delay hack | Direct = no hidden lag; PAD = 0.1 s full-travel limiter both ways |
| Wheel rotation and BeamNG angle | MOZA hardware (`moza_base.py` rotation) and steering binding "1:1 steering angle" | 1080 / 1080 | **1200 / 1200** (must match) | Makes vivace, bx, moonhawk and barstow 1:1 too; the soft lock still stops at each car's real lock |
| 1:1 behaviour (lockType) | steering binding | not set, so 3 "Disabled if needed" | keep 3 (or 1 "Normal") | 3 keeps trucks reachable; at 1200° every car in section 5 is 1:1 |
| Steering lock strength | FFB > `softlockForce` | 0.5 | 0.8–1.0 | Firmer end stop at the car's lock on a 5.5 N·m base (judgment) |
| FFB strength / smoothing | FFB > Strength `forceCoef`, Smoothing | 280 / 100 | keep (already tuned); docs say start at max smoothing and reduce | Hardware-specific tuning already done (project memory) |
| Reduce strength while parked | FFB > `lowspeedCoef` | true | keep true | Divides force by 10 below 5 km/h; prevents parked oscillation ([hyd] L550, L393) |
| Side acceleration strength | FFB > `gforceCoef` | 0 | keep 0 | An artificial, non-physical force ([hyd] L223) |
| Update rate limit / type | FFB > `frequency` / `updateType` | 0 (auto) / 0 | keep Automatic / Fast | Auto = safe rate up to 400 Hz ([hyd] L567-584) |
| Response correction curve | FFB > `responseCorrected` | false | false unless measured | Docs: advanced, needs a measured curve |
| Steering assists | Options > Controls (stabilization etc.) | false | keep false | They do not apply to the Direct filter anyway unless the "Direct" variants are on |
| HGP gears | Controls > HGP Shifter | game default (`button4`=R, 5–11 = gears 1–7) | keep; optionally add the lockout mod | Without it, slots above the top gear select top gear ([sl] L187) |
| Driver FOV | Options > Camera > Field of view (`cameraDriverFov`, vertical) | not set, so 55 | about 18–21° on the MacBook (50–60 cm); about 26–28° on a 24–32" monitor | Geometric match, `vFOV = 2·atan(H/2D)` |
| Seat adjustments | Options > Camera, `cameraDriverAllowSeatAdjustments` | not set, so false | **On**; set per car once | Saves the eye point per vehicle ([occ] L426-437) |
| OutGauge | Options > Other > Protocols | not set, so off (127.0.0.1:4444) | On at 4444 for `moza_revlights.py`; SimHub on its own port (e.g. 63392); MotionSim on a third port | Both default to 4444 and would collide ([defs] L271-278) |
| Mod: clutch delay valve + bite curve | new `mods/unpacked/my_clutchRealism/lua/vehicle/extensions/auto/...` | none | write it (section 7 sketch) | The only way to get per-car bite and engagement speed; vanilla has none |
| Mod: stricter synchros | new jbeam part per car with `synchronizerSettings` | defaults (`maxSynchroRate` 5000) | e.g. 1000–1500 rad/s², `requiredClutchInput` 0.9 | Vanilla syncs a 2.7k-rpm step in about 56 ms; realistic is about 0.15–0.25 s |
| Mod: gate lockout / refuse-until-clutch | same auto extension | none | optional (section 7, 3b) | Vanilla grinds, then auto-engages within about 190 rpm |
| Existing "Proper Manual Transmission Shift Logic" | repo 26620 | not installed | **do not install** | Requires assists on and does not support H-shifters |

### Gaps
- Every recommendation above still needs checking on the rig. Nothing was run in-game, per the brief.

[fc]: BeamNG.drive/lua/vehicle/powertrain/frictionClutch.lua
[mg]: BeamNG.drive/lua/vehicle/powertrain/manualGearbox.lua
[sl]: BeamNG.drive/lua/vehicle/controller/vehicleController/shiftLogic/manualGearbox.lua
[vc]: BeamNG.drive/lua/vehicle/controller/vehicleController/vehicleController.lua
[inp]: BeamNG.drive/lua/vehicle/input.lua
[filt]: BeamNG.drive/lua/common/filters.lua
[if]: BeamNG.drive/lua/common/inputFilters.lua
[utils]: BeamNG.drive/lua/common/utils.lua
[bind]: BeamNG.drive/lua/ge/extensions/core/input/bindings.lua
[act]: BeamNG.drive/lua/ge/extensions/core/input/actions/vehicle.json
[axisui]: BeamNG.drive/ui/ui-vue/src/common/modules/options/controls/components/editBinding/EditAxisOptions.vue
[hyd]: BeamNG.drive/lua/vehicle/hydros.lua
[pt]: BeamNG.drive/lua/vehicle/powertrain.lua
[main]: BeamNG.drive/lua/vehicle/main.lua
[og]: BeamNG.drive/lua/vehicle/protocols/outgauge.lua
[tmpl]: BeamNG.drive/lua/vehicle/controller/controllerTemplate.lua
[defs]: BeamNG.drive/settings/defaults.json
[loc]: BeamNG.drive/locales/translations/en-US/main.translation.json
[r5map]: BeamNG.drive/settings/inputmaps/0004346e.json
[hgpmap]: BeamNG.drive/settings/inputmaps/001e346e.json
[srpmap]: BeamNG.drive/settings/inputmaps/0003346e.json
[occ]: BeamNG.drive/lua/ge/extensions/core/cameraModes/occupant.lua
[mz]: BeamNG.drive/lua/ge/extensions/core/cameraModes/manualzoom.lua
[gecam]: BeamNG.drive/lua/ge/extensions/core/cameraModes/gameengine.lua
[udiff]: userfolder/settings/inputmaps/0004346e.diff
[ucloud]: userfolder/settings/cloud/settings.json
[uset]: userfolder/settings/settings.json
[umods]: userfolder/mods/
