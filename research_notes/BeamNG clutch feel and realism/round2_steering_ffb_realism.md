# Round 2: BeamNG steering FFB vs real power steering (EPAS vs hydraulic), and what a MOZA R5 + ES rim can reproduce — software-only fixes

Scope and conventions
- Game: BeamNG.drive 0.40.6 (buildbot 312033), CrossOver bottle "Steam". Everything was read only. Vehicle zips were read with `unzip -p` / Python `zipfile` without extracting into the game folder. Nothing in the game or user folder was modified, and the game was not launched.
- Software only, per the user's scope update: no hardware purchases or mods. Rim size comes up once, as a scaling factor.
- Labels: **[src file:line]** = local game or mod source; **[doc]** = official BeamNG or MOZA documentation; **[paper]** = academic or SAE work; **[forum]** = forum, review or blog. **[inf]** = my inference or calculation. Units are N·m and degrees.
- Path shorthands:
  - `GAME` = `<BeamNG install>`
  - **[hyd]** = `GAME/lua/vehicle/hydros.lua`
  - **[ps]** = `GAME/lua/vehicle/controller/powerSteering.lua`
  - **[inp]** = `GAME/lua/vehicle/input.lua`
  - **[gs]** = `GAME/lua/vehicle/guistreams.lua`
  - **[flt]** = `GAME/lua/common/filters.lua`
  - **[covetF]** = `covet.zip:vehicles/covet/covet_suspension_F.jbeam`
  - `USER` = `.../users/crossover/AppData/Local/BeamNG/BeamNG.drive/current`
- Round-1 material is not repeated here. That covers the FFB settings list, soft-lock and 1:1 mapping, the Boxflat setting ranges, and rim diameters (`beamng_clutch_model_and_settings.md` §4, `per_car_steering_shifter_brake.md` Q2/Q4, `moza_hardware_and_mods.md` §4). This file adds to it.
- Search note: the session's WebSearch budget ran out midway. The rest of the searching went through the user-authorised `~/.local/bin/websearch` helper, and pages were read with WebFetch, curl and pdftotext.
- The user's current settings:
  - Binding (`USER/settings/inputmaps/0004346e.diff`): forceCoef 280, smoothing 100, softlockForce 0.5, lowspeedCoef true, gforceCoef 0, angle 1080, filterType 2, responseCorrected false, responseCurve [[0,0],[1,1]], frequency 0 (auto). No Safety or Current torque is set.
  - Base: damper 20, friction 5, inertia 150, spring 0, hands-off protection on.

---

## Q1. How does vanilla BeamNG compute steering FFB, and how is "power steering" modelled? Does any vanilla car distinguish electric from hydraulic?

### Takeaway
BeamNG's steering force is the **elastic stretch of a very stiff "steering hydro" beam on the rack**. In other words, it is the axial rack force the tyre and suspension physics push back with, multiplied by constant gains. "Power steering" is an optional sub-part. It installs a controller that only scales that force by a factor that ramps linearly with speed. It does not touch steering physics, add an assist curve, friction or damping, or change bandwidth. **No vanilla config ships with it installed.** No vanilla car distinguishes electric from hydraulic assist in the FFB path.

### Cited Findings

**FFB force formula and pipeline (new detail beyond round 1)**

- **Core formula.** `forceAtWheel = wheelFFBForceCoefCurrent * (vehicleFFBForceCoef * wheelDispl * wheelPowerSteeringCoef + externalForce)` [src hyd:213].
  - `vehicleFFBForceCoef = v.data.input.FFBcoef * 1.2`, from each steering part's jbeam `"input": {"FFBcoef": ...}` [src hyd:44, hyd:604-606].
  - `externalForce` is set only through `setExternalForce()` [src hyd:134-136, hyd:779].
- **`wheelDispl` is commanded minus actual rack-hydro length**, in input space.
  - The code sums `simWheelPos += toInputSpace(h, h.state)` (commanded) and `hydroPos += toInputSpace(h, getBeamLength*invRefL)` (actual) over intact steering hydros, then takes `shDif = simWheelPos - hydroPos` [src hyd:436-442, hyd:461].
  - It calls `FFBcalc(shDif / count, ...)` every physics step [src hyd:469-470].
  - The steering hydro is a beam with `beamSpring 7,001,000 N/m, beamDamp 40` (Covet stock steering) [src covetF:1431]. Tyre and suspension loads at the tie rods stretch it slightly, and that stretch is the FFB signal.
- **The rack is position-driven.** With FFB active, the hydro state follows the interpolated wheel position `realWheelPos` (rate-limited by `inRate/outRate`) [src hyd:430-458]. The driver's rim angle sets the rack. The rack can only "fight back" through FFB torque on the rim.
- **Physical steering damper beams exist** in every steering part checked. In the Covet they are `//steering damper` beams with `beamDamp 70`, `beamDampFast 750` above 0.1 m/s, from the rack and tie rods to the subframe [src covetF:1409 (stock), :1492, :1575, :1673, :1771]. They resist fast rack motion, so they show up in the FFB as velocity-dependent force.
- **Smoothing is a windowed exponential smoother run every physics step.**
  - Code: `FFBsmooth:getWindow(clamp(force, ±10*curForceLimit), wheelFFBSmoothing, wheelFFBSmoothing2)`, with `wheelFFBSmoothing = smoothing*0.7` [src hyd:222-223, hyd:551].
  - The update step is `st += (sample - st) * 2/window` plus a very slow trend term (`window2 = max(5000,(500-0.7S)*100+5000)` samples) [src flt:567-584, hyd:23].
  - The code comment says it "must run at a constant rate, such as 2KHz" [src hyd:221].
- **The side-acceleration term is subtracted after smoothing**: `- GforceVelCoef * sensors.gx * GforceCoef`, with `GforceVelCoef = min(1, 1/(|wheelvel|+1))` [src hyd:223, hyd:390].
- **Soft compression and limit.** Above `0.9 × curForceLimit`, force is soft-compressed asymptotically toward the limit [src hyd:18, hyd:229-232]. The optional response-correction curve follows [src hyd:235, hyd:143-201].
- **Model-based damping comes next.** BeamNG fits the hardware's inertia (`FDmodel`: force vs wheel acceleration) and the self-centring stiffness (`Eqmodel`: force vs position). It adds a damping force with coefficient `min(5, 2*sqrt(sM*sK))`, which is critical damping of that mass-spring, only when force and displacement share a sign [src hyd:56-57, hyd:237-257]. This is an anti-oscillation stabiliser, not a model of a real steering damper.
- **Soft lock, clamp, send.** Then come the soft lock and clamp [src hyd:259-270]. Finally `sendForceFeedbackFun(obj, FFBID, forceAtDriver, 0, 0, 0)`: **only a constant-force torque is sent.** The damper, inertia and friction arguments are 0 [src hyd:274].
- **Force scale.** `FFmax = 10` means 100% of device torque [src hyd:8, hyd:17].
- **Speed blend.** `wheelFFBForceCoefCurrent = lerp(forceCoef/10, forceCoef, clamp(max(airspeed,|wheelspeed|)/(5/3.6), 0, 1))` when "Reduce strength while parked" is on [src hyd:393-394, hyd:550]. It is zeroed while the AI drives [src hyd:396-398].
- **Per-vehicle override.** A vehicle's steering hydro can override `lowspeedCoef` with `lowspeedCoefFFB` [src inp:166-173, hyd:546-549].
- **Safety torque.** `wheelFFBForceLimit = FFmax * clamp(torqueDesired/torqueCurrent, 0.1, 1)`. These are the binding's "Safety torque" and "Current torque" [src hyd:543-544].
  - The tooltip says to enter in "Current torque" the N·m currently selected in the wheel software, and that the sim "will not exceed the specified Safety torque". It also notes "around 4Nm for adults" [src `GAME/locales/translations/en-US/main.translation.json`, key `ui.controls.ffb.torque.tooltip`].

