# Clutch pedal feel: the physics of the force-vs-travel and torque-vs-travel curves in road cars

Evidence labels used throughout:
- **[measured]**: an instrumented measurement on real cars.
- **[spec]**: a published OEM or supplier specification or design target.
- **[vendor]**: a retailer or aftermarket marketing claim.
- **[anecdotal]**: a forum post or owner measurement.
- **[derived]**: my own arithmetic from cited numbers.
- **[estimate]**: my engineering judgement, not directly sourced.

Unit conversions: 1 N = 0.2248 lbf, 1 mm = 0.03937 in, 1 kgf = 9.81 N.

---

## 1. What does a typical passenger-car clutch pedal force-vs-travel curve look like, numerically?

### Takeaway
A modern hydraulic road-car clutch pedal travels about 120–160 mm (4.7–6.3 in), including 5–15 mm (0.2–0.6 in) of near-zero-force free play at the top. Force then rises to a peak somewhere in the first quarter to half of the stroke. OEMs target a peak of about 90–110 N (20–25 lbf). Past the peak the force falls ("drop-off") by roughly 15–50% toward the floor, then may firm up slightly before a hard floor stop. When drivers stamp to the floor in real driving, the forces they apply (≈125–180 N peaks) are well above the quasi-static pedal curve. The end-of-travel impact alone averages about 32% above the pre-disengagement maximum.

