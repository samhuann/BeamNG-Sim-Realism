# Round 2 (software-only scope): SRP Lite2 + Lite2 clutch, Boxflat/serial pedal curves and calibration, HGP gate, Pit House settings

Research date: 2026-12-02. This builds on `moza_hardware_and_mods.md` (round 1).

**Scope change:** partway through this round the user said **software only — no hardware mods or purchases**. Rims, cam mods and DIY bite mechanisms are therefore reduced to one line each in the last section.

**Source labels:**
- **[OFFICIAL]** — a MOZA product page, store data feed, support article or manual.
- **[RETAILER]** — a reseller's listing.
- **[REVIEW]** — a press or editorial review.
- **[COMMUNITY]** — a buyer review or a maker-site listing.
- **[REPO]** — Boxflat source, cloned at commit 100ac43 (2026-11-17) and read directly.
- **[PHOTO-EST]** — my estimate from MOZA's official renders or drawings.
- **[INFERENCE]** — my reasoning.

**How the data was gathered:**
- MOZA's storefront pages return HTTP 429 or a Cloudflare challenge. Prices, availability, SKUs and descriptions therefore come from MOZA's public Shopify product feeds (`us.`, `eu.`, `uk.` and global `mozaracing.com/products.json`), read on 2026-12-02. Each fact cites the matching product URL.
- Retailer facts come the same way, from the Apex Sim Racing and Sim Motion feeds.
- Boxflat facts come from a local clone of github.com/Lawstorant/boxflat and `gh` issue and PR queries.