**Power steering controller**

- **Formula** [src ps:22-28]:
  - `coef = max(strengthRange * max(min(wheelspeed, speedFast) - speedSlow, 0)/speedRange + strengthSlow, 0)`
  - `coef = max(coef + constantOffset, 0)`
  - `hydros.wheelPowerSteeringCoef = coef`
- **Defaults** are `strengthFast/Slow = 1`, `speedSlow/Fast = 0` and `constantOffset = -0.2`.
- **The speed ramp only runs** if `speedRange > 0 and strengthRange > 0` [src ps:34-48]. Otherwise the coefficient is a constant `1 + constantOffset`. With no controller at all it stays 1 [src hyd:16].
- **Official doc:** "used to simulate the effects of power steering on the forces at the steering wheel. **It only affects the strength of force feedback.**" Speeds are in m/s. The example uses `strengthFast 1, strengthSlow 0.10, speedSlow 2, speedFast 20, constantOffset -0.05` (page modified Jan 24, 2025) — [BeamNG doc: Power Steering controller](https://documentation.beamng.com/modding/vehicle/vehicle_system/controller/driversafetyelectronics/powersteering/).
- **Vanilla parts.**
  - Covet "Power Steering" is `strengthSlow 0.13, strengthFast 1, speedSlow 2 m/s, speedFast 20 m/s, constantOffset -0.05` [src covetF:1802-1813].
  - Bastion and ETK800 offer two variants:
    - "Power Steering" `{"constantOffset":-0.25}` is a constant 0.75 gain.
    - "Adaptive Power Steering" uses the speed ramp with `strengthSlow 0.12` [src `bastion.zip:bastion_suspension_F.jbeam` ~L27329-27352; `etk800.zip` same pattern].
  - Other cars use the speed ramp with `strengthSlow` 0.09–0.13 (sunburst2, sbr, scintilla, vivace, bx, pessima, moonhawk, barstow, midsize, etkc, autobello; the pickup uses `strengthFast 0.88`) [src grep of all vehicle zips].
- **Resulting Covet adaptive gain [inf, from ps:22-28]:** 0.08 at ≤7.2 km/h, 0.47 at 36 km/h, and 0.95 at ≥72 km/h, linear in between. Combined with lowspeedCoef (×0.1 at standstill), a parked car gets about 0.8% of the at-speed gain.
- **No vanilla config installs it.**
  - Every Covet (40), Bastion (20), Vivace (55), ETK800 (29) and BX (36) `.pc` sets its `*_power_steering` slot to `""`.
  - Across all vanilla `.pc` files, the slot is only ever `""` or `"none"`; the one exception is the Percheron's separate pump part [src scan of all `content/vehicles/*.zip` `.pc` files].
  - Slot defaults are `""` (for example `["covet_power_steering", ..., "", "Power Steering"]`) [src covetF:1366].
- **BeamNG's troubleshooting guide says to leave it off.** Under "It's advisable to reduce latencies as much as possible" it lists: "**Verify Power Steering is not installed in current vehicle (see Ctrl+W Parts menu)**" — [BeamNG Input Troubleshooting Guide PDF](https://documentation.beamng.com/support/hardware/steering_wheel_common_problems/Input_troubleshooting_guide.pdf).

**Per-car strength levers**

- **`$ffbstrength` is a per-car tuning variable** defined in each car's main jbeam: `["$ffbstrength","range","","Chassis",1,0.5,1.5,"Setup-Specific Force Feedback Multiplier","Scales the force feedback strength for THIS SETUP ONLY"]` [src `covet.zip:vehicles/covet/covet.jbeam` L29; `bastion.zip:bastion.jbeam` L27].
- Every steering part's FFBcoef is `$=$ffbstrength*k` [src covetF:1437].
- Configs use it. For example, `sbr/drift.pc` sets 1.5 and `sbr/electric_800.pc` sets 0.78 [src sbr.zip .pc files].

**Electric vs hydraulic**

- The only hydraulic steering pump in vanilla is the Percheron's `percheron_power_steering_pump`. It is a `hydraulicPump` powertrain device on `mainEngine` [src `percheron.zip`, ~L82349-82363].
- It drives only the **rear tag and pusher-axle steering cylinders** (`["hydraulicCylinder","steerPusher","steeringPump",...]`), not the front FFB steering [src percheron.zip ~L44887, ~L47578].
- The pickup's "Hydraulic Steering" is just a desert-truck rack-geometry part [src `pickup.zip` ~L19989].
- So no vanilla FFB path differs between EPAS and HPAS.

**Per-car FFB coefficients for the stand-in cars and the user's mods** (stock steering part first; `k` in `FFBcoef = $ffbstrength*k`; lock is half-range in degrees) [src steering parts in each zip, e.g. covetF:1357-1437]

| Car (stand-in for) | Stock steering k / lock | Other steering parts (k) |
|---|---|---|
| covet (Civic/Fiesta) | 9.5 / 540 | MR 12, quick 9, race 7.7, rally 8 |
| sunburst2 (Focus ST/WRX) | 9 / 510 | race 9, rally 9.5–11.5, drift 12 |
| bastion (S650-like) | 8 / 495 | GT sport 7.5, drift 10, race 6 |
| sbr (986-like) | 20 / 470 | quick 18, drift 15 |
| bx | 9 / 550 | sport 9, race 7, drift 9–10 |
| vivace | 7.5 / 560 | quick 7, race 6, rally 10 |
| etk800 / etkc | 10 / 510 ; 6 / 510 | 9.5–11 ; 6.5–14 |
| scintilla | 13 / 414 | — |
| BMW_E36 mod (user) | 10 / 612 | M3 10 (576), race 10.5, drift 12 |
| mate30 E30 mod (user) | 10 / 550 | quick 10, race/rally 10.5, drift 9 |

- The user's E36 mod also has a Power Steering part (adaptive values, `strengthSlow 0.12`). Some of its configs install it (`316i-coupe-grandma.pc`, `316i_19.pc`, `316i_uk.pc`) and others don't (`316i.pc`) [src `USER/mods/bmwe36_revamp_adamplg.zip`].

**Built-in monitoring**

- `hydros.forceAtWheelNorm` (post-compression), `forceAtDriverNorm` (post damping, soft lock and clamp) and `curForceLimitNorm` are streamed to the UI [src hyd:277-279, hyd:284; gs:111-114].

### Inferences
- **What BeamNG's native FFB does include [inf]:**
  - Caster and pneumatic-trail self-aligning torque.
  - Scrub at parking.
  - Bump kickback and torque steer through the tie rods.
  - Load transfer.
  - Physical rack damping.
- **What it leaves out:**
  - Any assist boost curve: the rim torque is linear in rack force.
  - Steering column and gear friction, and hysteresis.
  - EPAS motor inertia and filtering.
  - Hydraulic valve characteristics.
  - Active return and damping algorithms.
  - Any difference between assist types.
- **The vanilla "power steering" is not an assist model.** It is a speed-scheduled FFB gain: lighter when slow, near-unassisted gain when fast. Since vanilla configs don't install it, a stock car in BeamNG feels like an **unassisted rack with constant gain** (apart from the global parking reduction).
- **FFBcoef values are designer-normalised per car, not physical.** The SBR is k=20 and the ETKC is k=6. So "forceCoef 280" does not mean the same N·m per g on every car. Matching real torques needs a per-car calibration (Q5).
- **Smoothing as a filter.** With α = 2/(0.7·S) per 0.5 ms step, the main smoother is close to a first-order low-pass with τ ≈ 0.175·S ms, so the corner frequency is about 1/(2π·0.175·S ms) [inf]:

  | Smoothing S | Corner (approx.) |
  |---|---|
  | 25 | 36 Hz |
  | 50 | 18 Hz |
  | 100 (user) | 9 Hz |
  | 150 | 6 Hz |

  At the user's 100, a 20 Hz bump or kickback component reaches the rim at about 41% amplitude and 40 Hz at about 22%. The trend term only matters on a time scale of seconds and is ignored here. **The user's current setting already makes every car feel like a filtered EPAS car.**
- Because only constant force is sent, MOZA's "game damper/friction/inertia/spring gain" settings (Boxflat `main-set-*-gain`) should have no effect in BeamNG. Only the base's own natural damper, friction and inertia apply [inf from hyd:274].

### Gaps
- The bindings UI's slider range for Current and Safety torque sits in a compiled UI bundle that I could not parse. The tooltip says it is entered in N·m.
- Why BeamNG's guide associates the power-steering part with *latency* is not explained by 0.40.6 Lua, where it is a pure gain. It may be a legacy recommendation.
- I did not compute the absolute N·m-per-g of the native force for any car. That needs a calibration drive (Q5).

---

## Q2. What do real EPAS and hydraulic systems feel like in numbers, and where does BeamNG fall short?

### Takeaway
Real power steering is **strongly degressive**: torque climbs steeply in the first ~0.1 g and then flattens. Typical figures are about 2.4–2.8 N·m at 0.1 g, about 3.6 N·m at 0.3 g, and about 20 N·m/g gradient at centre falling to about 8–10 N·m/g at 0.1 g. On top of that sit about 1–1.6 N·m of friction at centre and parking effort around 3.7–4.5 N·m. Torque gets *heavier* with road speed and is designed to *fall* beyond about 0.65 g.

EPAS adds motor inertia and deliberate filtering: closed-loop haptic bandwidth is about 6–20 Hz, while hydraulic systems are "passive, high bandwidth." BeamNG's native rim torque is roughly linear in rack force and has no friction. With the vanilla adaptive part it is almost weightless when parking. So BeamNG misses on-centre weight, parking effort, friction and the EPAS-versus-hydraulic texture difference. It captures the physics-driven self-aligning torque, including some drop-off.

### Cited Findings

**On-centre and steady-state metrics (real cars)**

- Norman's (1984) typical values for a mid-size front-drive power-steered "foreign" car, and Higuchi & Sakai's 51 European and Japanese cars (2000s) [paper] — [Chevatco, *Exploration of steering feel*, KTH 2015, Table 1](https://www.diva-portal.org/smash/get/diva2:854670/FULLTEXT01.pdf):

  | Metric | Norman | Higuchi & Sakai |
  |---|---|---|
  | Torque at 0 g (friction indicator) | 0.9 N·m | 1.6 N·m |
  | Gradient at 0 g | 20 N·m/g | 20.8 N·m/g |
  | Torque at 0.1 g | 2.43 N·m | 2.84 N·m |
  | Gradient at 0.1 g | 7.9 N·m/g | 10.2 N·m/g |

- Same source:
  - "Without power steering, vehicle mass and steering ratio are identified as having the largest effect on the steering torque. With power steering added... it becomes the dominating factor in shaping the steering wheel torque."
  - EPS "are perceived as inferior" in feel because "the motor has more inertia compared with a purely hydraulic power steering, the steering torque feedback lags somewhat."
- "Realistic range" at 60 mph, citing Salaani et al., with a 1973 kg steer-by-wire test car [paper] — [Balachandran & Gerdes, IEEE/ASME T-Mech 2014, Table III](https://ddl.stanford.edu/sites/g/files/sbiybj25996/files/media/file/2014_ieeetm_balachandran_designingsteeringfeelforsbwvehiclesusingobjectivemeasures_0.pdf):

  | Measure | Realistic range | X1 test car |
  |---|---|---|
  | On-centre feel (gradient over ±0.05 g) | 7–33 N·m/g | 17 at 60 mph; 22–23 at 25 mph |
  | Sensitivity | 0.27–1.42 g/100° | — |
  | Linearity | 6–121 % | 25 % |
  | Returnability | 0.01–0.13 g | — |

  - Linearity is the 0.1–0.15 g gradient divided by the on-centre gradient. "A larger linearity indicat[es] a lower power assist effect and a clearer feel of tire dynamics."
- EPS assist-curve design (Li et al., AMEE 2017) [paper] — [Design of Assistance Characteristics Curve for EPS](https://www.atlantis-press.com/article/25883937.pdf):
  - Targets at 100 km/h are **2.6 N·m at 0.1 g** and **3.6 N·m at 0.3 g**.
  - Torque is linear over 0.1–0.42 g, nonlinear over 0.42–0.65 g, and "decreases when lateral acceleration is greater than 0.65g".
  - In parking, "the maximum steering wheel torque should be less than **4.5 Nm**". The test car measured **3.73 N·m at 70% of maximum steering angle at 10 km/h**.
  - Test vs target: gradient at 0 of 1.87 vs 1.97 N·m/(m/s²), about 18–19 N·m/g; torque at 1 m/s² of 1.95 vs 2.04 N·m; frictional loss of 7.91° vs 5.48°.
  - In the speed sweep, "steering wheel torque increases linearly with the vehicle speed increasing" over 20–90 km/h.
- Round-1 data (not repeated in detail), from a Volvo EPAS measurement: about 2.2–3.0 N·m peak at a standstill, hysteresis around 1 N·m, and 8 N·m judged enough as an end-stop [paper, Bergström & Jansson, Chalmers 2023, cited in `per_car_steering_shifter_brake.md` Q4].

**EPAS vs hydraulic dynamics**

- Chugh, Bruzelius, Klomp et al., AVEC 2018 (Chalmers/Volvo) [paper] — [Comparison of Steering Feel Control Strategies in EPAS](https://research.chalmers.se/publication/504620/file/504620_Fulltext.pdf):
  - Rack-mounted EPAS motor inertia "contributes to an additional impedance... the system bandwidth is reduced". This is "a fundamental difference to the passive response (or high bandwidth) of the hydraulic assisted system".
  - Open-loop EPAS uses "non-linear basic assist, inertia compensation, active damping... The aim is to replicate the hydraulic assisted system. This is achieved typically for lower frequencies".
  - Closed-loop controllers "attenuate the road disturbances".
  - Achieved haptic bandwidth is about **20 Hz** with torque control, and about **11 Hz (6 Hz with driver arms)** with position control.
  - Yaw and rack eigenfrequencies are about 1–2 Hz and 2–3 Hz at 75 km/h.
- Power steering history and EPS feel [doc/encyclopedic] — [Wikipedia: Power steering](https://en.wikipedia.org/wiki/Power_steering):
  - Modern hydraulic systems use "an electronic control valve to reduce the hydraulic supply pressure as the vehicle's speed increases".
  - EPS "give more assistance as the vehicle slows down, and less at faster speeds".
  - Early EPS had an "unnatural steering feel of the motor caused by the inertia".
  - A 1999 study found drivers expect feedback torque to rise with speed.
- Self-aligning torque [doc] — [Wikipedia: Self aligning torque](https://en.wikipedia.org/wiki/Self_aligning_torque): it "reaches a maximum at 2–4 degrees of slip" for production tyres and "falls to zero as the tire reaches its maximum lateral force capability".
- Porsche 997 (hydraulic) to 991 (EPS) [forum/blog; no date, no engineer quotes, unsourced "telemetry" claims] — [drivin911](https://www.drivin911.com/knowledge-articles/hydraulic-vs-electric-steering-porsche-911): EPS filters "high-frequency vibration", tyre micro-texture and rack chatter. Early 991 calibration reduced kickback at the cost of micro-feedback. Assist varies with speed, mode, steering velocity and lateral g.
- Owners' phrasing [forum]: "the hydraulic steering moves in your hand with the road while the electric steering is extremely precise" — [r/Porsche thread](https://www.reddit.com/r/Porsche/comments/17tsfzz/what_are_the_pros_and_cons_of_owning_a_9972_and_a/) (search snippet).

**Car-specific facts (new this round)**

- **Mustang S650:** steering type is "**Selectable-Effort Electric Power Assisted (EPAS)** rack-and-pinion", with steering modes **Normal, Comfort, Sport**, 15.5:1, and a 37.8 ft turning circle [doc] — [Ford 2026 Mustang Technical Specs PDF](https://www.fromtheroad.ford.com/content/dam/fordmediasite/us/en/library/2026/specs/2026_Mustang_Technical_Specs.pdf). This closes a round-1 gap.
- **Civic Type R FL5:** "Dual-Pinion, Variable-Ratio Electric Power Steering (EPS)", 2.10 turns, 11.6:1 [doc] — [Honda 2023 Type R specs](https://hondanews.com/en-US/honda-automobiles/releases/2023-honda-civic-type-r-specifications-features). Per drive mode [doc] — [Honda Info Center, 4-Mode Drive System](https://www.hondainfocenter.com/2023/Civic-Type-R/Feature-Guide/Engine-Chassis-Features/4-Mode-Drive-System/):

  | Mode | Steering assist | Honda's description |
  |---|---|---|
  | Comfort | High | "EPS lightens up the required effort" |
  | Sport | Medium | "direct, linear feel" |
  | +R | Low | "EPS firms up and delivers maximum road feel" |

- **MX-5 ND3 (2024):**
  - "A new steering rack with revised EPAS calibration". The rack is "a bit slower just off-center", and the steering is "less sensitive" [forum/review] — [The Drive 2024 MX-5 first drive](https://www.thedrive.com/car-reviews/2024-mazda-mx-5-miata-first-drive-review).
  - J.D. Power reports Mazda "reduced the amount of friction in the column" (search-result snippet only, not fetched) — [J.D. Power 2025 MX-5 RF](https://www.jdpower.com/cars/2025/mazda/mx-5-miata-rf).
  - Earlier ND reviews were split. One cites a "lack of self-centring" (search-result snippet only).
- **Focus ST, Fiesta ST, Civic Si FE1 and GR86** are EPAS, and the S650 was described as "light and dead-feeling". All from round 1, not repeated.
- **986 Boxster, E36 and E30** are hydraulic, the **AE86** is a manual or PS rack, and the **S2000** is EPS, as given in the coordinator's brief. Round 1 sourced the AE86 rack. I did not find a primary source this round for the 986, E36 or E30 assist type, or for the S2000's EPS.

**BeamNG players' experience [forum]**

- With side-acceleration strength at 0%, "you strictly feel the traction of the tires, with the wheel going light when you enter understeer or oversteer" — [Brian Koponen, BeamNG T300 settings, Feb 26 2026](https://www.briankoponen.com/beamng-drive-thrustmaster-tx-t300-settings/).
- One player reports "the more you raise side acceleration feedback the less the forces drop off with understeer" — [More immersive FFB thread](https://beamng.com/goto/post?id=1809851).
- A modder calls the default grip-change signalling "almost nonexistent" (BravoNovemberZulu, Mar 4 2026) — [beamng.com thread 108937](https://www.beamng.com/threads/working-on-ffb-mod-lost-help.108937/).
- Adaptive power steering at low speed is "very light, like im not steering a car at all" (G29, Dec 22 2021) — [Steam discussion](https://steamcommunity.com/app/284160/discussions/0/3199243212164604495/).
- A player says power-steering cars produce "almost no centering force" below 10 km/h even at max FFB, confirmed with the FFB visualiser. A reply suggests using "lower FFB strength while parked" instead of power steering. No BeamNG staff replied (May 5 2025) — [beamng.com thread 104510](https://www.beamng.com/threads/default-power-steering-settings-and-force-feedback-optimization.104510/).
- BeamNG's own guide warns that "AWD/FWD vehicles (specially the powerful ones) can show excessive torque-steer under throttle" — [BeamNG troubleshooting PDF](https://documentation.beamng.com/support/hardware/steering_wheel_common_problems/Input_troubleshooting_guide.pdf).

### Inferences
- **Degressivity is the biggest single gap [inf].**
  - Real torque goes from 0 to about 2.6 N·m by 0.1 g, then adds only about 1 N·m more by 0.3 g (EPS paper), so linearity is about 25–50%.
  - BeamNG's rim torque is close to proportional to rack force, which is roughly linear in lateral g until the tyre saturates.
  - If you tune forceCoef so mid-corner feels right, on-centre feels vague or "dead". If you tune on-centre, mid-corner clips.
  - A degressive output map fixes this (Q4/Q5).
- **Parking and low speed [inf].** Real EPAS parking effort is about 3.7–4.5 N·m, higher than highway on-centre effort. In BeamNG, `lowspeedCoef` (×0.1) plus any adaptive power-steering part (×0.08) makes parking almost weightless. The forum reports above agree.
- **Friction and hysteresis [inf].** Real systems have about 0.9–1.6 N·m at 0 g and about 1 N·m of hysteresis. BeamNG has none, apart from the MOZA base's own friction (5%, unknown N·m). This is part of why the wheel wanders and oscillates hands-off, and why on-centre lacks "stiction".
- **EPAS vs hydraulic character [inf].** The physically grounded difference is in **bandwidth and filtering** (EPAS attenuates above roughly 6–20 Hz; hydraulic passes kickback and texture), in **friction** (EPAS gear and column), and in **assist scheduling**. EPAS is software-scheduled with speed and drive mode. Engine-driven hydraulic assist is mostly speed-flat, unless it has an electronic valve.
  - BeamNG has one global smoothing setting, so it cannot give a Mustang a muted feel and an E36 a lively one at the same time.
- **Self-aligning-torque drop-off [inf].** BeamNG's native force does include an emergent drop as the tyres saturate, and reviewers feel it with side-acceleration at 0. It is lost when:
  - forces sit in the soft-compression zone (above 90% of the limit) or are clipped;
  - side-acceleration is raised (it adds a lateral-g term that keeps rising);
  - smoothing is high (the drop is low-frequency, so it survives smoothing, but kickback cues do not).

### Gaps
- There are no published rim-torque curves (N·m vs g or vs speed) for any of the user's cars. Ford, Honda, Mazda and Porsche publish only modes and ratios.
- I found no measured friction or bandwidth numbers for hydraulic sports-car racks (986, E36). The "high bandwidth" of hydraulics is stated qualitatively (Chugh et al.).
- I found no quantified torque at the grip limit (around 0.8–1 g) for sports cars. The EPS paper's car peaks at about 0.65 g, but the peak value is in a figure that was not extracted.

---

## Q3. Which existing BeamNG mods change steering or FFB character, and what do they actually do?

### Takeaway
None of them models EPAS-versus-hydraulic character. They fall into four groups:
- **Speed-gain power-steering parts** (Adjustable Power Steering 22620, Automatic Power Steering Adder 21172). Both just install or expose the vanilla speed-ramp gain.
- **Strength UI** (Experimental Force Feedback Mod 39163). It sets forceCoef.
- **Synthetic effects** (EnvyFFB 40147). It adds drift, understeer and pre-slip "spring" forces through `setExternalForce`.
- **Side-g and filter hacks** (More immersive FFB, FFB mod 2021, On The Edge FFB, Custom FFB Effects, FFB Oscillation Fix). These double or remap lateral g, add an EQ, or remove the soft lock, often by editing `hydros.lua`.

I verified the code of the four repository mods by downloading them to the scratchpad and reading them.

### Cited Findings

| Mod (link) | Author, version, date | What it actually changes (verified) | EPAS/HPAS? |
|---|---|---|---|
| [Adjustable Power Steering (22620)](https://www.beamng.com/resources/adjustable-power-steering.22620/) | DieMysterY, v1.0, May 18 2022; 10,897 downloads | One jbeam part per car in the `*_power_steering` slot, using the vanilla controller. Speed ramp is 0 to 27.78 m/s (100 km/h). Tuning sliders: "Slow Response" (`strengthSlow`, 0–1, default 0.1), "Fast Response" (`strengthFast`, 0.01–1, default 1, "must be higher than Slow"), and "Dampening" (actually `constantOffset`, −1–0, default −0.2) [src `vehicles/bastion/bastion_power_steering_adjustable.jbeam` in mod zip] | No. Gain only; "Dampening" is a mislabelled constant subtraction |
| [Automatic Power Steering Adder (21172)](https://www.beamng.com/resources/automatic-power-steering-adder.21172/) | angelo234, v1.06 (repo shows Apr 28 2025 update); 32,705 downloads; "Useful for FFB wheel users!" | GE extension. On vehicle spawn it walks the parts tree, fills any empty `power_steering` slot (preferring `*_power_steering_adaptive`) and respawns. Settings live in `settings/power_steering_adder_angelo234/settings.json` [src `scripts/power_steering_adder_angelo234/extension.lua`] | No. Installs the vanilla gain parts |
| [Experimental Force Feedback Mod (39163)](https://www.beamng.com/resources/39163/) | GlEdErS / ZOMVL, v1.0, Aug 21 2026 | UI app. Calls `hydros.getFFBConfig()` / `setFFBConfig({forceCoef=x})` from the GE side, re-applies on reset, plus tyre-pressure presets through Tuning vars [src `lua/ge/extensions/zomvl/forceFeedback.lua` L42-66, L89-90] | No. Global strength only |
| [EnvyFFB – Drift FFB (40147)](https://beamng.com/resources/envyffb-drift-force-feedback.40147/) | KirillEnvy, v1.0, Nov 3 2026 | Vehicle extension (auto-loaded) running at physics rate. Wraps `hydros.setExternalForce` with a mixer [src EnvyFFB.lua L292-316]. Adds forces from body slip, rear slip, yaw, "pre-slip", load feedback, and front-slip understeer bands (1.5–18°, multipliers 1.08 to 0.10, applied to its own spring) [src L12-120, L512-578, L956-966]. Divides by `hydros.wheelFFBForceCoefCurrent` so its output ignores forceCoef [src L286, L669, L994]. Page advice: in-game strength 1.5–2× lower, smoothing minimum, lock strength 0% | No. Drift and understeer cues, not assist character |
| [More immersive FFB (forum)](https://beamng.com/goto/post?id=1809851) | Brother_Dave, Jan–Feb 2025 | Users report it multiplies lateral g by 2 in the side-acceleration term (`... - GforceVelCoef*(2*sensors.gx)*GforceCoef`). Later builds tried to map longitudinal forces | No |
| [FFB mod (2021)](https://www.beamng.com/threads/ffb-mod.83708/) | Brother_Dave, Dec 20 2021 | UI change letting side-acceleration feedback go to 350% (vanilla max 20%) | No |
| [On The Edge FFB](https://beamng.com/posts/1725100) | Brother_Dave, May 2024 | Swaps `sensors.gx` for `gy` in the side-acceleration term. The author later wrote "VANILLA IS BETTER, KEEP VANILLA" | No |
| [Custom FFB Effects](https://beamng.com/goto/post?id=1903193) | Esquisita, Jan 2026 (LLM-written) | **Edits `hydros.lua`** to add `rawAdd/rawGain` hooks. Adds engine rumble, gearshift kick, and a low-speed "EQ" damping that is off above about 50 km/h. A user's EQ example uses a 60 Hz crossover, LF gain 1.5, HF gain 0.15. Speed-dependent damping attempts "did not work". The author says it is outdated | No, but its EQ idea is relevant |
| [FFB Oscillation Fix](https://www.beamng.com/posts/1915289/) | BadmanTru 2, Dec 2025–Jan 2026 | Removes soft-lock counter-force; "rework of slip factors". A later suggestion lowers a front-suspension SUPPORT beam's precompression instead | No |
| Elfin T5 `powerSteeringVariableRatio.lua` (user's installed mod) | fillman86 | Each `updateGFX`, scales `electrics.values.steering_input` by `lerp(centerRatio, outerRatio, |input|)` and sets `wheelPowerSteeringCoef = 1 + constantOffset` [src `USER/mods/fillman86_elfin_t5.zip:vehicles/elfint5/lua/controller/powerSteeringVariableRatio.lua` L12-29] | No. A variable-ratio kinematics example |

- Other search hits: "Advanced Steering" (24284) targets controllers and keyboards, not wheels; "VOX Drift Correction" (38748) is a drift assist (search snippets). I found no mod named or described as EPS, electric or hydraulic steering character. Searches covered beamng.com resources and forums, Steam and Reddit via the websearch helper.

### Inferences
- **The two power-steering mods make BeamNG lighter at low speed and do nothing for character [inf].** Players who install them get the "weightless when parking" complaint. They also contradict BeamNG's own advice to leave power steering uninstalled.
- **Coverage and value [inf].** Adjustable Power Steering covers 28 vehicles. Four of them (coupe, hatch, semi, old sunburst) no longer exist in 0.40.6. It lacks covet, sunburst2, bx and scintilla [src comparison of mod zip vs `content/vehicles`]. Its only real value is a per-car tunable speed ramp.
- **EnvyFFB shows the cleanest upgrade-safe hook pattern** [inf]:
  - an auto-loaded vehicle extension;
  - `enablePhysicsStepHook()` with `M.onPhysicsStep` [src EnvyFFB.lua L1010, L1289, L1357];
  - additive force through `setExternalForce`, normalised by `wheelFFBForceCoefCurrent`.

  Our mod should copy that pattern and not edit `hydros.lua`, which is how Custom FFB Effects and the side-g mods work.

### Gaps
- I did not download the forum-attachment mods (More immersive FFB, Custom FFB Effects, Oscillation Fix). Their descriptions come from thread text.
- The Adder's repo page lists both a Jan 2022 first release and an Apr 2025 update, while its `info.json` timestamp is Dec 2022. The version history is ambiguous.

---

## Q4. Design: a vehicle-Lua mod that gives each car an EPAS or hydraulic steering character (hook points, formula, per-car profiles)

### Takeaway
This is feasible without touching `hydros.lua`. Every physics step (2 kHz), immediately before `FFBcalc`, the mod:
1. reads the native rack term through the existing `hydros.testHook`;
2. sets `wheelPowerSteeringCoef = 0`;
3. sends its own shaped torque through `setExternalForce`.

The shaped torque combines a speed-scheduled degressive assist map, an EPAS low-pass on road detail (hydraulic passes it through), Coulomb friction and hysteresis, and a dissipative low-speed scrub for parking effort. The parameters are per car, keyed on `v.data.vehicleDirectory`. All forces are specified in "ES-rim N·m" and converted to BeamNG units.

### Cited Findings (hook points, all [src])

| Hook | Location | Why it matters |
|---|---|---|
| `M.wheelPowerSteeringCoef` (public, read live) | hyd:16; used at hyd:213 | Multiplies only the native rack term. Set it to 0 to take over |
| `setExternalForce(f)` → `externalForce` | hyd:134-136, hyd:779; used at hyd:213 | Additive term inside the `wheelFFBForceCoefCurrent` gain, but outside FFBcoef and power steering |
| `M.testHook(dtSim, simWheelPos_avg, hydroPos_avg)` | hyd:464-466, called just before `FFBcalc` at hyd:470 | Called every physics step whenever steering hydros exist. `simWheelPos - hydroPos` here equals the native `wheelDispl` (shDif/count, hyd:461-462). Return values: `runFFBCalc` is honoured; the returned `hydroPos` is ignored (shDif was computed before). Only `vehicle/extensions/inputTests.lua` uses it (L475, L478), so chain it |
| `M.wheelFFBForceCoefCurrent` | hyd:15, recomputed each `updateGFX` at hyd:393-394, 0 when AI drives (hyd:396-398) | Divide the injected force by it so effects are independent of forceCoef and lowspeedCoef (EnvyFFB does this) |
| `vehicleFFBForceCoef = FFBcoef*1.2` | hyd:604-606 (`v.data.input.FFBcoef`) | Converts `wheelDispl` into native force units |
| `setFFBConfig({smoothing=, forceCoef=, softlockForce=, gforceCoef=})` | hyd:498-511 | Runtime per-car changes. Calls `turnOffFFBInterfaces()`, so use it once at spawn only. `onFFBConfigChanged` resets it from bindings (hyd:551) |
| Response curve | hyd:143-201, hyd:235, hyd:554-558 (binding `responseCorrected`, `responseCurve`) | A global, no-code static output map |
| Steering lock, for wheel speed in °/s | `v.data.input.steeringWheelLock` (inp:148-183) | `ω_deg = d(simWheelPos)/dt × lock` |
| Speed | `electrics.values.wheelspeed`, `airspeed` (m/s) | Used by ps:23 and hyd:393 |
| Sign convention | hyd:253 (damping adds `+c·Δpos`), hyd:262-267 (soft lock pushes back with `+sign(pos)`) | **Positive force resists positive motion and position.** A resistive friction term is therefore `+F·tanh(ω/ω0)`. Verify on hardware |
| Telemetry for calibration | hyd:277-279; gs:111-114 | FFB Graph and Steering Position apps (Q5) |
| Auto-load pattern | EnvyFFB: `lua/vehicle/extensions/auto/EnvyFFBAuto.lua` → `extensions.load("EnvyFFB")`; `enablePhysicsStepHook()` (defined at `GAME/lua/vehicle/main.lua:65`) | Known-working distribution layout |

- The vanilla power-steering controller writes `wheelPowerSteeringCoef` in `updateGFX` (about 60 Hz) [src ps:22-28]. A `testHook` write at 2 kHz, made just before `FFBcalc`, wins every physics step [inf].

### Inferences (the design)

**Force formula** [inf; all `T_*` in N·m at the ES rim; `T_max = 5.5 N·m × base torque% × base FFB%`, which is 5.5 for the user]

Per physics step (dt = 0.5 ms), inside the chained `testHook`:

1. **Native rim torque**
   - `T_nat = C · kv · (simPos − hydroPos) · T_max / FFmax`
   - where `C = hydros.wheelFFBForceCoefCurrent`, `kv = 1.2·v.data.input.FFBcoef` and `FFmax = 10`.
   - This is what vanilla would send.
2. **Speed schedule (assist vs speed)**
   - `s = smoothstep(v1, v2, wheelspeed)`, then `G = lerp(gPark, 1, s)`.
   - EPAS: heavier with speed (Li et al.; Wikipedia).
   - Engine-driven hydraulic: nearly flat.
3. **Degressive "boost curve"**
   - `T_ast = G · [ Tk·tanh(a·T_nat/Tk) + b·T_nat ]`, with `a = k0·(1−lin)` and `b = k0·lin`.
   - The on-centre slope is `k0`, and the slope beyond the knee is `lin·k0`.
   - Real linearity is about 0.25–0.5 (Norman 7.9/20 = 0.40; Higuchi–Sakai 0.49; EPS paper about 0.26; X1 0.25).
   - A manual rack has `lin = 1` (no knee).
   - The map is monotonic, so the native SAT drop-off is preserved, but it is compressed by `lin` in the flat zone. Keep `lin ≥ 0.3`.
4. **Bandwidth (EPAS vs hydraulic)**
   - `L += (T_ast − L)·dt/(τ+dt)`, with `τ = 1/(2π·fc)`.
   - `T_bw = L + h·(T_ast − L)`.
   - EPAS: fc of about 8–12 Hz and `h` of 0.15–0.5, from Chugh et al.'s 6–20 Hz haptic bandwidths.
   - Hydraulic or manual: `h = 1` (no extra filtering), with the global BeamNG smoothing lowered to about 30 (about 30 Hz).
5. **Friction and hysteresis (column and gear)**
   - `T_f = Tfric · tanh(ω_deg / ω0)`, with `ω0` of about 5–10 °/s for smooth stick-slip.
   - Real `T0g` is 0.9–1.6 N·m, times 0.757 for the rim, giving about **0.7–1.2 N·m on the ES**.
6. **Low-speed scrub (parking effort)**
   - `T_s = Tscrub · (1 − smoothstep(0, vScrub, wheelspeed)) · tanh(ω_deg/ω0s)`.
   - It is dissipative, so it cannot oscillate, unlike adding spring force at a standstill.
   - The real parking target is 3.7–4.5 N·m, times 0.757, giving about **2.8–3.4 N·m on the ES**.
7. **Optional trims**
   - Torque-steer compensation (Focus ST): `T_bw *= 1 − tsc·throttle·(1−s_hi)`.
   - Mode variants (S650 Comfort/Normal/Sport; FL5 Comfort/Sport/+R): scale `G` and `h`.
8. **Inject**
   - `hydros.wheelPowerSteeringCoef = 0`
   - `hydros.setExternalForce((T_bw + T_f + T_s) · FFmax / (T_max · C))`, skipping when `C == 0` (AI driving).

Downstream, vanilla still applies smoothing, compression, the optional response curve, model damping and the soft lock [src hyd:223-270]. So set the global smoothing low and let the profile do per-car filtering.

**Code skeleton** [inf; untested; file layout copied from EnvyFFB]

```lua
-- mods/unpacked/steerCharacter/lua/vehicle/extensions/auto/steerCharacterAuto.lua
local M = {}; M.onExtensionLoaded = function() extensions.load("steerCharacter") end; return M

-- mods/unpacked/steerCharacter/lua/vehicle/extensions/steerCharacter.lua
local M, FFMAX, TMAX = {}, 10, 5.5           -- TMAX = R5 N·m x base torque% x base ffb%
local P, prevHook, L, prevSim = nil, nil, 0, 0
local function smooth(a,b,x) local t=math.min(1,math.max(0,(x-a)/(b-a))) return t*t*(3-2*t) end
local function hook(dt, simPos, hydroPos)
  local run, hp = true, hydroPos
  if prevHook then run, hp = prevHook(dt, simPos, hydroPos) end
  local C = hydros.wheelFFBForceCoefCurrent
  if C <= 0 or dt <= 0 then return run, hp end
  local kv   = 1.2 * (v.data.input.FFBcoef or 1)
  local Tnat = C * kv * (simPos - hydroPos) * TMAX / FFMAX
  local vms  = math.abs(electrics.values.wheelspeed or 0)
  local s    = smooth(P.v1, P.v2, vms)
  local G    = P.gPark + (1 - P.gPark) * s
  local a, b = P.k0 * (1 - P.lin), P.k0 * P.lin
  local Tast = G * (P.Tk * math.tanh(a * Tnat / P.Tk) + b * Tnat)
  local tau  = P.fc > 0 and 1 / (2 * math.pi * P.fc) or 0
  L = L + (Tast - L) * dt / (tau + dt)
  local Tbw  = L + P.h * (Tast - L)
  local w    = (simPos - prevSim) / dt * v.data.input.steeringWheelLock; prevSim = simPos
  local Tf   = P.Tfric * math.tanh(w / P.w0)
  local Ts   = P.Tscrub * (1 - smooth(0, P.vScrub, vms)) * math.tanh(w / P.w0)
  hydros.wheelPowerSteeringCoef = 0
  hydros.setExternalForce((Tbw + Tf + Ts) * FFMAX / (TMAX * C))
  return run, hp
end
M.onInit/onExtensionLoaded: P = PROFILES[v.data.vehicleDirectory] or PROFILES.default
  prevHook = hydros.testHook; hydros.testHook = hook
M.onExtensionUnloaded: hydros.testHook = prevHook; hydros.wheelPowerSteeringCoef = 1; hydros.setExternalForce(0)
```

**Per-car starting profiles** [inf; starting values to tune with Q5's calibration; torques in ES-rim N·m]

| Real car | BeamNG key | Type | gPark, v1–v2 (km/h) | k0 / Tk / lin | fc / h | Tfric | Tscrub |
|---|---|---|---|---|---|---|---|
| S650 Normal | bastion | EPAS | 0.55, 10–100 | 1.0 / 1.6 / 0.25 | 8 Hz / 0.15 | 1.0 | 2.4 |
| S650 Comfort/Sport | bastion cfg | EPAS | G ×0.85 / ×1.15 | same | 8 / 0.15–0.25 | 1.0 | 2.2/2.6 |
| Type R FL5 Sport | covet (or mod) | EPAS 2-pinion | 0.6, 10–90 | 1.0 / 1.8 / 0.35 | 12 / 0.4 | 0.7 | 2.2 |
| Type R +R / Comfort | same | EPAS | G ×1.15 / ×0.85 | lin 0.4 / 0.3 | 12 / 0.5 ; 10 / 0.3 | 0.7 | 2.2 |
| Civic Si FE1 | covet | EPAS 2-pinion | 0.6, 10–90 | 1.0 / 1.6 / 0.3 | 10 / 0.3 | 0.8 | 2.0 |
| Focus ST | sunburst2 | EPAS + TSC | 0.6, 10–90 | 1.0 / 1.7 / 0.3 | 10 / 0.3 | 0.9 | 2.2 |
| Fiesta ST | covet | EPAS | 0.6, 10–90 | 1.0 / 1.6 / 0.35 | 12 / 0.45 | 0.8 | 1.8 |
| MX-5 ND1 / ND3 | (mod) | EPAS 2-pinion | 0.6, 10–90 | 1.0 / 1.4 / 0.3 | 10 / 0.3 | 1.2 / 0.8 | 1.6 |
| GR86 | (mod) | EPAS | 0.6, 10–90 | 1.0 / 1.6 / 0.35 | 12 / 0.4 | 0.8 | 1.8 |
| S2000 AP1 | (mod) | EPS | 0.6, 10–90 | 1.0 / 1.6 / 0.4 | 12 / 0.5 | 0.8 | 1.8 |
| 986 Boxster | sbr | hydraulic | 0.85, 0–30 | 1.0 / 2.2 / 0.55 | off / 1.0 | 0.6 | 2.6 |
| E36 | BMW_E36 | hydraulic | 0.85, 0–30 | 1.0 / 2.2 / 0.5 | off / 1.0 | 0.6 | 2.6 |
| E30 | mate30 | hydraulic | 0.85, 0–30 | 1.0 / 2.4 / 0.55 | off / 1.0 | 0.7 | 2.8 |
| AE86 manual rack | (mod) | none | 1.0, flat | 1.0 / – / 1.0 | off / 1.0 | 0.5 | 4.0 cap |

- **Where the numbers come from:**
  - Friction is scaled from T0g of 0.9–1.6 N·m. ND1 gets more because of the reported column friction; ND3 gets less because of the reported reduction.
  - Scrub is scaled from 3.7–4.5 N·m of EPAS parking effort.
  - EPAS fc and h come from Chugh et al.'s 6–20 Hz. The S650 gets lower h because it is "light and dead-feeling". FL5 +R gets higher h ("maximum road feel") and higher G (assist "Low").
  - Hydraulic gPark is near 1 because an engine-driven pump gives roughly constant assist. That part is a general-engineering assumption, not sourced.
  - The AE86's real unassisted parking effort cannot be reached: the cap is 4.0 N·m, about 73% of 5.5.
- **Mode variants.** The S650 and FL5 modes can be separate BeamNG configs (`.pc`) with the profile chosen per config. Key on `v.config.partConfigFilename` if that is available in vehicle Lua; I did not verify it, which is why `v.data.vehicleDirectory` is the verified key (hyd:588).
- **Global settings to pair with the mod:**
  - BeamNG smoothing about 30, or 50 if low-speed buzz returns. Hydraulic profiles then pass texture, while EPAS profiles filter it themselves.
  - Keep lowspeedCoef on. The mod's terms are normalised by C, so they are unaffected.
  - Leave the vanilla power-steering slot empty. Don't run EnvyFFB at the same time, since both drive `setExternalForce`.
  - MOZA friction about 0–5% so friction is set per car in the mod.
- **Hydraulic kickback emphasis (optional):** `h` slightly above 1 for 986/E36 (1.1–1.2), or a global MOZA EQ lift at 15–40 Hz (Q5).
- **Risks:**
  - `testHook` is a test interface, not a documented API, so a game update could change it. A fallback is `enablePhysicsStepHook` plus `onPhysicsStep`, but its ordering relative to `hydros.update` was not verified.
  - 2 kHz Lua must stay allocation-free.
  - Degressive maps amplify small forces, including parked oscillation. The dissipative friction and scrub terms counter this.

**No-code partial alternative** [inf, from hyd:143-201]

- **Static degressive map via BeamNG's response curve.** Set `responseCorrected: true` with pairs `[driverOut, wheelMeasured]`. For an output of about desired^0.6, use `[[0.251,0.1],[0.381,0.2],[0.577,0.4],[0.736,0.6],[0.875,0.8],[1,1]]`. The game inverts it, so a desired 0.1 becomes a driver output of 0.25, a 2.5× on-centre boost.
- **The same shape on the base:** MOZA FFB curve Y at 20/40/60/80/100% = 38/58/74/88/100 (Boxflat `ffb-curve-y1..y5` = ids [34,5..9], X = [34,1..4]).
- **Per-car strength:** Tuning → Chassis "Setup-Specific Force Feedback Multiplier", 50–150%, saved to a config.
- **Speed scheduling:** install "Adaptive Power Steering" or the Adjustable Power Steering mod, keeping in mind that it lightens low speed.
- None of these give per-car EPAS or hydraulic bandwidth or friction.

### Gaps
- The design is untested in game. Both the force sign convention and whether `testHook` fires in every FFB mode need a hardware check: watch the FFB Graph while slowly turning at a standstill with the friction term only.
- BeamNG's native rim-torque-per-g (`T_nat` at 0.1 g and 0.3 g) is unknown until the calibration drive, so `k0` may need to be far from 1.
- Variable ratio (FE1, FL5, Focus ST: 13.7 to 10.1) is kinematic. The Elfin approach of scaling `steering_input` conflicts with 1:1 soft lock and was left out.

---

## Q5. MOZA R5 + ES rim: torque headroom, detecting clipping, and base settings that shape feel (software only)

### Takeaway
After scaling for the smaller rim, real EPAS torques fit well inside the R5's 5.5 N·m:
- about 1.8–2.1 N·m at 0.1 g;
- about 2.7 N·m at 0.3 g;
- about 2.8–3.4 N·m for parking.

That leaves about 35–50% headroom for kickback, provided cornering peaks stay below about 70% of the limit. BeamNG ships two clipping tools: the **Steering Position** app's "FFB Clipping" flag and the **FFB Graph** app. Setting "Current torque" to 5.5 makes the graph read in N·m. The base's road sensitivity, 6-band EQ and FFB curve can be set over serial, which allows a global EPAS-like or hydraulic-like voicing.

### Cited Findings
- **Steering Position app** (Dashboard category). It shows `ffbN = forceAtDriverNorm / curForceLimitNorm` and fades in an "**FFB Clipping**" label from 90% (opacity 0) to 100% (opacity 1) of the limit: `clip = clamp((|ffbN| − 0.9)/0.1, 0, 1)` [src `GAME/ui/modules/apps/SimpleSteering/app.vue` L104-114; name `ui.apps.steering_position.name` = "Steering Position"].
- **FFB Graph app** (Telemetry category). It plots "At wheel" (post-compression), "At driver" (post damping, soft lock and clamp) and "Limit ±". Displayed values are `norm × sensors.torqueCurrent` with a "%" label [src `GAME/ui/modules/apps/ForceFeedbackGraph/app.js` L11-13, L92-95]. `torqueCurrent` defaults to 100 [src hyd:544].
- **Compression knee** at 90% of the limit [src hyd:18, hyd:229-232].
- **Base settings over serial** (device 19 = 0x13, read group 40, write group 41) [src [Boxflat data/serial.yml](https://github.com/Lawstorant/boxflat/blob/main/data/serial.yml), fetched Dec 2 2026; descriptions from [descriptions.yml](https://github.com/Lawstorant/boxflat/blob/main/data/descriptions.yml)]:

  | Setting | Command id | Range / note |
  |---|---|---|
  | road-sensitivity | 12 | 0–10, default 10; "5 is balanced; lower for smoother feel" |
  | equalizer1–6 | 14, 15, 16, 17, 20, 44 | 10, 15, 25, 40, 60, 100 Hz; 0–400%, default 100% |
  | speed-damping | 25 | "Damping applied at high wheel speeds", 0–100%, default 0 |
  | speed-damping-point | 26 | 0–400 kph, default 120 |
  | natural-inertia | 19 | — |
  | natural-inertia-enable | 22 | — |
  | soft-limit-strength / retain / stiffness | 27 / 28 / 31 | — |
  | FFB curve | x1–x4 = [34,1..4], y0–y5 = [34,10] and [34,5..9] | 1-byte values |
  | Already in `moza_base.py` | 1, 2, 4, 7, 8, 9, 10, 13, 18, 19, 23 | — |

- **Game-effect gains are irrelevant.** Boxflat's `main-set-damper/friction/inertia/spring-gain` are gains for *game-generated* condition effects [src descriptions.yml]. BeamNG never sends those (hyd:274).
- **Rim scaling.** Round 1 found real rims of about 359–375 mm and the ES at about 280 mm. To match hand force, scale torque by about 140/185 ≈ 0.757 for a 370 mm rim (`per_car_steering_shifter_brake.md` Q2).

### Inferences
- **ES-rim targets [inf]** = real × 0.757:

  | Real-car figure | Real | On the ES rim | % of 5.5 N·m |
  |---|---|---|---|
  | Friction at 0 g | 0.9–1.6 N·m | 0.7–1.2 N·m | 12–22% |
  | Torque at 0.1 g | 2.4–2.8 N·m | 1.8–2.1 N·m | 33–39% |
  | Torque at 0.3 g | 3.6 N·m | 2.7 N·m | 49% |
  | Parking | 3.7–4.5 N·m | 2.8–3.4 N·m | 51–62% |

  If the user instead matches raw torque (no rim scaling), EPAS peaks of about 4.5–5 N·m land at 82–91%, inside the compression knee. **Use hand-force matching.**
- **Calibration procedure [inf]:**
  1. Set the binding's "Current torque" to 5.5, so the FFB Graph reads in N·m, and leave "Safety torque" at 5.5 or lower.
  2. Add the Steering Position and FFB Graph apps.
  3. In each stand-in car, at about 100 km/h, hold a steady sweeper at about 0.1 g and then about 0.3 g (use the gForces debug app). Read "At wheel".
  4. Adjust that car's Setup-Specific FFB Multiplier, or the mod's `k0`, until 0.3 g reads about 2.7 N·m.
  5. Check 0.1 g. If it reads well under about 1.9 N·m, which is expected without a degressive map, apply the response curve or the mod.
  6. Confirm "FFB Clipping" never lights during normal cornering. Kerbs are fine.
- **Clipping hides the understeer cue [inf].** A self-aligning-torque drop that happens above 90% of the limit is flattened by compression. Keeping peaks at or below about 70% preserves it.
- **Global base voicing [inf]:**
  - *EPAS-ish:* road sensitivity 4–6, EQ 40/60/100 Hz at 60–80%.
  - *Hydraulic-ish:* road sensitivity 8–10, EQ 15/25/40 Hz at 110–130%.

  These are global. Per-car switching could reuse round 1's file-watch idea: the vehicle Lua writes the profile name, and the Mac `moza_base.py` daemon writes ids 12/14–17/20/44 over serial. That is untested.
- **Speed-damping [inf].** Its "kph" point implies vehicle-speed telemetry, which the base probably doesn't receive from BeamNG under CrossOver without Pit House. Treat it as ineffective unless tested.
- Hardware, one line: a larger rim would remove the 0.757 scaling. That is out of scope.

### Gaps
- MOZA's mapping of friction/damper % to N·m, and the algorithm behind road sensitivity, are unpublished.
- Whether speed-damping works without game telemetry is unknown.
- The slider range for "Current torque" (whether it accepts 5.5) was not verified in the compiled UI.

---

## Q6. Synthesis: realism gaps and software fixes (for the R5 + ES rim)

### Takeaway
The big, cheap wins are, in order:
1. A degressive on-centre map (response curve now, the mod later).
2. Keeping peaks at or below about 70% of the limit, using the built-in clipping indicator, with forces matched to the ES rim.
3. Lower global smoothing, with per-car EPAS filtering moved into a mod.
4. Friction and parking scrub from the mod instead of the vanilla "power steering" part, which only makes low speed weightless.

The per-car EPAS-versus-hydraulic character needs the Q4 vehicle-Lua mod. No existing mod does it.

### Cited Findings
- Every row below traces to Q1–Q5 citations: hyd:213/223/229-235/274/393-394/464-470, ps:22-28, the Chugh 2018, Norman/Higuchi, Li 2017 and Balachandran 2014 papers, the BeamNG docs, and the mod code in Q3.

### Inferences

| Realism gap | Cause | Fix (setting / mod) | Expected effect | Effort |
|---|---|---|---|---|
| Vague, light on-centre; heavy mid-corner | No assist curve; linear rack force | Response curve x^0.6 now; mod `lin` | Firm centre, flatter mid-corner | Low / Med |
| Weightless parking and low speed | lowspeedCoef ×0.1; vanilla power steering ×0.08 | Leave power steering off; mod scrub 2–3 N·m | Real-like parking effort, no oscillation | Med |
| No steering friction or hysteresis | BeamNG sends torque only | Mod friction 0.6–1.2 N·m; base friction ≤5 | Centre "stiction", calmer hands-off | Low |
| Every car filtered alike | One global smoothing (100 ≈ 9 Hz) | Smoothing ~30; per-car EPAS low-pass | Hydraulic kickback returns; EPAS stays muted | Low + Med |
| No EPAS vs hydraulic difference | Not modelled anywhere | Q4 profiles (fc, h, gPark) | Mustang numb, E36 textured | Med |
| Wrong speed sensitivity | Vanilla ramp 0.08→0.95 over 7–72 km/h | EPAS 0.6→1 over 10–100 km/h | Heavier with speed, as in real cars | Low |
| Understeer cue lost | Peaks in the 90% knee or clipped | Calibrate to ≤70%; side-g 0 | Self-aligning-torque drop felt again | Low |
| Per-car strength arbitrary | FFBcoef tuned per car (k 6–20) | Setup FFB multiplier or profile `k0` | Same N·m per g across cars | Low |
| FWD torque steer too strong | No torque-steer compensation | Mod throttle trim (Focus ST) | Less tug under power | Med |
| No drive-mode steering effort | Not modelled | Per-config profile variants | S650 and FL5 modes | Low |
| Small rim gives more hand force | ES 280 mm vs ~370 mm | Scale targets ×0.76 | Real hand forces | Low |

- Minor items not in the table: variable-ratio kinematics, EPAS inertia emulation, and per-car base EQ switching over serial.

### Gaps
- None of these fixes has been validated on the user's rig. The first test should be the calibration drive in Q5 with the response curve. Build the mod only if the per-car character difference still matters after that.
