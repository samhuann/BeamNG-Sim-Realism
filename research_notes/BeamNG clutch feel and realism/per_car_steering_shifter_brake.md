# Per-car steering, shifter and brake specs for sim-rig matching (non-clutch)

Scope: what a MOZA R5 (5.5 N·m peak) + HGP H-pattern shifter + SR-P Lite pedals need to imitate each car in BeamNG.drive. Clutch data deliberately excluded (covered elsewhere).

Labels used on every number: **[OEM]** = manufacturer spec sheet / press kit; **[MAG]** = magazine measurement or spec box; **[VENDOR]** = aftermarket vendor claim; **[OWNER]** = owner/forum measurement; **[3RD]** = third-party database; **[EST]** = my estimate (reasoning given, no source).

Researched 2026-12-02. Several high-value pages (Edmunds track-test, eCFR, Pelican/LN etc.) refused automated fetches; where a number came only from a search-engine snippet of a page, that is noted.

---

## Q1. Lock-to-lock turns, total rotation and steering ratio per car

### Takeaway
Honda's modern cars are the quickest racks in the set (Civic Si 11.46:1 / 2.17 turns, Type R 11.6:1 / 2.1 turns, both variable-ratio EPS, about 760–780° total), the Focus ST is even quicker at lock (~1.8 turns, variable 13.7→10.1:1), while the old hydraulic/unassisted cars sit at 3–4 turns (E36 M3 ~3.0–3.2, AE86 manual rack 3.5, E30 ~4). The Mustang S650's ratio is published (15.5:1) but Ford does not publish its lock-to-lock; it is estimated at ~2.8 turns (~1000°).