**Which pedals do you have?** Your round-1 notes say "SR-P Lite", but the brief says "SRP Lite 2".
- **Box label:** the R5 Pro bundle (SKU T01D130002A) ships the Lite2. The R5 bundle (SKU T01D050003A) ships the original SR-P Lite. [OFFICIAL] — [MOZA US R5 Pro bundle](https://us.mozaracing.com/products/r5-pro-bundle); [MOZA US R5 bundle](https://us.mozaracing.com/products/r5-racing-bundle)
- **Visual tell:** Lite2 pedals have saw-tooth notched rear brackets and a 12-hole pedal face. The original Lite has smooth rear brackets and a 2-hole face. [PHOTO-EST]
- **Why it barely matters for software:** both connect through the base and use identical commands (Q2).

---

## Q1. SRP Lite2 and Lite2 clutch: what matters for software (sensor, travel, how the clutch axis appears)

### Takeaway
- **Sensors:** every Lite2 pedal, including the add-on clutch, is a **contactless Hall-effect position sensor** on a linear spring. The brake has no load cell, so all "feel" in software is a position-to-output curve.
- **Travel:** MOZA publishes no travel figure (mm or degrees) and no force numbers. No review measured them either.
- **Clutch pedal:** the Lite2 clutch is the same module as the throttle, with "same stock spring pressure". It bolts onto the existing plate with "no rewiring" and is read through the pedal set and the wheelbase.
- **How the clutch axis appears:** it is a **third axis on the R5 base's own joystick device**, not a new USB device. In Boxflat's Linux mapping, the base reports throttle on `ABS_Z`, brake on `ABS_RZ` and clutch on `ABS_THROTTLE`.

### Cited Findings
**Lite2 specs**
- The official spec table lists:
  - "Contactless Hall Sensor"
  - pedal face and base "High-strength Steel"
  - left/right adjustment "15 mm" and height adjustment "36 mm"
  - "Pedal curve adjustment: Supported" and "Real-time pedal output display: Supported"
  - No travel, force, dimension or connection data. [OFFICIAL] — [MOZA R5 Pro Bundle Support](https://support.mozaracing.com/en/support/solutions/articles/70000686951-moza-r5-pro-bundle-support)
- The R5 Pro bundle page says the pedals use "high-precision Hall sensors and a contactless design". It describes adjustment as "up to ±15 mm of lateral adjustment and 36 mm of height adjustment". The clutch is sold separately. [OFFICIAL] — [MOZA R5 Pro bundle page](https://mozaracing.com/pages/r5-pro-bundle)
- MOZA's pedal manual index has **no Lite2 manual and no Lite manual**. [OFFICIAL] — [MOZA pedal manuals](https://support.mozaracing.com/en/support/solutions/articles/70000627852-pedals-user-manual-tutorials)
- Reviews add nothing numeric. One says the brake "measures pedal travel rather than the force of your foot" (updated 2026-10-11). [REVIEW] — [Racing Rig Guide](https://racingrigguide.com/blog/moza-r5-review). PC Games Hardware (2026-09-07) calls the stock Lite2 brake soft and spring-only. [REVIEW] — [PCGH](https://www.pcgameshardware.de/Lenkraeder-Hardware-255542/News/Moza-R5-Pro-Bundle-43-Euro-Upgrade-Pedale-1552803/)

**Lite2 clutch**
- MOZA describes it as "a standalone upgrade for the SRP Lite2 pedal set". Its page says to "use MOZA Pit House to monitor pedal output and fine-tune travel and signal curves" and that it is "not compatible with SRP2 series". SKU T03D130001A. $39.90, in stock, "Dispatched within 3 business days". [OFFICIAL] — [MOZA US](https://us.mozaracing.com/products/srp-lite2-clutch-pedal); [MOZA global](https://mozaracing.com/products/srp-lite2-clutch-pedal)
- Two buyer reviews [COMMUNITY] — [MOZA US reviews](https://us.mozaracing.com/products/srp-lite2-clutch-pedal):
  - 2026-09-29: "basically identical with the throttle pedal that came with the R5 Pro package, same stock spring pressure".
  - 2026-10-03: "Works with the original SRP Lite Pedal set (R3/R5)".
- Apex Sim Racing, an authorised US dealer [RETAILER] — [Apex](https://www.apexsimracing.com/products/moza-racing-srp-lite2-clutch-pedal):
  - "bolts onto the existing baseplate … no rewiring".
  - "the sensor and adjustment range are identical".
  - "Because you can see the output live, setting the bite point stops being guesswork".
  - Fits the SRP Lite and SRP Lite2 sets from the R3, R5 and R5 Pro bundles.
- MOZA's full SR-P manual shows the pedal-side wiring hub: separate ports for "throttle position sensor", "brake position sensor", "brake pressure" and "clutch angle sensor", plus a "base port" that "can also be connected to the base through dual RJ45 data cable". [OFFICIAL, SR-P, not Lite2] — [SR-P manual PDF](https://cdn.shopify.com/s/files/1/0937/0802/6176/files/moza_sr_p_racing_pedals_manual.pdf?v=1779862951)
- The Alien Mods Lite2 load-cell kit plugs in by "RJ-11 … No need for additional USB slots". It is calibrated by "the same procedure as the standard Lite pedals in Moza Pithouse", with the 100% point settable from 15 to 125+ kg. This shows the Lite2 controller reads a brake-pressure input. [RETAILER/maker] — [Alien Mods Lite2 kit](https://alien-mods.com/shop/product/load-cell-kit-for-moza-srp-lite-2-pc-xbox/)

**How the axes appear [REPO]**
- When pedals are connected through the base, Boxflat's base axis map (`MOZA_AXIS_BASE_CODES`) is:
  - `ABS_X` steering
  - `ABS_Z` throttle
  - `ABS_RZ` brake
  - `ABS_THROTTLE` **clutch**
  - `ABS_Y` combined paddles, `ABS_RY`/`ABS_RX` left/right paddles, `ABS_RUDDER` handbrake.
- USB-direct pedal sets (SR-P, SRP2 and CRP) use a different map: `ABS_RX` throttle, `ABS_RY` brake, `ABS_RZ` clutch. The Lite and Lite2 have no USB port, so this map does not apply to them.
- Source: [boxflat/hid_handler.py](https://github.com/Lawstorant/boxflat/blob/main/boxflat/hid_handler.py)

### Inferences
- **What changes when a clutch is added:** in BeamNG under CrossOver, the R5 base (USB 346E:0004) stays the only pedal device. The clutch shows up as one more axis on it, alongside throttle and brake.
- **The axis label you will see is not confirmed:** the evdev names come from the HID usages. Clutch is likely the HID "Throttle" usage, which becomes `ABS_THROTTLE` on Linux. Under Windows/Wine DirectInput it may be named "Slider" or "Throttle", so bind it by pressing the pedal in BeamNG's controls screen rather than by name.
- **Bite point is software-only:** there is no mechanical bite. It must come from the clutch range and the 5-point curve (Q2), matched to where BeamNG's clutch engages, and read back through the live output.

### Gaps
- **Travel and force:** Lite2 travel (degrees or mm), forces and spring rate are unpublished and unmeasured. This matters for software only as the physical range behind the 0–100% calibration.
- **Clutch cable route:** whether the clutch plugs into the pedal-set hub or the base is never stated outright. "No rewiring" implies the hub.
- **Axis naming:** the Windows/Wine/macOS name of the clutch axis on the R5 base has not been verified on hardware.

---

## Q2. Boxflat / USB-serial support for Lite2 curves and calibration (device ids, commands)

### Takeaway
Boxflat has **no Lite2-specific code, issues or PRs, and needs none**.
- **Addressing:** pedals plugged into an R3, R5 or R5 Pro base are addressed generically as **device id 25 (pedals)** through the base's serial port.
- **Commands:** the commands are identical for the original SR-P Lite and the Lite2: direction, min/max range, 5-point curve, calibration, brake sensor ratio and live output.
- **Lite2-era change:** the only one is R5 **Pro** base detection, added in v1.36.2 on 2026-08-20.
- **Brake calibration:** Boxflat hides it by default behind a "Do it at your own risk" switch.
- **Your setup:** your existing Mac serial scripts should work unchanged with Lite2 pedals and a Lite2 clutch.

### Cited Findings
**Protocol and device ids [REPO]**
- Frame layout: `0x7E, payload length, group, device id, command id(s), value (big-endian), checksum`. Checksum = (sum of bytes + 13) mod 256. A reply adds 0x80 to the group and swaps the device-id nibbles. — [moza-protocol.md](https://github.com/Lawstorant/boxflat/blob/main/moza-protocol.md)
- Device ids in `data/serial.yml`: `main 18` (USB-direct), `base 19`, `pedals 25`, `hpattern 26`, `sequential 26`, `handbrake 27`. There is one `pedals` command group with no per-model variants. — [serial.yml](https://github.com/Lawstorant/boxflat/blob/main/data/serial.yml)

**Pedal commands, device 25, dumped from `serial.yml` [REPO]**

| Setting | Read grp | Write grp | Throttle id | Brake id | Clutch id | Type |
|---|---|---|---|---|---|---|
| direction (reverse) | 35 | 36 | 1 | 4 | 7 | int16 |
| range min (%) | 35 | 36 | 2 | 5 | 8 | int16 |
| range max (%) | 35 | 36 | 3 | 6 | 9 | int16 |
| curve Y1 (at 20%) | 35 | 36 | 14 | 18 | 22 | float32 |
| curve Y2 (at 40%) | 35 | 36 | 15 | 19 | 23 | float32 |
| curve Y3 (at 60%) | 35 | 36 | 16 | 20 | 24 | float32 |
| curve Y4 (at 80%) | 35 | 36 | 17 | 21 | 25 | float32 |
| curve Y5 (at 100%) | 35 | 36 | 27 | 28 | 29 | float32 |
| live output | 37 | — | 1 | 2 | 3 | int16 |
| calibration start | — | 38 | 12 | 13 | 14 | int16 |
| calibration stop | — | 38 | 16 | 17 | 18 | int16 |

- **Other pedal-group commands** (all group 35/36) [REPO]:
  - `brake-angle-ratio` id 26 (float; "0% = Only Angle Sensor / 100% = Only Load Cell", default 50).
  - `compat-mode` id 13 ("Forza Horizon 5 compatibility … Disable on Linux").
  - `throttle-hid-source` id 30 and `throttle-hid-cmd` id 31 (undocumented).
- **Descriptions** [REPO]: clutch min is "Clutch pedal minimum raw value", range "0 – 100 %", default 0%. Clutch max defaults to 100%. Both recommend "Calibrate automatically using the Calibration button". Clutch direction defaults to Off. — [descriptions.yml](https://github.com/Lawstorant/boxflat/blob/main/data/descriptions.yml)
- **Curve presets** [REPO]: X points are fixed at 20/40/60/80/100%. The UI presets are Linear [20,40,60,80,100], S-curve [8,24,76,92,100], Exponential [6,14,28,54,100] and Parabolic [46,72,86,94,100]. "Reset" writes linear, min 0, max 100, direction 0 and brake ratio 50. Calibration is "Fully depress the pedal once". — [panels/pedals.py](https://github.com/Lawstorant/boxflat/blob/main/boxflat/panels/pedals.py)
- **Brake calibration gate** [REPO]: `panels/others.py` has a switch "Enable Brake Calibration" with the subtitle "Do it at your own risk". It "Expose[s] brake calibration controls in the Pedals panel". Throttle and clutch calibration are always shown. — [panels/others.py](https://github.com/Lawstorant/boxflat/blob/main/boxflat/panels/others.py)

**Model detection and Lite2 status [REPO]**
- USB-direct pedal detection regex: `"gudsen moza (srp|sr-p|crp)[0-9]? pedals"`.
- Base regex: `"gudsen (moza )?r[0-9]{1,2} (pro base|ultra base|base|racing wheel and pedals)"`. The "pro base" part was added in commit d14ed0e, "Add support for R5 pro wheelbase" (2026-08-20, v1.36.2). That commit changed only this regex, the version and the release notes.
- Sources: [hid_handler.py](https://github.com/Lawstorant/boxflat/blob/main/boxflat/hid_handler.py); [commit d14ed0e](https://github.com/Lawstorant/boxflat/commit/d14ed0ed84ee2205d41df0f595af5f1709db7831)
- **Searches for "lite2", "Lite 2", "R5 Pro" and "SRP Lite"** found no Lite2 hits in code, issues or PRs. The relevant issues are:
  - **#147** (closed 2026-02-19), SR-P Lite with an Alien Mods load cell, "Calibrate grayed out". The answer was "Enable brake calibration in the `Other` panel". — [issue #147](https://github.com/Lawstorant/boxflat/issues/147)
  - **#156** (closed 2026-05-19), SR-P Lite "in the base", with stepped input. The cause was traced to the force-feedback driver, not Boxflat. — [issue #156](https://github.com/Lawstorant/boxflat/issues/156)
- **Issue #90 range behaviour:** with max set to 50%, the pedal outputs full scale at 50% travel. The maintainer runs "2% as start and 90% as end". "Calibration goes out of whack if any pedal goes under 0% … need another recalibration". [REPO/COMMUNITY] — [issue #90](https://github.com/Lawstorant/boxflat/issues/90)

### Inferences
- **Mac recipe for a Lite2 clutch** (all on device 25 through the R5's serial port):
  1. **Calibrate.** Write group 38 id 14 (start), press the clutch fully once, then write group 38 id 18 (stop).
  2. **Set the range.** Write clutch min/max (ids 8/9). A small top dead-zone, about 2–5%, stops a resting foot from slipping the clutch. A max of about 90–95% guarantees full disengagement.
  3. **Shape the curve.** Write clutch Y1–Y5 (ids 22–25, 29). Put the steepest part where BeamNG's clutch engages, so pedal travel through the bite is stretched.
  4. **Check.** Read group 37 id 3 while pressing, and/or watch BeamNG's OutGauge clutch field.
- **Same path as the original Lite:** the Lite2 uses the same firmware path, so no protocol changes are needed. Expect only the physical range behind 0–100% to differ.
- **Copy Boxflat's caution on the brake:** don't script brake calibration (group 38 ids 13/17) casually. Read back and save min/max/curve/ratio first. The known-good defaults to restore are min 0, max 100, linear, ratio 50.

### Gaps
- **No Lite2 hardware reports:** no Lite2 owner has posted Boxflat results. "No quirks" is inferred from the generic code path.
- **Persistence unconfirmed:** no official statement says which pedal values survive a power cycle. Round-1 evidence points to calibration being stored on-device. Test by unplugging, re-plugging and reading back.
- **Two undocumented commands:** the meaning of `throttle-hid-source` and `throttle-hid-cmd` (ids 30/31) is still unknown.

---

## Q3. MOZA HGP: gate layout and the software side

### Takeaway
- **Gate:** the HGP is 7+R. **Reverse is top-left and 7th is top-right, and both need a push-down on the lever.** All other gears are a normal H with 1–2 at the left.
- **Calibration** in both Pit House and Boxflat is "R → 7 → R".
- **How gears are reported:** each gear is a button. When the HGP is plugged straight into USB (your setup), it is its own device and gears are buttons 5–12 (Boxflat's numbering). Through a base, they are base buttons 113–120.
- **Throttle blip:** the auto-blip on downshifts is a Pit House feature. In Boxflat it is done by host software writing to a virtual throttle on Linux, so neither runs on your Mac.
- **Not published:** throw in mm.

### Cited Findings
- **Gate layout:**
  - "a seventh gear to the top right and a reverse gear to the top left … You need to push down on the gear lever to access both of these" (updated 2024-04-22). [REVIEW] — [SimRaceReviews](https://simracereviews.com/reviews/moza-hgp-shifter/)
  - "the shifter must be pressed down slightly, after which 7th or reverse gear can be engaged". [REVIEW] — [simracing-pc.de](https://simracing-pc.de/en/2023/03/19/moza-racing-hgp-shifter-review/)
- **Official spec and FAQ** [OFFICIAL] — [MOZA HGP support](https://support.mozaracing.com/en/support/solutions/articles/70000684329-moza-hgp-shifter-product-support):
  - "7 forward + 1 reverse (H-pattern)"; "15-bit non-contact high-precision angle sensor".
  - "USB-B to PC, or RJ11 to compatible MOZA wheelbase".
  - Knob thread "Standard".
  - The downshift blip is "Patented intelligent system (configurable in Pit House)" and can be enabled, disabled or adjusted for duration and intensity.
- **Official manual** [OFFICIAL] — [HGP manual PDF](https://cdn.shopify.com/s/files/1/0937/0802/6176/files/moza_hgp_shifter_manual_37deedb2-ebdf-4176-b7fe-7609e11af83b.pdf?v=1779862719):
  - Calibration: "1. Click 'Start Calibration.' 2. First shift into 'R,' then to '7,' and back to 'R.' 3. Click 'Finish Calibration' or wait for the countdown".
  - Drawing: housing 100 × 118 mm, base 143 mm, 241 mm overall height.
- **Boxflat H-pattern commands** (device 26) [REPO] — [serial.yml](https://github.com/Lawstorant/boxflat/blob/main/data/serial.yml); [panels/h_pattern.py](https://github.com/Lawstorant/boxflat/blob/main/boxflat/panels/h_pattern.py):
  - `hid-mode` id 1, `shifter-type` id 2, `direction` id 5, `paddle-sync` id 6 (read group 81, write group 82).
  - Live `output-x`/`output-y`: group 83, ids 1/2.
  - `calibration-start` and `calibration-stop`: group 84, ids 3 and 4.
- **Gear buttons** [REPO]:
  - `MOZA_HPATTERN_BUTTONS`: base range 113–120, USB-direct HGP range 5–12, universal hub 5–12.
  - Gear index = button − range start.
  - The blip logic ignores `gear < 1` and fires when `gear + 1 == last_gear` (a downshift).
  - So the first button of each block is reverse and the next seven are gears 1–7.
  - Source: [hid_handler.py](https://github.com/Lawstorant/boxflat/blob/main/boxflat/hid_handler.py)
- **Boxflat blip settings** [REPO]: `hpattern-blip-enabled` (default Off), `hpattern-blip-level` (0–100%, "Start around 50 %"), `hpattern-blip-duration` (0–1000 ms, "100–300 ms is typical"). Boxflat implements the blip by watching gear buttons and writing to a virtual throttle axis (evdev UInput) on Linux. — [descriptions.yml](https://github.com/Lawstorant/boxflat/blob/main/data/descriptions.yml); [hid_handler.py](https://github.com/Lawstorant/boxflat/blob/main/boxflat/hid_handler.py)

### Inferences
- **Calibrating on the Mac:** the HGP is on its own USB serial port (346E:001E). Calibrate with group 84 id 3, shift R → 7 → R, then group 84 id 4, as in round 1. Try device id 26 first; if there is no reply, try 18 (Boxflat's id for USB-direct devices).
- **Binding in BeamNG:** bind gears by pressing each one in the controls screen. Exact button numbers can shift by one between Linux evdev and Windows/Wine (0- vs 1-based numbering), so don't hard-code 5–12.
- **Matching car layouts:** with six-speed cars, leave 7th unbound. The HGP's reverse (up-left, push-down) matches cars with reverse up-left, such as the Mustang S650 per the parallel notes. It cannot match down-right reverse cars; that is mechanical.
- **Rev-matching on the Mac:** it has to come from BeamNG (vehicle auto-blip or assists) or from heel-and-toe. The firmware or Pit House blip is not reachable without Windows.

### Gaps
- **Throw and force:** HGP throw (mm or degrees), gate width and shift force are unpublished and unmeasured.
- **`hid-mode` / `shifter-type` values:** what these settings change on the HGP is undocumented in Boxflat.
- **Is the Pit House blip in firmware?** Whether it runs in firmware when the HGP is chained to a base, or only in Pit House, is unknown.

---

## Q4. What a Windows user would set in Pit House, and the Mac equivalents

### Takeaway
On Windows, Pit House exposes the following. Every **pedal** item has a direct Boxflat/serial equivalent; the HGP **blip** has no Mac equivalent.
- **Per pedal:** live output, start/end points (dead-zones and travel), reverse, a 5-point output curve, calibration, and (brake only) the angle/load-cell ratio.
- **HGP:** calibration, plus the downshift auto-blip (on/off, intensity, duration).

### Cited Findings
- MOZA's pedal manual says you "could check the working status of the pedal, reset the pedal starting point, ending point, and pedal travel in the MOZA Pit House". [OFFICIAL, SR-P manual] — [SR-P manual PDF](https://cdn.shopify.com/s/files/1/0937/0802/6176/files/moza_sr_p_racing_pedals_manual.pdf?v=1779862951)
- The Lite2 product pages say "use MOZA Pit House to monitor pedal output and fine-tune travel and signal curves". The Lite2 spec lists "Pedal curve adjustment" and "Real-time pedal output display". [OFFICIAL] — [MOZA US Lite2 clutch](https://us.mozaracing.com/products/srp-lite2-clutch-pedal); [MOZA R5 Pro support](https://support.mozaracing.com/en/support/solutions/articles/70000686951-moza-r5-pro-bundle-support)
- Boxflat states its pedal and device settings are a 1:1 match with Pit House (round 1). Its pedal panel exposes reverse, range start/end, curve presets plus 5 points, calibration, brake sensor ratio, live output and reset. [REPO] — [Flathub Boxflat](https://flathub.org/apps/io.github.lawstorant.boxflat); [panels/pedals.py](https://github.com/Lawstorant/boxflat/blob/main/boxflat/panels/pedals.py)
- For the HGP, Pit House offers calibration and the blip enable/duration/intensity. [OFFICIAL] — [MOZA HGP support](https://support.mozaracing.com/en/support/solutions/articles/70000684329-moza-hgp-shifter-product-support)
- For the Lite2 load cell, the maximum pressure is selected in Pit House. [RETAILER/maker] — [Alien Mods Lite2](https://alien-mods.com/shop/product/load-cell-kit-for-moza-srp-lite-2-pc-xbox/)

**Mapping table** ("Pit House setting" names are paraphrased from the cited pages; the serial column is [REPO]):

| Pit House setting (Windows) | Mac / serial equivalent | Notes |
|---|---|---|
| Pedal live output | grp 37 id 1/2/3 (thr/brk/clu) | Use for bite alignment |
| Start / end point (dead-zones, travel) | grp 35/36 ids 2/3, 5/6, 8/9 | 0–100 % |
| Reverse | ids 1 / 4 / 7 | Default off |
| Output curve (5 points) | ids 14–17+27 / 18–21+28 / 22–25+29 | Y at X = 20/40/60/80/100 % |
| Calibrate | grp 38: 12→16 / 13→17 / 14→18 | Brake calibration is "own risk" in Boxflat |
| Brake sensor ratio (load cell) | id 26 (float) | 0 = angle only; 100 = load cell only |
| HGP calibration | grp 84 id 3 → R,7,R → id 4 (device 26) | On the HGP's own USB port |
| HGP downshift blip | No Mac equivalent | Boxflat does it host-side on Linux only |

### Inferences
- **Nothing pedal-related is lost on the Mac.** For a Windows user, the realistic Lite2-clutch setup is:
  1. Calibrate.
  2. Set the start point about 2–5%.
  3. Set the end point about 90–95%.
  4. Use a curve that is flat at the top, then steep through the bite.
  5. Confirm with the live output.

  All five steps are available over serial.
- **The one Windows-only extra is the HGP blip.** Use BeamNG's vehicle auto-blip or heel-and-toe instead.

### Gaps
- **No official manual:** none was retrievable that documents Pit House's Lite or Lite2 pedal page field by field (ManualsLib is Cloudflare-blocked). The mapping relies on the SR-P manual, product copy and Boxflat's claimed 1:1 parity.
- **Possible hidden settings:** whether Pit House has Lite2-only options that Boxflat lacks is unknown, because no USB capture is public.

---

## Q5. Hardware items (out of scope per the user's software-only decision; one line each)

### Takeaway
These items were researched before the scope changed. They are recorded so nobody re-researches them.

### Cited Findings
- **Lite2 clutch purchase:** $39.90, in stock at MOZA US, Apex and Sim Motion. A buyer and Apex say it also fits the original Lite. — [MOZA US](https://us.mozaracing.com/products/srp-lite2-clutch-pedal); [Apex](https://www.apexsimracing.com/products/moza-racing-srp-lite2-clutch-pedal)
- **Lite2 performance kits:** throttle/clutch $25 (coil-spring cartridge) and brake $35 (elastomer stack). Fit on the original Lite is disputed. — [MOZA US T/C kit](https://us.mozaracing.com/products/srp-lite2-throttle-clutch-performance-kit); [MOZA US brake kit](https://us.mozaracing.com/products/srp-lite2-brake-performance-kit)
- **Lite2 load cell:** Alien Mods only, €59.99–67.99, 100 kg. — [Alien Mods](https://alien-mods.com/shop/product/load-cell-kit-for-moza-srp-lite-2-pc-xbox/)
- **Bite-point and cam mods:** none is Lite2-specific. MakerWorld 3564925 (rubber-band, 2026-11-07) and 3DRap target the original Lite. MOZA publishes no pedal CAD. — [Polyzon index](https://polyzon.org/en/m/moza-srp-lite); [MOZA 3D-print page](https://mozaracing.com/pages/3d-print)
- **DIY bite mechanisms:** a Belleville disc stack inside the rod cartridge is the closest to a real diaphragm clutch; an over-centre toggle only flattens the curve unless it is stronger than the main spring. Both are untested. — [Wikipedia, Belleville washer](https://en.wikipedia.org/wiki/Belleville_washer)
- **HGP:** the knob thread is probably M12 × 1.5 (community adapter, not official). An extension would lengthen throw. No spring mods exist. — [MakerWorld 1660419](https://makerworld.com/en/models/1660419-m12-x-1-5-m14-x-1-5-adapter-for-moza-hgp-shifter)
- **Bigger rims:** MOZA's 70 mm QR adapter ($49, steering-only with third-party rims) plus a 350 mm 6 × 70 rim (~$100). The CS V2P (330 mm, $229) keeps buttons. At 350 mm, 5.5 N·m gives about 80% of the ES's hand force and is adequate for road cars. — [MOZA QR](https://us.mozaracing.com/products/moza-qr); [Apex 350 mm rim](https://www.apexsimracing.com/products/sim-racing-spec-steering-wheel-vortz)

### Inferences
- None needed. These items are parked unless the user reopens hardware.

### Gaps
- Not pursued further after the scope change.

---

## Summary table

### Takeaway
| Item | What we now know | Source | Still unknown |
|---|---|---|---|
| Lite2 sensors | Hall position on all pedals; no load cell | [MOZA support](https://support.mozaracing.com/en/support/solutions/articles/70000686951-moza-r5-pro-bundle-support) | — |
| Lite2 travel / force | Unpublished; adjust 15 mm L/R, 36 mm height | [R5 Pro page](https://mozaracing.com/pages/r5-pro-bundle) | Degrees, mm, N |
| Lite2 clutch | Same spring as throttle; Hall; plate-mounted, "no rewiring" | [MOZA US](https://us.mozaracing.com/products/srp-lite2-clutch-pedal); [Apex](https://www.apexsimracing.com/products/moza-racing-srp-lite2-clutch-pedal) | Exact cable route |
| Clutch axis | Third axis on R5 base (`ABS_THROTTLE` on Linux) | [hid_handler.py](https://github.com/Lawstorant/boxflat/blob/main/boxflat/hid_handler.py) | Wine/Windows axis name |
| Boxflat Lite2 support | Generic device 25; same commands as Lite | [serial.yml](https://github.com/Lawstorant/boxflat/blob/main/data/serial.yml) | Real-world Lite2 reports |
| Clutch curve ids | grp 35/36 ids 22–25, 29; range 8/9; dir 7 | [serial.yml](https://github.com/Lawstorant/boxflat/blob/main/data/serial.yml) | Persistence across power cycles |
| Clutch calibration | grp 38 id 14 start, id 18 stop | [serial.yml](https://github.com/Lawstorant/boxflat/blob/main/data/serial.yml) | — |
| HGP gate | R top-left, 7 top-right, both push-down | [SimRaceReviews](https://simracereviews.com/reviews/moza-hgp-shifter/) | Throw mm, gate width |
| HGP software | Calibrate R→7→R (grp 84 id 3/4); gears are buttons | [HGP manual](https://cdn.shopify.com/s/files/1/0937/0802/6176/files/moza_hgp_shifter_manual_37deedb2-ebdf-4176-b7fe-7609e11af83b.pdf?v=1779862719) | Meaning of hid-mode / shifter-type |
| Pit House-only | HGP downshift blip | [MOZA HGP support](https://support.mozaracing.com/en/support/solutions/articles/70000684329-moza-hgp-shifter-product-support) | Whether firmware-side via base |

### Cited Findings
- See Q1–Q4 above.

### Inferences
- **Software actions, in order:**
  1. Run clutch calibration over serial.
  2. Set the start point to about 2–5% and the end point to about 90–95%.
  3. Write a bite-stretching curve.
  4. Verify via grp 37 id 3 or OutGauge.
  5. Recalibrate the HGP (R→7→R).
  6. Rely on BeamNG for rev-matching.

### Gaps
- The web-search budget ran out mid-round. A fallback search helper later worked but returned nothing new on Lite2 travel. GTPlanet RigBuilder, Newegg and ManualsLib pages that might list Lite2 travel were all bot-blocked.