### Cited Findings
**Travel and free play**
- **[spec]** "Current passenger car sector pedal travels" are **120 … 160 mm** (4.7–6.3 in) — [LuK Symposium 2006, "Clutch and release system" (Zink et al.)](https://www.schaeffler.com/remotemedien/media/_shared_media/08_media_library/01_publications/schaeffler_2/symposia_1/downloads_11/02_Clutch_and_release_system.pdf)
- **[spec]** LuK's release-travel plot uses **0–150 mm pedal travel** against about **0–10 mm release-bearing travel** (ideal, cold, and warm curves) — [LuK, "Clutch and Operation as a System" (Zink & Shead)](https://www.schaeffler.com/remotemedien/media/_shared_media/08_media_library/01_publications/schaeffler_2/symposia_1/downloads_11/3_Clutch_System.pdf)
- **[spec]** Toyota (2007 FJ Cruiser, Land Cruiser):
  - pedal free play **5.0–15.0 mm** (0.197–0.591 in)
  - push-rod play at pedal top **1.0–5.0 mm** (0.039–0.197 in)
  - pedal height from asphalt sheet 183.5–193.5 mm (FJ) and 197.5–207.5 mm (LC, LHD)
  - Sources: [Toyota FJ Cruiser RM](https://www.purefjcruiser.com/docs/2007%20Toyota%20FJ%20Cruiser%20Repair%20Manual/Clutch/Clutch%20Pedal/01800210.pdf); [Toyota Land Cruiser RM](https://lc100e.github.io/pdf/rm/rm616e/m_cl_0002.pdf)
- **[spec, from an OCR'd snippet; unverified]** Honda EP3 Civic:
  - pedal free play ~**10–16 mm** (0.39–0.63 in)
  - pedal height **193 mm** (7.60 in)
  - pedal stroke ~**130–140 mm** (5.1–5.5 in)
  - disengagement height **115 mm** (4.53 in)
  - Source: [ManualsLib, Honda EP3 manual p. 429 (search snippet)](https://www.manualslib.com/manual/804994/Honda-Ep3.html?page=429)

**Peak force and drop-off**
- **[spec]** LuK, from a "high number of measured vehicles": the **target range for maximum pedal load is 90 N to 110 N** (20–25 lbf). An SAC (self-adjusting clutch) plus a pedal over-center spring covers engines up to about **300 Nm** "without compromise". Achievable peak load rises with engine torque, and the spread between cars comes from different operating travels and release-system ratios — [LuK 2006](https://www.schaeffler.com/remotemedien/media/_shared_media/08_media_library/01_publications/schaeffler_2/symposia_1/downloads_11/02_Clutch_and_release_system.pdf)
- **[spec]** Total pedal work to disengage is **6–12 J** depending on application (mean, without friction). A 300 Nm application needs **8 J**. Work is roughly proportional to maximum pedal load — [LuK 2006](https://www.schaeffler.com/remotemedien/media/_shared_media/08_media_library/01_publications/schaeffler_2/symposia_1/downloads_11/02_Clutch_and_release_system.pdf)
- **[measured, LuK prototype]** A heavy (high-torque) pedal had an original **maximum pedal load of 200 N (45 lbf) and a drop-off of 100 N (22 lbf)**. A variable-ratio pedal cut this to **160 N peak / 40 N drop-off**. In a second example, electro-hydraulic clutch servo assistance took a **250 N (56 lbf)** pedal down to **120 N (27 lbf) with a 20 N (4.5 lbf) drop-off** — [LuK 2006](https://www.schaeffler.com/remotemedien/media/_shared_media/08_media_library/01_publications/schaeffler_2/symposia_1/downloads_11/02_Clutch_and_release_system.pdf)
- **[spec, SAE abstract]** FCA engineers (SAE 2014-36-0139): "a comfortable clutch pedal should have a load between **10 kgf and 13 kgf**" (98–127 N; 22–29 lbf, citing Shaver). The suggested comfortable curve "starts with a progressive increase load until approximately **¼ of the stroke**, and after a decreasing load until the pedal reaches its stroke limits" — [SAE 2014-36-0139, "Development of Auxiliary Spring for Clutch Pedals"](https://saemobilus.sae.org/content/2014-36-0139)
- **[simulation validated against a test, search snippet only]** Yan et al. (2024) report a simulated peak pedal force of about **84.4 N** (19 lbf), with "maximum pedal stroke about 50 mm" at the peak point (wording garbled). Force is nearly flat afterwards and rises sharply near **130 mm** at the travel limit. I could not open the full text (Springer blocked the fetch) — [Yan et al., Chin. J. Mech. Eng. 2024, 37:124](https://link.springer.com/content/pdf/10.1186/s10033-024-01115-4.pdf)

**Measured forces on real cars**
- **[measured]** Giacomin & Bretin (Sheffield), 1982 Ford Fiesta 1.1 vs 1987 Volvo 340, 13 subjects:
  - Static force-angle curves top out at about **80–90 N** (Fiesta) and lower for the Volvo (read from the figure axes; the paper gives no exact values).
  - Fiesta force at the pre-disengagement maximum was **>25% higher** than the Volvo's statically and **21% higher** dynamically.
  - The dry-friction "break-away" force rise reached **up to 10 N** (2.2 lbf) on the Fiesta and was almost absent on the Volvo.
  - Dynamic **end-of-travel impact: mean 124 N, SD 38 N, maximum 200 N** (28 ± 8.5 lbf, max 45 lbf). On average the impact was **32% above the maximum force before disengagement**.
  - Sampling at 1000 Hz was needed to capture the impact peak.
  - Source: [Giacomin & Bretin 1997, "Measurement of the Comfort of Automobile Clutch Pedal Actuation"](https://hcdstudios.com/wp-content/uploads/2019/08/gb1997mot.pdf)
- **[measured]** Same paper: their six-point parametric model of a disengagement stroke is:
  1. dry-friction break force
  2. minimum after motion starts
  3. maximum before disengagement
  4. minimum after disengagement
  5. start of end-of-travel impact
  6. impact peak

  Static and dynamic curves were "pretty much the same except for the initial rise due to friction and the end-of-travel impact" — [Giacomin & Bretin 1997](https://hcdstudios.com/wp-content/uploads/2019/08/gb1997mot.pdf)
- **[measured]** Olmeda et al., Hyundai i30, 22 drivers. Maximum clutch force during real driving, by driving experience:
  - mean 130 N (0–5 yr)
  - 177 N (6–10 yr)
  - 136 N (11–20 yr)
  - 141 N (>20 yr)
  - individual range 77–246 N, with a 166 N spread between drivers
  - The authors also report an "acute hysteresis" between the force going down and the force coming up (no numbers given).
  - Source: [Olmeda et al., Sensors 2018, 18(9):2797](https://www.mdpi.com/1424-8220/18/9/2797/htm)
- **[measured, as cited by Olmeda]** Literature values: Pannetier & Wang (2014) **147–209 N**; Li et al. (2012) **≈150 N**; Giacomin & Bretin (1997) **124 ± 38 N** — [Olmeda et al. 2018](https://www.mdpi.com/1424-8220/18/9/2797/htm)

**Temperature**
- **[measured, LuK]** At maximum release force, pedal travel lost to elasticity rises from **30% of total pedal travel (cold) to 55% (warm)**. The increased elasticity "leads to a significant shift in the clutch separation point towards the end of pedal travel" — [LuK, Clutch and Operation as a System](https://www.schaeffler.com/remotemedien/media/_shared_media/08_media_library/01_publications/schaeffler_2/symposia_1/downloads_11/3_Clutch_System.pdf)

### Inferences
- **[derived]** "Peak pedal force" means different things in different sources. The quasi-static design value (LuK 90–110 N) is what the mechanism needs. Driver-applied maxima (125–180 N) include overshoot and the floor impact. A sim pedal's spring curve should target the quasi-static values. The floor should be a stiff stop that can take ~150–250 N impacts.
- **[derived]** A plausible modern hydraulic car, using LuK's 8 J for 300 Nm over ~140 mm: average force ≈ 8 J / 0.14 m ≈ **57 N** (13 lbf). That fits a ~100 N peak with a substantial drop-off and a low free-play section.
- **[estimate]** Peak location: the FCA "¼ stroke" guidance, plus the Yan et al. snippet (~50 mm of a ~130 mm stroke ≈ 0.38), puts the force peak at **25–45% of travel from the top**.

### Gaps
- No OEM publishes full force-travel curves for named modern cars. The closest are LuK's anonymised curves and the 1980s Fiesta/Volvo data. I found no reliable measured curve for a specific 2000s–2020s model (e.g., Civic, GR86, M2, Mustang).
- The Yan et al. 2024 numbers come from a search snippet. I could not verify the full text.
- I found no quantitative data on the up-stroke vs down-stroke hysteresis band for a modern hydraulic pedal. Olmeda calls it "acute" without numbers, and Giacomin gives only the ~10 N break-away friction.

---

## 2. Why does force drop near the floor? Diaphragm (Belleville) spring, cushion spring, and the pedal over-center/assist spring

### Takeaway
Two mechanisms work together.

1. **The clutch side.** The diaphragm spring is a coned (Belleville) disc deliberately designed with a regressive load-deflection curve. Its force falls as it is deflected past its operating point. While the disc is still clamped, the release load equals the diaphragm force minus the cushion-spring force, so it rises as the cushion unloads. Once the pressure plate lifts off, the release load follows the falling diaphragm curve: that is the drop-off. Near the floor it may rise again as the spring passes its minimum and clearance is created.
2. **The pedal box.** An over-center (toggle) spring pushes the pedal up before its crossover point and helps push it down after. Its effect is symmetric about the crossover, and it can shave tens of newtons off the peak.

Both effects are tuned so the pedal is lightest where the driver is not modulating torque.

### Cited Findings
**Diaphragm spring and cushion spring (clutch side)**
- **[spec, LuK]** In a conventional clutch, two loads act on the pressure plate: the diaphragm spring pushes it toward the engine, and the cushion (marcel) segments push it back. Equilibrium with no pedal force is the intersection of the two curves (fully engaged). The release load needed is "the difference between the two characteristic curves". Diaphragm-spring fingers act as levers that reduce load and increase travel — [LuK, "The self-adjusting clutch – SAC" (Reik)](https://www.schaeffler.com/remotemedien/media/_shared_media/08_media_library/01_publications/schaeffler_2/symposia_1/downloads_11/2_Self_Adjusting_Clutch.pdf)
- **[spec, LuK]** "Depending on the relation between thickness and formed height in free position [h₀/s], the diaphragm spring can deliver various characteristic curves… In extreme cases a snap spring can be designed that will snap over center." Diaphragm springs "produce regressive curves over certain ranges" — [LuK SAC paper](https://www.schaeffler.com/remotemedien/media/_shared_media/08_media_library/01_publications/schaeffler_2/symposia_1/downloads_11/2_Self_Adjusting_Clutch.pdf)
- **[spec, LuK]** After the cushion load reaches zero, extra release travel is needed for clearance. Here "the diaphragm spring curve… rises steeply, while the cushion deflection has reached zero… force is required to provide clearance" — [LuK SAC paper](https://www.schaeffler.com/remotemedien/media/_shared_media/08_media_library/01_publications/schaeffler_2/symposia_1/downloads_11/2_Self_Adjusting_Clutch.pdf)
- **[spec, LuK]** Low-release-load clutches have "in principle a strong 'drop-off' in the release load characteristic because of the approximation of the diaphragm spring to the cushion spring curve" — [LuK 2006](https://www.schaeffler.com/remotemedien/media/_shared_media/08_media_library/01_publications/schaeffler_2/symposia_1/downloads_11/02_Clutch_and_release_system.pdf)
- **[spec, LuK]** Example clutch characteristic (LuK clutch course, Figs. 24–26):
  - Release travel 0–9 mm; clamp loads up to ~6–8 kN.
  - "**8 mm release travel corresponds to 2 mm lift**", i.e., a **4:1 finger lever ratio**, which also applies to the ratio of clamp load to release load.
  - Without cushion deflection, clamp load "falls linearly and relatively sharply" during disengagement.
  - With cushion deflection, the release travel over which clamp load diminishes "is around twice as great", and "the pronounced peak in the required release load is reduced".
  - The release load "initially rises until the point of operation is reached, and then slowly drops again".
  - Source: [LuK clutch course (Schaeffler)](https://images.carid.com/luk/items/pdf/luk-tecbr-clutchdisc-luk-tecbr-kupplungskurs-lowres-6844-users-manual.pdf)
- **[spec, LuK]** Release loads: LuK's SAC comparison figure shows release loads within a 0–2 kN band over 0–8 mm release travel (SAC lower than conventional). Its SAC I/II comparison plots force up to 2000 N over 1–7 mm actuation travel. A travel-loss example uses a **2000 N** (450 lbf) release load. Sources: [LuK SAC paper](https://www.schaeffler.com/remotemedien/media/_shared_media/08_media_library/01_publications/schaeffler_2/symposia_1/downloads_11/2_Self_Adjusting_Clutch.pdf); [LuK clutch course](https://images.carid.com/luk/items/pdf/luk-tecbr-clutchdisc-luk-tecbr-kupplungskurs-lowres-6844-users-manual.pdf); [LuK 2006](https://www.schaeffler.com/remotemedien/media/_shared_media/08_media_library/01_publications/schaeffler_2/symposia_1/downloads_11/02_Clutch_and_release_system.pdf)
- **[spec, LuK]** Energy accounting at 300 Nm:
  - Cushion-spring work ≈ **1.0 J**, taken as the 100% reference.
  - A conventional clutch needs about **800%** of this at the pressure plate when new, rising to about **1000%** when worn.
  - An SAC needs about **640%**. Finger compliance raises it to about **720%**, and release-system stiffness losses to **~800% (8.0 J)**.
  - Stiffness losses are about **20%** of total operating work.
  - Source: [LuK 2006](https://www.schaeffler.com/remotemedien/media/_shared_media/08_media_library/01_publications/schaeffler_2/symposia_1/downloads_11/02_Clutch_and_release_system.pdf)

**Almen–László (Belleville) spring equation**
- **[formula]** Almen & László, "The Uniform-Section Disk Spring", *ASME Trans.* 58 (1936) 305–314, is the basis of disc-spring load-deflection theory — [Mastricola et al., OSU 2017 (review)](https://mae.osu.edu/media/document/2021-03-02/mmt_coned_springs_mastricola_2017.pdf)
- **[formula]** The DIN 2092 form, for constant-thickness springs (K₄ = 1):

  **F(s) = [4E/(1−μ²)] · [t⁴/(K₁·Dₑ²)] · (s/t) · [ (h₀/t − s/t)·(h₀/t − s/(2t)) + 1 ]**

  - h₀ is the free cone height (height minus thickness).
  - t is thickness, s is deflection, and Dₑ is the outer diameter.
  - δ = Dₑ/Dᵢ, and K₁ is a geometry factor in δ.
  - The page itself notes that its rendering is garbled; verify against DIN 2092 / EN 16984.
  - Source: [Wikipedia, Belleville washer](https://en.wikipedia.org/wiki/Belleville_washer)
- **[formula, partly sourced]** K₁ is a function of δ and ln δ. Roymech gives it, but in garbled form. The commonly used DIN 2092 expression is K₁ = (1/π)·((δ−1)/δ)² / [ (δ+1)/(δ−1) − 2/ln δ ]. I am stating this from the standard as I know it; the fetched sources did not render it cleanly — [Roymech disc springs](https://www.roymech.co.uk/Useful_Tables/Springs/Springs_disc.html)
- **[spec]** The DIN formula's validity range for ordinary steel disc springs is about Dₑ/t 16–40, **h₀/t 0.4–1.3**, and Dₑ/Dᵢ 1.75–2.5. It over-predicts force for very thin discs (Dₑ/t > 50). DIN 2092 is now **DIN EN 16984** — [disc-spring handbook excerpt (search snippet)](https://www.scribd.com/doc/36792483/Handbook)

**Pedal-box over-center (helper) spring**
- **[spec, LuK]** Over-center springs are "already charged and pre-stressed before the system is actuated". This "not only redistributes the operating work… but also reduces it". They "always have a **symmetrical characteristic curve with respect to the cross-over point**". "Before the cross over point, the over-center spring generates a positive load to return the pedal and after the cross over point a negative load to reduce the pedal load." Two-stage over-center curves are a further development — [LuK 2006](https://www.schaeffler.com/remotemedien/media/_shared_media/08_media_library/01_publications/schaeffler_2/symposia_1/downloads_11/02_Clutch_and_release_system.pdf)
- **[measured, LuK functional sample]** A leaf-spring/roller/coulisse energy accumulator cut maximum pedal load by **65 N** (14.6 lbf) "whilst achieving the desired return load of **15 N**" (3.4 lbf). An in-clutch servo spring offers up to **20 N** of reduction — [LuK 2006](https://www.schaeffler.com/remotemedien/media/_shared_media/08_media_library/01_publications/schaeffler_2/symposia_1/downloads_11/02_Clutch_and_release_system.pdf)
- **[patent]** Over-center assistance "will preferably not exceed **30%** of the total force required to release the clutch" — [Clayton Dewandre, US 4,821,518](https://www.freepatentsonline.com/4821518.html)
- **[patent]** If the assist is too strong at the bottom, the clutch's restoring force "may no longer be sufficient" to return the pedal. Assist springs are confined to designs that keep a positive return force — [patent results summarised via search, DE10258939A1 / DE19950657A1 family](https://patents.google.com/patent/DE10258939A1/en)
- **[patent]** A non-linear helper spring aims "mainly to lower the initial high force and soften the drop after the maximum" — [DE19919339A1](https://patents.google.com/patent/DE19919339A1/en)
- **[patent]** A past-dead-center spring acting only in the first segment of travel reduces pedal force. A rubber cushion offsets the initial force rise it causes — [US 5,215,176](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/5215176)
- **[patent]** Ford's clutch-by-wire force-simulation pedal: an over-center spring plus a linear return spring gives a curve that rises from neutral, peaks, then falls. Friction in the return spring produces hysteresis, with lower force on the return stroke. The whole travel corresponds to about **35° of pedal rotation** — [US 2017/0351291 A1](https://patents.google.com/patent/US20170351291)
- **[patent]** A multi-spring over-center design is described as "effective in reducing operator fatigue in stop-and-go traffic" — [US 2007/0193400 A1](https://patents.google.com/patent/US20070193400)

### Inferences
- **[derived from the formula]** Write the bracketed term as f(s) = s·[(h−s)(h−s/2)+1], with s and h in units of t.
  - df/ds = 0 has real roots only when **h₀/t > √2 ≈ 1.414**.
  - Below √2 the spring is monotonic but softening.
  - At √2 it has a zero-slope (constant-force) inflection.
  - Above √2 it has a genuine **negative-rate (falling-force) region**.
  - Above **h₀/t ≈ 2√2 ≈ 2.83** the force reaches zero or goes negative, i.e., it snaps through (bistable).
  - Clutch diaphragm springs deliberately sit above the ordinary washer range (0.4–1.3) to get the falling-force region LuK describes. I did not find a published typical h₀/t for clutch diaphragms. **[estimate]** 1.5–2.2.
- **[derived]** The shape of the whole pedal curve, from the top:
  1. Free play (return spring and seal friction only).
  2. A rising branch. Release load at the bearing ≈ (F_diaphragm − F_cushion)/i_finger, and it grows as the cushion unloads. Elasticity in the fingers, fork, hose and slave cylinder adds pedal travel here.
  3. A peak near pressure-plate lift-off.
  4. The drop-off, where the release load follows the regressive diaphragm curve.
  5. An optional slight rise near the floor (clearance region, diaphragm past its minimum).
  6. A rigid stop.

  The over-center spring adds a symmetric "+ before crossover / − after crossover" term, which moves the felt peak earlier and deepens the drop.
- **[derived]** Order of magnitude: a 2000 N release load with a ~20:1 overall force ratio gives ≈100 N at the pedal. An over-center spring worth 20–65 N moves the peak by that much.

### Gaps
- I found no published numeric over-center spring force or torque curve for a specific production pedal box. LuK's Fig. 22 (one- vs two-stage over-center spring) is not legible in the text extraction.
- No source gave typical h₀/t, finger count, or thickness values for production clutch diaphragm springs.

---

## 3. Where does the clutch bite, how wide is the engagement band, how does the cushion spring shape it, and how do wear and SAC move it?

### Takeaway
On the pressing stroke, torque capacity falls from full to zero across the rising-force part of the stroke, and the force peak sits near pressure-plate lift-off. On the release stroke, torque therefore returns as the foot comes back up through the force-peak region. It reaches full clamp shortly after the force falls back toward the return-spring level near the top.

Honda and Toyota specs place full disengagement at roughly **45–65% of stroke from the top**. Toyota requires at least **25 mm (1 in) of reserve** below the release point. The modulation band is plausibly **25–45% of total travel** (~35–60 mm). The cushion spring is what makes the band wide and progressive: without it, LuK says the band halves and the clamp rises "steeply and suddenly".

Wear raises the bite point on clutches that are not self-adjusting. The LuK SAC keeps both the release load and the operating point essentially constant over the clutch's life. Hydraulic warm-up can push the separation point substantially toward the floor.

### Cited Findings
**Release-point specs**
- **[spec]** Toyota "clutch release point" check: "measure the stroke distance from the point that the gear noise stops (release point) up to the full stroke end position". Standard: **25 mm (0.98 in) or more** (FJ Cruiser, Land Cruiser; the same figure appears for Corolla and MR2 in search snippets). Sources: [Toyota FJ Cruiser RM](https://www.purefjcruiser.com/docs/2007%20Toyota%20FJ%20Cruiser%20Repair%20Manual/Clutch/Clutch%20Pedal/01800210.pdf); [Toyota LC RM](https://lc100e.github.io/pdf/rm/rm616e/m_cl_0002.pdf)
- **[spec, snippet]** Honda EP3 Civic: pedal height 193 mm, disengagement height **115 mm**, stroke ~130–140 mm — [ManualsLib Honda EP3 (search snippet)](https://www.manualslib.com/manual/804994/Honda-Ep3.html?page=429)

**Torque vs release travel and pedal travel**
- **[measured, LuK]** Three clutches with the same maximum torque (**600 Nm**) are modulated over **0–6 mm of release travel**. The **≤150 Nm** range "is decisive for driveaway". The steepness of each clutch in that range differs. Once installed, release-system ratio and elasticity can make very different clutches feel identical at the pedal (LuK Figs. 10–12; pedal-travel axis 0–100 mm) — [LuK, Clutch and Operation as a System](https://www.schaeffler.com/remotemedien/media/_shared_media/08_media_library/01_publications/schaeffler_2/symposia_1/downloads_11/3_Clutch_System.pdf)
- **[measured, LuK]** Across 20 vehicles, a good subjective drive-away rating (>6) needs a "limit engagement speed" of at least **25 mm/s** of pedal. The measured spread runs from **5 mm/s (rating 1) to 60 mm/s (rating 10)** — [LuK, Clutch and Operation as a System](https://www.schaeffler.com/remotemedien/media/_shared_media/08_media_library/01_publications/schaeffler_2/symposia_1/downloads_11/3_Clutch_System.pdf)
- **[spec, LuK]** A flatter pedal-load curve also gives "a likewise flatter clutch torque characteristic curve between the **engagement point and approximately 100 Nm**", which improves modulation in traffic — [LuK 2006](https://www.schaeffler.com/remotemedien/media/_shared_media/08_media_library/01_publications/schaeffler_2/symposia_1/downloads_11/02_Clutch_and_release_system.pdf)

**Cushion spring and torque capacity**
- **[spec, LuK]** Cushion work is "required so that the driver can modulate the torque… the clutch disc must not be infinitely stiff, otherwise only a digital torque transfer would be possible" — [LuK 2006](https://www.schaeffler.com/remotemedien/media/_shared_media/08_media_library/01_publications/schaeffler_2/symposia_1/downloads_11/02_Clutch_and_release_system.pdf)
- **[spec, LuK]** "As long as the pressure plate is still making contact with the clutch disc, the **clamp load and cushion spring load are balanced**." With cushion deflection, the clamp load "slowly increases along a curve, as the cushion springs must first be compressed". Without it, clamp load "increases just as steeply and suddenly during clutch engagement" — [LuK clutch course](https://images.carid.com/luk/items/pdf/luk-tecbr-clutchdisc-luk-tecbr-kupplungskurs-lowres-6844-users-manual.pdf)
- **[measured, LuK]** Cushion travel is about **0–1.0 mm** with loads up to ~**6000 N**. The cushion curve changes after ~10,000 km of run-in, as segments embed in the facing. Triple-wave or "feathered" segments, or facings bonded to steel carriers, stabilise it — [LuK SAC paper, Fig. 15–16](https://www.schaeffler.com/remotemedien/media/_shared_media/08_media_library/01_publications/schaeffler_2/symposia_1/downloads_11/2_Self_Adjusting_Clutch.pdf)
- **[spec, LuK]** Torque capacity is **M = r_m · n · μ · F_a**, with r_m = (d_i + d_a)/4. Example: d_i 134 mm, d_a 190 mm, F_a **3500 N**, μ 0.27, n = 2 gives **153 Nm**. μ is **0.27–0.32 for organic** and **0.36–0.40 for inorganic** linings. Capacity always exceeds maximum engine torque by a safety factor — [LuK clutch course](https://images.carid.com/luk/items/pdf/luk-tecbr-clutchdisc-luk-tecbr-kupplungskurs-lowres-6844-users-manual.pdf)
- **[academic]** Cushion-spring compression and load, together with dry friction, are the main determinants of torque transmissibility. Cushion temperature changes its load-deflection curve and therefore the torque transmissibility. Sources: [Vasca et al., "Torque Transmissibility Assessment for Automotive Dry-Clutch Engagement"](https://www.researchgate.net/publication/224135585_Torque_Transmissibility_Assessment_for_Automotive_Dry-Clutch_Engagement); [cushion temperature effect](https://www.researchgate.net/publication/258177751_Modelling_the_cushion_spring_characteristic_to_enhance_the_automated_dry-clutch_performance_The_temperature_effect)

**Wear, the SAC, and temperature**
- **[spec, LuK]** Conventional clutch over its life:
  - Disc thickness falls **1.5–2.0 mm**.
  - Clamp load first rises to the diaphragm peak, then drops back to about the new level at the wear limit.
  - The clutch "is designed to begin to slip before the wear limit".
  - Release load rises with wear.
  - Source: [LuK clutch course](https://images.carid.com/luk/items/pdf/luk-tecbr-clutchdisc-luk-tecbr-kupplungskurs-lowres-6844-users-manual.pdf)
- **[spec, LuK]** How the SAC works and what it buys:
  - A sensor diaphragm spring with a near-constant force band, set slightly above the target release load, plus a ramp ring.
  - When wear raises the release load above the sensor load, the pivot moves and the ramp ring fills the gap. This returns the curve intersection, and hence the operating point and release load, "to its original location".
  - Result: a release characteristic that "virtually never changes over its service life".
  - Adjustment reserve is **3–4 mm** for small clutches and up to **10 mm** for large ones.
  - **Overstroking** by >30% of permissible release travel (e.g., rapid pedal pumping in some hydraulic systems) can cause false adjustment and slip.
  - Sources: [LuK SAC paper](https://www.schaeffler.com/remotemedien/media/_shared_media/08_media_library/01_publications/schaeffler_2/symposia_1/downloads_11/2_Self_Adjusting_Clutch.pdf); [LuK clutch course](https://images.carid.com/luk/items/pdf/luk-tecbr-clutchdisc-luk-tecbr-kupplungskurs-lowres-6844-users-manual.pdf)
- **[spec, LuK]** SAC II cuts actuation force by **up to 15%** at the same torque. SAC III reduces the max–min force difference, i.e., a flatter pedal, for premium applications — [LuK clutch course](https://images.carid.com/luk/items/pdf/luk-tecbr-clutchdisc-luk-tecbr-kupplungskurs-lowres-6844-users-manual.pdf)
- **[anecdotal]** "As the clutch disc wears thinner the pressure plate has to move further to clamp it and the clutch engages closer to the top of the pedal travel." Air, worn master or slave cylinders, and worn release parts give the same high-bite symptom. Sources: [FIAT Forum](https://www.fiatforum.com/threads/clutch-high-bite-point-new-clutch.521663/latest); [Ford-Trucks forum](https://www.ford-trucks.com/forums/1023608-does-clutch-pedal-engagement-get-closer-to-floor-as-clutch-wears.html)
- **[patent]** The bite point "depends on the temperature and the wear of the clutch" — [US 9,562,576 (search snippet)](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/9562576)
- **[measured, LuK]** Warm vs cold: elastic travel loss at maximum release force goes from **30% to 55% of pedal travel**, which moves the separation point toward the floor — [LuK, Clutch and Operation as a System](https://www.schaeffler.com/remotemedien/media/_shared_media/08_media_library/01_publications/schaeffler_2/symposia_1/downloads_11/3_Clutch_System.pdf)

### Inferences
- **[derived]** Key coupling. While the plate is in contact, clamp = cushion load, and release load × finger ratio = diaphragm − cushion (LuK). So:

  **clamp ≈ F_diaphragm − i_finger · F_release**

  Because the diaphragm force is nearly flat over the ~1 mm cushion region, **torque fraction ≈ 1 − F_release/F_release,at lift-off** on the rising-force branch. In words: torque falls to zero as the clutch-side pedal force climbs to its peak. The bite point on release sits just "above" (toward the top of) the force-peak region. This is why sim makers place the bite at or just before the force peak (see §8).
- **[derived]** Honda EP3 example: 193 − 115 = 78 mm of a ~135 mm stroke puts separation at **x ≈ 0.58** of travel from the top, with free play ending at x ≈ 0.1.

  Toyota's ≥25 mm reserve on a ~140 mm stroke means separation must occur at **x ≤ 0.82**.

  LuK's Fig. 10: modulation over ~6 mm of ~9–10 mm release travel. Mapped through a ~15:1 pedal/bearing travel ratio plus 30–55% elastic losses, that implies an engagement band of roughly **0.25–0.45 of pedal travel**. **[estimate]**
- **[derived]** The torque a driver feels as "bite" (the car begins to creep) is not where T = 0. With a capacity of ~1.2–1.5× engine peak torque and LuK's drive-away-relevant range of ≤150 of 600 Nm (≤25% of capacity), creep starts at roughly **T ≈ 0.05–0.15** of capacity.
- **[estimate]** Shape. Release travel maps to cushion compression, whose load rises progressively, so torque vs pedal starts gently at first contact and steepens. Elastic losses (larger at high force) then flatten the final approach to full clamp. A power law T ∝ uⁿ with n ≈ 1.5–2.5 fits this qualitative description. A no-cushion puck or race disc is closer to n ≈ 1 over a band about half as wide.

### Gaps
- I found no published measured torque-vs-pedal-travel curve for a named production car with numeric axes. LuK's Fig. 12 axis values (0–100 mm pedal, 0–100 Nm) are partly unreadable in the extraction.
- The Honda EP3 numbers are from an OCR snippet and should be re-checked in the full manual.
- No quantitative source gives how far the bite point moves per mm of facing wear on a hydraulic non-SAC clutch.

---

## 4. Clutch delay valves (CDV), clutch dampers and restrictors

### Takeaway
A CDV is a one-way hydraulic restrictor. Fluid returns from the slave cylinder slowly, so engagement is slowed while disengagement stays fast. Its purpose is to stop a dumped clutch from shock-loading the driveline. The only owner measurement I found (2025 Acura Integra Type S, high-speed video) is a sudden pedal release taking **99 ms** for the fork to finish its travel stock vs **62 ms** with the CDV deleted. A separate master-cylinder damper adds about 31 ms of initial lag. Claims of 0.2–0.5 s delay are unsourced.

Because the valve limits flow rate, it mainly affects fast releases. A slow, modulated release below the valve's flow limit is barely affected **[inference]**.

Known users:
- BMW, from 1997: E39, E46, E9x, F87 M2, G87 M2, G29 Z4.
- Honda/Acura: 9th- and 10th-gen Civic, Civic Type R, Integra Type S, 2014 Accord.
- Subaru: WRX 2006–2026, STI 2006–2021, Impreza 2008–2010, Legacy/Outback 2005–2009.
- Ford Mustang S550/S650: a "peak torque limiter" elbow, per forums.

### Cited Findings
- **[encyclopedic]** CDVs "operate as one-way restrictor valves that limit the volume of fluid that can move through the lines in a given time". They protect the transmission, differential, half-shafts, axles and CV joints from too-fast engagement. BMW: E39, E46 "and others, from 1997", as a separate fitting that is easily removed. Honda: some 9th-gen Civics, integral to the slave cylinder. The article carries a citation-needed tag — [Wikipedia, Clutch delay valve](https://en.wikipedia.org/wiki/Clutch_delay_valve)
- **[anecdotal measurement]** 2025 Integra Type S (DE5), ~1000 fps video, cold engine at ~75 °F, sudden pedal release:
  - Clutch fork completes travel in **99 ms stock vs 62 ms with the CDV deleted**.
  - The deleted car begins full-speed travel at **32 ms vs 63 ms** stock. The poster attributes this to a clutch-master-cylinder damper acting in both directions.
  - The poster sums this to ~**99 ms** of total delay per shift.
  - The deleted car is "58% engaged" by the time the stock car starts moving at full speed.
  - The poster calls the attributions hypotheses from a single test.
  - Source: [CivicXI forum, CDV delete analysis](https://www.civicxi.com/forum/threads/clutch-delay-valve-delete-analysis-and-how-to.62611/)
- **[unverified]** "Delay typically ranges from 0.2 to 0.5 seconds". I found no primary source, and it conflicts with the ms-scale measurement above — [Grokipedia, Clutch delay valve](https://grokipedia.com/page/clutch_delay_valve)
- **[vendor]** Subaru fits the CDV "to prevent excessive drivetrain shock from someone who side-steps the clutch". Deleting it "makes the clutch release feel more natural". Fitment: 2006–2024 WRX, 2006–2021 STI, 2008–2010 Impreza, 2005–2009 Legacy/Outback — [Perrin FAQ](https://perrin.com/blogs/news/faq-clutch-delay-valve-delete). Overtake lists 2006–2026 WRX, with the valve inside the slave cylinder — [Subispeed listing](https://www.subispeed.com/products/overtake-clutch-delay-valve-delete-2006-2026-subaru-wrx-2006-2021-sti)
- **[vendor]** BMW E90/E92 genuine CDV is "designed to reduce the clutch engagement speed" — [Turner Motorsport](https://www.turnermotorsport.com/BMW-E90-Parts/c-1048-bmw-clutch-delay-valve/m-151-genuine-bmw?Nrpp=12). Delete threads exist for the F87 M2, G87 M2 and G29 Z4: [F87](https://f87.bimmerpost.com/forums/showthread/1625114/clutch-delay-valve-removal-diy), [G87](https://g87.bimmerpost.com/forums/showthread/2057366/clutch-delay-valve-cdv-delete?p=30603332), [G29](https://g29.bimmerpost.com/forums/showthread.php?t=2137928)
- **[anecdotal]** Honda 2014 Accord EX 6-speed: the restrictor makes the disc take "a fraction of a second longer" to engage — [DriveAccord](https://www.driveaccord.net/threads/2014-ex-6spd-clutch-delay-valve-device-removed.139418/). Removal guides exist for the 10th-gen Civic 1.5T and the Civic Type R: [PRL Motorsports](https://prlmotorsports.com/blogs/news/10th-gen-civic-1-5t-clutch-delay-valve-removal); [CivicX CTR thread](https://www.civicx.com/forum/threads/ctr-clutch-delay-valve-removal.22065/latest)
- **[anecdotal]** Ford Mustang: owners say Ford calls the part a "**Peak Torque Limiter**", an elbow between the clutch line and the transmission. An S550 TSB reportedly names it, and the S650 is believed to have it. One owner blames it for a 2024 GT pedal that "rose slowly". The TSB was not retrieved — [Mustang7G forum](https://www.mustang7g.com/forums/goto/post?id=3450392)
- **[vendor]** Tilton's flow-control valve is described as allowing quick disengagement while slowing the release, a race-part analogue of the CDV — [Pegasus Auto Racing listing (snippet)](https://www.pegasusautoracing.com/productdetails.asp?RecID=6087)

### Inferences
- **[derived]** Modelling. Treat the CDV as a rate limit or first-order lag applied only in the engaging direction, between pedal position and effective release position. The Integra data suggests ~**30–40 ms** extra on a snap release, plus ~30 ms from a damper that acts in both directions. Sensible sim defaults are a time constant **τ ≈ 0.03–0.10 s**, or a maximum engagement rate that makes a full band traversal take ≥ ~0.1 s. A value of 0.2–0.5 s would represent an aggressive, unverified worst case.
- **[derived]** Compare LuK's finding that good drive-away needs a pedal engagement speed ≥25 mm/s. A CDV only intervenes far above that rate: crossing a 40–50 mm band in 0.1 s is 400–500 mm/s. So a CDV should be invisible during normal launches and felt only on fast shifts and clutch dumps.
- **[inference]** Because fluid must flow back through the restriction to the master cylinder, a CDV can also slow the **pedal's** return when the foot comes off quickly (Mustang anecdote). On a passive sim pedal this can only be emulated on the torque side, not in pedal feel.

### Gaps
- No OEM document gives CDV orifice size, flow rate or engagement time. No measured BMW timing was found.
- I found no confirmation of CDVs on the Toyota GR86/Subaru BRZ or Mazda MX-5. These are often assumed, but no source was retrieved, so treat them as unknown.

---

## 5. Dual-mass vs single-mass flywheels, and Stage 1/2/3 aftermarket clutches

### Takeaway
Pedal effort is set by the pressure plate's clamp and release loads, not by the flywheel. A DMF changes engagement *feel* by adding torsional compliance (often paired with an undamped disc), which smooths take-up and reduces idle rattle. An SMF conversion feels more direct and rattles more.

Aftermarket pressure plates raise clamp load by about 20–150%. Vendor-stated pedal-effort increases are about **10–35%** for Stage 1/2-type kits, and the claims conflict. Cerametallic and puck discs narrow and sharpen the engagement band ("more aggressive engagement"). Twin-plate clutches *reduce* pedal load for the same torque (LuK: −40%).

### Cited Findings
**Flywheels**
- **[spec, LuK]** A torsional-damper disc "is the ideal solution where use of a dual mass flywheel (DMF) is impossible due to the costs involved or the lack of mounting space". DMF discs may be built with or without a torsional damper. LuK disc ranges "for vehicles with a dual mass flywheel" list "specially tuned cushion deflection", "smooth build up of torque when starting" and "ergonomic pedal forces" — [LuK clutch course](https://images.carid.com/luk/items/pdf/luk-tecbr-clutchdisc-luk-tecbr-kupplungskurs-lowres-6844-users-manual.pdf)
- **[vendor/anecdotal]** DMFs give "fluid engagement and a more refined feel". SMF conversions bring more idle gear rattle with the clutch engaged in neutral, which goes away with the pedal pressed. One owner reports less engine braking with an SMF. Sources: [ECS Tuning Valeo SMF kit](https://www.ecstuning.com/b-valeo-parts/single-mass-flywheel-conversion-kit/52401220~val/); [Rennlist 997 GT2/GT3 thread](https://rennlist.com/forums/997-gt2-gt3-forum/1108852-dual-mass-to-single-mass-flywheel-post15401509.html)

**Aftermarket clutch effort**
- **[vendor]** Exedy FAQ: Stage 1/2 Sport "typical pedal effort increase is **20–35%** depending on application". Hyper (multi-plate) series: "similar or lighter pedal effort than stock". Stage 2 cerametallic "will have a more aggressive engagement… take off RPM may need to be increased" — [Exedy USA FAQ](https://www.exedyusa.com/faq/)
- **[vendor]** Exedy Stage 1 Organic cover gives clamp load "approximately **40% higher** than the genuine part" (search snippet). The Stage 2 cover averages a "40% increase in clamp load" (snippet) — [Exedy Stage 1 Organic](https://www.exedyusa.com/product-serie/stage-1-organic-clutch-kit/)
- **[vendor]** Exedy distributor: "Stage 1 & 2 Clutch have **10–30%** Higher Pedal effort than stock" — [Flatlander-IPP](https://www.flatlander-ipp.nl/exedy-clutchkits/exedystage1-honda.shtml)
- **[vendor, conflicting]** South Bend Stage 2 Daily: "expect a pedal effort increase of **20%–25%**" ([HKP Tuning listing](https://www.hkptuning.com/products/south-bend-clutch-00-03-bmw-m5-5-0l-e39-stage-2-daily-clutch-kit)). Elsewhere it is described as having increased clamp load "with little or no change in pedal effort" (search summary). Unresolved.
- **[vendor]** ACT clamp-load tiers per retailer listings:
  - Heavy Duty **+20–50%**, "stock to moderate" or "light to moderate" pedal.
  - Xtreme **+50–120%**, "moderate to stiff".
  - MaXX Xtreme **+70–150%**, described as "light to moderate" by CARiD and "stiff to very stiff" by MVP. These conflict.
  - Sources: [MVP Motorsports ACT](https://www.mvpmotorsports.com/act/act-component-pressure-plate/h032); [CARiD ACT HD](https://www.carid.com/act/heavy-duty-clutch-pressure-plate.html); [CARiD ACT Xtreme](https://www.carid.com/act/xtreme-clutch-pressure-plate.html)
- **[vendor]** ACT catalog: "may be an increase in pedal effort ranging from light to heavy, depending on the application" — [ACT catalog PDF](https://Carid.Com/images/act/products/pdf/act-catalog.pdf)
- **[secondary]** Stage 2 clutches are typically "10–25% heavier pedal compared to OEM". ACT HD clamp is "~39% over OE per ACT's specification" — [Clutch Plate World](https://clutchplateworld.com/what-is-a-stage-2-clutch/)
- **[spec, LuK]** Twin-plate clutch: "the operating load can be lowered by **40%** with the same moment of transmission". It needs ~20 mm more axial space — [LuK 2006](https://www.schaeffler.com/remotemedien/media/_shared_media/08_media_library/01_publications/schaeffler_2/symposia_1/downloads_11/02_Clutch_and_release_system.pdf)
- **[spec, LuK]** Lining μ: organic 0.27–0.32, inorganic 0.36–0.40. A higher μ gives more torque at the same clamp load, and therefore the same pedal effort — [LuK clutch course](https://images.carid.com/luk/items/pdf/luk-tecbr-clutchdisc-luk-tecbr-kupplungskurs-lowres-6844-users-manual.pdf)

### Inferences
- **[derived]** Pedal effort rises more slowly than clamp load. Exedy pairs ~+40% clamp with +20–35% effort. Vendors reshape the diaphragm (more regression) and lever ratio to hide some of the increase. **[estimate]** Model aftermarket kits by scaling peak force by 1.1–1.35 (Stage 1/2) and up to ~1.5 (ACT Xtreme-class). Scale the drop-off proportionally.
- **[estimate]** For cerametallic or puck discs (often unsprung, with little or no cushion), narrow the engagement band to ~0.5–0.7× OEM width and make the torque ramp more linear or abrupt (n → 1). This follows LuK's statement that removing cushion deflection halves the modulation travel.
- **[estimate]** A DMF does not change F(x). In a sim, represent it through driveline compliance and damping (the game's flywheel and driveline model), not the pedal curve.

### Gaps
- No manufacturer publishes measured pedal-force curves (N vs mm) for stock vs aftermarket clutches on the same car. All percentages are vendor claims.
- No numeric data on whether SMF conversions change pedal effort; this depends on the bundled pressure plate.

---

## 6. Hydraulic vs cable actuation, hydraulic ratio, pedal ratio and typical bores

### Takeaway
Pedal effort is the release-bearing load divided by an overall ratio. That ratio is the pedal lever ratio × hydraulic area ratio (slave/master) × fork ratio (if any) × efficiency. Pedal travel scales by the same ratio, plus elastic losses.

LuK cites a "usual" modern system with a **285 mm² master (Ø19.05 mm = 3/4 in)** and a **775 mm² slave (Ø31.4 mm)**, a hydraulic ratio of about 2.7. Overall pedal-to-bearing travel is about **15:1** (150 mm pedal ↔ ~10 mm bearing). The diaphragm fingers add another ~**4:1** between the bearing and the pressure plate.

Hydraulic systems lose up to half the pedal travel to elasticity, and more when warm. Enlarging both cylinders by 30% cut travel loss by 30%.

### Cited Findings
- **[spec, LuK]** Master and slave bores, and the effect of enlarging them:
  - "A system that is usual for today": master **285 mm²**, slave **775 mm²**.
  - Increasing both by 30% (380 / 1025 mm²) cut pedal travel loss **from 25 mm to 17 mm at a 2000 N release load** (−30%).
  - Hydraulic ratio = slave area / master area.
  - "The usual surface areas of the master and slave cylinders today arose largely from the standardized size of the brake cylinder."
  - Source: [LuK 2006](https://www.schaeffler.com/remotemedien/media/_shared_media/08_media_library/01_publications/schaeffler_2/symposia_1/downloads_11/02_Clutch_and_release_system.pdf)
- **[spec, LuK]** A variable-hydraulic-ratio master cylinder with a **14%** spread gives about **7%** load reduction. A variable pedal ratio with up to **60%** spread gives about **30%** reduction. Optimising the conventional system alone gains 10–15%. Electro-hydraulic servo example: switch-on threshold **30 N = 5 bar**, reduction factor 0.4 — [LuK 2006](https://www.schaeffler.com/remotemedien/media/_shared_media/08_media_library/01_publications/schaeffler_2/symposia_1/downloads_11/02_Clutch_and_release_system.pdf)
- **[measured, LuK]** Travel loss can reach "up to half of the pedal travel". The diaphragm fingers and release fork, "located on the high force level and low ratio stage", have the most influence on the coupling points. In the example, the slave cylinder and hose have the most potential for improvement. LuK compares mechanical (cable), semi-hydraulic and concentric-slave-cylinder systems on this basis — [LuK, Clutch and Operation as a System](https://www.schaeffler.com/remotemedien/media/_shared_media/08_media_library/01_publications/schaeffler_2/symposia_1/downloads_11/3_Clutch_System.pdf)
- **[spec, LuK]** Diaphragm finger lever ≈ **4:1** (8 mm release travel = 2 mm plate lift) — [LuK clutch course](https://images.carid.com/luk/items/pdf/luk-tecbr-clutchdisc-luk-tecbr-kupplungskurs-lowres-6844-users-manual.pdf)
- **[patent]** "The higher the ratio of the cross-sectional area of the clutch release cylinder to… the clutch master cylinder, the smaller the pedal stroke". Shrinking the master bore lowers pedal force but lengthens the stroke — [clutch master-cylinder patent US 7,845,481 (search snippet)](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/7845481)
- **[worked example]** Triumph TR6: a 0.75 in master with a 1.0 in slave gives slave force = **178%** of master force. A 0.70 in master gives 204%. The pedal lever multiplies force **3.86×** — [TR6 clutch calculations PDF](https://static1.squarespace.com/static/5c6dec53b10f25d4edf0b3f7/t/5c6ef6e024a6946c5c6f263d/1550776033070/Clutch+Calculations.pdf)
- **[vendor]** Aftermarket swing-mount pedal (Speedway Motors): **7:1 pedal ratio, 3/4 in master**, 7/8 in pull-type slave — [listing](https://www.walmart.com/ip/794890423)
- **[spec]** FTE concentric slave cylinders: **Ø15.87–38.1 mm**, stroke up to **45 mm** — [FTE catalog](https://images.carid.com/fte/info/pdf/fte-kupplungs-catalog.pdf)
- **[spec, SAE abstract]** The light-truck hydraulic paper covers master-cylinder geometry, lever and push-rod dimensions, and hydraulic and mechanical losses, but gives no numbers in the abstract — [SAE 2007-01-2564](https://saemobilus.sae.org/papers/hydraulic-clutch-actuation-systems-light-trucks-2007-01-2564)

### Inferences
- **[derived]** Bore diameters: 285 mm² = Ø19.05 mm (3/4 in) and 775 mm² = Ø31.4 mm (1.24 in), giving a hydraulic force ratio of **2.72**. LuK's enlarged version is Ø22.0 / Ø36.1 mm.
- **[derived]** Pedal ratio: LuK's servo example has 30 N pedal ↔ 5 bar. That is 0.5 MPa × 285 mm² = 142.5 N at the master pushrod, so the **pedal lever ratio is ≈ 4.75:1**, ignoring springs. The overall ideal travel ratio of ~15:1 divided by 2.72 gives a pedal × fork ratio of ≈ **5.5**. **[estimate]** Typical OEM hydraulic pedal ratios are ~4.5–7:1.
- **[derived]** Force check: a 2000 N release load ÷ (4.75 × 2.72) ≈ 155 N without assist. With an over-center spring worth 30–60 N and a better ratio (or a CSC with no fork losses), that lands at LuK's 90–110 N target.
- **[estimate]** Cable vs hydraulic. Cable systems have no fluid compliance or temperature-dependent travel loss, but more sliding friction, hence a larger force hysteresis band. Older cable cars without self-adjusters have a bite point that drifts with wear. I found no numeric comparison.

### Gaps
- No OEM pedal-ratio tables for named modern cars were found.
- No quantitative cable-vs-hydraulic hysteresis or friction data were found.

---

## 7. Human-factors limits: what clutch effort is acceptable or "heavy"?

### Takeaway
There is no binding passenger-car standard (FMVSS/ECE/ISO) for clutch effort that I could find. Industry practice converges on a quasi-static peak of about **90–130 N (20–29 lbf)**: under 100 N is "light", over 130 N is "hard". About 170 N is acceptable for commercial vehicles. Comfort also depends on the slope of the force rise, the end-of-travel impact, and seating geometry (hip torque), not just peak force. Drivers can feel force differences of about **7%** (Weber fraction).

### Cited Findings
- **[spec, SAE abstract]** "For passenger cars, a comfortable pedal force is considered light when it is under **100 N** and hard if over **130 N**. For commercial vehicles, about **170 N** are considered acceptable" — [SAE 2007-01-2564](https://saemobilus.sae.org/papers/hydraulic-clutch-actuation-systems-light-trucks-2007-01-2564); same figures on [ResearchGate](https://www.researchgate.net/publication/270587038_Hydraulic_Clutch_Actuation_Systems_for_Light_Trucks)
- **[spec]** LuK target maximum pedal load **90–110 N**. Its passive solutions can hold 110 N up to ~500 Nm of engine torque. Above that, active assistance or twin plates are needed — [LuK 2006](https://www.schaeffler.com/remotemedien/media/_shared_media/08_media_library/01_publications/schaeffler_2/symposia_1/downloads_11/02_Clutch_and_release_system.pdf)
- **[spec, SAE abstract]** A comfortable load is **10–13 kgf** (98–127 N), citing Shaver — [SAE 2014-36-0139](https://saemobilus.sae.org/content/2014-36-0139)
- **[academic, snippet]** A ride-comfort paper suggests limits of **330 N (brake)** and **280 N (clutch)**. These look like strength-based maxima, not comfort targets — [Pedal force determination respect to ride comfort](https://www.researchgate.net/publication/320579910_Pedal_force_determination_respect_to_ride_comfort)
- **[course notes, snippet]** A clutch limit of **124 N** derived from 5th-percentile-male leg strength, for agricultural tractor controls — [Sathyabama SAU1305](https://sist.sathyabama.ac.in/sist_coursematerial/uploads/SAU1305.pdf)
- **[measured]** Comfort findings (Giacomin & Bretin):
  - Comfort correlated with the change in trunk–thigh angle over the stroke, the end-of-travel impact peak, and the slope of the force rise before disengagement.
  - Force differences above the **7% Weber fraction** (Southall) are perceptible.
  - Surprisingly, the lighter Volvo was rated as having more resistance.
  - Source: [Giacomin & Bretin 1997](https://hcdstudios.com/wp-content/uploads/2019/08/gb1997mot.pdf)
- **[spec, LuK]** LuK treats hip-point torque, not foot force, as the driver's "controlled variable". The leg's weight preloads the pedal, and seat position can turn the same pedal curve into a sharply falling hip-torque curve that is hard to modulate — [LuK, Clutch and Operation as a System](https://www.schaeffler.com/remotemedien/media/_shared_media/08_media_library/01_publications/schaeffler_2/symposia_1/downloads_11/3_Clutch_System.pdf)
- **[spec, patent]** Over-center springs are explicitly aimed at reducing "operator fatigue in stop-and-go traffic" — [US 2007/0193400 A1](https://patents.google.com/patent/US20070193400)

### Inferences
- **[estimate]** Sim bands for quasi-static peak force:

  | Category | Peak force |
  |---|---|
  | Light | 60–90 N (13–20 lbf) |
  | Typical | 90–120 N (20–27 lbf) |
  | Heavy | 130–170 N (29–38 lbf) |
  | Very heavy / race | ≥200 N (≥45 lbf) |

- **[derived]** Because of the 7% Weber fraction, sim changes of less than ~7% in peak force or drop-off will not be noticed. Use steps of at least 10%.

### Gaps
- I found no ISO, SAE recommended-practice or EU regulation that sets a passenger-car clutch-force limit. SAE J-documents may exist behind a paywall but were not located.

---

## 8. What sim-pedal makers say about the real-car curve (only as it describes real cars)

### Takeaway
High-end makers all describe the real clutch as a rise to a peak followed by a fall. They call it "regressive", "degressive", "concave" or "S-shaped". They treat the force peak as the cue for the bite point, which matches the physics in §3. Their quoted numbers are tuned to user taste or race cars, not measured road cars.

### Cited Findings
- **[vendor]** Heusinkveld: "The clutch features a regressive spring mechanism to simulate a typical concave clutch curve", with three force-curve settings and adjustable preload — [Heusinkveld Sprint](https://heusinkveld.com/?p=164233)
- **[vendor]** Fanatec Podium clutch: an adjustable bite-point mechanism moves where the resistance peak sits in the travel. App curves from forgiving to abrupt engagement are matched to it — [Fanatec, Pedal Curves Explained](https://www.fanatec.com/us/en/explorer/products/pedals/podium-pedals-explained-part-2-pedal-curves/)
- **[vendor]** Asetek Invicta clutch: four spring positions. The bite point is presented as the peak of the force rise before it declines — [Asetek support page (search snippet)](https://asetek.com/simsports/?p=3056)
- **[vendor]** Simucube Co-Pedal: an S-shaped force curve "so the bite point can be felt before the pedal fully releases" — [Simucube Co-Pedal](https://simucube.com/?p=63673). ActivePedal curves allow up to 20 control points — [Simucube Tuner changelog](https://docs.simucube.com/Tuner/Changelog.html)
- **[vendor, snippet]** A Simucube driver profile described as race-car-like: preload 9.67 kg, slip begins after ~10 kg, flat from mid-travel, max 40.7 kg (≈400 N); separate bite vibration at 41 mm. These are tuned values, not a measured road car. My direct fetch did not show the content — [Simucube blog (search snippet)](https://simucube.com/?p=61473)
- **[anecdotal]** Users disagree on whether a degressive sim clutch conveys engagement. Some say bite is perceived mostly through sound and vehicle motion — [Overtake.gg thread](https://www.overtake.gg/threads/heusinkveld-or-simtag-clutch-pedal.212400/)

### Inferences
- **[derived]** Sim makers place the bite at or just before the force peak. This agrees with the clamp ≈ diaphragm − i·release relation in §3. A realistic in-game torque map should put the engagement band on the rising-force side of the pedal's peak.

### Gaps
- No sim maker publishes a measured road-car curve with numbers that it claims to reproduce.

---

## 9. Parametric model: pedal force F(x) and clutch torque fraction T(x)

### Takeaway
Below is a plottable piecewise model. Normalised pedal travel x runs from 0 (pedal at rest, top) to 1 (floor). The defaults reproduce a typical modern hydraulic road car:
- 140 mm stroke
- 100 N peak at x = 0.40
- 35% drop-off
- engagement band from x = 0.15 to x = 0.50
- pedal work ≈ 10 J

That last figure sits inside LuK's 6–12 J range. Ranges for each parameter are given so cars can be differentiated. Each default is tagged with its source or marked as an estimate.

### Cited Findings (parameter provenance)
- L = 120–160 mm — [LuK 2006](https://www.schaeffler.com/remotemedien/media/_shared_media/08_media_library/01_publications/schaeffler_2/symposia_1/downloads_11/02_Clutch_and_release_system.pdf)
- Free play 5–15 mm — [Toyota RM](https://www.purefjcruiser.com/docs/2007%20Toyota%20FJ%20Cruiser%20Repair%20Manual/Clutch/Clutch%20Pedal/01800210.pdf); Honda EP3 10–16 mm — [snippet](https://www.manualslib.com/manual/804994/Honda-Ep3.html?page=429)
- Peak 90–110 N target; drop-off examples 100/200 N, 40/160 N, 20/120 N — [LuK 2006](https://www.schaeffler.com/remotemedien/media/_shared_media/08_media_library/01_publications/schaeffler_2/symposia_1/downloads_11/02_Clutch_and_release_system.pdf)
- Peak at ~¼ stroke — [SAE 2014-36-0139](https://saemobilus.sae.org/content/2014-36-0139)
- Return load ≈15 N — [LuK 2006](https://www.schaeffler.com/remotemedien/media/_shared_media/08_media_library/01_publications/schaeffler_2/symposia_1/downloads_11/02_Clutch_and_release_system.pdf)
- Break-away friction ≤10 N; end-stop impact 124 ± 38 N (max 200 N) — [Giacomin & Bretin](https://hcdstudios.com/wp-content/uploads/2019/08/gb1997mot.pdf)
- Separation x ≈ 0.58 (Honda EP3, derived); Toyota reserve ≥25 mm — [Toyota RM](https://lc100e.github.io/pdf/rm/rm616e/m_cl_0002.pdf)
- Work 6–12 J — [LuK 2006](https://www.schaeffler.com/remotemedien/media/_shared_media/08_media_library/01_publications/schaeffler_2/symposia_1/downloads_11/02_Clutch_and_release_system.pdf)
- Cushion halves the band if absent — [LuK clutch course](https://images.carid.com/luk/items/pdf/luk-tecbr-clutchdisc-luk-tecbr-kupplungskurs-lowres-6844-users-manual.pdf)
- Warm travel loss 30%→55% — [LuK, Clutch and Operation as a System](https://www.schaeffler.com/remotemedien/media/_shared_media/08_media_library/01_publications/schaeffler_2/symposia_1/downloads_11/3_Clutch_System.pdf)
- CDV ~37 ms (+~31 ms damper) on a snap release — [CivicXI](https://www.civicxi.com/forum/threads/clutch-delay-valve-delete-analysis-and-how-to.62611/)

### Inferences (the recipe; all functional forms are [estimate], parameter values as tagged)

**Notation.** x ∈ [0,1] is pedal travel from the top (x·L in mm). The smoothstep S(u) = 3u² − 2u³ with u clamped to [0,1] gives zero slope at the knots.

**A. Mean (quasi-static) pedal force F(x), in N.**

```
1  Free play      0 ≤ x ≤ x_fp :  F = F0 + 3·(x/x_fp)
2  Rise           x_fp < x ≤ x_pk :  F = (F0+3) + (F_pk − F0 − 3)·sin(π/2 · (x − x_fp)/(x_pk − x_fp))
3  Drop-off       x_pk < x ≤ x_v :  F = F_pk − (F_pk − F_v)·S((x − x_pk)/(x_v − x_pk))
4  Floor firm-up  x_v < x ≤ 1 :     F = F_v + (F_end − F_v)·S((x − x_v)/(1 − x_v))
5  End stop       x > 1 :           rigid stop; real cars see 1.3× pre-disengagement max on impact (≈125–200 N)
```

The sine on the rising branch is concave: steep early, flattening into the peak, as in the FCA comfort curve.

**B. Hysteresis.** Pressing: F_down = F + H/2. Releasing: F_up = max(F − H/2, F_min). The default H = 15 N (range 8–25 N) **[estimate, anchored on Giacomin ≤10 N break-away plus Olmeda's "acute hysteresis"]**. F_min = 5 N keeps a positive return force.

**C. Clutch torque-capacity fraction T(x)**, where 1 = full clamp (capacity ≈ 1.2–1.5 × engine peak torque **[estimate]**):

```
u = clamp((x_sep − x)/(x_sep − x_lock), 0, 1)
T(x) = u^n
```

T = 0 for x ≥ x_sep (released). T = 1 for x ≤ x_lock (fully clamped). The felt bite or creep is at T ≈ 0.05–0.15. With the defaults, T = 0.10 occurs at x ≈ 0.39 (55 mm from the top).

A physics-linked alternative, from the clamp ≈ diaphragm − i·release relation **[derived]**: on the rising branch, T(x) ≈ 1 − (F(x) − F_springs(x))/(F_pk − F_springs(x_pk)), where F_springs is the pedal-box return/over-center contribution. Use it if you want torque to track the force curve automatically.

**D. Default parameters and plausible ranges**

| Param | Meaning | Default | Range | Basis |
|---|---|---|---|---|
| L | total pedal travel | 140 mm (5.5 in) | 120–160 mm | LuK [spec] |
| x_fp | end of free play | 0.06 (8 mm) | 0.03–0.12 | Toyota/Honda [spec] |
| F0 | force at rest | 12 N (2.7 lbf) | 5–25 N | LuK return load 15 N [spec]; [estimate] |
| x_pk | force-peak location | 0.40 | 0.25–0.50 | FCA ¼; Yan ~0.38 [snippet] |
| F_pk | quasi-static peak | 100 N (22.5 lbf) | 60–170 N | LuK 90–110; SAE <100 light, >130 hard |
| x_v | drop-off valley | 0.85 | 0.70–0.95 | [estimate] |
| F_v | valley force | 0.65·F_pk | 0.5–0.85·F_pk | LuK drop-offs 17–50% [measured] |
| F_end | force at floor | F_v + 7 N | F_v + 0–20 N | LuK "clearance needs force" [spec]; [estimate] |
| H | hysteresis band | 15 N | 8–25 N | [estimate] |
| x_lock | full clamp regained | 0.15 | 0.08–0.30 | [estimate] |
| x_sep | release (zero-torque) point | 0.50 | 0.40–0.70; must be ≤ 1 − 25 mm/L | Honda EP3 ≈ 0.58 [derived]; Toyota ≥25 mm reserve [spec] |
| n | torque-ramp exponent | 2.0 | 1.0 (puck, no cushion) – 3.0 (soft OEM) | LuK cushion behaviour; [estimate] |
| τ_CDV | engage-direction lag | 0 (none) or 0.05 s | 0.03–0.10 s (0.2–0.5 s unverified) | CivicXI [anecdotal]; Grokipedia [unverified] |

**E. Default curve, sampled [derived; computed with the formulas above]**

| x | mm | F (N) | F_down | F_up | T |
|---|---|---|---|---|---|
| 0.00 | 0 | 12 | 20 | 5 | 1.00 |
| 0.06 | 8 | 15 | 23 | 8 | 1.00 |
| 0.15 | 21 | 49 | 57 | 42 | 1.00 |
| 0.25 | 35 | 80 | 88 | 73 | 0.51 |
| 0.33 | 46 | 96 | 103 | 88 | 0.24 |
| 0.40 | 56 | 100 | 108 | 93 | 0.08 |
| 0.45 | 63 | 99 | 106 | 91 | 0.02 |
| 0.50 | 70 | 96 | 103 | 88 | 0.00 |
| 0.60 | 84 | 85 | 93 | 78 | 0 |
| 0.70 | 98 | 74 | 82 | 67 | 0 |
| 0.85 | 119 | 65 | 73 | 58 | 0 |
| 0.95 | 133 | 70 | 78 | 63 | 0 |
| 1.00 | 140 | 72 | 80 | 65 | 0 |

- Integrated mean-branch work is **≈10.0 J** (down-branch 11.1 J), inside LuK's 6–12 J. To hit LuK's 8 J for a 300 Nm car, lower F_v to ~0.55·F_pk or F_pk to ~85 N.

**F. Variants [estimate; scaling anchored on cited vendor or LuK numbers]**

| Variant | Changes from default |
|---|---|
| Light economy car | F_pk 70–85 N; drop 20–30%; band 0.15–0.55; n 2.5 |
| Typical modern car (default) | As in table D |
| Heavy torque car, older or no SAC | F_pk 130–170 N; drop 40–50% (LuK 200/100 N example); x_pk 0.30 |
| Stage 1/2 organic | F_pk × 1.10–1.35 (Exedy 20–35%, Flatlander 10–30%); band × 0.85; n 1.8 |
| Cerametallic / puck | F_pk × 1.2–1.5; band × 0.5–0.7 (no cushion: LuK "about half"); n 1.0–1.3 |
| Twin-plate (LuK) | F_pk × 0.6 (−40% operating load); band slightly narrower |
| Worn conventional clutch | x_sep and x_lock both shifted ~0.05–0.15 toward the top; F_pk up (release load rises with wear); SAC: no change |
| Hot hydraulics | x_sep shifted +0.05–0.15 toward the floor (LuK: travel loss 30%→55%) |
| CDV car (BMW 1997+, Honda/Acura, Subaru WRX/STI, Mustang S550/S650) | On the engage direction only, run x_eff through a first-order lag τ ≈ 0.05 s before computing T(x). Disengage direction unfiltered. |

**G. Mapping onto a passive sim pedal [estimate].** A passive spring or elastomer clutch (e.g., a MOZA SR-P Lite) cannot reproduce the drop-off mechanically unless a regressive or over-center mechanism is added. The torque side can still be made realistic. Apply T(x) with these defaults as the game's clutch-input curve: dead zone to x_fp, engagement between 0.15 and 0.50, nothing beyond 0.50. If needed, add an engage-only lag for CDV cars. The physical pedal should end in a firm stop able to take ~150–250 N impacts.

### Gaps
- Functional forms (sine rise, smoothstep drop, power-law torque) are engineering choices fitted to qualitative descriptions and a few numeric anchors. They are not fitted to a measured curve of a named modern car.
- No measured data were found to calibrate per-car parameters (e.g., the exact Civic Type R, BMW M2 or Mustang GT pedal curve). Owner measurements with a load cell or luggage scale plus a ruler, at 5–10 mm steps, would be the cheapest way to calibrate x_pk, F_pk and F_v per car.
