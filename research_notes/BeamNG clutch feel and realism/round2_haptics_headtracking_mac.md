# Round 2: feel cues a passive MOZA rig can't give (haptics, head tracking), on a Mac running BeamNG under CrossOver

Scope: MOZA R5 + ES rim, SR-P Lite pedals, HGP shifter, BeamNG.drive 0.40.6 in a CrossOver 26.3 bottle ("Steam") on an Apple Silicon Mac (macOS 27). Source labels: **[src]** = read directly in the local BeamNG install (file links at the bottom); **[doc]** = official docs; **[vendor]** = manufacturer or retailer page; **[paper]** = engineering literature or patent; **[forum]** = community report; **[derived]** = my arithmetic or design inference. **UNTESTED ON MAC** marks anything nobody has reported working on macOS + CrossOver. The companion note `moza_hardware_and_mods.md` section 6 already covers SimHub-on-Linux, Monocoque, and OutGauge basics; this round adds cue physics, prices, the native synthesis route, the custom-protocol fields, and head tracking.

## 1. What the real-car cues physically are (frequency and rough amplitude)

### Takeaway
Most of what you "feel" in a manual car sits in three bands. Below about 10 Hz are driveline shuffle and shunt (2–10 Hz) and clutch judder (5–20 Hz, typically 10–12 Hz); these are motion, not buzz. From about 20 to 100 Hz are engine firing at low rpm (a 4-cylinder idles at about 27 Hz, a V8 at about 50 Hz), road texture, and rumble strips (50–100 Hz). Above about 150 Hz are gear rattle and synchro grind (hundreds of Hz to kHz), which the hand on the lever feels best, since fingertip sensitivity peaks near 250 Hz. Seat bass shakers cover only the middle band (roughly 10–80 Hz). I found no published seat-acceleration amplitudes for these cues, so amplitudes have to be tuned by feel.