### Cited Findings
**2026 Mustang GT (S650), base, MT-82-D4**
- Steering ratio **15.5:1** for the GT [OEM] — [Ford 2026 Mustang Technical Specs PDF](https://www.fromtheroad.ford.com/content/dam/fordmediasite/us/en/library/2026/specs/2026_Mustang_Technical_Specs.pdf); same 15.5:1 on Ford's preliminary 2024 sheet (dated Sept 2022) — [Ford 2024 Mustang technical specifications (via FFP)](https://ffperformance.co/wp-content/uploads/2023/04/2024-mustang-technical-specifications.pdf)
- S650 GT shares the 15.5:1 ratio with the EcoBoost and is quicker than the S550's 16.0:1 [MAG] — [FordMuscle first drive, 2024 Mustang GT](https://www.fordmuscle.com/features/new-vehicles/first-drive-the-2024-mustang-gt-is-muscular-modern-and-mature)
- No lock-to-lock figure for the S650 was found in Ford's spec sheets, first-drive reviews, or mustang7g threads — [mustang7g search results, e.g. EPAS belt-failure thread](https://www.mustang7g.com/forums/threads/start-car-steering-automatically-turns-right-full-lock.168707)
- Power steering is electric (EPAS); a mustang7g thread attributes a steering lock-up to an EPAS belt failure [OWNER] — [mustang7g](https://www.mustang7g.com/forums/threads/start-car-steering-automatically-turns-right-full-lock.168707)

**2022–2026 Honda Civic Si (FE1)**
- Steering ratio **11.46:1**, **2.17** turns lock-to-lock, dual-pinion variable-ratio EPS [OEM] — [Honda 2022 Civic Si specifications (hondanews)](https://hondanews.com/en-US/honda-automobiles/releases/release-bc2bc74408027960dba69cafec0b7e38-2022-civic-si-specifications-features); same figures on the 2025 sheet [OEM] — [Honda 2025 Civic Si specifications](https://hondanews.com/en-US/honda-automobiles/releases/release-410d07897fdd63d8043cb7275002c6b3-2025-honda-civic-si-specifications-features)
- Conflicting: ConceptCarz lists 14.1:1 and 2.11 turns, but as generic data [3RD] — [conceptcarz](https://www.conceptcarz.com/s31839/shows/shows.aspx). Honda's own figure is preferred.

**2023–2026 Honda Civic Type R (FL5)**
- Steering ratio **11.6:1**, **2.1** turns lock-to-lock [OEM] — [Honda 2023 Civic Type R specifications](https://hondanews.com/en-US/honda-automobiles/releases/2023-honda-civic-type-r-specifications-features); repeated on 2024 sheet — [Honda 2024 Civic Type R specifications](https://hondanews.com/en-US/honda-automobiles/releases/release-ce25b2bdc6167d48c9de61f4f90554fa-2024-honda-civic-type-r-specifications-features)
- Dual-pinion, variable-ratio EPS; ratio varies over a **17% range** [MAG/trade press] — [SAE Mobility Engineering, "Civic Type R Is Honda's Technology Showcase"](https://www.mobilityengineeringtech.com/component/content/article/48871-sae-ma-07224)

**2013–2018 Ford Focus ST (Mk3)**
- Variable-ratio rack: **~13.7:1 near center quickening to ~10.1:1 at full lock**; standard Focus is linear 14.7:1; Edmunds estimates ST lock-to-lock **~1.8 turns** vs ~2.6 for the base car [MAG; from search snippet — the Edmunds page returned 403 to direct fetch] — [Edmunds 2013 Focus ST suspension walkaround](https://edmunds.com/car-reviews/track-tests/2013-ford-focus-st-suspension-walkaround.html)
- The often-quoted "13.5:1 / 9.5:1" figures could not be verified anywhere.
- EPAS with Ford Torque Steer Compensation [MAG] — [australiancar.reviews Focus ST](https://australiancar.reviews/?p=53378)

**2014–2019 Ford Fiesta ST (Mk7)**
- Ratio **13.69:1** (down from 14.6:1 on the regular Fiesta) [MAG] — [australiancar.reviews Fiesta ST](https://australiancar.reviews/?p=53369)
- UK spec table: 13.69:1 and **2.32** turns lock-to-lock, EPAS [OWNER-posted spec table] — [fiestastforum UK specifications thread](https://www.fiestastforum.com/threads/ford-fiesta-st-uk-specifications.1501/latest)
- A 2021 Ford EU tech sheet lists 12:1 — that is the later Mk8 ST, not the Mk7 [OEM] — [Ford Fiesta ST 2021 TechSpecs EU](https://media.ford.com/content/dam/fordmedia/Europe/documents/en/2021/FordFiestaST2021_TechSpecs_EU.pdf)
- The ratio change on Mk7 ST reportedly came from moving the tie-rod pickup on the knuckle (secondhand) [OWNER] — [fiestastforum ST vs non-ST rack](https://www.fiestastforum.com/threads/anyone-know-the-difference-between-st-and-non-steering-rack.11856)

**2000 Porsche Boxster S (986)**
- No 986-specific figure found. A Rennlist member states all 996 and 986 variants share the same steering rack [OWNER] — (cited in search of) [Rennlist 996 forum](https://rennlist.com/forums/996-forum/24703-various-996-model-s-rack-ratio-and-lock-to-lock.html)
- 996 (C2, C4, GT3): ratio **16.9:1**, **2.98** turns lock-to-lock (poster's own data, no citation) [OWNER] — [Rennlist "various 996 model's rack ratio and lock to lock"](https://rennlist.com/forums/996-forum/24703-various-996-model-s-rack-ratio-and-lock-to-lock.html)

**K20 reference: DC5 Acura RSX Type-S / EP3 Civic Si**
- RSX Type-S (2002): ratio **15.1:1**, **2.64** turns lock-to-lock, "variable, speed-sensitive" rack-and-pinion power steering [OEM] — [Honda 2002 Acura RSX/RSX Type-S specifications](https://hondanews.com/en-US/releases/release-adb0454bed14c263063cd9004c34c7d6-2002-acura-rsx-and-rsx-type-s-specifications); repeated for 2004 — [2004 RSX specifications](https://hondanews.com/en-US/releases/release-34d72a086b54bdfac70ff4004c34c4e5-2004-acura-rsx-specifications)
- 2006 RSX sheet lists **14.9:1** (later revision) [OEM] — [2006 RSX specifications](https://hondanews.com/en-US/releases/release-0daa64f6d63e67bca17317004c34c18f-2006-acura-rsx-rsx-type-s-specifications)
- Cars.com rounds 2002 Type-S to "3" turns [3RD] — [cars.com](https://www.cars.com/research/acura-rsx-2002/specs/3291/)
- EP3 Civic Si: no ratio/lock-to-lock found.

**Contrast references**
- Honda S2000 AP1 (2000–03): **13.8:1**, **2.4** turns [OEM] — [Honda 2002 S2000 specifications chart](https://hondanews.com/en-US/releases/release-ac6c52b46473ca4f83631d004c34c7ed-2002-honda-s2000-specifications)
- S2000 AP2 (2004–09): **14.9:1**, **2.6** turns per a forum post quoting Honda release material [OWNER quoting OEM]; another poster says lock-to-lock did not change in 2004 — conflict unresolved — [s2ki "steering ratio turn"](https://www.s2ki.com/forums/s2000-talk-1/steering-ratio-turn-521587/); 2008–09 CR returned to 13.8:1 / 2.4 [OWNER] — same thread family [s2ki changing steering ratio](https://www.s2ki.com/forums/s2000-talk-1/changing-steering-ratio-533112/)
- Mazda MX-5 ND: **15.5:1**, **2.7** turns, dual-pinion EPS, 10.4 m wall-to-wall [3RD fan blog summarising Mazda data; trim/year not stated] — [roadster.blog ND technical specification](https://www.roadster.blog/2015/11/mx-5-roadster-nd-technical-specification.html)
- Toyota GR86 (2nd gen): **13.5:1** overall, **2.5** turns lock-to-lock, EPS [OEM] — [Toyota pressroom, All-New 2022 GR 86](https://pressroom.toyota.com/all-new-2022-toyota-gr-86-thrills-around-every-corner/); a low-authority FAQ claims no official number exists — contradicted by Toyota's own release — [kevinsautos FAQ](https://kevinsautos.com/faq/what-is-the-steering-ratio-of-the-gt86.html)
- BMW E36 M3: 1995 rack **~3.0** turns (variable unit); 1996+ rack **~3.2** turns per E30 Zone wiki; ratio not published in sources found [OWNER/wiki] — [E30 Zone wiki, Steering Rack Conversions](https://www.e30zone.net/e30wiki/index.php/Steering_Rack_Conversions); Z3 rack ~2.7 turns is the common quick swap — same source
- BMW E30 (325i): stock rack **~4** turns lock-to-lock; forum estimate ~20.5:1 [OWNER] — [Grassroots Motorsports 318is rack project](https://grassrootsmotorsports.com/project-cars/1991-bmw-318is/project-bmw-318is-replacing-steering-rack); [e30zone wiki](https://www.e30zone.net/e30wiki/index.php/Steering_Rack_Conversions). The "19.6:1 E30 M3" figure could NOT be verified.
- Toyota AE86: manual (unassisted) rack **3.5** turns; power-steering version **3** turns; manual rack stroke 152 mm [OWNER reference] — [aeu86.org Quaife QSR / manual steering info](https://www.aeu86.org/forum/Thread-Quaife-QSR-Installation-amp-manual-steering-info); Quaife quick rack cuts 3.5 → **2.5** turns [VENDOR] — [Quaife QSR AE86 listing](https://compare.parts/product/22187142907-quaife-quick-rack-pinion-kit-toyota-corolla-ae86-lhd-2-5-turns-lock-to-lock)
- Caution on turns vs ratio: turns lock-to-lock depend on rack stops/travel, so two racks with the same ratio can show different turns [OWNER] — [Grassroots Motorsports E36 M3/Ti steering ratios thread](https://grassrootsmotorsports.com/forum/grm/e36-m3ty-steering-ratios/102717/page1)

### Inferences
- Total wheel rotation (turns × 360°): Type R ≈ 756°, Civic Si ≈ 781°, Fiesta ST ≈ 835°, S2000 AP1 ≈ 864°, GR86 ≈ 900°, S2000 AP2 ≈ 936°, RSX-S ≈ 950°, ND ≈ 972°, 986/996 ≈ 1073°, E36 M3 ≈ 1080–1150°, AE86 ≈ 1260° (manual rack) / 1080° (PS), E30 ≈ 1440°, Focus ST ≈ 650°.
- **[EST] Mustang S650 lock-to-lock ≈ 2.8 ± 0.2 turns (~1000° ± 70°).** Reasoning: across the cars with both numbers published, turns×360/ratio implies ~61–68° of total road-wheel travel (S2000 63°, RSX 63°, ND 63°, 996 63°, GR86 67°, Civic Si 68°). 15.5 × 63–70° = 980–1085°. The Mustang's large turning circle argues for the lower end. Treat as low confidence until someone counts turns on the user's car (easy: tape on the rim, count from lock to lock).
- For the MOZA R5 the user already set hardware rotation to 1080°. In BeamNG, if the binding's "steering angle" equals the hardware range, the in-game wheel should track the rim 1:1 and the car's own lock sets where steering stops (verify in-game; BeamNG vehicle jbeams carry their own lock values). Cars above ~1080° (E30, AE86 manual) cannot be reproduced 1:1 at the current hardware setting.
- Variable-ratio racks (Civic Si, Type R, Focus ST, early E36 M3 "variable" rack, possibly S650 not stated) cannot be reproduced by a single linear rotation setting; BeamNG's per-car steering is what defines that, not the base.

### Gaps
- S650 Mustang turns lock-to-lock: not published anywhere found. Also unverified whether the S650 has driver-selectable steering-effort modes.
- EP3 Civic Si ratio/turns not found.
- 986 Boxster S specific ratio/turns not found; 996 data and the "shared rack" claim are forum-only.
- E36 M3 and E30 ratios not found from a BMW source; ND MX-5 numbers come from a fan blog, not Mazda directly.
- Edmunds Focus ST figures were read from a search snippet (page blocks fetches).

---

## Q2. Steering wheel diameter vs the MOZA ES rim (~280 mm)

### Takeaway
Real cars in this set use roughly 360–375 mm rims; no OEM publishes the number, and the only consistent source is a steering-wheel-cover sizing database. The ES rim (~280 mm) is ~25% smaller in radius, which matters more for feel than any torque setting.

### Cited Findings
- 2024 Ford Mustang (S650): **14¾ in ≈ 375 mm** diameter, 4⅛ in grip circumference; 2015–2020 S550: 14½ in ≈ 368 mm [3RD] — [AutoPadre Ford Mustang steering wheel size](https://autopadre.com/steering-wheel-size/ford-mustang)
- 2023–2024 Honda Civic (not Type R specific): **14½ in ≈ 368 mm** [3RD] — [AutoPadre Honda Civic steering wheel size](https://www.autopadre.com/steering-wheel-size/honda-civic)
- Mazda MX-5 2006–2022 (covers ND): **14½ in ≈ 368 mm** [3RD] — [AutoPadre Mazda Miata steering wheel size](https://www.autopadre.com/steering-wheel-size/mazda-miata)
- Toyota GR86 2023–2024: **14⅛ in ≈ 359 mm** [3RD] — [AutoPadre Toyota GR86](https://www.autopadre.com/steering-wheel-size/toyota-gr86); aftermarket direct-fit wheels for 86/GR86 are 340–375 mm [VENDOR] — [Vertex 350 mm direct fit (subimods)](https://subimods.com/products/vertex-350mm-direct-fit-leather-steering-wheel-2017-2023-brz-2017-2021-gt86-2022-2023-gr86)
- AutoPadre figures are cover-sizing measurements from a single third party and may round [3RD caveat].

### Inferences
- Hand force = rim torque ÷ rim radius. Same torque on a 280 mm rim (r = 140 mm) produces **~34% more hand force** than on a 375 mm Mustang wheel (r = 187.5 mm), ~31% more than on a 368 mm wheel, ~28% more than on a 359 mm wheel. To reproduce real-car hand forces, scale target torques by ~0.75–0.78.
- [EST] Unsourced cars: Type R, Focus ST, Fiesta ST, 986, S2000, RSX, E36 M3, E30, AE86 almost certainly fall in the 355–390 mm band typical of airbag-era and 1980s wheels (E30/AE86 non-airbag wheels likely the larger end). Owners can measure across the rim outer edge in 30 seconds.
- Smaller rim also means a given rotation angle covers less hand travel (arc length scales with radius), so the ES will feel "quicker" than the real car even at a 1:1 rotation match.

### Gaps
- No OEM steering wheel diameter for any of the 14 cars was found; Type R, Focus ST, Fiesta ST, 986, S2000, RSX/EP3, E36, E30, AE86 diameters remain unmeasured here.

---

## Q3. Shifter throw, gate pattern, reverse position, shift effort/notchiness

### Takeaway
Almost no manufacturer publishes a shifter throw in mm, including Honda for the FL5 Type R (the "~35 mm" figure could not be found anywhere). The only absolute stock number in this set is the Mustang MT-82's ~3.53 in (derived from MGW's table); everything else is vendor percentages. Reverse lockout styles are well established: Ford Focus/Fiesta ST and GR86 use a lift-up collar, Mazda 6-speeds use push-down, Honda S2000 uses a sideways-pressure lockout, and the S650 has reverse up-left.

### Cited Findings
**Mustang S650 GT (Getrag MT-82-D4)**
- Stock throw **≈ 3.53 in (≈ 90 mm)**, derived from MGW's published table (MGW Standard shifter + standard handle = 3.000 in, sold as a 15% reduction) [VENDOR-derived] — [MGW Shifters](https://www.mgwshifters.com/) and the user's prior MT-82 dossier (`~/Documents/Mustang_Shifter_Dossier/MT82_Shifter_Feel_Dossier.pdf`). Whether MGW's "throw" is neutral-to-gear or gear-to-gear (e.g., 1→2) is not stated in the notes — treat the definition as uncertain.
- Steeda and Barton publish only percentage reductions [VENDOR] — same dossier.
- Reverse is **up and to the left** (left of 1st) per The Drive's report on the S650 six-speed [MAG, pre-launch] — [The Drive, next-gen Mustang keeps six-speed manual](https://thedrive.com/news/next-gen-ford-mustang-will-keep-its-six-speed-manual-transmission)
- Dark Horse (Tremec TR-3160) owners describe pulling up a reverse lockout and reverse being hard to engage; suggested fix is select 1st then R with clutch in [OWNER] — [mustang7g "DH manual difficult getting into reverse"](https://www.mustang7g.com/forums/threads/dh-manual-difficult-getting-into-reverse.168533)

**Civic Type R FL5 / Civic Si FE1**
- No Honda mm figure found for FL5 or FE1 shift stroke; Honda spec pages don't list it — [Honda 2023 Type R specs](https://hondanews.com/en-US/honda-automobiles/releases/2023-honda-civic-type-r-specifications-features)
- FL5 qualitative: more rigid throw, less free play, gate reworked for faster 2→3 and 4→5 [MAG] — [WhichCar](https://www.whichcar.com.au/?p=524191); revised gate and lever, precise throws [MAG] — [Edmunds 2023 Type R first drive](https://www.edmunds.com/car-news/2023-honda-civic-type-r-first-drive-review.html)
- FK8 aftermarket: Hybrid Racing allows ~10–20% reduction and warns >20% makes gears hard to find; Torque Solution claims 40% shorter [VENDOR] — [Hybrid Racing FK8 combo](https://hybrid-racing.com/products/hybrid-racing-short-shifter-cable-combo-17-21-civic-type-r), [procivic Torque Solution](https://www.procivic.com/p/gm/10th-gen/civic/torque-solution-short-shifter-kits.html)
- A CAE Ultra motorsport shifter for FK8 quotes ~75 mm throw — a race part, not stock [VENDOR] — [Raptor Racing CAE Ultra](https://www.raptorracing.ca/products/cae-ultra-shifter-4631)
- Searches for "40 mm" Type R figures returned shifter *height* adjustments (Acuity 10–40 mm lower), not throw [VENDOR] — [Acuity FD2 shifter (rzcrewgarage)](https://rzcrewgarage.com/products/acuity-adjustable-performance-shifter-honda-fd2r-1960-3w)

**Focus ST Mk3 / Fiesta ST Mk7**
- Both use a **pull-up (lift collar) reverse lockout** under the knob [VENDOR] — [Steeda Sidewinder knob listing](https://steeda.eu.com/products/steeda-sidewinder-gear-knob-polished-or-black)
- No stock throw figures found.

**Porsche 986 Boxster S**
- No stock throw or reverse-position source found. Owners report reverse as the worst gate with one aftermarket short shifter (another owner disagreed) [OWNER] — [Rennlist Schnell short shifter thread](https://rennlist.com/forums/boxster-and-boxster-s-986-forum/1300828-schnell-short-shifter.html)

**K20 (RSX Type-S / EP3)**
- Hybrid Racing V3 RSX shifter: throw adjustable **10–50% shorter than stock**, gate spacing separately adjustable; percentages approximate and knob-height dependent [VENDOR] — [Hybrid Racing V3 RSX](https://www.hybrid-racing.com/products/hybrid-racing-short-shifter-assembly-v3-02-06-rsx)
- Z3 bolt-in K-swap shifter: 40–75% shorter; older A2: 100% / 75% / 50% of stock settings [VENDOR] — [Hybrid Racing K-swap bolt-in](https://www.hybrid-racing.com/products/hybrid-racing-k-swap-bolt-in-short-shifter)
- No absolute stock throw found.

**Honda S2000**
- Honda: linkage mounted on top of the case to cut play; "Shift throws are short and direct"; detent/lateral springs centre neutral on the 3–4 plane; aluminium lever in rubber isolator; **"Reverse-gear lockout is a mechanical type, which can be released by pressing the shift lever to the side"**; double-cone synchros on 1/3/4, triple-cone on 2nd [OEM] — [Honda S2000 Transmission press release](https://hondanews.com/en-US/releases/release-4a111fc377fd37d93a2f73004c34c870-honda-s2000-transmission)
- Owners: reverse is at the far right with extra push past the gate [OWNER] — [s2ki shift pattern thread](https://www.s2ki.com/forums/s2000-talk-1/shift-pattern-11851/)
- Honda never published a stock throw; owner consensus ~1.6–1.8 in (≈ 41–46 mm) per the user's prior dossier (unverified) [OWNER].

**Mazda MX-5 ND**
- CravenSpeed ND short shifter = 30% shorter than stock, retains reverse lockout: "simply push down to shift into reverse" [VENDOR] — [CravenSpeed ND short shifter instructions](https://www.cravenspeed.com/nd-short-throw-shifter-instructions/)
- Mazda manual: 6-speed has a device preventing R by mistake; push lever down to select R (model year of page not confirmed as ND) [OEM] — [Mazda MX-5 owner's manual p.155 (manualslib)](https://www.manualslib.com/manual/516747/Mazda-Mx-5.html?page=155)
- NC (2006–15) 6-speed: push down, move left, then up for R [VENDOR] — [Moss Miata install sheet 994-060](https://mossmiata.com/media/instructions/994-060_INST.pdf)
- CAE ND shifter: 30–55% reduction depending on setting [VENDOR] — [CAE ND installation manual](https://cae-racing.de/mediafiles/Sonstiges/MAZDA/10069%20Mazda%20MX5%20ND%206%20speed%20Installation%20Manual_0820221_NEW.pdf)

**Toyota GR86**
- **Lift-up reverse lock ring** on the 6MT [VENDOR] — [Beatrush GR86 knob](https://www.kamispeed.com/products/beatrush-duracon-white-shift-knob-brz-fr-s-gt86); factory lockout is oversized [VENDOR] — [Billetworkz GR86 knob](https://billetworkz.com/products/6-speed-wrx-weighted-2022-brz-gr86-fitment)

**E36 M3, E30, AE86**: no throw or gate sources were retrieved in this pass.

### Inferences
> **Superseded 2026-12-02 by `round3_real_shift_patterns.md`.** That round checked these against owner's manuals and knob photos. Main corrections: the E36 M3 has reverse top-left (not down-right); the S2000 lockout is push-down; the E30 M3 dogleg was Euro-only (US cars had a normal H); the 986 S 6MT has reverse top-left; the GR86 has reverse top-left.
- [EST] Reverse positions not verified by a fetched source (author's prior knowledge, medium-to-low confidence; check the knob): Honda FE1/FL5/DC5 6-speeds and EP3 5-speed — R far right and down (beside 6th/5th) with a lockout against 5→R; S2000 — far right/down beside 6th (consistent with the sideways-pressure lockout and owner "far right" reports); Focus ST and Fiesta ST — R left of 1st (up) with lift collar; ND — push-down then left/up beside 1st (like NC); GR86 — lift ring, side not verified; E36 M3 — R down-right; E30 325i — R up-left; E30 M3 dogleg Getrag 265 — 1st down-left, R up-left; AE86 T50 — R down-right; 986 Boxster S 6-speed — not known.
- [EST] Throw ranking for HGP tuning (longest → shortest): Mustang MT-82 (~90 mm, long, rubbery cable-free but notchy/vague) > E30/E36/AE86/986 (older long-lever rod linkages, likely 60–80 mm) > Focus/Fiesta ST, ND, GR86, Civic Si (cable or short remote, ~50–60 mm) > Type R / S2000 (shortest, ~40–50 mm). This is a reasoned ranking, not measured data.
- The MOZA HGP's throw is fixed hardware; what can be matched is the *ratio* between cars and the notch/gate stiffness (if adjustable), not absolute travel.

### Gaps
- No OEM or measured mm throw for FL5 Type R (the "~35 mm" premise is unsupported), FE1 Si, Focus ST, Fiesta ST, 986, RSX/EP3, ND, GR86, E36 M3, E30, AE86.
- No gate-width (cross-gate) numbers found for any car.
- No shift-effort (N) measurements found for any car. Ford patent US 5,628,703 (~70% of synchro work is spinning the clutch disc; from the user's MT-82 dossier) explains why effort depends more on the clutch disc than the shifter.
- Reverse positions for most cars come from author knowledge, not fetched sources (see Inferences).

---

## Q4. Real steering torque at the rim, PS type and feel, vs the MOZA R5's 5.5 N·m

### Takeaway
Published rim-torque data for these specific cars does not exist in open sources. The best available real-vehicle measurement (a modern Volvo EPAS car) shows only ~2–3 N·m to hold 90–180° of lock at a standstill, and steer-by-wire developers treat ~8 N·m as enough for an end-stop. So a 5.5 N·m base is adequate for modern EPAS cars, marginal for heavy hydraulic cars at the limit, and cannot reproduce unassisted parking effort (AE86 manual rack).

### Cited Findings
- EPAS vehicle measurement (Volvo, 2019 V60-class rack): stationary car steered to 90° then 180°: torque peaks **~2.2–3.0 N·m**, steady **~1.9–2.2 N·m** [academic measurement] — [Bergström & Jansson, Chalmers MSc thesis 2023, "Development and Implementation of Torque Feedback for Steer-by-wire systems"](https://odr.chalmers.se/bitstreams/716d80db-1c4d-46cd-878e-8ab0411a293c/download)
- Same thesis: end-stop torque of **8 N·m** was judged enough to tell the driver to stop turning without needing a large actuator; steering-system hysteresis tops out around **~1 N·m**; ~1 N·m friction compensation was needed to overcome rig friction [academic] — same source
- On-center steering feel is characterised by torque vs lateral acceleration (gradient factor + degressivity) and tuned via the assist boost curve [SAE] — [Pfeffer & Harrer, SAE 2008-01-0502](https://saemobilus.sae.org/papers/centre-steering-wheel-torque-characteristics-steady-state-cornering-2008-01-0502)
- Standard metrics: torque at 0 g, torque gradient at 0.1 g (N·m/g), hysteresis; without power steering, vehicle mass and steering ratio dominate steering torque [academic] — [Exploration of Steering Feel (Scribd copy)](https://www.scribd.com/document/616544102/Exploration-of-Steering-Feel)
- SAE J266 is the standard steady-state test that measures steering torque gradient vs lateral acceleration — [SAE J266_202504](https://saemobilus.sae.org/standards/j266_202504-steady-state-directional-control-test-procedures-passenger-cars-light-trucks)
- PS type per car (sourced): S650 Mustang EPAS [OWNER] ([mustang7g](https://www.mustang7g.com/forums/threads/start-car-steering-automatically-turns-right-full-lock.168707)); Civic Si and Type R dual-pinion variable-ratio EPS [OEM] (Honda sheets above); Focus ST EPAS + torque-steer compensation [MAG] ([australiancar.reviews](https://australiancar.reviews/?p=53378)); Fiesta ST EPAS [OWNER spec table] ([fiestastforum](https://www.fiestastforum.com/threads/ford-fiesta-st-uk-specifications.1501/latest)); ND dual-pinion EPS [3RD] ([roadster.blog](https://www.roadster.blog/2015/11/mx-5-roadster-nd-technical-specification.html)); GR86 EPS [OEM] ([Toyota pressroom](https://pressroom.toyota.com/all-new-2022-toyota-gr-86-thrills-around-every-corner/)); RSX-S "speed-sensitive" PS [OEM] ([Honda RSX 2002](https://hondanews.com/en-US/releases/release-adb0454bed14c263063cd9004c34c7d6-2002-acura-rsx-and-rsx-type-s-specifications)); AE86 manual (unassisted) or PS rack [OWNER] ([aeu86.org](https://www.aeu86.org/forum/Thread-Quaife-QSR-Installation-amp-manual-steering-info)).
- S650 steering described as "light and dead-feeling" (The Drive, per the user's prior CTR-vs-Mustang dossier) [MAG] — [The Drive 2024 Mustang GT first drive](https://www.thedrive.com/car-reviews/2024-ford-mustang-gt-first-drive-review-specs-price-options-impressions)
- S2000 steering feel debate: quicker AP1 feel partly attributed to tyre size/balance, not only ratio [OWNER] — [s2ki AP1 vs AP2 steering](https://www.s2ki.com/forums/s2000-under-hood-22/question-ap1-vs-ap2-steering-530169/)

### Inferences
- [EST] Typical rim torques, from general vehicle-dynamics practice (not sourced to a specific car): modern EPAS road cars ~1–3 N·m in normal driving, ~3–5 N·m near the grip limit; heavy hydraulic racks (E36 M3, 986) somewhat higher and with more texture; unassisted small cars (AE86 manual rack) low at speed but 10–20+ N·m when parking.
- Combine with the rim-size effect (Q2): the ES rim needs only ~75–78% of real torque to give the same hand force. So 5.5 N·m on a 280 mm rim ≈ the hand force of ~7.0–7.3 N·m on a 360–375 mm wheel, which covers EPAS cars at the limit with headroom, and approximates hydraulic cars. It does not cover unassisted parking.
- Practical mapping: keep BeamNG force strong enough that cornering peaks sit around 50–70% of base max so detail (texture, kickback) has headroom; the user's current forceCoef 280 / base FFB 100 should be judged against this, not against "real car torque."
- "Communicative" cars (986 hydraulic, E36/E30 hydraulic, AE86, S2000 AP1, Fiesta ST per reviews) are distinguished by more road-texture and self-aligning torque change near the limit, not by higher total torque; in BeamNG that comes from lower smoothing and lower base damper, not higher force.

### Gaps
- No published rim-torque (N·m) measurement for any of the 14 cars, at any speed or lateral g.
- No measured torque gradient (N·m/g) values for sports cars were found; SAE papers that would hold them are paywalled.

---

## Q5. Brake pedal feel: travel, firmness, force vs deceleration; stiff vs travel-based sim brake

### Takeaway
Car brake feel is defined by three curves (deceleration vs pedal force, deceleration vs travel, force vs travel), and good road-car tuning gives a short initial travel then a force-controlled pedal. A Japanese-origin patent puts the preferred initial feel at ~0.1 g for 15–25 N with 7–15 mm of travel. No per-car pedal-force-for-1 g numbers were found, so the sim brake should be set short and stiff (force-dominant) rather than long and soft.

### Cited Findings
- Pedal feel is traditionally characterised by deceleration vs pad force, deceleration vs travel, and travel vs force [SAE] — [The Biomechanics of Brake Pedal Feel, SAE 2026-01-0796](https://saemobilus.sae.org/papers/biomechanics-brake-pedal-feel-2026-01-0796)
- Patent data point: **0.1 g at ~15–25 N pedal force with 7–15 mm pedal travel** judged best; 0.15 g at 10 mm judged too sharp [patent] — [US 6,315,371 "Brake system" (USPTO PDF)](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/6315371)
- GM Brake Feel Index (Ebert & Kaatz, SAE 940331) combines pedal force, travel and preload versus targets into one number correlated with customer perception; historically the objective measure was pedal force vs deceleration [SAE] — [SAE 940331 Objective Characterization of Vehicle Brake Feel](https://saemobilus.sae.org/papers/objective-characterization-vehicle-brake-feel-940331); [US 7,814,751 spring-adjusted pedal feel](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/7814751)

### Inferences
- [EST] For the SR-P Lite: set the brake for short travel and high spring/elastomer stiffness, with the input curve reaching ~70–80% brake (BeamNG near ABS threshold on most cars) at a force you can repeat, and keep the first ~10% of travel giving only light braking (mirrors the 0.1 g / 15–25 N / 7–15 mm "initial bite" target).
- [EST] Per-car flavour: modern boosted cars (S650, Civic Si/Type R, Focus/Fiesta ST, GR86, ND) — short travel, firm, near-linear; 986 Boxster S and E36 M3 — firm but more travel and more modulation; AE86/E30 — softer, longer, more effort. The S650 base GT's 4-piston front brakes are a firm, high-boost pedal per the user's handling dossier context.
- Whether the SR-P Lite brake is load-cell or position (Hall) based was not checked here; if it is position-based, stiffness is the only way to make it force-like.

### Gaps
- No published pedal force for 1 g, or travel to firm point, for any of the 14 cars. Old Road & Track road tests printed "pedal effort for 0.5 g stop (lb)" for 1980s–90s cars (E30, AE86 era) but no copies were reachable.
- FMVSS 135 pedal-force bounds (author recollection: 65–500 N for effectiveness tests) could not be verified because eCFR redirected the fetch.

---

## Summary: per-car control spec table

### Takeaway
Steering numbers are solid (OEM) for the Hondas, GR86 and S2000 AP1; magazine/owner-grade for Focus ST, Fiesta ST, 986, E36, E30, AE86; estimated for the S650's lock-to-lock. Shifter throw is the weakest data across the board.

### Cited Findings
Source for each row is in Q1–Q5 above. "est" = estimate; "n/f" = not found.

| Car | Lock-to-lock turns | Total rotation (°) | Steering ratio | Wheel dia (mm) | PS type | Shifter throw (mm) | Reverse position | Notes | Confidence |
|---|---|---|---|---|---|---|---|---|---|
| 2026 Mustang GT S650 (MT-82-D4) | est ~2.8 | est ~1000 | 15.5:1 [OEM] | ~375 [3RD] | EPAS | ~90 (3.53 in) [VENDOR-derived] | Up-left, past 1st [MAG] | Light/dead feel per The Drive | Ratio high; turns low |
| Civic Si FE1 | 2.17 [OEM] | 781 | 11.46:1 variable [OEM] | ~368 (Civic) [3RD] | Dual-pinion EPS | n/f | est down-right by 6th | Quick rack | High (steering) |
| Civic Type R FL5 | 2.1 [OEM] | 756 | 11.6:1, 17% variable [OEM] | n/f (est ~365) | Dual-pinion EPS | n/f (35 mm unverified) | est down-right by 6th | Rigid, low-play gate | High (steering) |
| Focus ST Mk3 | ~1.8 [MAG est] | ~650 | 13.7→10.1:1 variable [MAG] | n/f (est ~370) | EPAS + TSC | n/f | Lift collar; est left of 1st | Very quick at lock | Medium |
| Fiesta ST Mk7 | 2.32 [OWNER table] | 835 | 13.69:1 [MAG] | n/f (est ~365) | EPAS | n/f | Lift collar; est left of 1st | | Medium |
| 2000 Boxster S 986 | 2.98 (996 rack) [OWNER] | ~1073 | 16.9:1 (996) [OWNER] | n/f (est ~365–375) | Hydraulic | n/f | n/f | Shared-rack claim forum-only | Low-med |
| RSX Type-S DC5 (K20) | 2.64 [OEM] | 950 | 15.1:1 (14.9 in 2006) [OEM] | n/f | Speed-sensitive PS [OEM] | n/f; HR 10–50% shorter [VENDOR] | est down-right by 6th | EP3 Si data n/f | High (steering) |
| S2000 AP1 / AP2 | 2.4 [OEM] / 2.6 [OWNER] | 864 / 936 | 13.8:1 [OEM] / 14.9:1 | n/f | Power-assisted (type not verified here) | n/f; owner ~41–46 | Far right, sideways-push lockout [OEM+OWNER] | CR = 13.8:1 | High AP1, med AP2 |
| Mazda MX-5 ND | 2.7 [3RD] | 972 | 15.5:1 [3RD] | ~368 [3RD] | Dual-pinion EPS | n/f; aftermarket 30% shorter | Push-down lockout [OEM/VENDOR] | | Medium |
| Toyota GR86 (2nd gen) | 2.5 [OEM] | 900 | 13.5:1 [OEM] | ~359 [3RD] | EPS | n/f | Lift-up ring [VENDOR]; side n/f | | High (steering) |
| BMW E36 M3 | ~3.0 ('95) / ~3.2 ('96+) [wiki] | 1080–1150 | n/f | n/f | Hydraulic (est) | n/f | est down-right | '95 rack variable | Low-med |
| BMW E30 325i / M3 | ~4 [OWNER] | ~1440 | ~20.5:1 est [OWNER] | n/f | Hydraulic (est) | n/f | est up-left; M3 dogleg | 19.6:1 M3 unverified | Low |
| Toyota AE86 | 3.5 manual / 3.0 PS [OWNER] | 1260 / 1080 | n/f | n/f | None or hydraulic | n/f | est down-right | Quaife = 2.5 turns | Low-med |

### Inferences
- At the user's current 1080° hardware rotation, every car except the E30 (and AE86 manual rack) fits inside the range; the modern Hondas use only ~70% of it.
- Biggest real-to-sim mismatches to tune around: rim diameter (~25% smaller radius → ~1.3× hand force per N·m), and the Mustang's long ~90 mm throw vs whatever the HGP's fixed throw is.

### Gaps
- Per-car steering wheel diameters (most rows), all OEM shifter throws, gate widths, shift efforts, brake pedal force-vs-g curves, and S650 lock-to-lock remain unpublished/unfound; the S650 numbers can be measured directly on the user's own car (turns lock-to-lock, wheel diameter, knob travel 1→2 with a ruler).
