# Round 2: OEM-published and measured clutch pedal curves for the target cars

Labels follow round 1: **[OEM]** manufacturer journal, spec or press; **[MEAS]** instrumented or owner measurement with a stated method; **[OWNER]** owner anecdote, no measurement; **[VENDOR]** aftermarket seller claim; **[EST]** my estimate. "Read from figure" means I digitised a published plot; those values are approximate (about ±3% of full scale). Units: 1 lbf = 4.448 N, 1 kgf = 9.807 N, 1 in = 25.4 mm.

Scope note: this round only adds what round 1 (per_car_clutch_data.md, clutch_physics_fundamentals.md) lacked. The session's shared web-search quota ran out partway through this round. Japanese magazine and blog searches, Toyota/Subaru/Nissan technical reviews, Porsche/BMW searches and Exedy Japan/Cusco tables were therefore not searched. They are listed under Gaps rather than reported as "nothing exists".

---

## 1. Do OEM technical journals publish clutch pedal effort or force-travel curves for these cars?

### Takeaway
Yes, but only as shapes. Mazda's 2015 technical review publishes the ND MX-5's clutch pedal effort curve (press and release) and its transmitted-torque curve, overlaid on the previous NC. Both axes are unnumbered. It is the first OEM force-travel and torque-travel curve for a named target car. It shows a mild peak at about 60% of stroke, a 17% drop-off, a large press/release hysteresis, and a low first bite at about 70% of stroke from the top. Honda's 2002 technical review gives real numbers for clutch release load at the bearing (1.5–1.9 kN) on its 3-litre-class 6MT. Honda's S2000 transmission papers say nothing about pedal force.

### Cited Findings

