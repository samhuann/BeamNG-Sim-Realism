# Round 3: punishing bad manual-transmission technique in BeamNG.drive 0.40.6 (grinds, too-fast shifts, money shifts, clutch abuse, lugging) and grading every shift

Scope and conventions. Game build 0.40.6.0.312033, read-only from the CrossOver Steam install (link targets at the bottom). Labels: **[src file:line]** = read directly in the local game Lua/JSON/jbeam; **[doc]** = official BeamNG material; **[forum]** = community posts (claims, not verified); **[real-world source]** = engineering/trade/owner-club sources outside BeamNG; **[derived]** = my arithmetic on the verified formulas; **[design]** = my proposal, untested. Nothing in the game folder was modified, the game was not launched, and no mod code was run. Prior notes: round 1 section 3 (shift acceptance, synchronizer defaults) and the in-progress `mods/manual_realism/lua/vehicle/extensions/auto/manualRealism.lua` (bite curve, clutch delay valve, gate lockout, optional `synchroRate`). This round does not duplicate those.

One correction to round 1: when a gearbox has no `synchronizerSettings`, reverse's sync capability is `100` in **rad/s** (≈ 955 rpm), not 100 rpm, because every other entry has already been converted with `rpmToAV` ([mg] L626-641).

## 1. What vanilla does today: synchros, grinding, refusal, pop-out

### Takeaway
Vanilla never refuses a gear. An unsynced selection always becomes "neutral + grind", a fixed 50 N·m pull toward the target speed, and the gear drops in automatically once the speeds are within 20 rad/s (≈191 rpm). Wear is 5e-6 per joule of grind energy, so a crunch with the clutch pressed costs about 0.1–0.4% and a clutchless bang about 5–7%. 100% wear turns that one gear into neutral. Pressing R (vehicle reset) restores everything. Gear pop-out exists only as commented-out code. That is why grinding gears in the sim costs almost nothing.

### Cited Findings
- **[src mg L196-264] Shift acceptance** (called from the shift logic with `availableSyncTime` = lever time in neutral, [sl] L552-557):
  - If no sync time is passed (sequential/paddle), all synchro checks are skipped (L203-204).
  - Clutchless shift is allowed if `|Δω| ≤ maxClutchRPMDifference (50 rpm) × synchroWearCoef` (L214, default L626).
  - Otherwise it grinds when `|Δω|` exceeds `maxSynchroRPMDifference` (L219-223; default infinite, L628), when the clutch is pressed less than `requiredClutchInput` 0.8 (L226-231), or when `availableSyncTime × maxSynchroRate × synchroWearCoef < |Δω|` (L233-242; `maxSynchroRate` default 5000 rad/s², L629).
  - All three grind cases hard-code `maxGrindingTorque = 50` (L223, L231, L242).
  - `synchroWearCoef = linearScale(wear, 0.1, 1, 1, 0.4)` (L211): a worn synchro tolerates less Δω and syncs more slowly.
- **[src mg L66-85, L99-148] Grind physics.**
  - While grinding, the gearbox runs its neutral update. The grind torque is added to the input-shaft virtual mass (L77), and a reaction `-grindingTorque × sign` goes to the output (L79).
  - Grind torque is `linearScale(avDifference, 1, 1000, 50, 5)` on the **signed** Δω (L103). `linearScale` clamps its input ([math] L1236-1238). [derived] So on upshifts (Δω negative: input faster than target) the torque is always the full 50 N·m. On downshifts it falls with Δω, to 37 N·m at 280 rad/s. This is a small, probably unintended asymmetry.
  - Wear per physics step is `|Δω · T_grind · synchroWearCoef · dt|` (L106-107). That is joules of grind energy × 5e-6 by default (L630).
  - At wear ≥ 1 the gear's ratio is set to 0 ("disable this specific gear") and it "engages" into nothing (L109-114).
  - **The gear engages automatically once `|Δω| < 20` rad/s** (L116-128). The grind sound pitch equals Δω in rpm (L130).
  - The UI message "Synchronizer damage (Gear %g): %d%%" appears at the first damage and then every +1% (L132-142). A temporary damageTracker flag `gearbox.synchroWear` is set (L144-145).
- **[src sl L563-576, L210-214] The shift logic waits in state `gearGrind`** until the gearbox stops grinding (engaged), or until the lever goes to neutral, which calls `gearbox:setGearIndex(0)` and cancels the grind (also [mg] L249-251).
- **[src sl L189-194] The only refusal in vanilla** is the Gearbox Safety assistant. It keeps the old gear if the new one would put the engine above `engine.maxAV`. The user has it off (round 1).
- **[src mg L178-194] Gear pop-out is commented out.** The disabled rule is: at synchro wear ≥ 0.75, once per second, pop to neutral with probability rising from 1% at 75% wear to 5% at 100% (L186), with the message "Gear popped out, too much transmission damage" (L189). No comment says why it was disabled.
  - Leftover fields are never read anywhere in `lua/vehicle`: `misShiftPenaltyTimer` (L464, L511), `isShiftGrinding` (L467, L516), `gearPopOutTimer` (L468, L517), `gearDamageThreshold` default 3000 (L520) (my grep).