### Cited Findings
- **Engine firing frequency.** In a four-stroke engine each cylinder fires once every two crank revolutions, so the main firing order equals cylinders ÷ 2. Frequency (Hz) = order × rpm/60. — [carnoise substack, "An ode to engine orders"](https://carnoise.substack.com/p/an-ode-to-engine-orders); [Wikipedia, Firing order](https://en.wikipedia.org/wiki/Firing_order); a USPTO engine-monitoring patent gives the same rpm/60 × cylinders-per-revolution form — [US 11008964](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/11008964).
- **Clutch take-up judder** is "the first rigid body low frequency (5-20Hz) torsional mode of the clutch system", occurring during engagement. — [Loughborough, "Effect of clutch lining frictional characteristics on take-up judder"](https://repository.lboro.ac.uk/articles/Effect_of_clutch_lining_frictional_characteristics_on_take-up_judder/9562334/files/17194505.pdf). A drivetrain patent in the same search gives "generally smaller than 20 Hz, in most cases typically 10-12 Hz". The excerpt didn't isolate which patent; it is one of [US 9206898](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/9206898) or [US 10384685](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/10384685).
- **Judder and engine orders.** Judder worsens when engine speed harmonics coincide with the clutch system's natural frequency. Engine-related judder can be identified because its frequency is "essentially equal to, or essentially half as high as, the engine frequency" (patent). — [Lancashire / SAE 2018-01-1475 (Patel et al.)](https://knowledge.lancashire.ac.uk/id/eprint/32103/1/32103%20Patel-et-al-SAE-2018-01-1475.pdf); [US 10384685](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/10384685) (search excerpts). There is a separate high-frequency judder-type noise ("eek", "squeal") at 200–1000 Hz. — [UNIMORE, MSSP 2023](https://iris.unimore.it/bitstream/11380/1298645/13/1-s2.0-S0888327023001632-main_compressed.pdf)
- **Shuffle, shunt and clunk.**
  - Shuffle is the first rigid-body mode of the whole driveline, below the judder frequency, and shunt (the fore-aft jolt) is coupled to it. — Loughborough clutch-judder literature (search excerpt) — [Loughborough repository](https://repository.lboro.ac.uk/articles/Effect_of_clutch_lining_frictional_characteristics_on_take-up_judder/9562334/files/17194505.pdf)
  - Shuffle frequency "is usually in the range 2–7 Hz". The first swing of transient torque "can be 2–3 times the steady state response" and is perceived as the short jerk of clonk. Shuffle is excited by rapid engine or brake torque change, clutch engagement, or gear shifting. — [core.ac.uk driveline clonk paper](https://core.ac.uk/download/288388431.pdf)
  - Transients occur at 2–10 Hz depending on gear. — [UTS paper](https://opus.cloud1.lib.uts.edu.au/bitstream/10453/7130/1/2005003577.pdf)
  - Tip-in/tip-out is the classic trigger. — [SAE 850967 (Krenz)](https://saemobilus.sae.org/content/850967)
  - Clonk needs lash and torque reversal. — [SAE 2001-01-1502](https://saemobilus.sae.org/content/2001-01-1502)
- **Gear rattle** (unloaded gears hammering in their backlash, driven by engine torsionals) sits at 450–4000 Hz at idle and creep in one SAE SUV study (search excerpt). — [SAE 2021-01-0702](https://saemobilus.sae.org/papers/research-manual-transmission-rattle-noise-experiment-technique-2021-01-0702)
- **Grind / clash.** Clash happens when the shift completes before the synchronizer has matched speeds. Forcing a shift "rush[es] past the synchronizer leading to grinding", and cold fluid slows synchro action. No grind frequency in Hz was found. — [NHTSA TSB MC-10126251](https://static.nhtsa.gov/odi/tsbs/2014/MC-10126251-9999.pdf); [US 6561051](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/6561051)
- **[src] BeamNG's grind model.**
  - While a grinding shift is active, grinding torque is scaled from max down to 10% as the speed difference across the synchro goes from 1 to 1000 rad/s.
  - The grind sound's pitch is set to |speed difference| × avToRPM.
  - Synchro wear accumulates per gear, and a gear is disabled at 100% wear ("Synchronizer damage (Gear n): x%").
  - Source: [manualGearbox.lua L99–141][mg]
- **Ride and road texture.**
  - Body bounce of a medium car is about 1–1.5 Hz and the wheel mode is about 10 Hz. — [2-DOF ride comfort notes (Scribd)](https://www.scribd.com/document/7082834/2dof-ridecomfort)
  - A seat patent places wheel hop at about 12–17 Hz. — [US 7073865](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/7073865)
  - Humans have the lowest tolerance for vibration between 3 and 8 Hz. — [Chalmers thesis](https://odr.chalmers.se/bitstreams/e56c17f2-1362-4b18-9b08-3c22d0a2aecb/download)
  - ISO 2631 weighting is split into 1–4, 4–8 and 8–80 Hz intervals (secondary description, not the standard itself). — [Scribd ride-comfort notes](https://www.scribd.com/document/7082834/2dof-ridecomfort)
- **Rumble strips (a proxy for kerbs).**
  - Frequency ≈ speed ÷ groove spacing. A cylindrical strip at 60 mph gives about 75 Hz, and a 12-inch bump-grind gives 88 Hz.
  - Michigan sinusoidal strips peaked at 100 / 80 / 63 / 50 Hz for 12 / 14 / 18 / 24-inch wavelengths.
  - Interior analysis used 31.5–315 Hz. Vibration was felt in cars but not in large trucks.
  - Sources: [NASEM, Effective Low-Noise Rumble Strips (2024)](https://www.nationalacademies.org/read/27861/chapter/4); [NAP 14323](https://www.nap.edu/read/14323/chapter/11)
- **Hand and foot sensitivity.**
  - Fingertip vibrotactile sensitivity peaks near 250 Hz. The Pacinian range runs about 65–400 Hz, with thresholds flat across 10–65 Hz. — [PMC6577777](https://pmc.ncbi.nlm.nih.gov/articles/PMC6577777)
  - The Pacinian channel is about 63–250 Hz at the fingertip; the same study covers toe and heel, but I did not extract those values. — [Southampton 2008, thresholds at finger, forearm, toe and heel](https://eprints.soton.ac.uk/58637/1/14594_DJW_MM_MJG_2008_Vibrotactile_thresholds_at_finger_forearm_toe_and_heel.pdf)

### Inferences
- **[derived] Main firing frequency (Hz) vs rpm** (even-firing engines):

| rpm | 4-cyl (×2) | 6-cyl (×3) | V8 (×4) |
|---|---|---|---|
| 700 (idle) | 23 | 35 | 47 |
| 800 (idle) | 27 | 40 | 53 |
| 1500 | 50 | 75 | 100 |
| 2400 | 80 | 120 | 160 |
| 3000 | 100 | 150 | 200 |
| 6000 | 200 | 300 | 400 |
| 7000 | 233 | 350 | 467 |

  A shaker rated 10–80 Hz (BST-1) can reproduce true firing frequency only up to about 2400 rpm on a 4-cylinder and about 1200 rpm on a V8. That is exactly the range where firing vibration is strongest at the seat (idle shake, lugging, clutch take-off). Above it, a synthesizer should fold the frequency down (for example, halve it) and fade the amplitude, the way SimHub's "frequency range" mode maps weak-to-strong effects onto a from–to band ([SimHub wiki](https://github.com/zegreatclan/SimHub/wiki/Shake-It-for-bass-shakers)).
- **[derived] Grind estimate.** A synchro or dog clash rate is roughly (engagement teeth) × (speed mismatch in rev/s). Assuming 30–40 teeth (an unsourced assumption) and a 1000–2000 rpm mismatch, that gives roughly 500–1300 Hz. This is a hand cue (knob LRA or exciter), not a seat-shaker cue. BeamNG already exposes the mismatch that drives it (section 3).
- **[derived] Kerbs.** Kerb ridges follow the same speed ÷ spacing rule as rumble strips. At 30 m/s over 0.3 m spacing that is 100 Hz, so a 10–80 Hz shaker covers kerbs only at lower speeds or wider ridge spacing.
- **[derived] Which actuator suits which cue.**
  - Shuffle and shunt (2–10 Hz) are below every tactile transducer's rated band. On a fixed rig they are better rendered as a short amplitude-modulated burst (for example, a 30–40 Hz carrier modulated at 3–6 Hz) or left to the wheel's force feedback.
  - Judder (5–20 Hz) sits at the bottom edge of shaker capability. The same carrier-plus-modulation trick applies.
  - Firing frequency, road texture and kerbs suit a seat shaker.
  - Grind and gear engagement suit the hand on the lever.

### Gaps
- I found no source that measures seat or pedal acceleration amplitudes (m/s²) for idle shake, clutch judder, gear-engagement clunk, or 4-cylinder vs V8 at the seat. Amplitudes must be set by ear and feel.
- I found no measured synchro-clash or grind frequency in Hz; the 500–1300 Hz figure is my estimate from an assumed tooth count.
- No race-kerb-specific vibration spectra were found; rumble strips are used as a proxy.
- Foot (toe and heel) vibrotactile thresholds exist in the Southampton paper but weren't extracted.

## 2. Hardware options, prices (USD, late 2026) and where they mount

### Takeaway
A complete seat-haptics chain costs about $120–170: one Dayton BST-1 (about $78) or a pair of TT25-8 pucks (about $18–24 each), a small class-D amp (Fosi TB10D, about $60 on sale), and a $20–30 class-compliant USB audio dongle so the shaker gets its own output on the Mac. The most notable pedal option is MOZA's own Pedal Haptic Feedback (PHF) kit. It costs about $39–45, lists the SR-P Lite as compatible, and runs up to 100 Hz, but it is configured in Pit House (Windows), so driving it from the Mac is unproven. MOZA's "Active Shifter" ($588) is a separate force-feedback base, not an HGP add-on. A DIY shifter-knob haptic (DRV2605L at $7.95 plus a small LRA and an ESP32) is cheap but needs 3D printing and firmware.

### Cited Findings
**Seat transducers**
- **Dayton BST-1.**
  - Specs: 10–80 Hz, Fs 30 Hz, 50 W RMS, 4 Ω, 3.75 lb. Set the amp's low-pass to 80 Hz or lower.
  - Mounting: bolt with four fasteners to a rigid, flat surface under or behind the seat frame, clear of padding and moving parts.
  - Price: MSRP $77.99. Dayton names its BSA-200 (drives up to four BST-1s), DTA-100LF and DTA-2.1BT2 as matching amps; no prices were shown.
  - Source: [Dayton Audio BST-1](https://www.daytonaudio.com/product/1245/bst-1-high-power-pro-tactile-bass-shaker-50-watts). Retail listings range $66–100. — [eBay](https://www.ebay.com/p/1130487728); [Newegg](https://www.newegg.com/p/0S6-00SH-00243)
- **Dayton TT25-8 PUCK.** 20–80 Hz, Fs 40 Hz, 15 W RMS / 30 W max, 8 Ω, 3.5" diameter × 1". $17.98 at Parts Express (MSRP $23.99); a 4-pack exists. — [Parts Express](https://www.parts-express.com/Dayton-Audio-TT25-8-PUCK-Tactile-Transducer-Mini-Bass-Shake-300-386); [Dayton TT25-8](https://www.daytonaudio.com/product/1104/tt25-8-puck-tactile-transducer-mini-bass-shaker); [4-pack](https://daytonaudio.com/product/1668/tt25-8-puck-tactile-transducer-mini-bass-shaker-8-ohm-4-pack)
- **ButtKicker Mini LFE.** $109.99 official. The response is "about 5–200 Hz" in the text but 10–200 Hz in the spec table; a retailer says 10–350 Hz, and one user's sine test didn't reach 5 Hz. 4 Ω, 50–250 W. — [ButtKicker](https://thebuttkicker.com/products/buttkicker-mini-lfe-haptic-transducer); [Full Compass](https://fullcompass.com/prod/636714-buttkicker-bk-mini-lfe-restock-item-buttkicker-mini-lfe); [Bax-shop review](https://www.bax-shop.co.uk/passive-subwoofer/fischer-amps-buttkicker-mini-lfe)
- **ButtKicker Gamer PLUS.** US list $279.95 (both US listings found were sold out; another showed $319.99). The maker calls it "ideal for gaming chairs and small to medium sim rigs"; Gamer PRO is $349.95. — [Sim-Motion US](https://us.sim-motion.com/products/buttkicker-gamer-plus); [Velocity Pro Sims](https://www.velocityprosims.com/products/buttkicker-gamer-plus); [ButtKicker](https://thebuttkicker.com/products/buttkicker-gamer-plus/)

**Amps and audio outputs**
- **Fosi amps.** TB10D $59.99 on sale ($79.99 list). BT20A $79.99. BT20A Pro $99.99 (RCA/Bluetooth in, pre-out). BT20A MAX $229.99. — [Fosi sale page](https://fosiaudio.com/pages/summer-sale); [ecoustics](https://www.ecoustics.com/products/fosi-audio-bt20a-max/); [SoundGuys](https://www.soundguys.com/product/fosi-audio-bt20a-pro-amplifier/)
- **USB audio dongles.**
  - Behringer UCA222: class compliant (plug-and-play on Mac), 2 RCA outs, about $19.50–26. — [Adorama](https://www.adorama.com/BEUCA222.html); [Equipboard](https://equipboard.com/items/behringer-u-control-uca222-usb-audio-interface); [Musicstore](https://www.musicstore.de/en_US/USD/Behringer-UCA222/art-PCM0008615-000)
  - A DIY haptic-pedal write-up says a UCA202 "should suffice" at about $30 and that a separate audio interface is needed for haptics. — [blekenbleu haptics notes](https://blekenbleu.github.io/pedals/haptic.htm)
- **SimHub ShakeIt** drives up to 8 channels per audio interface, and several interfaces at once. — [SimHub wiki](https://github.com/zegreatclan/SimHub/wiki/Shake-It-for-bass-shakers)

**Pedal haptics**
- **MOZA PHF (Pedal Haptic Feedback).**
  - Capability: "capable of frequencies up to 100 Hz" (Pit House frequency 0–100 Hz, intensity 0–100%), with Pit House effects ABS, TC, engine RPM, lock-up, wheel slip and gear shifts. Clutch bite is not listed.
  - Compatibility: the specs list SR-P, SRP2, CRP2 and SR-P Lite; the feature text says "SRP Lite2".
  - Connection: a separate control box (12 V 2 A) connects directly to the PC or through a MOZA wheelbase. An "Open Ecosystem" mode allows third-party non-active pedals with custom mounts.
  - Motor type: not stated.
  - Source: [MOZA PHF page](https://mozaracing.com/pages/phf-module)
- **PHF price and review.**
  - About $39–45 for the kit (module, control box, cables), €45 in the EU, extra modules about €23. — [OC Racing review](https://ocracing.com/?p=51576)
  - OC Racing (MOZA-sponsored; unit supplied free) used it with SR-P Lite pedals. They praised the easy Pit House setup, said the feedback lacks the sharpness of linear systems, and noted a mostly plastic build. — [OC Racing review](https://ocracing.com/?p=51576)
  - Another review (search excerpt) says the clutch can vibrate around the simulated bite point but found it not especially realistic. — [boxthislap](https://boxthislap.org/moza-phf-pedal-haptic-feedback-kit/) (direct fetch blocked by a bot check)
  - Retail: AU$89 at JB Hi-Fi, £38.99 at Scan. — [JB Hi-Fi](https://www.jbhifi.com.au/products/moza-pedal-haptic-feedback-kit); [Scan](https://www.scan.co.uk/products/mozapedalhapticfeedbackkit-independent-control-box-high-performance-motor-integrated-mounting-bracke)
- **Simagic P-HPR.** A linear haptic module, $43.99–49 in the US. Frequency and amplitude are adjustable in SimPro Manager, and SimHub is supported. Simagic says it is "exclusively designed for SIMAGIC products"; a retailer says other brands need a universal driver. — [Simagic P-HPR](https://simagic.com/pages/details-p-hpr); [Apex Sim Racing](https://www.apexsimracing.com/products/haptic-pedal-reactor); [Trakracer](https://trakracer.com.au/products/simagic-haptic-pedals-reactor)
- **Others.**
  - Simucube ActivePedal Pro €1,682–3,424; Ultimate €2,159–6,381. — [Simucube](https://simucube.com/?p=63499)
  - Asetek's Invicta and Initium clutches give a mechanical bite point; no haptic motor was found. — [Podium1](https://podium1racing.com/products/asetek-invicta-clutch)
  - Heusinkveld: no pedal-haptic product found.
  - 3DRap "Feeling PRO" (4 × 12 V rumble motors, SimHub-driven, €169–389) and a Printables SR-P haptic-motor mount are in the companion note — [3DRap](https://3drap.it/what-can-i-use-to-improve-the-moza-sr-p-and-sr-p-lite-pedals); [Printables 1266399](https://www.printables.com/model/1266399-moza-r3-to-r12-srp-pedals-simrig-mods)

**Shifter haptics**
- **MOZA Active Shifter.** The AB9 force-feedback base with H-pattern and sequential knobs: 12 Nm peak, 9 Nm continuous, dual servos for "vibration and resistance to mimic real-world gearboxes", with vibration, clicks and grinding effects. $588 bundle. The $39 knob "requires the firm's flight simulator-focused AB9 FFB Base to work". — [Traxion (18 Mar 2025)](https://traxion.gg/mozas-active-shifter-is-a-haptic-gear-shifter-with-12-nm-of-peak-torque/); [MOZA active shifter knob](https://mozaracing.com/products/active-shifter-knob); [Best Buy $39.99](https://www.bestbuy.com/product/moza-racing-active-grip-sim-racing-shifter-knob-for-pc/J3R84PHWQS)
- **HGP knob mount.** The HGP's replaceable knob "supports most aftermarket knobs with standard threading". — [MOZA CA HGP page](https://ca.mozaracing.com/products/hgp-shifter)
- **DIY knob driver.** Adafruit DRV2605L breakout: $7.95 (1–9 units). It drives both ERM and LRA motors over I2C and works with Arduino, Raspberry Pi and CircuitPython; the motor is sold separately. — [Adafruit 2305](https://www.adafruit.com/products/2305)

### Inferences
- **[derived] Cheapest full seat chain:** BST-1 ($77.99) + Fosi TB10D ($59.99) + UCA222 (~$26) ≈ **$164**. With two TT25-8 pucks instead (~$36), it is about **$122**. The TB10D is stereo, so channel L can drive the seat and channel R a puck on the pedal plate or heel rest. That puts two independent effect channels on one $26 dongle.
- **Mounting.**
  - BST-1: bolted under the seat frame or seat slider plate, per Dayton's guidance.
  - TT25-8: a puck epoxied or bolted to the pedal baseplate or heel plate gives a foot-level cue cheaply. On a specific pedal arm (clutch), a TT25 is heavy for a moving arm; the PHF or a small LRA/ERM is the better fit there.
  - HGP: either a 3D-printed knob on the standard thread with an LRA inside (wired through a thin cable along the lever) or a TT25 clamped to the shifter's mounting plate, so the whole lever buzzes. The knob is better for grind (Pacinian band), and the plate mount is simpler.
- **Clutch pedal first.** Per the user's setup notes, the stock SR-P Lite has no clutch pedal, so any clutch-pedal haptic depends on first adding one (companion note, section 1).
- **MOZA PHF on the Mac is unproven.** It is configured and fed from Pit House. Whether its control box can be driven over USB serial from macOS (as the user already does for base settings via Boxflat's protocol), or whether Pit House's telemetry-to-haptics works inside CrossOver, is unknown. Buy it only if willing to experiment. The cheap price lowers the risk.
- **MOZA Active Shifter.** This is the only commercial product that would give real gear-engagement and grind resistance, but it replaces the HGP rather than adding to it. It depends on Pit House (Windows), and BeamNG support is unknown. Not a fit for this Mac setup.

### Gaps
- Dayton BSA-200 / DTA-100LF prices and current US stock for the ButtKicker Gamer PLUS were not found.
- No LRA or ERM motor prices were gathered (only the driver board).
- No documentation was found for the PHF control box's USB protocol, or whether Boxflat (the open-source MOZA tool) supports it. No data on whether PHF effects can be driven by audio or raw commands rather than Pit House.
- The Simagic P-HPR "universal driver" for non-Simagic pedals was not identified.
- No Heusinkveld or Asetek pedal-haptic products were found (absence of evidence, not confirmation).

## 3. Software on macOS: existing tools, Wine options, and the native route (BeamNG protocols)

### Takeaway
No ready-made macOS app turns BeamNG telemetry into tactile audio. SimHub (ShakeIt) is Windows-only, has a Linux/Wine guide, but has no macOS/CrossOver reports. SimHaptic appears to be a flight-sim product, and its page could not be loaded. The practical route is a small native program. It uses Python with sounddevice/numpy, or Swift with AVAudioEngine (the user already runs a compiled Swift audio player). It listens on 127.0.0.1 to BeamNG's OutGauge (rpm/gear/clutch/throttle) and MotionSim (BNG1 accelerations) UDP feeds and synthesizes effects to the USB dongle, leaving game audio on the normal output. A custom BeamNG protocol mod can add the cues OutGauge lacks: transmitted clutch torque, clutch slip, grinding state, per-wheel slip and surface. These fields exist in the local Lua source.

### Cited Findings
- **[doc] OutGauge layout (LFS format, in order).**
  - Fields: time (unsigned, always 0), car char[4] ("beam"), flags u16, gear char (R=0, N=1, 1st=2…), plid char (0), speed float m/s, rpm float, turbo float bar, engTemp float °C, fuel 0–1, oilPressure (0), oilTemp float °C, dashLights u32, showLights u32, throttle 0–1, brake 0–1, clutch 0–1, display1/display2 char[16] (empty), optional int id.
  - Implemented light bits: DL_SHIFT, FULLBEAM, HANDBRAKE, TC, SIGNAL_L/R, OILWARN, BATTERY, ABS. "Not all fields are implemented at the moment."
  - Source: [BeamNG protocols doc](https://documentation.beamng.com/modding/protocols/)
- **[doc][src] MotionSim layout (all float, after char[4] "BNG1").**
  - Fields: pos XYZ; vel XYZ; acc XYZ ("gravity not included"); up vector XYZ; roll/pitch/yaw position, velocity and acceleration.
  - In the shipped file, velocity, acceleration and angles are the *smoothed* values, and `isPhysicsStepUsed` returns true ("update rate could reach UP TO min(getMaxUpdateRate(), 2000 Hz)").
  - Sources: [BeamNG protocols doc](https://documentation.beamng.com/modding/protocols/); [motionSim.lua][ms]
- **[src] Defaults.**
  - OutGauge: off, 127.0.0.1:4444, max 60 Hz.
  - MotionSim: off, 127.0.0.1:**4444**, max 200 Hz. The default ports collide, so move one.
  - Source: [defaults.json L271–278][defs]
- **[doc] Custom protocol.**
  - Path: `USER_FOLDER/mods/unpacked/<name>/lua/vehicle/protocols/<name>.lua`. Reload with Ctrl+R, and pack via Mods Manager. Use a unique packet marker as "BNG1" does.
  - Source: [BeamNG protocols doc](https://documentation.beamng.com/modding/protocols/)
  - [src] The module interface, visible in the shipped motionSim.lua: `init`, `reset`, `getAddress`, `getPort`, `getMaxUpdateRate`, `isPhysicsStepUsed`, `getStructDefinition` (a C struct string that protocols.lua compiles with `ffi.cdef`), and `fillStruct(o, dtSim)`. protocols.lua sends packets with `socket.udp()`. — [motionSim.lua][ms]; [protocols.lua L150–159][proto]
- **[src] Fields a custom protocol can read** (vehicle Lua):
  - Clutch engagement: `electrics.values.clutchRatio` (and `clutch = 1 − clutchRatio`). — [vehicleController.lua L550–551][vc]
  - Friction-clutch device state: `device.clutchAngle` (wind-up angle across the clutch), `device.torqueDiff` / `device.outputTorque1` (torque transmitted through the clutch, clamped to lockTorque), and `device.clutchRatio`. — [frictionClutch.lua L91–109][fc]
  - Gearbox grinding: `device.isGrindingShift` (commented "expose the current grinding to the outside world"), `device.grindingTorque`, `device.grindingShiftTargetIndex`, and per-gear `device.synchroWear`. — [manualGearbox.lua L99–160][mg]
  - Per wheel: `wd.lastSlip`, `wd.lastSideSlip`, `wd.slipEnergy`, `wd.downForceRaw`, `wd.contactDepth`, `wd.contactMaterialID1/2`. — [wheels.lua L374][wh]
  - Engine load: `device.instantEngineLoad` / `device.engineLoad`. — [combustionEngine.lua L307–320, L588][ce]
  - Device lookup: `powertrain.getDevice(name)`, `getDevicesByType(type)`, `getDevicesByCategory(cat)`. — [powertrain.lua L901–923, L1154–1157][pt]
- **SimHub ShakeIt** offers a single-frequency mode (gain modulated only) or a frequency-range mode (weak effects at the "from" frequency, strong at "to"), plus Light / Adaptive / Fat hold modes. — [SimHub wiki](https://github.com/zegreatclan/SimHub/wiki/Shake-It-for-bass-shakers)
  - A DIY haptics page notes that ShakeIt needs "properly configured Windows Audio". — [blekenbleu](https://blekenbleu.github.io/pedals/haptic.htm)
  - No report was found of SimHub running under CrossOver on macOS (searched again this round; CrossOver 26.3 with Wine 11 and D3DMetal 3.0 is current). — [AlternativeTo, CrossOver 26 news](https://alternativeto.net/news/2026/2/crossover-26-released-with-wine-11-ntsync-on-linux-and-support-for-many-new-games-on-mac); companion note section 6
- **Open-source building blocks.**
  - Shakersynth: a Python bass-shaker driver for DCS that uses "parametric real-time audio synthesis, provided by pyo". — [PyPI Shakersynth](https://pypi.org/project/Shakersynth/0.2.1/)
  - haptic-glove: an MIT-licensed Python + ESP32 project that parses LFS OutGauge UDP. — [haptic-glove (ecosyste.ms)](https://awesome.ecosyste.ms/projects/github.com%2Fprmditya%2Fhaptic-glove)
  - Syntacts: an audio-driven vibrotactile toolkit, published in IEEE ToH. — [Syntacts comparison](https://srl.mcgill.ca/hat-box/compare.html)
  - Monocoque/simapi: Linux; generates shaker pulses from rpm, gear changes and tyre slip. — [simapi shakers](https://spacefreak18.github.io/simapi/shakers)
- **SimHaptic** redirects to "simhaptic-for-msfs-x-plane" on rkapps.shop, which suggests a flight-sim focus. The page returned HTTP 429, so its OS and racing support are unconfirmed. — [rkapps SimHaptic](https://rkapps.shop/products/simhaptic-for-msfs-x-plane?utm_source=simhaptic)
- **BlackHole** (for routing game audio) is a HAL audio plug-in installed in `/Library/Audio/Plug-Ins/HAL`. "No kernel extensions or modifications to system security necessary." Apple Silicon builds, 2 to 256 channels, GPL-3.0. It works with a Multi-Output Device in Audio MIDI Setup. — [BlackHole](https://github.com/ExistentialAudio/BlackHole)
- **Wine UDP reaching native listeners (Linux evidence).**
  - Falcon BMS users run Windows opentrack in Wine with UDP output to a Linux-native opentrack listener, and report it works. — [Falcon BMS forum](https://forum.falcon-bms.com/post/344389)
  - The X-Plane 12 Linux thread uses the same pattern. — [opentrack discussion #1836](https://github.com/opentrack/opentrack/discussions/1836)

### Inferences
- **[derived] Native synth design (Python or Swift; no kernel extension, no Wine).**
  1. **Listeners.** OutGauge on 4444 (shared with the user's `moza_revlights.py`, which already binds it, so either merge the two into one process or have BeamNG's OutGauge feed one listener that rebroadcasts). MotionSim on 4445. Custom protocol on 4446 at 200–500 Hz, using physics-step updates.
  2. **Engine.** f = rpm/60 × cyl/2 (cylinders set per car, or sent by the custom protocol). Fold above about 80 Hz and reduce amplitude with rpm. Base amplitude rises at idle and low rpm ("lugging"), plus throttle × engineLoad.
  3. **Clutch bite and slip.** Slip speed = engine AV − clutch output AV, gated by `clutchRatio` between about 0.05 and 0.95. Intensity ∝ |torqueDiff| × slip. Render a 30–40 Hz carrier amplitude-modulated at about 8–12 Hz (the judder band) when slip is high at low road speed.
  4. **Gear engagement clunk and shunt.** On a gear change in OutGauge, or a sign change in torqueDiff, send a 40–80 ms decaying 40–60 Hz pulse scaled by rpm mismatch. Add a slower 3–6 Hz envelope on MotionSim longitudinal jerk for tip-in/tip-out shunt.
  5. **Grind.** While `isGrindingShift` is true, send a short noisy burst scaled by grindingTorque. Route it to the shifter channel (knob LRA via ESP32 serial, or a TT25 on the shifter plate) plus a little seat buzz.
  6. **Road and kerbs.** High-pass MotionSim vertical acceleration (or wheel downForce/contactDepth) into band-limited noise at 20–80 Hz, scaled by speed. Use per-wheel slip and lock-up from `lastSlip`.
  7. **Output.** Select the dongle by device name. A block size of 128–256 frames at 48 kHz adds only about 3–5 ms. Telemetry rate (OutGauge 60 Hz) dominates latency, which is another reason to use the custom protocol at a higher rate for clunks.
- **[derived] Zero-code fallback (no BlackHole needed).** Create a macOS Multi-Output Device (headphones plus USB dongle) as Wine's default output, and low-pass the amp at 80 Hz. The shaker then plays BeamNG's own low-frequency audio (engine, impacts; BeamNG has an LFE slider and per-category volumes). It is crude: UI, music and crashes also shake. The user's `macradio` player plays through the default output, so music would shake the seat unless it is pointed at the headphones only.
- **SimHub under CrossOver** remains a possible but unproven experiment (Linux guide: dotnet48, specific SimHub version). It would also depend on Wine's CoreAudio path for ShakeIt output. Lower priority than the native route.
- **UNTESTED ON MAC.** Wine sockets map to host sockets, so BeamNG's UDP to 127.0.0.1 should reach native listeners as it does on Linux. The user's own rev-light script uses this path; whether it has been confirmed in-game isn't recorded in their notes.

### Gaps
- SimHaptic's OS and racing support, and Sim Racing Studio's Mac or Wine status, were not verified (page fetch failed; Sim Racing Studio not researched this round).
- How custom protocols expose their own settings in Options (address, port, rate) is not documented. Hard-coding them in the Lua module works, as the shipped files show in comments.
- Whether `powertrain.getDevice("clutch")` is the device name on every car was not checked. Device names vary by vehicle, so `getDevicesByType("frictionClutch")` is safer (inference).
- No existing open-source OutGauge-to-shaker program was found for any OS.

## 4. Head tracking on Mac + CrossOver for BeamNG

### Takeaway
BeamNG supports TrackIR natively. The game binary looks up `NPClient64.dll` through the registry key `Software\NaturalPoint\NATURALPOINT\NPClient Location`, checks NaturalPoint's signatures, and feeds a global camera filter. It has no FreeTrack-client path. So whatever runs inside the CrossOver bottle must present the TrackIR/NPClient interface. Opentrack's freetrack output does exactly that: it writes that same registry key and has an "Enable both" mode. There are two realistic recipes, and neither has a BeamNG-on-Mac report.
- **(A) Paid, explicitly CrossOver-supported:** MacOpentrack (native webcam NeuralNet tracker) plus matatata's "Opentrack Wine Bridge" (from €1.99).
- **(B) Free-ish:** Windows opentrack running inside the same bottle with "UDP over network" input and freetrack output (TrackIR enabled). It is fed by any Mac-native tracker sending opentrack UDP to 127.0.0.1:4242: MacOpentrack, the HeadTrack Steam app ($13.99; webcam, iPhone or AirPods), or a phone app.

### Cited Findings
- **[src] BeamNG binary strings.**
  - Registry key: `Software\NaturalPoint\NATURALPOINT\NPClient Location` and `\NPClient64.dll`.
  - Required exports: NP_GetSignature, NP_RegisterWindowHandle, NP_RegisterProgramProfileID, NP_QueryVersion, NP_RequestData, NP_GetData, NP_StartDataTransmission, etc.
  - Errors include "DLL detected and loaded, but DllSignature is unexpected (could be TrackIR software not running)". No FreeTrack strings are present.
  - Source: [BeamNG.drive.x64.exe][exe]
- **[src] TrackIR camera filter.** It is a global, hidden camera filter. It initialises TrackIR once and then applies yaw/pitch/roll (`rotate_sensitivity = 0.01`) and translation (`move_sensitivity = 0.00005`) to the camera. It disables itself when an OpenXR session is running. — [trackir.lua][tir]
  - UI hint: "This BeamNG application supports the TrackIR head tracking device; just plug it in and restart the application!" — [main.translation.json L4527][loc]
- **opentrack freetrack output.**
  - It sets `QSettings("NaturalPoint", "NATURALPOINT\\NPClient Location")` and the Freetrack client path. The UI offers "Enable both / Use freetrack, disable TrackIR / Use TrackIR, disable freetrack", a "Locate NPClient" registry button, and "Clear location when tracking is stopped". It also spawns a dummy TrackIR process.
  - Sources: [ftnoir_protocol_ft.cpp](https://github.com/opentrack/opentrack/blob/master/proto-ft/ftnoir_protocol_ft.cpp); [ftnoir_ftcontrols.ui](https://github.com/opentrack/opentrack/blob/master/proto-ft/ftnoir_ftcontrols.ui) (read from raw GitHub)
  - The README lists "freetrack implementation (Windows)", "Wine freetrack glue protocol (Linux, OSX)", "Relaying via UDP from a different computer" (input), "Relaying UDP to another computer" (output), and "NeuralNet Tracker, AI-based head pose estimation with webcams". It says macOS is "currently unmaintained" upstream. — [opentrack README](https://cdn.jsdelivr.net/gh/opentrack/opentrack@master/README.md)
- **The Wine output** uses a wrapper process plus shared memory. — [ftnoir_protocol_wine.cpp](https://github.com/opentrack/opentrack/blob/master/proto-wine/ftnoir_protocol_wine.cpp)
  - Users report wrapper breakage on Wine 6.x and on Wine 9.5 (works on 9.4). — [WineHQ bug thread](https://list.winehq.org/mailman3/hyperkitty/list/wine-bugs@winehq.org/thread/UGMMG5S4NPWPUQCEUDFIAYJPBBZIIJMN); [Falcon BMS forum](https://forum.falcon-bms.com/post/318264)
  - The "Windows build of opentrack using FreeTrack output in the same Wine prefix" behaves like a native setup on Linux. A two-stage pattern (Windows opentrack and Linux opentrack linked by UDP) is reported working. — [Falcon BMS forum](https://forum.falcon-bms.com/post/344389); [opentrack discussion #1836](https://github.com/opentrack/opentrack/discussions/1836)
- **MacOpentrack (matatata fork).**
  - Codesigned and notarised builds are sold on Gumroad (price not visible). The fork includes PointTracker, the NeuralNet face tracker and X-Plane modules. Per a search excerpt, the Gumroad page requires "macOS Sonoma or Sequoia" because of Qt. — [MacOpentrack page](https://matatata.github.io/MacOpentrack.html); [Gumroad](https://matatata.gumroad.com/l/macopentrack) (page body didn't render for me)
  - "I had to remove the old Wine/X-Plane Output protocol due to changes in Wine since version 10.12." — [MacOpentrack page](https://matatata.github.io/MacOpentrack.html)
  - Latest release is 2026.1.1-matatata.4 (11 Jul). — [releases](https://github.com/matatata/opentrack/releases)
- **Opentrack Wine Bridge.** An "alternative solution" that "has the benefit of even working with CrossOver".
  - The old integration "does not work with CrossOver out of the box".
  - €1.99 minimum. The free demo stops sending pose data after 30 minutes. Games must support FreeTrack or TrackIR. It needs current MacOpentrack.
  - Its DLL Manager reinstalls files into CrossOver.app after updates ("the case recently with the CrossOver 26.1 Update"). Known issue: `/usr/local/bin` must exist.
  - Sources: [MacOpentrack page](https://matatata.github.io/MacOpentrack.html); [Gumroad (search excerpt)](https://matatata.gumroad.com/l/opentrackwinebridge); [releases](https://github.com/matatata/opentrack/releases)
- **HeadTrack** (SmartFusionLabs, Steam, released 11 Feb 2026, $13.99, free demo).
  - Runs on macOS 11+ (M1/Intel). Inputs: phone gyro or camera via its free app, AirPods/Beats (macOS 14+ recommended), or webcam.
  - Outputs: FreeTrack (recommended), UDP/Opentrack, Mouse, FlightGear, X-Plane.
  - "On Linux/macOS this can send head tracking data to Windows games running under Wine, Proton, CrossOver, and Parallels."
  - Source: [Steam store](https://store.steampowered.com/app/4214760)
- **Linuxtrack** has a Mac build and a Wine plugin for TrackIR games (installed per prefix), but is old. — [linuxtrack wiki, Wine Games](https://github-wiki-see.page/m/uglyDwarf/linuxtrack/wiki/Wine-Games); [Softpedia Mac](https://mac.softpedia.com/get/Utilities/Linuxtrack.shtml)
- **Other macOS reports.** A War Thunder user found the macOS opentrack build works for X-Plane, but War Thunder (native Mac) couldn't see any output. — [War Thunder forum](https://forum.warthunder.com/t/are-there-ways-to-get-opentrack-or-any-kind-of-head-tracking-work-on-macos/156769)

### Inferences
- **[derived] Recipe B (most transparent, nearly free; UNTESTED ON MAC).**
  1. Install Windows opentrack into the "Steam" bottle.
  2. Input "UDP over network" (port 4242). Output "freetrack 2.0 Enhanced" with "Enable both" (or "Use TrackIR"), so it writes the NPClient Location key in that bottle's registry.
  3. Start tracking *before* launching BeamNG, since TrackIR is initialised once at startup.
  4. On the Mac side, send opentrack UDP to 127.0.0.1:4242 from:
     - MacOpentrack's NeuralNet webcam tracker with "UDP over network" output; or
     - HeadTrack's UDP/Opentrack output (iPhone, AirPods or webcam); or
     - a phone app pointed at the Mac's IP.
  5. Risks: the Windows Qt app under CrossOver, and Wine's handling of the dummy TrackIR process. The Linux equivalent is reported working.
- **[derived] Recipe A** (MacOpentrack + Wine Bridge) is the only route whose author explicitly claims CrossOver support. It is cheap (€1.99+ plus the MacOpentrack purchase) but not verified on BeamNG, CrossOver 26.3 or macOS 27 (the stated requirement is Sonoma/Sequoia).
- **HeadTrack's FreeTrack output alone may not be enough.** BeamNG speaks only the NPClient (TrackIR) protocol, and the Steam page doesn't say whether HeadTrack's FreeTrack output also registers NPClient. Use its UDP output into Recipe B, or test its demo first.
- **Value on one screen.** Head tracking on a single monitor needs an amplified response curve, so small head turns give large camera turns. This is useful for looking into apexes, mirrors and over-the-shoulder at junctions. It doesn't create a physical cue; it restores the glance a real driver uses.
- **Mac hygiene.** All of these are user-space apps. The Wine Bridge modifies the CrossOver app bundle (reinstalled after each CrossOver update), and nothing needs a kernel extension.

### Gaps
- No report exists of BeamNG head tracking working on macOS by any route. No report was found of Windows opentrack running inside a CrossOver Mac bottle.
- The Opentrack Wine Bridge mechanism (NPClient vs FreeTrack DLL, registry handling) and its tested CrossOver versions are undocumented on the pages I could load.
- Whether HeadTrack's FreeTrack output installs NPClient for TrackIR-only games is unknown.
- MacOpentrack's price and its compatibility with macOS 27 were not visible.

## 5. Look-ahead as a head-tracking substitute, and audio realism

### Takeaway
BeamNG's driver camera has a built-in "Look-ahead" that yaws the view toward the car's *direction of travel* (slip angle) once moving faster than about 15 m/s. It is velocity-based, not steering- or apex-based, so it helps in slides but does not look into a corner on turn-in. Audio has per-category volume sliders (power unit, transmission, surface, etc.), an LFE slider and a "Stereo Headphones" option, but I found no in-cabin filter setting.

### Cited Findings
- **[src] Driver camera settings and defaults:**
  - "Look-ahead angle" (default 10, "Limits inertia-based camera rotation")
  - "Look-ahead smoothness" (default 50)
  - "Inertia strength" (cameraDriverPhysics, default 100)
  - "Lock roll to horizon" (0) and stable pitch (0)
  - Sources: [defaults.json L106–114][defs]; [main.translation.json L3702–3711][loc]
- **[src] Look-ahead logic.**
  - A "rock on a string" smoothed velocity vector gives a yaw offset = angle between velocity and car-forward, clamped to ±1.1 rad. It is multiplied by lookAheadAngle (setting ÷ 100) and faded in with forward speed (full at 15 m/s). It is disabled in VR. — [occupant.lua L296–331][occ]
  - No steering-input term appears in the occupant, onboard or driver camera code (grep for "steer" found none). — [occupant.lua][occ]
- **[src] Audio options:** Master, Power Unit ("Engine, exhaust and electric motor"), Forced Induction, Transmission, Suspension, Surface ("Skids and rolling noise"), Collision, Aero, Environment, Music, UI, Other, LFE ("Surround sound subwoofer control"), Intercom, voice count, "Stereo Headphones", FMOD options. — [main.translation.json L4092–4135][loc]

### Inferences
- **[derived] Look-ahead settings.** Raising "Look-ahead angle" to about 20–30 approximates a driver glancing along the slide in drifts and oversteer, and costs nothing. It won't replace head tracking for turn-in or junction checks.
- **[derived] Headphones.** Closed-back headphones are the better audio choice on a haptic rig. They mask the audible buzz of shakers and pucks and keep the cabin sound mix in the right place. Turning Transmission and Surface up relative to Power Unit makes whine, grind and road noise more prominent, which a real cabin conveys partly through structure-borne noise.
- **[derived] Shakers and the LFE slider.** If the zero-code "game audio to shaker" route is used, the LFE and Power Unit sliders become the shaker's mix controls.

### Gaps
- No documentation found on what "Stereo Headphones" changes (HRTF vs downmix), or on any interior or occlusion filter for driver view.
- No steering-linked or apex look-ahead mod was searched for this round.

## 6. Ranked plan: cue | hardware | Mac software route | cost | effort | realism gain

### Takeaway
The highest-value step is one seat shaker driven by a native Mac program from BeamNG's UDP feeds. Extending that with a small custom protocol mod (clutch torque/slip, grind state) gives the clutch-bite and driveline cues directly; that is about $120–170 of hardware and an evening or two of code. Head tracking is next (roughly free to $25 if a webcam, iPhone or AirPods is available) but has no BeamNG-on-Mac report. Pedal and shifter haptics come after, because a clutch pedal must exist first and the shifter knob is a 3D-print-plus-firmware project.

### Cited Findings
- Prices, specs and compatibility are as cited in sections 2–4. BeamNG field availability is as cited in section 3 ([manualGearbox.lua][mg], [frictionClutch.lua][fc], [vehicleController.lua][vc]).

### Inferences
- **[derived] Ranking**, by realism gain per dollar and hour, with the Mac constraint (user-space only, no kernel extensions):

| # | Cue | Hardware | Software route on Mac | Cost (USD) | Effort | Realism gain |
|---|---|---|---|---|---|---|
| 1 | Idle shake, lugging, revs, gear-change thump, road/kerbs (seat) | Dayton BST-1 under seat + Fosi TB10D + Behringer UCA222 | Native Python (sounddevice) or Swift (AVAudioEngine) synth from OutGauge (4444) + MotionSim (4445) | ~$165 (~$122 with 2× TT25-8) | Medium: ~200–300 lines; tune by feel | High |
| 2 | Clutch bite: slip shudder, judder, take-up load, shunt | Same shaker (no new hardware) | Custom protocol mod streaming clutchRatio, torqueDiff, slip AV, engineLoad at 200–500 Hz to the same synth | $0 | Medium: one Lua file + synth effects | High (the cue the rig most lacks) |
| 3 | Glances to apex/mirrors (head tracking) | Webcam, iPhone or AirPods already owned | Recipe B: Windows opentrack in bottle (UDP in, freetrack/TrackIR out) fed by MacOpentrack or HeadTrack UDP; or Recipe A: MacOpentrack + Wine Bridge | $0–~$25 (HeadTrack $13.99; Bridge €1.99+; MacOpentrack price unknown) | Low–medium; UNTESTED ON MAC | Medium–high on one screen |
| 4 | Foot-level engine/clutch buzz | TT25-8 on pedal baseplate (2nd amp channel) | Same synth, second output channel | ~$18 | Low | Medium |
| 5 | Pedal haptic on a clutch pedal (once one is fitted) | MOZA PHF kit (SR-P Lite listed) | Pit House only; Mac control path unknown (serial? CrossOver?) | ~$39–45 | Unknown; experimental | Medium (reviewer: bite vibration "not especially realistic") |
| 6 | Grind and engagement through the lever | DRV2605L + LRA in a 3D-printed HGP knob, ESP32/Arduino over USB serial; or TT25 on shifter plate | Custom protocol isGrindingShift/grindingTorque → synth → serial command or audio channel | ~$25–40 (knob); ~$18 (plate) | High (print + firmware); low for plate puck | Medium (grind is a hand cue at 150–1000+ Hz) |
| 7 | Audio realism | Closed-back headphones | BeamNG category sliders (Transmission/Surface up), music kept off the shaker device | $0 | Trivial | Low–medium |
| 8 | Slide look-ahead | None | Raise Look-ahead angle 10 → 20–30 | $0 | Trivial | Low (velocity-based, not apex) |
| 9 | Game audio straight to shaker | Chain from #1 | Multi-Output Device (headphones + dongle), amp low-pass 80 Hz | $0 extra | Trivial | Low–medium (crude; UI/music shake too) |
| 10 | Real gear-engagement resistance | MOZA Active Shifter (AB9 base) | Pit House (Windows); replaces HGP; BeamNG support unknown | $588 | High; likely not viable on Mac | High in principle, unproven |
| 11 | ShakeIt-style effects via SimHub | Chain from #1 | SimHub in CrossOver (dotnet48); no Mac reports | $0 | Medium; may fail | Same as #1 if it works |

- **[derived] Suggested order.**
  1. Build #1 with OutGauge only.
  2. Add #2, the custom protocol. This is where clutch feel appears.
  3. Try #3 using the HeadTrack demo or MacOpentrack.
  4. Do #4, #7 and #8 the same day; they're free or cheap.
  5. Decide #5 and #6 after a clutch pedal is fitted.

### Gaps
- None of the haptic or head-tracking chains above has been tested on this Mac, on CrossOver, or with BeamNG. The ranking is a design judgment from the cited parts.
- Realism-gain ratings are qualitative. No user study comparing seat versus pedal versus shifter haptics for clutch control was found.

[ms]: BeamNG.drive/lua/vehicle/protocols/motionSim.lua
[proto]: BeamNG.drive/lua/vehicle/protocols.lua
[defs]: BeamNG.drive/settings/defaults.json
[loc]: BeamNG.drive/locales/translations/en-US/main.translation.json
[tir]: BeamNG.drive/lua/ge/extensions/core/cameraModes/trackir.lua
[occ]: BeamNG.drive/lua/ge/extensions/core/cameraModes/occupant.lua
[exe]: BeamNG.drive/Bin64/BeamNG.drive.x64.exe
[fc]: BeamNG.drive/lua/vehicle/powertrain/frictionClutch.lua
[mg]: BeamNG.drive/lua/vehicle/powertrain/manualGearbox.lua
[wh]: BeamNG.drive/lua/vehicle/wheels.lua
[ce]: BeamNG.drive/lua/vehicle/powertrain/combustionEngine.lua
[vc]: BeamNG.drive/lua/vehicle/controller/vehicleController/vehicleController.lua
[pt]: BeamNG.drive/lua/vehicle/powertrain.lua