**Mazda Technical Review No. 32 (2015), "Lightweight Drivetrain for New Roadster" (ND, 6MT) [OEM]**
- Mazda's two clutch-system goals for the ND: (1) the best clutch disengagement and engagement points, and (2) pedal characteristics that let the driver control acceleration at will. Using ergonomics, both points were placed in the travel range where the left leg's burden is lowest. Mazda also defined an optimal stroke from the pedal's fully-pressed position to the engagement point. Its Fig. 2 plots "Burden on Leg vs Clutch Pedal Travel": seat reaction force, leg muscle force, and a humped "clutch pedal reaction force" curve, with the minimum-burden zone at mid-travel — [Mazda Tech. Review 2015 No. 20](https://www.mazda.com/content/dam/mazda/corporate/mazda-com/ja/pdf/innovation/monozukuri/technology/tech-review/2015/2015_no020.pdf)
- Mazda says it tuned the transmitted-torque curve so the relationship between the driver's work and vehicle acceleration is linear. Fig. 3, "Clutch Pedal Transferred Torque Characteristics", compares new (ND, solid) with previous (NC, dashed). It shows pedal effort (N, left axis, no numbers) on both the depressing and releasing sides, and transferred torque (Nm, right axis, no numbers) against pedal travel (mm, no numbers) — [same source](https://www.mazda.com/content/dam/mazda/corporate/mazda-com/ja/pdf/innovation/monozukuri/technology/tech-review/2015/2015_no020.pdf)
- **Fig. 3, read from figure (I digitised it at 400 dpi).** Travel is normalised to each car's own full stroke. The ND's stroke ends at about 0.92 of the plot's x-range and the NC's at about 0.99, so **the ND stroke is about 7% shorter than the NC's** (assuming a shared x-scale). Force is normalised to the ND press-side peak = 1.00.

  | ND travel (fraction of ND stroke) | Press force (rel.) | Release force (rel.) | Transferred torque (fraction of plotted range) |
  |---|---|---|---|
  | 0.00 | 0.13 | 0.05 | off-scale (fully clamped) |
  | 0.09 | 0.22 | 0.08 | off-scale |
  | 0.17 | 0.35 | 0.17 | off-scale |
  | 0.25 | 0.51 | 0.26 | off-scale |
  | 0.33 | 0.69 | 0.37 | off-scale |
  | 0.39 | 0.82 | 0.46 | ≈1.0 (curve enters the plot) |
  | 0.42 | 0.85 | 0.49 | 0.81 |
  | 0.46 | 0.90 | 0.53 | 0.59 |
  | 0.50 | 0.93 | 0.56 | 0.39 |
  | 0.54 | 0.97 | 0.59 | 0.22 |
  | 0.58 | 0.99 | 0.61 | 0.11 |
  | 0.62 | **1.00 (peak)** | 0.62 | 0.05 |
  | 0.66 | 0.99 | 0.61 | 0.02 |
  | 0.71 | 0.97 | 0.61 (engagement-point mark ≈0.72) | ≈0 |
  | 0.79 | 0.90 | 0.57 | 0 |
  | 0.87 | 0.83 | 0.53 | 0 |
  | 0.91 | **0.83 (valley)** | 0.53 | 0 |
  | 0.95 | 0.84 | 0.54 | 0 |
  | ≈1.00 | near-vertical rise (floor stop) | — | 0 |

  Curve features, all read from the figure:
  - ND press side: drop-off from peak to valley ≈ **17%**. At rest the pedal shows ≈13% of peak (preload).
  - ND release side: sits at ≈62% of the press side at the peak, i.e. hysteresis ≈ **38% of peak** at mid-stroke and ≈30% at the valley.
  - ND torque: rises from zero at ≈0.71 of stroke (on release) to the top of the plotted range by ≈0.39. The tail near zero is concave-up and gentle: the last ~0.1 of stroke before full release carries only ~5–10% of the plotted torque.
  - The plotted torque range is probably only the launch-relevant low-torque region, not full capacity. That is an inference; the axis has no numbers.
  - NC (dashed): press-side curve tracks the ND up to a similar peak at ≈0.60 of its stroke. It then stays nearly flat, drooping only ≈8% before a later floor wall. The NC torque line is straighter and reaches zero later, at ≈0.77 of NC stroke (engagement mark ≈0.79). In plot units, the ND engagement point is ≈0.11 of travel closer to the top than the NC's.
  - Source: [Mazda 2015 No. 20, Fig. 3](https://www.mazda.com/content/dam/mazda/corporate/mazda-com/ja/pdf/innovation/monozukuri/technology/tech-review/2015/2015_no020.pdf)
- Mazda's companion ND articles ("Jinba-ittai performance feel", No. 19; "Packaging", No. 18) discuss accelerator response and a straight-ahead pedal layout. I found no clutch-force numbers in them — [No. 19](https://www.mazda.com/content/dam/mazda/corporate/mazda-com/ja/pdf/innovation/monozukuri/technology/tech-review/2015/2015_no019.pdf); [No. 18](https://www.mazda.com/contentassets/c8bdee142bcb4b3b8da1a0f9b4a46785/files/2015_no018.pdf)
- Mazda's SKYACTIV-MT introduction (2012) and the small Demio MT (2015) cover shift effort and gearbox losses, not clutch pedal force — [2012 No. 6](https://www.mazda.com/contentassets/c9c12efa86a64ebab4353fb441ff3b9c/files/2012_no006.pdf); [2015 No. 6](https://www.mazda.com/content/dam/mazda/corporate/mazda-com/ja/pdf/innovation/monozukuri/technology/tech-review/2015/2015_no006.pdf)

**Mazda Technical Review No. 23 (2005), "Human characteristics in pedal operation" [OEM, measured, cars anonymised]**
- Mazda measured clutch pedal force and stroke on production cars with a load cell and a displacement sensor on the pedal pad. The pedal was cycled through full stroke, pressing and releasing. Four vehicles were measured, but only "Vehicle A" (rated good) and "Vehicle B" (rated poor) are shown — [Mazda Tech. Review 2005 No. 14](https://www.mazda.com/content/dam/mazda/corporate/mazda-com/ja/pdf/innovation/monozukuri/technology/tech-review/2005/2005_no014.pdf)
- **Fig. 9, read from figure (no force numbers).** Both cars show a hysteresis loop, with the release branch well below the press branch.
  - Vehicle A has the shorter stroke (≈0.75 of B's). Its engagement zone (bold) sits where the force is **flat**, near mid-stroke at the top of the loop.
  - Vehicle B's engagement zone sits on a **rising-force** part of the release branch, placed far from the driver.
  - Mazda concludes that A lets the driver engage where leg force is largest and pedal force is constant. B forces modulation where pedal force is changing and leg force is weak.
  - Source: [same source](https://www.mazda.com/content/dam/mazda/corporate/mazda-com/ja/pdf/innovation/monozukuri/technology/tech-review/2005/2005_no014.pdf)
- In the same study, subjects' leg force on a step peaked with the toe pulled back ≈100 mm from full extension (d ≈ 0.65 m) — [same source, Fig. 10](https://www.mazda.com/content/dam/mazda/corporate/mazda-com/ja/pdf/innovation/monozukuri/technology/tech-review/2005/2005_no014.pdf)

**Honda R&D Technical Review Vol. 14 No. 2 (Oct 2002), "Development of New Manual Transmission for 3-Liter Class Vehicle" [OEM, measured]**
- The 6MT uses a self-adjusting clutch (SAC) "to reduce changes in clutch pedal effort". On a conventional clutch, the diaphragm's set position moves as the disc wears, causing a large load change — [Honda R&D Tech. Review 14-2](https://global.honda/jp/technical-review/PDF/014-2/014-2_37.pdf)
- **Fig. 16, maximum release load vs friction-disc wear, read from figure:**
  - Conventional ("MT in the past"): **1.50 kN new → 1.69 kN at 0.40 mm wear → 1.92 kN at 0.75 mm wear** (+28%).
  - New SAC 6MT: saw-tooths between **≈1.52 and 1.65 kN** across 0–0.75 mm of wear.
  - These are release-bearing loads, not pedal forces.
  - Source: [same source](https://global.honda/jp/technical-review/PDF/014-2/014-2_37.pdf)
- The same 6MT uses a dual-mass flywheel — [same source](https://global.honda/jp/technical-review/PDF/014-2/014-2_37.pdf)

**Honda S2000 papers [OEM]**
- Honda R&D Technical Review Vol. 11 No. 1 (high-rev S2000 6MT) and Vol. 11 No. 2 ("Sporty shifting feel of the S2000") cover synchronisers, shift effort and gate design. Neither gives a clutch pedal force or curve — [Vol. 11-1](https://global.honda/jp/technical-review/PDF/011-1/011-1_39.pdf); [Vol. 11-2](https://global.honda/jp/technical-review/PDF/011-2/011-2_73.pdf)
- The S2000 Japanese fact book describes a two-layer clutch lining for 9,000 rpm and a flywheel "among the lightest in the 2-litre class". It gives no pedal force — [Honda S2000 factbook 1999](https://www.honda.co.jp/factbook/auto/s2000/199904/023.html)
- The FK2 Type R fact book transmission page covers a 40 mm shift stroke and synchros, with no clutch pedal data — [Honda Civic Type R factbook 2015 P16](https://www.honda.co.jp/factbook/auto/CIVIC_TYPE_R/201510/P16.pdf)

**JSAE / J-STAGE [academic]**
- J-STAGE hits for clutch pedal feel were human-factors papers: pedal sensory/motor characteristics, muscle activity, and force perception following Fechner's law. None gave a named-car clutch curve — [JSAE Trans. 45(2) 2014](https://www.jstage.jst.go.jp/article/jsaeronbun/45/2/45_20144291/_article/-char/en); [JSME 2014](https://www.jstage.jst.go.jp/article/transjsme/80/809/80_2014bms0019/_article/-char/ja); [Robomec 2015](https://www.jstage.jst.go.jp/article/jsmermd/2015/0/2015__1A1-G04_1/_article/-char/en)

### Inferences
- **The ND curve contradicts round 1's default model in two ways.**
  - The ND drop-off is only ≈17% (the NC's ≈8%), against round 1's default of 35%.
  - Mazda puts the force peak (≈0.62) **before** the torque reaches zero (≈0.71). The peak sits inside the torque band, not after it.

  For an ND profile, use: peak ≈0.60 of stroke, valley ≈0.85 of peak at ≈0.90, first bite (zero torque) ≈0.70 from the top, and the torque band running ≈0.70 → 0.40 with a concave (progressive) start. Release-side force should be ≈0.6× press-side force.
- The ~38% hysteresis is much larger than round 1's 15 N default. On a ~90 N ND pedal that is ~30–35 N. A sim cannot reproduce it on a passive pedal, but it explains why real clutches feel lighter on the way up, where modulation actually happens.
- Honda's 2002 figure turns LuK's statement "release load rises with wear" into numbers. A conventional (non-SAC) clutch gains ~25–30% release load over its first 0.75 mm of wear. Pedal effort should scale roughly the same, absent assist-spring effects. That gives a "worn clutch" sim variant: force × 1.25, bite moved toward the top.
- **[EST]** The 3-litre-class Honda 6MT in the 2002 paper is, to my knowledge, the gearbox of the 2003-on Accord V6 6MT / Acura CL Type-S / TL 6MT. The paper itself does not name the car.

### Gaps
- Mazda's ND and NC figures have no numeric axes. I found no ND or NC absolute pedal force anywhere.
- Toyota Technical Review, Subaru Technical Review (86/BRZ), Nissan Technical Review and Honda's FK8/FL5 papers could not be searched after the search quota ran out.
- Porsche Engineering and LuK papers naming a car (e.g., 986) were not found.
- No OEM clutch-curve publication was found for Ford, BMW or Porsche.

---

## 2. Owner measurements and measured curves for specific target cars

### Takeaway
The headline find is a load-cell force-travel curve for a DE5 Integra Type S. The owner states it uses the same clutch system as the FL5 Civic Type R. Effort rises to about 111 N by 76 mm, stays flat at about 109–111 N to 114 mm, and rises to 117 N near the floor of a 132 mm stroke. Honda's over-center helper spring adds about 15 N at the top and subtracts about 20 N near the floor; that is what flattens the curve. No comparable measurement was found for any other target car. Assist-spring rates were confirmed for the S550 (185 lb/in) and reported for the GR86 (150 lb/in, unverified).

### Cited Findings

**DE5 Integra Type S / FL5 Civic Type R: load-cell pedal curve [MEAS, owner]**
- Who and when: owner "Spart" (2025 Integra Type S, DE5), first post 4 June 2025.
- Method:
  - Force measured "utilizing a load cell", in half-inch steps from fully out to the floor.
  - Total throw measured at **5-3/16 in (132 mm)**; the last 3/16 in was skipped to avoid the hard stop.
  - Three stock runs and three spring-removed runs were averaged.
  - All readings were taken while slowly pushing the pedal down (press branch), because friction makes up-stroke readings lower.
  - Where on the pad the load cell sat is not stated.
- The owner says the curves are valid only for FL5/DE5 ("the clutch in the FL5/DE5 is different" from the Si's).
- Source: [CivicXI "Clutch helper spring delete" p. 1](https://www.civicxi.com/forum/threads/clutch-helper-spring-delete.58711/); load cell confirmed on [p. 2, post #16](https://www.civicxi.com/forum/threads/clutch-helper-spring-delete.58711/page-2)
- **Chart values, read from the owner's chart images** (digitised; the chart draws smoothed lines through the half-inch points):

  | Travel (in) | Travel (mm) | Fraction of 132 mm | Stock (lbf / N) | Helper spring removed (lbf / N) | Spring contribution (N) |
  |---|---|---|---|---|---|
  | 0.5 | 12.7 | 0.10 | 5.6 / 25 | 3.2 / 14 | +11 (return) |
  | 1.0 | 25.4 | 0.19 | 11.1 / 49 | 7.8 / 35 | +15 |
  | 1.5 | 38.1 | 0.29 | 16.2 / 72 | 14.3 / 64 | +8 |
  | 2.0 | 50.8 | 0.39 | 19.6 / 87 | 18.6 / 83 | +4 |
  | 2.5 | 63.5 | 0.48 | 23.6 / 105 | 23.8 / 106 | ≈0 (crossover) |
  | 3.0 | 76.2 | 0.58 | 24.9 / 111 | 27.0 / 120 | −9 (assist) |
  | 3.5 | 88.9 | 0.67 | 24.8 / 110 | 28.1 / 125 | −15 |
  | 4.0 | 101.6 | 0.77 | 24.5 / 109 | 28.5 / 127 | −18 |
  | 4.5 | 114.3 | 0.87 | 24.5 / 109 | 29.0 / 129 | −20 |
  | 5.0 | 127.0 | 0.96 | **26.4 / 117** | **30.7 / 137** | −19 |

  The 5.0 in values (26.4 and 30.7 lbf) are stated in the post text; the rest are read from the chart — [CivicXI p. 1](https://www.civicxi.com/forum/threads/clutch-helper-spring-delete.58711/)
- Owner's description, matching the table:
  - In the first ≈2.4 in the spring acts as "a very weak return spring", adding ≈2.5 lbf.
  - After ≈2.4 in it "breaks over center". Stock force then falls slightly as travel continues while staying positive ("like a compound bow, just less dramatic").
  - Both curves "sharply dip up" after 4.5 in, which he attributes to the clutch.
  - Removing the spring raises full-travel effort by 4.3 lbf (+16%).
  - The master cylinder has an internal return spring, so the pedal does not sag without the helper spring.
  - Source: [CivicXI p. 1](https://www.civicxi.com/forum/threads/clutch-helper-spring-delete.58711/)
- **[OWNER, perception only]** FL2 (11th-gen Civic hatch, K20C2, base 6MT) owner after removing the same-style spring:
  - Stock: "Clutch has a peak pressure point halfway, then the pressure drops towards the bottom."
  - Without the spring, the engagement point "feels further down (60% pedal pressed)"; with it, "higher (30% pedal pressed)".
  - Source: [CivicXI p. 4, post #48](https://www.civicxi.com/forum/threads/clutch-helper-spring-delete.58711/page-4)

**Mustang S550 / S650 / GT350: assist spring [VENDOR, OWNER]**
- **[VENDOR]** Steeda: "Your 2015+ Mustang comes with a **185 lb/in** clutch assist spring installed from the factory". Its replacement is 35 lb/in. (Round 1 had 185 lb/in only for the 2014 S197 test car and 130 lb/in for the S650.) — [Steeda 555-7022 (S550)](https://steeda.com/steeda-555-7022-s550-clutch-spring); S650 130 lb/in re-confirmed at [Steeda 555-7033](https://www.steeda.com/steeda-555-7033-ford-mustang-clutch-spring-assist). That page's title says "45 lb/in" while its body says 35 lb/in, an internal inconsistency.
- **[OWNER]** On the S550, the helper spring "is on two pivots at either end and breaks over center at about **one quarter of the travel** to the floor". It pushes the pedal to the floor at the bottom and slightly toward the driver at the top — [CivicXI p. 1 (Spart, ex-S550 owner)](https://www.civicxi.com/forum/threads/clutch-helper-spring-delete.58711/)
- **[OWNER]** Ford deleted the assist spring at the factory on later GT350s ("I think for the 2019–2020 cars") and added a small pedal return spring. Not verified against a Ford document — [CivicXI p. 4, post #47](https://www.civicxi.com/forum/threads/clutch-helper-spring-delete.58711/page-4)

**GR86 / BRZ (ZN8): assist spring [OWNER, unverified]**
- A spring table posted by owner "ZN8" (8 Feb 2023) lists the stock clutch assist spring at **150 lb/in** against 65 lb/in for the MTEC replacement (−57%). The stock figure has no stated source.
- Owner "Conscript", after fitting a ~64 lb/in spring: effort is more even, "softer at the top but harder toward the bottom". The pivot point "where the pedal used to push back as it lifted" became "almost imperceptible", and the bite point was easier to judge.
- Source: [GR-Zoo "The clutch pedal thread"](https://www.gr-zoo.com/threads/gr86-the-clutch-pedal-thread.2622/post-53698)

**Calibration anchor from a non-target car [MEAS, method thin]**
- Road Race Engineering's table of "actual clutch pedal effort as the clutches are installed" (1G/2G Mitsubishi DSM, 4G63T):
  - 1990 AWD stock: **23 lb (102 N)**.
  - ACT 2600 (same part on different cars): **29, 36, 43, 45 lb (129–200 N)**.
  - Clutch Masters 2100: 22–23 lb.
  - Note: "The 2G cars have a heavier assist spring on the pedal assembly, this will make their numbers lower."
  - Instrument, pedal location and peak-versus-floor are not stated.
  - Source: [RRE clutch pressure](https://roadraceengineering.com/clutchpressure.htm)

### Inferences
- **FL5 (and probably FK8) sim profile, from the measured data:**
  - Stroke 132 mm.
  - Force ≈25 N at 10% → 87 N at 39% → 111 N by 58%.
  - Flat at 109–111 N to 87%, then 117 N at 96%; rigid stop just beyond.
  - Press-branch work integrates to **≈10.6 J** **[derived]**, inside LuK's 6–12 J range.
  - There is essentially **no drop-off** (≈2%). Honda's over-center spring flattens the clutch's rising curve rather than creating a dip. Round 1's 35% drop default is wrong for this car.
- The spring "contribution" column is a direct measurement of an OEM over-center helper's effect at the pedal: about +15 N return at the top and −20 N assist at the bottom, crossing at ≈48% of travel. That fits LuK's "up to 20–65 N" range and its "symmetric about cross-over" description.
- **[EST]** For the Mustangs, where only spring rates are known (S550 185, S650 130 lb/in), a reasonable model applies a ±20–35 N over-center term with crossover near 25% of travel. That is earlier than Honda's ≈48%, per the S550 owner, and gives the "easy-stiff-easy" hump owners describe. I could not find the Mustang pedal geometry, so the magnitude is an estimate.
- The FL2 owner's sense that the bite moved from 30% to 60% pressed after spring removal is perception, not measurement. The hydraulics did not change. It suggests that where drivers feel the bite is strongly cued by where force stops rising. In the sim, that argues for placing the bite near the knee of the force curve.
- The DSM table shows the same ACT pressure plate measuring 29–45 lb on different cars. Per-car variation (pedal ratio, assist spring, wear) of about ±20% is normal, so the single FL5 measurement should be read as ±10–15%.

### Gaps
- No load-cell or scale curve was found for the S650, S550, FE1 Si, FK8, Focus ST, Fiesta ST, 986, K20 cars, S2000, ND/NC/NA, GR86, E36/E30 or AE86. (FL5 is covered via the DE5 proxy.)
- The FL5/DE5 chart is press-branch only. The release branch and hysteresis were not measured.
- The pedal-pad location of the load cell is unstated. Force at the pad centre versus toe can differ by ~10%.
- The S2KI threads fetched ("Clutch pedal pressure", "difference in clutch feel 2006 vs 2007 AP2") had no numeric measurements — [S2KI 251482](https://www.s2ki.com/forums/s2000-under-hood-22/cutch-pedal-pressure-251482/); [S2KI 1172873](https://www.s2ki.com/forums/s2000-under-hood-22/difference-clutch-feel-between-2006-2007-ap2-1172873/). The Stangnet "2007 Clutch Pedal Effort" thread returned 403.

---

## 3. Aftermarket vendor numbers: pedal force, clamp load, release stroke

### Takeaway
Ogura (ORC) is the only vendor found that publishes absolute pedal forces: 11–15 kgf (108–147 N) for its standard covers and 13–19 kgf (127–186 N) for high-pressure covers. ORC says other brands' "reinforced" clutches match its high-pressure figures. It also publishes per-car recommended release-cylinder strokes (e.g., AP1 S2000 10.4 mm, ZN6 86 13.1 mm, NC MX-5 13.0 mm) and a 125–145 mm pedal-stroke guideline. Exedy and Ford Performance give only relative or torque-capacity claims.

### Cited Findings
- **[VENDOR] ORC Technical Catalog Vol. 15 (North America, 2026) pedal force:**
  - 250L STD **11–15 kgf (24.3–33.1 lbf)**; 250L HP **13–18 kgf (28.7–39.7 lbf)**.
  - 400L STD **12–15 kgf** (lbf column repeats 24.3–33.1); 400L HP **17–19 kgf (37.5–41.9 lbf)**.
  - Other ORC series fall between STD and HP.
  - "Typical reinforced clutches from other companies have the same pedal force as when using ORC high-pressure covers."
  - No stock-car baseline is given.
  - Source: [ORC catalog](https://ogura-clutch.com/ORC/ORCcatalog.pdf)
- **[VENDOR] ORC recommended release-cylinder stroke (mm, recommendation / upper limit):**

  | Chassis | Stroke (mm) |
  |---|---|
  | AE86 | 12.5 / 13.0 |
  | ZN6/ZC6 (86/BRZ gen 1) | 13.1 / 13.6 |
  | AP1 S2000 (pull type) | 10.4 / 11.1 |
  | DC5 (JDM K20 Integra/RSX) | 13.0 / 13.4 |
  | EG6/EK4/EK9/DC2 | 12.3 / 12.8 |
  | GE8 Fit | 14.0 / 14.5 |
  | NA/NB MX-5 | 14.3 / 14.8 |
  | NC MX-5 | 13.0 / 13.5 |
  | ND | not listed |
  | ZN8, FK8/FL5, AP2 | not listed |

  Source: [ORC catalog p. 30](https://ogura-clutch.com/ORC/ORCcatalog.pdf)
- **[VENDOR] ORC pedal guidance:**
  - Ideal free play 10–15 mm of pedal stroke.
  - Overall pedal stroke "differs from vehicle to vehicle, but it should be **125~145 mm**".
  - Too much free play moves the engagement/release position "toward the engine" (i.e., toward the floor).
  - Source: [ORC catalog p. 31](https://ogura-clutch.com/ORC/ORCcatalog.pdf)
- **[VENDOR] Exedy capacities (no pedal numbers):**
  - FK8 Type R Stage 1 Organic (08810): **344 lb-ft**, 240 mm sprung disc, "pedal efforts will be slightly higher" — [PASMAG](https://pasmag.com/performance/transmission-drivetrain/exedy-honda-civic-type-r-stage-kits-now-available)
  - Focus ST 2013–18 Stage 1 (07812): **368 lb-ft**, "pedal efforts may be slightly elevated" — [Edge Autosport](https://edgeautosport.com/exedy-stage-1-organic-clutch-kit-ford-focus-st-2013-2018-07812)
  - 2012+ Civic Si Stage 1 + flywheel (08806FW): **1,596 lb clamp load** (via search excerpt; 9th-gen K24 Si, not FE1) — [MA Performance listing](https://www.maperformance.com/products/exedy-stage-1-organic-clutch-hf02-lightweight-flywheel-multiple-fitments-08806fw)
- **[VENDOR] Ford Performance** M-7560-A302N (1986–2001 V8 Fox/SN95, not a target car): "up to 10% less pedal effort than stock", with ≈40% more capacity (via search excerpts). I found no Ford Performance clutch kit page for the S650, Focus ST or Fiesta ST that states pedal effort — [Steeda listing](https://www.steeda.com/ford-racing-mustang-clutch-kit-161-m-7560-a302n.html); [CJ Pony Parts](https://www.cjponyparts.com/ford-performance-clutch-kit-10-5-mustang-v8-1986-2001/p/CK230/)

### Inferences
- **[derived]** Exedy says Stage 1/2 add 10–35% effort over stock (round 1), and ORC says reinforced clutches sit at 13–19 kgf (127–186 N). Together these imply a stock baseline of roughly 10–15 kgf (≈95–145 N) for the sporty Japanese cars ORC covers. That matches the measured FL5 (111–117 N) and the DSM stock 102 N. Round 1's "light car" estimates of 70–90 N for the ND and GR86 may be low; 85–105 N is safer until measured.
- **[derived]** Release-cylinder stroke plus a 125–145 mm pedal implies a pedal-to-slave travel ratio of ≈10–13:1. Examples: AP1 ≈ 130/10.4 ≈ 12.5; NA/NB ≈ 130/14.3 ≈ 9. A larger ratio (S2000 AP1) means a stiffer-geared pedal for the same release load. The AP1's short 10.4 mm pull-type stroke is consistent with its reputation for a short, crisp clutch.

### Gaps
- Exedy Japan, Cusco, OS Giken and ATS tables were not checked (search quota ended). Japanese vendors sometimes list 純正比 (ratio-to-stock) pedal forces.
- ACT and Clutch Masters do not publish per-car stock pedal effort in what I could reach. South Bend pages were not reached this round.

---

## 4. Japanese, German and Russian magazine or enthusiast measurements

### Takeaway
None found in what I could search. No Japanese kgf readings, German "Pedalkraft" tests, ADAC data or Za Rulem test figures turned up for any target car before the search quota ran out.

### Cited Findings
- Japanese searches for クラッチ踏力 with the ND/FL5 found Mazda's journal and vendor pages, but no measured kgf for a named car. One UK MX-5 owner says his son's NC2 is "definitely heavier than my ND" — [MX5OC forum](https://forum.mx5oc.co.uk/t/too-heavy-clutch-pedal/146750) (via search excerpt)
- Russian searches found Za Rulem articles on clutch wear and Volga clutch tests (relative pedal-effort ratings only). A Russian technical journal cites a **147 N maximum clutch-pedal force limit** as a normative reference (via search excerpt, not opened, source standard unknown) — [Za Rulem 2006](https://www.zr.ru/archive/zr/2006/02/miagkii-koeffitsiient); [eco-vector journal](https://journals.eco-vector.com/2074-0530/article/download/69602/50578)
- German searches returned only LuK/Schaeffler background ("as a first approximation… proportional relation between actuation work and maximum pedal force") and forum threads without numbers — [Schaeffler, Kupplung und Ausrücksystem](https://www.schaeffler.com/remotemedien/media/_shared_media/08_media_library/01_publications/schaeffler_2/symposia_1/downloads_11/02_Kupplung_und_Ausruecksystem.pdf)
- Chinese searches (离合器踏板力 实测) found only subjective reviews, e.g., an Integra 6MT pedal described as lighter than the FK7 Civic's — [Sina Auto](https://auto.sina.cn/2026-07-09/detail-inihewtc8663940.d.html) (via search excerpt)

### Inferences
- The 147 N figure, if it is a regulatory or design ceiling, sits right at SAE's ">130 N = hard" line from round 1. It makes a sensible upper bound for a "heavy stock road car" sim profile (986, Mustang).

### Gaps
- Not searched (quota): Japanese magazine road tests (Motor Fan, CAR GRAPHIC, Option); みんカラ owner kgf measurements; auto motor und sport and Motor-Talk owner measurements; Autocar data pages.

---

## 5. Clutch delay valve and restrictor timings

### Takeaway
Nothing new beyond round 1's Integra/Civic (99 ms stock vs 62 ms deleted) and BMW G8x (162 vs 94 ms) figures. No timing was found for the S650, GR86, S2000 AP2, E36 or Focus/Fiesta ST.

### Cited Findings
- The only new related item: the DE5/FL5 owner notes a master cylinder with an internal return spring. He contrasts it with the S550, whose pedal does not fully return without the assist spring — [CivicXI p. 4, post #47](https://www.civicxi.com/forum/threads/clutch-helper-spring-delete.58711/page-4). This is about pedal return, not CDV timing.

### Inferences
- Keep round 1's τ ≈ 0.03–0.10 s engage-side lag for CDV cars.

### Gaps
- No CDV orifice or timing data for any target car beyond round 1. Not further searched because the quota ran out.

---

## 6. Updated summary table and what is still missing

### Takeaway
One target car now has a real measured curve: the FL5 Type R, via the DE5 Integra Type S proxy, with a flat-topped 109–117 N pedal over a 132 mm stroke. One target car now has an OEM-published curve shape: the ND MX-5, with its peak at about 60% of stroke, a 17% drop-off and a low first bite. Everything else still rests on round 1's estimates, now better bounded by ORC's absolute forces and a measured over-center spring effect of about ±20 N.

### Cited Findings
- All values below are cited in Sections 1–4. This section only aggregates them.

### Inferences

**Update to round 1's summary table** (only rows with something new; "R1" = round 1 value)

| Car | New number(s) | Source | Confidence |
|---|---|---|---|
| Civic Type R FL5 (via DE5 Integra Type S) | Stroke **132 mm**. Press-branch force 25 N @13 mm, 87 N @51 mm, **111 N plateau 76–114 mm**, **117 N @127 mm**; no drop-off (≈2%). Helper spring +15 N top / −20 N bottom, crossover ≈62 mm (48%). Spring-deleted: 137 N @127 mm. Replaces R1 "110–130 EST / ~140 mm EST" | [CivicXI load-cell, MEAS](https://www.civicxi.com/forum/threads/clutch-helper-spring-delete.58711/) | Medium (one owner, 3-run avg, proxy car, press branch only) |
| Civic Type R FK8 | No force data; Exedy St1 08810 344 lb-ft, 240 mm disc. Use FL5 curve as proxy [EST] | [PASMAG, VENDOR](https://pasmag.com/performance/transmission-drivetrain/exedy-honda-civic-type-r-stage-kits-now-available) | Low |
| Civic Si FE1 | No measurement; FE1/FL5 clutches differ (owner). Base FL2: perceived peak halfway then drop (OWNER). Keep R1 EST, but bound 95–115 N using the FL5 anchor and lower torque [EST] | [CivicXI p. 3–4](https://www.civicxi.com/forum/threads/clutch-helper-spring-delete.58711/page-4) | Low |
| Mazda MX-5 ND | OEM shape: peak ≈0.62 of stroke, valley 0.83× peak at ≈0.91, preload 0.13× peak. Release branch ≈0.6× press. **First bite ≈0.71 from top**, plotted torque band ≈0.71→0.39. Stroke ≈7% shorter than NC. No absolute N; raise R1 70–90 N to 85–105 N [EST] | [Mazda Tech. Review 2015 No. 20 Fig. 3, OEM, read from figure](https://www.mazda.com/content/dam/mazda/corporate/mazda-com/ja/pdf/innovation/monozukuri/technology/tech-review/2015/2015_no020.pdf) | High (shape), none (absolute) |
| Mazda MX-5 NC / NA-NB | NC: flatter, ≈8% drop-off, first bite ≈0.77 of stroke (OEM figure). Release-cylinder stroke NC 13.0 mm, NA/NB 14.3 mm | [Mazda 2015 No. 20](https://www.mazda.com/content/dam/mazda/corporate/mazda-com/ja/pdf/innovation/monozukuri/technology/tech-review/2015/2015_no020.pdf); [ORC, VENDOR](https://ogura-clutch.com/ORC/ORCcatalog.pdf) | Med (shape) / Med (stroke) |
| Toyota GR86 / BRZ (ZN8) | Over-center assist spring ≈150 lb/in stock (owner table, unverified) vs 65 lb/in aftermarket. Push-back at top then pivot. Gen-1 ZN6 release stroke 13.1 mm. Add a hump/over-center term like the Honda one [EST] | [GR-Zoo, OWNER](https://www.gr-zoo.com/threads/gr86-the-clutch-pedal-thread.2622/post-53698); [ORC](https://ogura-clutch.com/ORC/ORCcatalog.pdf) | Low |
| Mustang GT S650 | No force data. Spring 130 lb/in (R1, re-confirmed). Over-center term ±20–35 N, crossover ≈25% of travel [EST, by analogy to the S550 owner report and the Honda measurement] | [Steeda 555-7033, VENDOR](https://www.steeda.com/steeda-555-7033-ford-mustang-clutch-spring-assist) | Low |
| Mustang S550 (contrast) | Factory assist spring **185 lb/in** (VENDOR, now confirmed for S550). Crossover ≈¼ travel (OWNER). 2019–20 GT350 had the assist spring deleted at the factory (OWNER, unverified) | [Steeda 555-7022](https://steeda.com/steeda-555-7022-s550-clutch-spring); [CivicXI](https://www.civicxi.com/forum/threads/clutch-helper-spring-delete.58711/page-4) | Med (rate), Low (rest) |
| S2000 AP1 | Release-cylinder stroke **10.4 mm** (pull type), the shortest in ORC's list, implying a high pedal-to-slave ratio ≈12.5:1 [derived] | [ORC, VENDOR](https://ogura-clutch.com/ORC/ORCcatalog.pdf) | Med (stroke) |
| K20 (DC5 / RSX-S equivalent) | Release-cylinder stroke 13.0 mm | [ORC](https://ogura-clutch.com/ORC/ORCcatalog.pdf) | Med |
| Toyota AE86 | Release-cylinder stroke 12.5 mm | [ORC](https://ogura-clutch.com/ORC/ORCcatalog.pdf) | Med |
| Focus ST Mk3 | No force data; Exedy St1 07812 capacity 368 lb-ft | [Edge Autosport](https://edgeautosport.com/exedy-stage-1-organic-clutch-kit-ford-focus-st-2013-2018-07812) | Low |
| Calibration: generic | ORC street clutches 11–15 kgf (108–147 N), "reinforced" 13–19 kgf (127–186 N). ORC pedal stroke guideline 125–145 mm, free play 10–15 mm | [ORC](https://ogura-clutch.com/ORC/ORCcatalog.pdf) | Med (vendor) |
| Calibration: 1990 DSM (non-target) | Stock 23 lb (102 N) as installed; ACT 2600 29–45 lb on four cars (±20% car-to-car) | [RRE, MEAS](https://roadraceengineering.com/clutchpressure.htm) | Med-Low (method unstated) |
| Calibration: Honda 3 L 6MT (2002) | Release-bearing load 1.50 kN new → 1.92 kN at 0.75 mm wear (conventional); SAC 1.52–1.65 kN | [Honda R&D Tech. Review 14-2](https://global.honda/jp/technical-review/PDF/014-2/014-2_37.pdf) | High (OEM) |

**Model changes these imply for the round-1 parametric model [derived/EST]**
- Drop-off: the measured or OEM-shown cars have 2% (FL5), 8% (NC) and 17% (ND). Lower the default F_v from 0.65·F_pk to **0.85–0.95·F_pk**. Keep 0.6–0.7 only for cars known to have a strong regressive diaphragm (none confirmed here).
- Peak location: FL5 plateau starts ≈0.58, ND peak ≈0.62, NC ≈0.60. Move the default x_pk from 0.40 to **≈0.55–0.62**.
- Bite: on the ND the first torque appears ≈0.70 from the top, and torque builds over ≈0.30 of stroke. Use x_sep ≈ 0.70 and x_lock ≈ 0.40 for the ND-like "low, wide, progressive" profile.
- Hysteresis: the ND shows release force ≈0.6× press force. The real band is ≈30–40% of peak, far wider than the 15 N default.
- Over-center helper (Honda measured): +15 N at 0.2 of stroke, 0 at 0.48, −20 N at 0.85. Use this as the template for the Mustang, GR86 and Fiesta/Focus ST assist springs. Shift the crossover to ≈0.25 for the Mustang.

### Gaps
**Still not found, and why:**
- Absolute force numbers for any of the following. Searches found none; for some cars searching stopped when the quota ran out.
  - S650/S550 (only spring rates).
  - FE1 Si.
  - Focus ST, Fiesta ST.
  - 986 Boxster S.
  - EP3/DC5/FN2 K20 cars.
  - S2000.
  - ND/NC/NA (shape only).
  - GR86/BRZ.
  - E36/E30.
  - AE86.
- Toyota, Subaru and Nissan technical reviews, Honda FK8/FL5 technical papers and Porsche/LuK car-specific papers were not searched after the quota ran out.
- Japanese magazine or blog kgf measurements, German or ADAC measurements and Autocar data were not searched (quota).
- No CDV timings beyond round 1.
- No release-branch (up-stroke) measurement for any named car except the ND's unscaled OEM figure.
- The cheapest way to close the Mustang gap is still a luggage-scale or load-cell sweep on the user's own 2026 GT at 12.7 mm (0.5 in) steps, press and release, using the DE5 owner's method.