- **[src mg L446-484] Reset wipes it all.** Ratios are restored and wear zeroed (L470-474), and the damage flag is cleared (L479). Synchro wear only persists through part condition (L293-327), i.e. career-style saves, not freeroam resets.
- **[src mg L536-537] Hook point.** `updateGrinding` and `setGearIndex` are stored as fields on each device instance and called with colon syntax (`device:updateGrinding(dt)` L72, `gearbox:setGearIndex(...)` [sl] L520/L557). An extension can therefore wrap them per vehicle without editing the file. `selectUpdates` (L87-97) is a file-local function, so only vanilla code paths can switch the neutral/in-gear update functions.
- **[src] Only three vanilla vehicles define `synchronizerSettings`** (round 1: md_series, nine, us_semi). The user's target cars run on the defaults.
- **[forum]**
  - "Each gearshift gives about 1% synchro-damage" (a keyboard/no-clutch user after the v0.30 change) — [Steam discussion](https://steamcommunity.com/app/284160/discussions/0/5374541530385092347/).
  - Advice from another user: "hold [the shift] for half a second and you will never damage a synchro again" — [Steam discussion](https://steamcommunity.com/app/284160/discussions/0/3882723431876833778/). Both are search snippets only.

### Inferences
- **[derived] What a grind costs today.** Covet 5M, 1→2 at 6000 rpm: Δω = 280 rad/s (2676 rpm). Wear ≈ 5e-6 × E, with E ≈ ½·I·Δω² if the 50 N·m does all the syncing.
  - **Clutch pressed, lever too fast:** only the light input shaft needs syncing (gearbox neutral virtual inertia, I ≈ 0.005–0.02 kg·m²). E ≈ 0.2–0.8 kJ, so **wear ≈ 0.1–0.4% and the delay is about 30–110 ms**. Roughly 250–1000 such crunches would kill one gear.
  - **No clutch (engine coupled):** I ≈ 0.25–0.35 kg·m² (engine + flywheel). E ≈ 10–14 kJ, so **≈ 5–7% per bang**, with about 1.4–2 s of grinding (less on upshifts, where engine friction helps). About 15–20 clutchless bangs kill a gear, and each one still ends with the gear engaged.
  - The inertia values are estimates. The exact figure is `gearbox.cumulativeInertia` in neutral ([mg] L383-385), which can be read in the vehicle console.
- At the default `maxSynchroRate` 5000, the same 1→2 needs only 56 ms in neutral; at 1200 it needs 234 ms ([derived]; round 1).
- The reset wipe ([mg] L470-479, [ce] L1397) is the biggest reason damage "isn't a serious punishment" in freeroam: R undoes everything.

### Gaps
- Exact per-car neutral inertia was not measured. Run `dump(powertrain.getDevice("gearbox").cumulativeInertia)` in neutral to get it.
- The reason the pop-out code was disabled is undocumented. A likely cause, not verified: popping out under an H-shifter leaves the physical lever in a gear the game no longer shows.

## 2. What vanilla does today: money shifts and over-rev

### Takeaway
Engine over-rev damage exists. Above `maxPhysicalRPM` (default jbeam `maxRPM × 1.05`), an `overRevDamage` value accumulates as (excess rad/s × seconds) / 1500. Each frame it rolls for "valvetrain damaged" (a 2% torque loss per hit) once it is at least 0.10, and for "engine locked up" once it is at least 0.60. The rev limiter only cuts throttle, so it cannot stop the wheels from driving the engine. But damage depends on time spent over the limit, not on peak rpm. In a Bastion V8, a 3→2 money shift from 6000 rpm (8630 rpm, 1.38× the limiter) does **nothing** if the driver clutches in within about 0.75 s. A real engine could bend valves within a few revolutions at that speed.

### Cited Findings
- **[src ce L498-528] (in `updateGFX`, L428, so it runs once per graphics frame):**
  - `rpmTooHigh = |AV| > maxPhysicalAV`, and damageTracker `engine.overRevDanger` is set (L500-501).
  - Accumulation: `overRevDamage += (|AV| − maxPhysicalAV)·dt / maxOverRevDamage`, clamped to 0–1 (L503).
  - Each frame: `lockupChance = random(60,100)·0.01` and `valveHitChance = random(10,60)·0.01` (L504-505).
    - If `lockupChance ≤ overRevDamage`: `lockUp()` (torque and AV state 0, engine broken, starter disabled; L287-302), damage flag `catastrophicOverrevDamage`, the message "Overrev damage: Engine locked up" (L506-509, [vst] L62), and an explosion sound and particles (L511-521).
    - If `valveHitChance ≤ overRevDamage`: `scaleOutputTorque(0.98, 0.2)` (torque × 0.98 per hit, floor 0.2; L258-262), flag `mildOverrevDamage`, and the message "Overrev damage: Valvetrain damaged" (L523-527, [vst] L61).
- **[src ce L1886]** `maxPhysicalAV = (jbeam maxPhysicalRPM or jbeam maxRPM × 1.05) × rpmToAV`. **[src ce L1773]** `maxOverRevDamage = jbeam maxOverRevDamage or 1500`. **[src ce L1397]** reset sets `overRevDamage = 0`.
- **[src ce L656-700, L737] The rev limiter only modifies throttle** (`throttle = device:applyRevLimiter(engineAV, throttle, dt)`). Rev-limiter types are "rpmDrop" (default), "timeBased" and "soft" (L1970-1996). When the limiter exists, `maxAV`/`maxRPM` become `revLimiterRPM` (L1974-1978). Nothing caps engine AV when the drivetrain back-drives it.
- **[src vehicle jbeams, read-only `unzip -p`]**
  - No vanilla vehicle sets `maxOverRevDamage` (scan of all `content/vehicles/*.zip`), so 1500 applies everywhere.
  - `maxPhysicalRPM` is set only in barstow, bluebuck, burnside, miramar, moonhawk, nine, sunburst2, us_semi and wl40. Examples: sunburst2 2.0 maxRPM 7500 → 7750; moonhawk small V8 maxRPM 5000 → 6000.
  - Bastion small V8 (`common.zip` `vehicles/common/engines/bastion/bastion_engine_v8_small.jbeam`): `maxRPM` 6400 (L48), so the over-rev threshold is 6720 rpm. Limiter by tune: 5600 / 6000 / 6250 (L498, L515, L538).
  - Others: covet maxRPM 6700/7500 with limiters 6500–7500; sbr 7200 with limiter 7000; bx i4 7000 with limiters 6600–7000.
- **[src] Damage UI labels:** "Mild Over Rev Damage", "Catastrophic Over Rev Damage", "Over Rev Risk" ([loc] L2877-2879).
- **[forum]**
  - "Overrev damage (solved)" thread (2017) — [beamng.com](https://www.beamng.com/threads/overrev-damage-solved.44337/).
  - Players asking why they "can't money shift" were running Gearbox Safety — [Reddit](https://www.reddit.com/r/BeamNG/comments/166comy/money_shift/), snippet only.

### Inferences
- **[derived] Bastion 6M** (2.97/2.10/1.46/1.00/0.74/0.50). The excess is measured against 6720 rpm; the ratio column is against a 6250 rpm limiter.

  | Mis-shift | Engine rpm | × limiter | Vanilla rate (/s) | Time to first valve-hit chance (0.10) | Time to lock-up zone (0.60) |
  |---|---|---|---|---|---|
  | 3→2 @ 6000 | 8630 | 1.38 | 0.133 | 0.75 s | 4.5 s |
  | 5→3 @ 4500 | 8878 | 1.42 | 0.151 | 0.66 s | 4.0 s |
  | 6→4 @ 5000 | 10000 | 1.60 | 0.229 | 0.44 s | 2.6 s |
  | 4→2 @ 5500 | 11550 | 1.85 | 0.337 | 0.30 s | 1.8 s |
  | 4→1 @ 5000 | 14850 | 2.38 | 0.568 | 0.18 s | 1.1 s |

  - A quick "oops, clutch back in" costs nothing unless the over-rev is huge.
  - Once damage is above 0.10, valve-hit rolls happen every frame. The total torque loss therefore depends on frame rate (30 vs 60 fps under CrossOver), a side effect of doing this in `updateGFX`.
- A clutch rated at about 1.25× peak torque ([fc] L174) holds while the wheels spin the engine up. The engine reaches the wheel-driven rpm in roughly 0.1 s, so the clutch does not protect it.
- Tightening two device fields at load time (section 6) changes vanilla's own mechanism from "time over the limit" to "almost instant", with no new damage code needed.

### Gaps
- I did not check whether any race tune sets `revLimiterRPM` above 1.05 × its jbeam `maxRPM`. If one does, hitting the limiter itself would accrue vanilla over-rev damage. Worth one console check per car.

## 3. What vanilla does today: clutch dumps, riding the clutch, driveline shock, lugging, half-engaged gears

### Takeaway
Clutch abuse is punished only through heat. Slip energy heats a 10 kg (per-car 3–6.2 kg) clutch that cools at 30 W/K. Grip falls above 300 °C and the clutch is permanently damaged at 500 °C. A dump produces little heat and no shock damage, because no driveshaft, halfshaft or differential in vanilla breaks from torque. Shafts only break when their trigger beam breaks in a crash. Lugging is not modelled at all. Half-engaged gears cannot exist with a button-based H-shifter.

### Cited Findings
- **[src fc L19-77] Clutch thermals** (graphics-rate):
  - Energy in = `frictionLossPerUpdate` = Σ `torqueDiff·Δω·dt` over the physics steps of that frame (L111; reset L61).
  - Cooling = `(T − T_env)·30·coolingCoef·dt` (L20, L24).
  - Temperature change = energy / (mass × 490) (L26, L294-296).
  - Efficiency falls from 1 at 300 °C to 0.5 at 400 °C (L27). The clutch is permanently damaged at 500 °C, after which efficiency is fixed at 0.25 (L28, L45-49, L59, L289-292).
  - Messages "High clutch temperature...", "Clutch overheating...", "Clutch permanently damaged!" (L38-49), plus smoke (L30-33).
  - Shift-logic `setLock` zeroes the thermal input (L119-121).
- **[src fc L123-146]** Deform damage and odometer wear reduce `lockTorque` and add free play. Slip energy causes no wear (no lining-wear term).
- **[src pt L798-811, L1142] `powertrain.breakDevice(device)`** calls `device:onBreak()`, breaks the trigger beams, shows "{{deviceName}} broken" ([vst] L53) and sets damageTracker. It is exported, so a mod can call it.
- **[src shaft L213-216]** `onBreak` only sets `isBroken` and disconnects. `shaft.lua`, `differential.lua` and `torsionReactor.lua` contain no torque limit or fatigue logic (grep for break/torque/damage).
- **[src pt L812-826]** Devices break only through `beamBroke`, i.e. when a jbeam beam named in `breakTriggerBeam` fails.
- **[src bastion.zip jbeams]**
  - Halfshafts: `"breakTriggerBeam":"halfshaft_RL"` / `"halfshaft_RR"` with uiName "Rear Left/Right Halfshaft".
  - Driveshaft: `"breakTriggerBeam":"driveshaft"`, uiName "Rear Driveshaft".
  - Axles: `"axle_RL"` etc.
- **[src ce, ce-thermals] No lugging or knock model.**
  - The only "knock" is a sound for damaged rod bearings ([cet] L627-630).
  - Rod-bearing damage is triggered by oil overheating ([cet] L605).
- **[src sl L479] Half-engagement.** With the clutch assistant off, `clutchRatio = 1 − pedal` (remapped by manualRealism). The gearbox is either in a gear or in neutral; there is no partial-engagement state. The HGP reports gear slots as buttons (round 1), so lever force and travel are invisible to the game.

### Inferences
- **[derived] Thermals with the Bastion clutch** (clutchMass 5 → 2450 J/K):
  - A hard launch dissipating about 80 kJ raises the clutch about 33 °C.
  - Getting from 20 °C to 300 °C needs about 690 kJ, i.e. about 8–9 back-to-back hard launches with little cooling in between.
  - Riding the clutch at a light 1.5 kW slip settles at only about +50 °C, so it is never punished.
  - A dump (short slip, wheelspin) adds less heat than a slow, slippy launch. The vanilla clutch therefore punishes the "nice" launch more than the dump.
- A clutch dump's only vanilla consequences are wheelspin or wheel hop and the tyre forces on the chassis. There is no driveline failure path unless the car crashes.

### Gaps
- I could not measure BeamNG's peak gearbox output torque during a dump without running the game. The clutch clamp (`±lockTorque` ≈ 1.25 × peak torque + an inertia term, [fc] L104, L174) suggests in-sim peaks of about 1.3–2 × engine torque × gear ratio, but this is unmeasured.

## 4. Real-world consequences to calibrate against

### Takeaway
Real gearboxes block an unsynced gear instead of grinding it in. The blocker ring physically holds the sleeve until speeds match. Grinding (clash) happens only when the blocker is overpowered or worn, or when the clutch does not release. Money-shift damage is about peak rpm and happens in a fraction of a second. Porsche treats anything from about 10% above the limiter as "major" and anything above about 1.3× as the top risk band. A clutch dump's danger is shock torque: engine torque plus inertia torque, with design amplification factors of 1–2.8×. I found no reliable source for "how many grinds kill a synchro", so that has to be a game-design choice.

### Cited Findings
- **Blocking instead of grinding.**
  - "The synchro ring has external teeth that match the engagement teeth on the speed gear, and until these teeth line up the shift is blocked. As the shaft speeds equalize, the blocking ring … relaxes … to permit the slider to engage" — [Transmission Digest, Weinberg, "The Science of Synchronization"](https://www.transmissiondigest.com/the-science-of-synchronization/) [real-world source].
  - Same article: "The greatest single cause of synchronizer damage or hard shifting comes from a clutch that is not releasing fully" (it specifies a 0.050-inch air gap). With bad clutch release, "the keys are struggling against a torque load that should not be there and ultimately will break." It also names rushed shifts and riding the clutch as driver abuse [real-world source].
- **Phases of a synchronizer shift.** The phases are asynchronizing, synchronizing/locking (friction torque reduces Δω while the ring blocks the sleeve), unlocking, meshing and engaging. "Back tapers at the teeth of the sliding sleeve and the gear wheel locking toothing avoid decoupling under load", which is the pop-out mechanism when they wear. If the sleeve "moves too fast, at the end of the stroke it will smash in the gear wheel causing gear engagement noise and possible mechanical damage" — [x-engineer, Gear synchro](https://x-engineer.org/gear-synchro/) [real-world source].
- **How synchros fail.**
  - Failure is defined as clashing, which happens "when the sliding sleeve tries to mesh … while there is still a significant rotational speed difference". In rig tests, "all synchronizers failed because the values of CoF at the beginning of the engagement were too low": the friction degrades until the blocker no longer works.
  - Overload endurance tests at specific friction work of about 0.7–1.1 J/mm² ran to 7,285–14,785 cycles. Raising oil temperature from 80 to 95 °C cut cycles to failure by a factor of 4.
  - Higher sliding speed and friction power at the same friction work caused more damage.
  - Source: [Stockinger et al., Forsch Ingenieurwes 2020, Springer](https://link.springer.com/article/10.1007/s10010-020-00406-1) [real-world source].
- **Over-rev thresholds (Porsche DME log).**
  - Cayman/Boxster 3.4 with a 7,200 rpm limiter: Range 1 7,200–7,500; R2 7,500–7,700; R3 7,700–7,900; R4 7,900–8,400; R5 8,400–9,500; R6 > 9,500 rpm.
  - "Range 2 and above are mechanical over revs but within the safety parameters … Ranges 4-6 are considered major and may eventually be catastrophic. Porsche will not CPO a car with Range 4 or higher."
  - "At the rev limiter (7200 RPM) one rev lasts 0.00833 seconds … 21 Range 3 revs have lasted 0.2 seconds."
  - Source: [PCA Tech Q&A](https://www.pca.org/tech/can-you-explain-over-rev-reports-what-the-numbers-mean--1574834645) [real-world source].
  - 986/996 (M96) DMEs log only two ranges (at the limiter; beyond it). "If a driver selects too low a gear … the car's momentum can mechanically drive the engine past this safety point … Valves may collide with pistons" — [LN Engineering guide](https://docs.lnengineering.com/article/28-porsche-ignition-over-rev-ranges-guide) [real-world source].
  - "Instant failure would normally be caused by valves hitting a piston. Subsequent or delayed failure is often caused by a compromised timing chain … a 50 operating hour window of danger." Under 10 recorded ignitions "represents fractions of a second, insufficient time, in our experience to cause damage", while "Porsche … consider the registering of a single ignition … to be relevant" — [911virgin](https://911virgin.com/engine-revs/) [real-world source, dealer opinion].
- **Mechanism.**
  - "The rev limiter cannot save you because the wheels, not the throttle, are driving the engine" — [ClubManual](https://clubmanual.com/resources/manual-transmission-encyclopedia/money-shift-explained) [secondary].
  - FCP Euro's worked example: an engine with a 6,500 redline driven to 8,500 by a 3→2 instead of 3→4 risks valve float (valve-piston contact on interference engines) and spun bearings. "Your clutch … may not be a fan" — [FCP Euro](https://www.fcpeuro.com/blog/what-is-a-money-shift) [secondary].
- **Engine-specific claims (forum level only).**
  - Coyote 5.0 (S550): "Possible bent valve if you accomplished more than 8400 RPM … Motor will likely run with lightly bent valves, but performance will suffer" — [Mustang6G](https://www.mustang6g.com/forums/threads/miss-shift-money-shift.180671/) [forum].
  - S650 Gen 4 Coyote redline is shown at 7,500 — [Reddit r/Mustang](https://www.reddit.com/r/Mustang/comments/17gaxgv/redline_lockout/) [forum, snippet].
  - BMW S52: 6,500 rpm in 3rd → about 12k in 2nd is "well into valve float territory, so count on having had valve to piston collisions" — [BimmerFest](https://www.bimmerfest.com/threads/money-shift.970093/) [forum, snippet only; the page blocked fetch].
  - S52: "I would not rev a stock S52 beyond 7000 rpm for any period of time" — [Bimmerforums](https://www.bimmerforums.com/forum/showthread.php?1953177-Rev-limiter-setting-for-a-stock-S52-engine-(BMWCR-IS)) [forum, snippet].
  - K20C1: "Valves are the weak point in raising the limiter on these cars" — [CivicXI](https://www.civicxi.com/forum/threads/raising-stock-rev-limiter.60479/) [forum, snippet].
- **Clutch-dump shock.**
  - "Machinery's handbook specify some amplification factor varying from 1 to 2.8 … depending on power source and load type." A reply: "Far worse is the clutch-dump launch on asphalt, where the torque required to accelerate the wheels is added to the torque required to break traction." Another: the driveline sees "max engine torque (if the throttle is wod) + the inertia torque. … A more rigid driveline leads to quicker deceleration and higher inertia torque" — [Eng-Tips](https://www.eng-tips.com/threads/impact-loading-on-driveline.426223/) [forum, engineers].

### Inferences
- **Synchro realism has two tiers.**
  - Clutch fully in and lever early: the gear is blocked (a notchy delay) and goes in once synced, with no damage.
  - Clutch not released, or lever forced faster than the blocker can hold: a clash/grind that wears the blocker and dog-tooth chamfers. Repeated clashes give pop-out (worn back-tapers).
  - Vanilla merges both into "grind then engage".
- **Over-rev calibration as a ratio to the limiter.** Porsche's bands map to about 1.04–1.07 (R2), 1.07–1.10 (R3), 1.10–1.17 (R4, "major"), 1.17–1.32 (R5) and over 1.32 (R6). This is a usable generic curve for any BeamNG engine via `engine.maxAV`. Damage needs only tens of ms above the band (a few revolutions), not seconds.
- **Per-engine anchors** (forum-grade, for sanity only):
  - Coyote: about 8,400 rpm ≈ 1.12 × 7,500, so bent valves become possible in Porsche R4 territory.
  - S52: about 12k vs a 6.5k cut = 1.85×, certain contact.
  - These agree with a float threshold of about 1.10× and near-certain damage above about 1.3×.

### Gaps
- No primary OEM valve-float rpm was found for the Coyote Gen 4, K20C1, M96 or S50/S52. The K20C1 limiter (commonly cited as about 7,000 rpm) and the S52 cut (about 6,500 rpm) were not verified here.
- No credible source quantifies "N grinds = worn synchro". Rig data concern normal synchronizations (thousands of overload cycles), not clashes. Wear per grind in the mod is therefore a tuning choice.
- No measured shock factor for passenger-car clutch dumps was found (only the 1–2.8 design range). The breakage probability in the mod is a game-design choice.
- Lugging consequences (detonation, or low-speed pre-ignition in turbo direct-injection engines such as the K20C1) were not sourced in this round. Treat lugging as grade-only.

## 5. Existing community mods

### Takeaway
Nothing does what is wanted. One joke mod blows the car up on any grind. One new engine-wear mod ignores transmissions. One realistic-transmission mod is abandoned and only covers two cars. None grades shifts or models blocking, money-shift peak damage or driveline shock.

### Cited Findings
- **Punitive Syncro Mechanics 1.0.1** by sideswipe (Mods of Mods). "This mod makes your car explode and break if you grind gears at all." First release Oct 15, 2024; last update Apr 1, 2025; about 7.2k downloads; 0.40 compatibility not stated — [resource 32380](https://www.beamng.com/resources/punitive-syncro-mechanics.32380/). It is a binary deterrent, not realism.
- **RealDamage 1.1** by AA Battery (UI app). Covers engine wear, overheating, low oil pressure, mechanical failures, per-part repair and save/load. Released Nov 3, 2026, updated Nov 16, 2026 (current game era). The description does not mention gearbox, synchros or over-rev — [resource 40043](https://www.beamng.com/resources/realdamage.40043/).
- **Realistic Manual Transmissions 0.9.1** by Hell_Raiser_999. "The behavior of the transmission is now more like the real thing", plus a recorded transmission sound. Supports the Vivace/Torgac and Soliad Lansdale only; last update Jul 7, 2023; a 2025 reviewer calls it dead — [resource 27325](https://www.beamng.com/resources/realistic-manual-transmissions.27325/).
- **Smart H-Shifter** remaps H-pattern positions for automatics/EVs; it is input help, not punishment — [resource 39032](https://www.beamng.com/resources/smart-h-shifter.39032/) (snippet only).
- **From round 1:** "Proper Manual Transmission Shift Logic" requires the assists and "DOES NOT SUPPORT H-Shifters" — [resource 26620](https://www.beamng.com/resources/26620/).
- **[forum]** A 2017 thread, "Gearbox Damage simulation", reports that dropping 5th→1st "blew out the 1st gear". That was the pre-v0.30 system — [beamng.com](https://www.beamng.com/threads/gearbox-damage-simulation.38186/) (snippet).

### Inferences
- A custom extension is needed. It should sit beside `manualRealism.lua` and share its loading approach.
- If the user ever installs RealDamage, check it does not also wrap the engine damage fields this design touches.

### Gaps
- I did not download any of these mods to read their code. Whether Punitive Syncro Mechanics hooks `updateGrinding` or calls `breakDevice` is unknown.

## 6. "Strict manual" mod design: hook points, formulas, default thresholds

### Takeaway
A second vehicle extension, `lua/vehicle/extensions/auto/strictManual.lua`, in the same mod as `manualRealism.lua`, can do everything without touching vanilla files. It needs five things:

1. Wrap the gearbox device's `setGearIndex` to classify each unsynced selection as **blocked** (clutch in, lever just early) or **clash** (no clutch, or forced).
2. Replace `updateGrinding` per instance so a blocked gear waits silently and a clash grinds loudly with five times the wear and no auto-engage, handing off to vanilla's own engage only when legitimately synced.
3. Retune the engine's `maxPhysicalAV`/`maxOverRevDamage` and add a peak-rpm valve-contact rule.
4. Detect clutch dumps and roll driveline breakage through `powertrain.breakDevice`.
5. Run pop-out from accumulated dog-tooth wear.

It touches neither `shiftToGearIndex` (manualRealism owns that) nor the clutch ratio (manualRealism owns that too).

### Cited Findings (hook points, all [src])
| Hook | Where | Use |
|---|---|---|
| `gearbox.setGearIndex(dev, idx, availableSyncTime)` instance field | [mg] L196-275, field L537; called [sl] L520, L557, L211 | Wrap: call original, then read `dev.isGrindingShift`, `dev.grindingShiftTargetIndex` (L153-155) and classify |
| `gearbox.updateGrinding(dev, dt)` instance field, physics rate | [mg] L99-148, field L536, called L72 | Replace: own torque, wear, sound; call the original only to engage (it runs the file-local `selectUpdates`, L128) |
| `gearbox.setGearGrinding` | [mg] L150-176 | Starts and stops the grind state and sound |
| Per-gear tables | `shiftMaxSynchroRate` L629, `shiftRequiredClutchInput` L627, `shiftAllowedNonClutchAVDifference` L626, `synchroWear` L615/L624, `gearRatios` L519 | Read; set synchro wear |
| Gearbox outputs | `outputTorque1` L57-58, `invMaxExpectedOutputTorque` = 1/(engine max torque × gear ratio) L267-268, `inputAV`, `outputAV1`, `cumulativeInertia` L384 | Shock factor; Δω; synchro torque |
| Clutch device | `gearbox.parent` = frictionClutch; `.clutchRatio` L109 (already remapped by manualRealism); `.frictionLossPerUpdate` (J this frame, read before powertrain.updateGFX resets it, [fc] L61/L111, [main] L95-101); `.damageLockTorqueCoef` L96 | Pedal state; slip energy; lining wear |
| Engine | `powertrain.getDevice("mainEngine")` ([sl] L607); `maxPhysicalAV` [ce] L1886; `maxOverRevDamage` L1773; `maxAV` = limiter L1977-1978; `scaleOutputTorque(state, floor)` L258-262; `lockUp()` L287-302; `outputAV1`; `torqueData.maxTorque` ([fc] L174) | Over-rev rules |
| Driveline break | `powertrain.breakDevice(device)` [pt] L798-811, L1142; `powertrain.getDevicesByType("shaft")`; `uiName`/`breakTriggerBeam` in jbeam | Clutch-dump failures |
| Damage UI | `damageTracker.setDamage(group, name, value)` [dt] L46; keys `engine.mildOverrevDamage`, `engine.catastrophicOverrevDamage`, `gearbox.synchroWear` ([loc] L2877-2890) | Vanilla damage app shows our damage too |
| Messages | `guihooks.message(msg, ttl, category, icon)` [gh] L126-129 (the category de-duplicates); vanilla uses `messageForSeatedPlayers({txt=...}, ttl, cat)` [gh] L132+ | On-screen grade and failure text |
| Lifecycle | auto-load [main] L327; `onReset` hook [main] L454; device reset wipes wear [mg] L470-479, [ce] L1397 | Re-apply persistent damage (optional) |
| File output | `io.open(name, "w")` used for CSV by vanilla `extensions/telemetryLogger.lua` L43; `writeFile` [utils] L914 | Shift log |

### Inferences — design ([design], untested)

**Compatibility with manualRealism.**
- manualRealism wraps `controller.mainController.shiftToGearIndex` and writes `electrics.values.clutchRatio` plus `clutch.clutchRatio` in its `updateGFX` (`manualRealism.lua` L129-145, L166-171). It optionally sets `gearbox.shiftMaxSynchroRate` (`synchroRate`, L114-117).
- strictManual wraps gearbox device methods instead, so the two never double-wrap.
- The physics-rate checks read `dev.parent.clutchRatio`, which the clutch device refreshes from the remapped electric every step ([fc] L84, L109). Extension load order therefore does not matter for correctness.
- Keep the synchro-capacity knob in one place (manualRealism's `synchroRate`, suggested 1000–1500). strictManual reads whatever is in `shiftMaxSynchroRate`.
- Re-detect devices when `powertrain.getDevice("gearbox")` changes (same pattern as manualRealism L130).

**A. Synchros: block versus clash.** For a selection of gear i with Δω₀ = |outputAV1·ratio_i − inputAV| > clutchless tolerance:
- `need = Δω₀ / (maxSynchroRate_i · wc)`, where `wc = linearScale(wear_i, 0.1, 1, 1, 0.4)` (mirrors [mg] L211).
- `clutchIn = (1 − clutch.clutchRatio) ≥ requiredClutchInput_i` (default 0.8; with manualRealism's remap this means capacity ≤ 4%).
- Classify:
  - **Blocked** if `clutchIn and availableSyncTime ≥ blockMargin · need`. The blocker ring is doing its job.
  - **Clash** otherwise: no clutch, or the lever arrived in less than `blockMargin` × the time needed (forced past the blocker).
- **Blocked behaviour (physics rate).**
  - Synchro torque `T = maxSynchroRate_i · wc · gearbox.cumulativeInertia`, applied on the input side, which drives Δω down at exactly the synchro rate. No grind sound.
  - Engage when `|Δω| < engageAV` (hand off to vanilla `updateGrinding`, which engages below 20 rad/s).
  - If the clutch comes up while blocked, T = 0: the synchro cannot drag the engine and the lever stays in neutral. Wear = 0, or a tiny `1e-6·E` for realism.
- **Clash behaviour.**
  - Grind sound on, with `gearGrindLoop` pitch = Δω in rpm exactly as vanilla ([mg] L130).
  - Grind torque 50 N·m if `clutchIn`, else 0. Teeth skating against a coupled engine do not sync it; the driver must rev-match.
  - Wear per step `+= wearPerJ · |Δω| · 50 · dt`, plus a one-off `clashWear · min(Δω₀/200, 2)` at the clash.
  - Dog-tooth wear on that gear `+= dogPerClash · min(Δω₀/100, 3)`.
  - Engagement: clutch-in clash engages once `|Δω| < engageAV`. A clutchless clash never engages until the lever goes back to neutral (vanilla already cancels the grind on neutral, [sl] L210-214). The driver must re-select, which is the realistic "it won't go in".
  - At wear ≥ 1, call vanilla `updateGrinding` once: it zeroes the ratio and the gear is gone ([mg] L110-114).
- **[derived] Resulting cost** (Covet 1→2 at 6000 rpm, Δω₀ = 280 rad/s, with the defaults below):
  - Clutch in, lever at 60% of `need`: blocked, a delay of about `need`, no damage.
  - Clutch in, lever at 30% of `need`: crunch, about 1.5–3% wear (versus vanilla 0.1–0.4%).
  - Clutchless bang, lever held 0.2 s: about 8% wear plus dog wear 0.15.
  - Clutchless bang held 0.5 s: about 19% wear.
  - About 5–12 bangs lose the gear (versus about 15–20 in vanilla, and vanilla still engaged every time).

**B. Pop-out (re-enabling the disabled idea, driven by clashes).**
- Each graphics frame in gear g, detect a load reversal: the sign of `gearbox.outputTorque1` flips while |torque| > 0.2/`invMaxExpectedOutputTorque`, which is the usual moment a worn gear jumps out.
- On each reversal roll `p = popBase · dogWear_g²`. Separately, keep vanilla's disabled synchro-based rule (wear ≥ 0.75 → 1–5%/s, [mg] L182-193).
- On a pop: call the original `setGearIndex(dev, 0)` and show "Gear %d popped out". The physical HGP lever stays in the slot, so the driver must cycle it through neutral; the shift logic only reacts to new button events ([sl] L185-215). That mirrors a real pop-out, where the lever ends up in neutral.

**C. Money shift / over-rev (two knobs).** Let `r = engine.outputAV1 / engine.maxAV` (maxAV = limiter).
- **Knob 1, data-only, two lines at load:** `engine.maxPhysicalAV = engine.maxAV * 1.08` and `engine.maxOverRevDamage = 100`.
  - Vanilla's own L503-527 rolls then fire almost at once. [derived] Bastion 3→2 @ 6000: damage rate about 2/s, first valve hits after about 50 ms, lock-up zone about 0.3 s. 4→1 @ 5000: about 8.5/s, lock-up in about 70 ms.
  - This keeps vanilla's frame-rate-dependent randomness.
- **Knob 2, peak-based (recommended).**
  - Track peak r and the time spent above `floatRatio` while the clutch is engaged (capacity > 0.5). At the end of an excursion (r falls below 1.02) apply one outcome:
    - r_peak < 1.05: nothing; grade only (Porsche R1–R2).
    - 1.05–1.10: "over-rev" grade penalty, no damage (R3).
    - 1.10–1.20 for ≥ 20 ms (about 3 revolutions): valve-float contact with probability `p = 0.5·(r−1.10)/0.10`. On a hit, `scaleOutputTorque(0.92, 0.2)` and set `mildOverrevDamage` (R4–R5 territory).
    - 1.20–`boomRatio`: bent valves certain: `scaleOutputTorque(linearScale(r,1.20,1.35,0.85,0.55), 0.2)` and flag + message "Overrev damage: Valvetrain damaged".
    - ≥ `boomRatio` (1.35): `engine:lockUp()`, set `catastrophicOverrevDamage`, message "Overrev damage: Engine locked up" (R6 ≈ 1.32×).
  - Leave vanilla's accumulator at its defaults as a background, or neutralise it by setting `maxOverRevDamage` very large so only knob 2 decides.

**D. Clutch dump → driveline.**
- Capacity is `c = clutchRatio²` (manualRealism already linearised capacity, round 1 section 1).
- A dump is c rising from < 0.1 to > 0.9 within `dumpTime` while slip `|engine.outputAV1 − gearbox.inputAV| > dumpSlipAV` at the start, in a forward gear.
- Over the next 0.4 s track the shock factor `SF = |gearbox.outputTorque1| · gearbox.invMaxExpectedOutputTorque` (= multiple of peak engine torque × gear ratio).
- Break probability `p = shockPMax · clamp((SF − shockBreak)/1.0, 0, 1) · gripFactor`, where `gripFactor = 0.5` if the driven wheels slip more than 20% within 0.1 s (wheelspin unloads the driveline, per the Eng-Tips discussion).
- On failure, `powertrain.breakDevice(weakest)`: prefer a shaft whose `uiName` contains "Halfshaft" (IRS cars), else "Driveshaft".
- Also keep a fatigue sum `fatigue += max(SF−1.3, 0)²·0.05` and break at 1, so repeated abuse fails even if each roll passes.
- **Ship with breakage off and SF logging on first.** In-sim SF has never been measured, and the clutch clamp may keep it under about 2.

**E. Clutch riding and lining wear (light touch).**
- Every frame, `slipJ = clutch.frictionLossPerUpdate` (read in our `updateGFX`, before `powertrain.updateGFX` resets it).
- Lining wear: `clutch.damageLockTorqueCoef = max(0.2, coef − slipJ · 1e-8)`, i.e. about −1% capacity per MJ of slip.
- A "riding" flag fires when moving in gear with c between 0.05 and 0.9 for more than 2 s.
- Thermals stay vanilla. Their numbers are already plausible for hard slip (section 3).

**F. Lugging (grade only).** In gear ≥ 2 with c > 0.9, rpm < max(1500, 1.8·idle) and throttle > 0.6 for more than 1.5 s, show "Lugging" and apply a grade penalty. Engine damage is off by default (unsourced).

**G. Persistence (optional "hardcore").** Vanilla reset wipes synchro and over-rev damage. In `onReset`, re-apply the saved `synchroWear`, dog wear, the engine's torque scaling and broken flags from a per-car JSON (`jsonWriteFile` [utils] L466). Provide a "repair" console call to clear it. I have not verified that `onReset` runs after the device resets.

**Default thresholds and rationale**

| Parameter | Default | Rationale |
|---|---|---|
| maxSynchroRate (manualRealism `synchroRate`) | 1200 rad/s² (race boxes 1500–2000) | 1→2 at 6k needs about 0.23 s, a brisk real shift; vanilla 5000 → 56 ms |
| blockMargin | 0.5 | Lever in at least half the needed time = blocker holds; faster = forced crunch |
| engageAV | 5 rad/s (48 rpm) | Real sleeves mesh near zero Δω; vanilla's 20 rad/s (191 rpm) is generous |
| requiredClutchInput | keep 0.8 | With the manualRealism remap that means ≤ 4% capacity, a genuinely released clutch |
| wearPerJ | 2.5e-5 /J (5× vanilla) | Clutchless clash ≈ 8–20%; clutch-in crunch ≈ 1.5–3% |
| clashWear | 0.01 × min(Δω/200, 2) | Fixed sting per crunch so short crunches still count |
| dogPerClash / popBase | 0.05 × min(Δω/100, 3) / 0.15 | About 4–7 bad clutchless clashes → about 2–15% pop-out per load reversal |
| floatRatio / bendRatio / boomRatio | 1.10 / 1.20 / 1.35 × limiter | Porsche R4 "major" ≈ 1.10, R6 ≈ 1.32; Coyote forum 8.4k ≈ 1.12 |
| float dwell | 20 ms | About 3 revs at 8–9k; Porsche counts single ignitions as relevant |
| dumpTime / dumpSlipAV | 0.15 s / 150 rad/s (1430 rpm) | A "dump" engages 0→90% capacity faster than a human launch modulates |
| shockBreak / shockPMax | 1.8 / 0.10 (off until calibrated) | Design amplification range 1–2.8 (Machinery's Handbook via Eng-Tips) |
| lugging | < max(1500, 1.8·idle) rpm, throttle > 0.6, > 1.5 s | Grade only |

### Gaps
- None of this was executed. Validate in `mods/unpacked` with Ctrl+R:
  - Dump `gearbox.cumulativeInertia`, the grind duration and the SF values during deliberate abuse.
  - Check that the `updateGrinding` replacement keeps the grind sound in sync (the vanilla loop is started in `setGearGrinding`, [mg] L159-163).
  - Confirm `onReset` ordering.
- Whether vehicle-Lua `io.open(name, "a")` (append) works in BeamNG's virtual filesystem is unverified. The vanilla precedent uses "w" only. Fallback: keep rows in memory and rewrite the file with "w" every N shifts.

## 7. Per-shift grading, on-screen feedback and CSV log

### Takeaway
A shift record opens when the gearbox leaves a gear (index goes to 0 through our `setGearIndex` wrapper) and closes about 1.5 s after the next gear engages, or on abort. That window captures neutral time, clutch use, block or clash, rev-match error at re-engagement, slip energy, peak over-rev and shock factor. A 100-point score maps to a letter grade, shown for about 4 s and appended to a CSV per car. Nothing in vanilla does this. The vanilla "Good shift, perfection: %.1f%%" line is a commented-out print ([mg] L244).

### Cited Findings
- **[src]** Data available each frame or call:
  - `availableSyncTime` (the argument to `setGearIndex`, [sl] L552).
  - Pedal `input.clutch`, plus `electrics.values.clutch_input` (round 1, [inp] L683-686).
  - `clutch.clutchRatio` ([fc] L109); `engine.outputAV1`; `gearbox.inputAV`/`outputAV1`/`outputTorque1` ([mg] L47-64).
  - `clutch.frictionLossPerUpdate` ([fc] L111).
  - `electrics.values.throttle`, `wheelspeed`.
  - `gearbox.synchroWear` ([mg] L615).
- **[src]** Display: `guihooks.message(text, 4, "strictManual.grade")` ([gh] L126-129). Logging: `io.open` CSV, as vanilla `telemetryLogger.lua` L43-57 does, to a relative path in the user folder.
- **[doc]** Round 1: develop in `mods/unpacked/<name>` and reload with Ctrl+R ([BeamNG protocols doc](https://documentation.beamng.com/modding/protocols/)).

### Inferences — grading spec ([design])
Metrics per shift:

| Field | Definition |
|---|---|
| from, to | Gear indices |
| t_neutral_s | `availableSyncTime` |
| t_total_s | Old gear out → new gear engaged |
| need_s | Δω₀ / (synchroRate·wc) |
| pedalMax, pedalAtSelect | Peak clutch pedal during the shift; pedal when the gear was selected |
| result | ok / clutchless_ok (within tolerance) / blocked / clash / aborted |
| wearAdded_pct, dogAdded | Damage from this shift |
| revErr_rpm | (engine AV − gearbox input AV)·9.549 when capacity first passes 0.3 on re-engagement; signed (+ = engine too high) |
| slip_kJ | Σ frictionLossPerUpdate from re-engagement start to lock-up |
| peakRPM, peakRatio | Max engine rpm and r in the 1.5 s after engagement |
| shockSF | Peak shock factor in the 0.4 s after lock-up |
| lug, riding, popout | Flags |

**Score (start at 100, floor 0).**

| Event | Penalty |
|---|---|
| Clash with clutch | −25 |
| Clash without clutch | −45 |
| Blocked (early lever) | −5 |
| Clutch not used beyond tolerance | −15 (if not already penalised by a clash) |
| Rev-match error | −min(30, abs(revErr)/50): 500 rpm error = −10, ≥ 1500 = −30. Applies on downshifts; on upshifts, errors over 800 rpm give −min(15, …) (a dump after a slow shift) |
| Slip energy above 1.5 × an ideal-launch reference (for shifts, > 5 kJ) | −10 |
| shockSF > 1.4 | −15 |
| Over-rev, r 1.0–1.05 | −10 |
| Over-rev, 1.05–1.10 | −25 |
| Over-rev, ≥ 1.10 | −60, and the grade is forced to F |
| Lug or riding flag | −10 each |
| Upshift t_total > 1.0 s (slow, unless cruising) | −5 |

Letters: A ≥ 90, B ≥ 75, C ≥ 60, D ≥ 40, F < 40.

**On-screen line** (one line, about 4 s), for example: `2→3  B 82 | 0.31 s (need 0.23) | clutch 96% | +180 rpm | no grind | peak 6,050 (0.97×)`. On a clash, a second message gives the synchro percentage, as vanilla does.

**CSV**, per car and session, for example `strictManual/<car>_<date>.csv`. Header:
`t,car,from,to,score,grade,t_neutral_s,t_total_s,need_s,pedalMax,pedalAtSelect,result,wearAdded_pct,dogAdded,revErr_rpm,slip_kJ,peakRPM,peakRatio,shockSF,lug,riding,popout`.
The same mod works for the Windows friend: vehicle Lua is platform-neutral and relative paths land in that user's BeamNG folder.

**Minimal code skeleton** (untested; shows the hook mechanics, not every branch):
```lua
-- lua/vehicle/extensions/auto/strictManual.lua
local M = {}
local abs, min, max = math.abs, math.min, math.max
local C = {blockMargin=0.5, engageAV=5, wearPerJ=2.5e-5, clashWear=0.01, dogPerClash=0.05, popBase=0.15,
           floatRatio=1.10, bendRatio=1.20, boomRatio=1.35, dumpTime=0.15, dumpSlipAV=150, shockBreak=1.8, shockPMax=0}
local gb, cl, eng, seen, origSet, origGrind
local mode, dog = nil, {}          -- "block" / "clash" for the pending grind; dog-tooth wear per gear

local function wc(i) return linearScale(gb.synchroWear[i], 0.1, 1, 1, 0.4) end           -- mirrors manualGearbox.lua L211
local function clutchIn(i) return (1 - (cl.clutchRatio or 1)) >= gb.shiftRequiredClutchInput[i] end

local function strictSet(dev, idx, t)
  origSet(dev, idx, t)                                    -- vanilla classification (L196-275)
  if idx == 0 or not dev.isGrindingShift then mode = nil return end
  local i = dev.grindingShiftTargetIndex
  local dAV = abs(dev.outputAV1 * dev.gearRatios[i] - dev.inputAV)
  local need = dAV / (dev.shiftMaxSynchroRate[i] * wc(i))
  if clutchIn(i) and t and t >= C.blockMargin * need then
    mode = "block"; if dev.gearGrindLoop then dev.gearGrindLoop:setVolumePitch(0, 0, 0, 0) end
  else
    mode = clutchIn(i) and "clashClutch" or "clash"
    dev.synchroWear[i] = min(1, dev.synchroWear[i] + C.clashWear * min(dAV / 200, 2))
    dog[i] = min(1, (dog[i] or 0) + C.dogPerClash * min(dAV / 100, 3))
  end
end

local function strictGrind(dev, dt)                       -- physics rate (called from neutralUpdateTorque, L72)
  if not dev.isGrindingShift then return end
  local i = dev.grindingShiftTargetIndex
  local dAV = dev.outputAV1 * dev.gearRatios[i] - dev.inputAV
  local cin = clutchIn(i)
  if dev.synchroWear[i] >= 1 or (abs(dAV) < C.engageAV and cin and mode ~= "clash") then
    return origGrind(dev, dt)                             -- vanilla engages (<20 rad/s) and runs selectUpdates (L117-128)
  end
  local T = 0
  if mode == "block" and cin then T = dev.shiftMaxSynchroRate[i] * wc(i) * dev.cumulativeInertia
  elseif mode ~= "block" and cin then T = 50 end          -- clutchless clash: teeth skate, nothing syncs the engine
  dev.grindingTorque, dev.grindingTorqueSign = T, sign(dAV)
  dev.grindingTorqueReactionSign = sign(dAV) * sign(dev.gearRatios[i])
  if mode ~= "block" then
    dev.synchroWear[i] = min(1, dev.synchroWear[i] + abs(dAV * 50 * dt) * C.wearPerJ)
    if dev.gearGrindLoop then dev.gearGrindLoop:setVolumePitch(1, abs(dAV) * 9.5493, 1, 1) end
  end
end

local function detect()
  seen = powertrain.getDevice("gearbox"); gb = seen; cl = gb and gb.parent; eng = powertrain.getDevice("mainEngine")
  if not (gb and gb.type == "manualGearbox" and cl and cl.type == "frictionClutch" and eng) then gb = nil return end
  origSet, origGrind = gb.setGearIndex, gb.updateGrinding  -- instance fields (L536-537)
  gb.setGearIndex, gb.updateGrinding = strictSet, strictGrind
  eng.maxOverRevDamage = 1e9                              -- hand over-rev to the peak rule below (or use knob 1 instead)
end

local peakR, overT = 0, 0
local function updateGFX(dt)
  if powertrain.getDevice("gearbox") ~= seen then detect() end
  if not gb then return end
  -- over-rev, peak-based (section 6C)
  local r = eng.outputAV1 / eng.maxAV
  if r > 1.02 then peakR = max(peakR, r); if r > C.floatRatio then overT = overT + dt end
  elseif peakR > 0 then
    if peakR >= C.boomRatio then eng:lockUp(); damageTracker.setDamage("engine", "catastrophicOverrevDamage", true)
      guihooks.message("Money shift: engine destroyed", 6, "strictManual.overrev")
    elseif peakR >= C.bendRatio or (peakR >= C.floatRatio and overT > 0.02 and math.random() < 0.5 * (peakR - 1.10) / 0.10) then
      eng:scaleOutputTorque(peakR >= C.bendRatio and linearScale(peakR, 1.20, 1.35, 0.85, 0.55) or 0.92, 0.2)
      damageTracker.setDamage("engine", "mildOverrevDamage", true)
      guihooks.message(string.format("Over-rev %.0f rpm (%.2fx): valvetrain damaged", peakR * eng.maxAV * 9.5493, peakR), 6, "strictManual.overrev")
    end
    peakR, overT = 0, 0
  end
  -- pop-out on load reversal, clutch-dump shock, riding/lugging, shift grading + CSV: see sections 6B/6D-F and 7
end

M.onExtensionLoaded = function() detect(); if not gb then return false end end
M.updateGFX = updateGFX
M.onReset = function() mode, peakR, overT = nil, 0, 0 end   -- device reset already re-zeroed wear (L470-479)
return M
```
- A device-level reinit replaces the gearbox object; `detect()` re-wraps it (same idea as manualRealism L130).
- `onExtensionUnloaded` should restore `origSet`/`origGrind` when the device is still the same object.

### Gaps
- Signed rev-match error at "capacity > 0.3" assumes manualRealism's capacity mapping. Without manualRealism, use `clutchRatio² > 0.3` directly (round 1 regime).
- The grade weights are judgment. Adjust them after a session of CSV data.

## 8. Synthesis table

### Takeaway
Vanilla punishes clutch heat reasonably, punishes huge money shifts only if the driver stays off the clutch for seconds, and barely punishes grinding. Nothing is ever refused, nothing pops out, nothing breaks from shock, and reset erases it all. The strict-manual extension fixes each case with sourced or explicitly game-design thresholds.

### Cited Findings
- All rows below come from sections 1–7. Source labels are in the cells' originating sections.

### Inferences
| Mistake | Vanilla consequence (0.40.6) | Real consequence | Proposed mod behaviour | Thresholds |
|---|---|---|---|---|
| Banging gears without the clutch | Grind with 50 N·m pull, then auto-engages at < 191 rpm; ≈ 5–7% synchro wear per bang; gear lost at 100% ([mg] L99-148, L214-231) | Lever blocked: the synchro cannot drag engine inertia. Forcing it clashes the dog teeth, wears blocker and chamfers, breaks keys (Transmission Digest) | Clash: loud grind, no engage until the lever returns to N; 5× wear plus a per-clash sting; dog wear → pop-out | Clutch < 0.8 pedal and Δω > 50 rpm; wearPerJ 2.5e-5; clashWear 0.01·min(Δω/200,2) |
| Shifting too fast for the synchros (clutch in) | Grind then engage; ≈ 0.1–0.4% wear; default 5000 rad/s² means only near-instant shifts grind ([mg] L233-242) | Notchy and blocked until synced, then it goes in. A crunch only if forced past the blocker (x-engineer, Transmission Digest) | Blocked: silent delay, engages when synced. Forced (< 50% of needed time): crunch with wear | synchroRate 1200; blockMargin 0.5; engageAV 5 rad/s |
| Money shift (downshift that over-revs) | Rev limiter bypassed. Damage accrues over time above 1.05 × jbeam maxRPM; Bastion 3→2 @ 6k is harmless if the clutch goes in within 0.75 s ([ce] L498-528, L737) | Peak-rpm event: valve float, valve-piston contact, bearings, delayed timing-chain failure. Porsche: ≥ 1.10 × limiter "major", ≥ 1.32 × top band (PCA, LN, 911virgin) | Peak-based: warning, then chance of valve damage, then certain torque loss, then lock-up; vanilla damage flags and messages | 1.05 warn; 1.10 float (20 ms); 1.20 bent; 1.35 lock-up (× limiter) |
| Half-engaged / forced gear | Not modelled (binary HGP; pop-out code commented out, [mg] L182-193) | Worn back-tapers or dogs → jumps out under load or decel (x-engineer) | Dog wear from clashes; pop-out roll on each load reversal; vanilla's synchro-wear pop-out rule restored | p = 0.15·dog² per reversal; synchro ≥ 0.75 → 1–5%/s |
| Dumping the clutch | Only clutch heat (small for a quick dump); no driveline breakage path ([fc] L19-77, [shaft] L213-216, [pt] L798-826) | Shock = engine torque + inertia torque; amplification 1–2.8×; worst with grip (Eng-Tips) | Detect dump; log shock factor; optional break of halfshaft or driveshaft via breakDevice; fatigue sum | 0→90% capacity < 0.15 s with slip > 1430 rpm; SF > 1.8; pMax 0.10 (off until calibrated) |
| Riding the clutch | Light slip never heats past about +50 °C; no lining wear ([fc] L24-26) | Lining and release-bearing wear, glazing (Transmission Digest lists it as abuse) | Lining wear from slip energy; "riding" flag and grade penalty; vanilla thermals kept | −1% capacity per MJ of slip; 0.05 < capacity < 0.9 for > 2 s |
| Lugging | Not modelled | Knock and bearing load (unsourced here) | Grade penalty and message only | < max(1500, 1.8·idle) rpm, throttle > 0.6, > 1.5 s |
| Pressing R after abuse | Synchros, gears and over-rev damage all reset ([mg] L470-479, [ce] L1397) | Damage persists | Optional persistence through onReset with a per-car JSON | Off by default |
| No feedback on technique | Synchro % message only; "perfection" print commented out ([mg] L244) | — | Per-shift score, letter grade, 4 s on-screen line, CSV per car | A ≥ 90, B ≥ 75, C ≥ 60, D ≥ 40 |

### Gaps
- Thresholds marked as game-design choices (wear per grind, pop-out rate, shock break probability, lining wear) have no real-world dataset behind them. Tune them from the CSV log after a test session.

[mg]: BeamNG.drive/lua/vehicle/powertrain/manualGearbox.lua
[sl]: BeamNG.drive/lua/vehicle/controller/vehicleController/shiftLogic/manualGearbox.lua
[ce]: BeamNG.drive/lua/vehicle/powertrain/combustionEngine.lua
[cet]: BeamNG.drive/lua/vehicle/powertrain/combustionEngineThermals.lua
[fc]: BeamNG.drive/lua/vehicle/powertrain/frictionClutch.lua
[shaft]: BeamNG.drive/lua/vehicle/powertrain/shaft.lua
[pt]: BeamNG.drive/lua/vehicle/powertrain.lua
[main]: BeamNG.drive/lua/vehicle/main.lua
[dt]: BeamNG.drive/lua/vehicle/damageTracker.lua
[gh]: BeamNG.drive/lua/common/guihooks.lua
[utils]: BeamNG.drive/lua/common/utils.lua
[math]: BeamNG.drive/lua/common/mathlib.lua
[inp]: BeamNG.drive/lua/vehicle/input.lua
[vst]: BeamNG.drive/locales/translations/en-US/vehicleSystems.translation.json
[loc]: BeamNG.drive/locales/translations/en-US/main.translation.json
