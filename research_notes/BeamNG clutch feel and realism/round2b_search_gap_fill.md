# Round 2b: search gap fill (Japanese/European clutch pedal forces, CDV timings, BeamNG mod verification)

Date: 2026-12-02. Fills gaps left in `per_car_clutch_data.md`, `round2_oem_measured_clutch_curves.md` and `round2_beamng_mods_for_target_cars.md`; nothing here repeats those files except where a new source confirms or contradicts them.

Labels: **[MEAS-vendor]** = vendor states the number was measured on a real car; **[MEAS-owner]** = owner/shop measurement with a stated instrument; **[VENDOR]** = vendor claim without a stated measurement; **[OEM]**; **[OWNER]** = anecdote, no number; **[derived]** = my arithmetic. kgf → N uses ×9.81. Pedal-force numbers from vendors are single readings, probably the peak value on a push-pull gauge at the pedal pad; none states pad location or press vs release branch.

---

## 1. Japanese pedal-force sources (ATS, HKS, Trust, Minkara, Maruha, M&M, Cusco)

### Takeaway
Japanese tuners publish measured stock pedal forces for six of the target platforms. The headline numbers: S2000 AP1 157–167 N and AP2 147 N, DC5/EK9/DC2 K-/B-series Type R 157 N, first-gen 86/BRZ 93–103 N (three vendors agree), GR86/BRZ ZN8 143 N, and MX-5 ND 110 N (RF) / 120 N (soft top). These replace round 1's estimates for those cars and overturn its ranking: the ND is not the lightest, the ZN6 86 is, and the S2000 and DC5 are heavier than the measured FL5 (117 N).

### Cited Findings

**ATS (Active Traction Service) "ペダル踏力 & クラッチ重量一覧表"** — [ATS weight.html](https://www.a-t-s.co.jp/clutch/weight.html)
- Header: "ノーマルの操作力は、弊社の開発車両の測定値" = stock pedal forces are **measured on ATS's development cars** [MEAS-vendor]; "車輌個体差によって数値が若干前後します" (values vary slightly car to car).
- Table columns are cover clamp load (kg) → pedal operating force (kgf). Rows relevant here:

  | Platform (ATS label) | Stock (ノーマル) | ATS carbon clutch by cover clamp load |
  |---|---|---|
  | Honda EK9, DC2, **DC5, AP1** (lumped in one row) | **16 kgf = 157 N** | 1000 kg → 16 kgf (157 N); 1300 kg → 18 (177 N); 1600 kg → 24 (235 N) |
  | Toyota **ZN6 (86)** | **9.5 kgf = 93 N** | Spec2 1400 / Pro-spec2 1600 → 10.5 (103 N) |
  | Subaru **ZC6 (BRZ)** | **9.5 kgf = 93 N** | same as ZN6 |
  | Mazda **NA8C** (NA 1.8 Roadster) | not listed | 1000 kg → 13 (128 N); 1300 kg → 15 (147 N) |
  | Calibration, non-target: Nissan FR (S-chassis) 16 (157 N); Mitsubishi CP9A Evo 16 (157 N); Subaru GC8 12 (118 N); Mazda FD3S 15 (147 N); Toyota SW20/ST205 15 (147 N); NSX: 1100 kg cover 19 (186 N) | | |

- Not in the force table: FK8/FL5, FD2, EP3, NC/ND, ZN8, AE86, Mustang, Ford, Porsche, BMW (AE86, Porsche 993/996/964 and BMW E36/E46 appear only in the weight table).
- ATS's "adult male" feel scale for pedal force: ≤13 kgf (≤128 N) light; 14–17 (137–167 N) fairly light; 18–20 (177–196 N) normal; 21–25 (206–245 N) fairly heavy; ≥26 (≥255 N) heavy. On ATS's own scale, a stock S2000/DC5 at 16 kgf counts as "fairly light" — [ATS weight.html](https://www.a-t-s.co.jp/clutch/weight.html)
- Stock flywheel / disc / total clutch-assembly mass, kg [VENDOR, measured weights]: DC5/FD2 4.7 / 1.4 / 9.4; EK9/DC2 7.7 / 1.3 / 13.4; AP1/AP2 6.2 / 1.2 / 12.1 (AP1 and AP2 lumped); AE86 7.5 / 0.82 / 11.9; ZN6/ZC6 total 15.5; BMW E36/E46 total 17.2; Porsche 993 (listed for 993/996/964) flywheel incl. ring gear 6.1 / disc 2.0 / total 12.5 — [ATS weight.html](https://www.a-t-s.co.jp/clutch/weight.html)
- The second ATS link (ats-clutch-check-02.html) is only a clutch wear-inspection worksheet (cover gap 2.0–3.0 mm casing type, plate flatness 0–0.1 mm); it has no pedal forces — [ATS check sheet](https://www.a-t-s.co.jp/clutch/ats-clutch-check-02.html)

**HKS LA Clutch comparison tables ("踏力は実車での測定値です" = pedal force measured on the actual car; individual variation, use as a guide)** [MEAS-vendor]
- **86/BRZ ZN6/ZC6:** stock **103 N** vs LA 157 N (152%). Stock flywheel 9.28 kg, disc 1.52 kg, kit 15.72 kg — [HKS LA 86](https://www.hks-power.co.jp/product_db/power_train/db/14153)
- **GR86/BRZ ZN8/ZD8:** stock **143 N** vs LA 180 N (126%). Stock flywheel 10.0 kg, disc 1.54 kg, kit 15.9 kg — [HKS LA GR86](https://www.hks-power.co.jp/product_db/power_train/db/33463)
- **S2000 AP1:** stock **167 N** vs LA 196 N (117%); stock flywheel 6.3 kg, disc 1.36 kg, kit 12.3 kg. **AP2:** stock **147 N** vs LA 206 N (140%); stock flywheel **9.6 kg**, kit 16.0 kg — [HKS LA S2000](https://www.hks-power.co.jp/product_db/power_train/db/13755)
- HKS's AP2 flywheel mass (9.6 kg) contradicts ATS's single AP1/AP2 row (6.2 kg). It agrees with the round-1 "22 lb AP2 flywheel" article, so ATS probably lists the AP1 part for both.

**Trust/GReddy, ZN6/ZC6** [VENDOR, presumably measured]: "ペダル踏力（純正 9.6 kgf ⇒ パフォーマンスクラッチ 18.5 kgf）" = stock **94 N** → 181 N — [Trust ZN6/ZC6 clutch](https://www.trust-power.com/products/powertrain/zn6-zc6_clutch)

**R Magic (ND Roadster pro shop), Minkara blog, 6 Jun 2020** [MEAS-owner/shop, push-pull scale, pedal pushed "almost perpendicular"] — [Minkara R Magic](https://minkara.carview.co.jp/userid/154459/blog/44065716/)
- ND **RF (series 3 and later) stock ≈110 N**; ND **soft-top stock 120 N** ("more reaction force than the RF"; the shop guesses the RF is deliberately lighter).
- ORC Racing Concept clutch on the RF ≈170 N (≈1.5× stock); FD3S with Exedy Hyper Single VF ≈220 N; FC3S with Exedy Carbon-R twin ≈220 N ("about the limit for street use"); a Mitsubishi Minica kei car 88 N.
- Cross-check: ATS's stock FD3S figure is 15 kgf (147 N), consistent with a reinforced clutch reading 220 N on the same kind of gauge.

**Maruha Motors (Roadster specialist), "パワークラッチ インプレッションと補足"** [MEAS-shop, hook-on pedal force tester read in kg; Roadster generation not stated, page context is NA/NB-era parts; test cars had ~1 year on their clutches] — [Maruha clutch notes](https://www.maruhamotors.co.jp/parts/clutchhosoku.php)
- Stock clutch **18 kgf (177 N)**; stock-shape reinforced (600 kgf clamp) 20 kgf (196 N); other-brand "system" clutch 30 kgf (294 N); Maruha Power Clutch (1,000 kgf clamp, high lever ratio) 19 kgf (186 N).
- The shop notes that freshly greased release bearings make a pedal feel lighter.

**M&M Honda (Japan)** [VENDOR, unusable per car]: the FK8 clutch cover page lists clamp 10,300 N, 5.38 kg, "クラッチペダル踏力 139 N, 純正比 112%" — [M&M FK8 cover](https://mandm-honda.com/product/civic-fk8-reinforced-clutch-cover/). The **identical** block (10,300 N / 5.38 kg / 139 N / 112%) appears on the FL5 cover, FD2 disc, EP3 disc and DC5 disc pages — [M&M FL5](https://mandm-honda.com/product/civic-fl5-reinforced-clutch-cover/); [M&M FD2](https://mandm-honda.com/product/civic-fd2-ultra-fiber-reinforced-clutch-disc/); [M&M EP3](https://mandm-honda.com/product/civic-ep3-ultra-fiber-reinforced-clutch-disc/); [M&M DC5](https://mandm-honda.com/product/integra-dc5-ultra-fiber-reinforced-clutch-disc/) (FL5/FD2/EP3/DC5 via search excerpts). It is boilerplate. At most it implies a stock ≈124 N [derived: 139/1.12] for one unstated Honda.

**Cusco** [VENDOR]
- GR86/86/BRZ clutch spring (Feb 2025, fits ZN6/ZN8/ZC6/ZD8): Cusco says it "deliberately increases clutch pedal force to optimize the reaction-force change while pressing". It says this makes the meet point easier to sense and the pedal return faster — [Cusco clutch spring](https://www.cusco.co.jp/products/new_products/20250214_clutch-spring.html). Cusco's Instagram says it found that the stock car's tricky half-clutch "comes from the spring at the pedal base" — [Cusco Instagram](https://www.instagram.com/p/DN4O-gRk1hm/) (via search excerpt).
- Cusco single clutch system: 1,200 kgf (11,800 N) clamp, "pedal feel like stock" (no N figures) — [Cusco single clutch](https://www.cusco.co.jp/catalog/clutch/singleclutch_system.html)

**Others checked, no numbers:**
- ORC Light series: standard cover is "close to stock" pedal force — [ORC Light](http://www.ogura-racing.com/light_clutch.html).
- Toda OJISAMA kit: same pedal force as stock — [Toda OJISAMA](https://www.toda-racing.co.jp/product/ojisama/).
- Spoon FK7 clutch: pedal force about +10% vs stock. This is for the FK7 10th-gen 1.5T, not the FK8 — [Spoon 22300-FK7-001](https://www.spoonsports.jp/products/details/22300-FK7-001/10th-11th-civic) (via search excerpt).
- Calibration, non-target: Lotus Elise stock clutch "about 12 kgf" (118 N) — [Bodyshop Kobayashi ORC page](https://www.bodyshop-kobayashi.com/p_eng_pt_toy_orcclutch.htm) (via search excerpt).
- [OWNER] FL5: stock clutch plus flywheel weighed 14 kg vs ORC 559D 13 kg — [CARTUNE FL5](https://cartune.co.jp/notes/0spSKmxi6i) (via search excerpt).

### Inferences
- **Independent agreement:**
  - ZN6/ZC6: 93 N (ATS), 94 N (Trust) and 103 N (HKS), a ±5% spread across three tuners.
  - S2000 AP1: 157 N (ATS) vs 167 N (HKS), ±3%.
  - So Japanese vendor gauge readings look repeatable to about ±10%. Read the single-source numbers (ND, ZN8, AP2) as ±10–15%.
- **Ranking, measured stock:** ZN6 86/BRZ (~100) < ND (110–120) ≈ FL5 (117, round-2 load cell) < ZN8 GR86 (143) ≈ AP2 S2000 (147) < DC5/EK9/AP1 (157–167). Round 1 had the ND lightest (70–90 N EST) and the GR86 at 90–110 N; both were too low.
- AP2 is ~12% lighter than AP1 despite a 50% heavier flywheel. This fits Honda having changed the AP2 clutch/pedal package (AP2 slave also gained the CDV). It is not explained by any source.
- GR86 (ZN8) is ~40% heavier than the ZN6. That matches the bigger FA24 torque, and Cusco's spring product suggests the over-center spring shapes the GR86 feel more than the clamp load does.
- Maruha's stock-Roadster 177 N is far above R Magic's ND 110–120 N and ATS's 128 N for an ATS clutch on an NA8C. Different gauges, a hook versus a push gauge, worn old cars and an unknown generation all make it an outlier. Use it only for within-source ratios: a stock-shape reinforced clutch is +11% and an aftermarket system clutch is +67%.

### Gaps
- No Japanese stock figure for FL5/FK8 (only the M&M boilerplate), FD2, EP3, NC, AE86 or Japanese-market Ford/Porsche/BMW.
- An FD2 push-pull gauge comparison posted on X (two Type R cars at ~150,000 and ~200,000 km, in N) exists, but its values are only in images behind the X login — [X post](https://x.com/R6_aki02/status/2119434772493807889).
- R Magic says it also measured a stock FD3S "to be introduced later"; that post was not located.

---

## 2. German and English owner measurements (986, S2000, S650/S550, Focus ST, Fiesta ST)

### Takeaway
No new instrumented number for any of these cars. German and English threads give relative statements only: the 986 Boxster S is noticeably heavier than the non-S, and heavy 986 pedals are usually a worn pressure plate, a dry release lever or a broken over-center spring. The ACT HD clutch on an S2000 made the pedal "about 50% stiffer". S650 owners describe a slow, damped pedal return.

### Cited Findings
- **[OWNER] 986 S vs non-S (Germany):** a 2002 Boxster S (82,500 km) owner says the clutch is "rel. schwergängig", noted in a Porsche Centre inspection report, while a '97 non-S needs "wesentlich geringerem Kraftaufwand". The fix reported by another owner: greasing a dry release-lever thrust bearing made it "as light as my diesel company car" — [PFF thread 2726510](https://www.pff.de/thread/2726510-kupplung-im-s-sehr-schwergaengig/)
- **[OWNER] 986 S 2004:** heavy from new and much heavier than another same-year Boxster. Replies give three causes: a worn pressure-plate diaphragm (after replacement "light as any Golf, no longer like the old 5-tonne MAN army truck"), the pedal over-center spring, and wear — [PFF thread 2743575](https://www.pff.de/thread/2743575-kupplung-beim-986-s-2004-geht-sehr-schwer/)
- **[OWNER] UK 986 3.2 S at 104k mi:** "so stiff", gritty in the bottom quarter of travel; replies blame a broken helper spring or a worn clutch — [PistonHeads](https://www.pistonheads.com/gassing/topic.asp?t=1578615)
- **[MAG, relative] S2000 + ACT HD clutch:** "the ACT clutch pedal is about 50% stiffer" than the no-name stock-replacement clutch it replaced. ACT HD had 39% more clamp than that clutch (ACT typically 20–25% over stock) — [MotoIQ 2016](https://motoiq.com/evaluating-the-act-heavy-duty-clutch-and-xact-prolite-flywheel-for-the-honda-s2000/4/)
- **[OWNER] S650 (2024 GT, ~500 mi, Jan 2024):** when released, the pedal "goes up smoothly; it doesn't immediately bounce right up", unlike the owner's 2007 Mustang, which "would shoot up immediately". He feels it slows double-clutch downshifts — [Mustang7G "smooooth / sticky? clutch"](https://www.mustang7g.com/forums/threads/smooooth-sticky-clutch.159982/)
- **[OWNER] S650 (2025 GT 6MT, Nov 2025):**
  - With the assist spring removed entirely, the car was "much easier to drive smoothly 1st through 3rd gear" than with the stock or Steeda spring, and he could "barely" detect the friction point through his foot.
  - He later found that much of his "on/off switch" engagement came from an uncleared throttle-position-sensor fault (P2122/P2127); after the dealer cleared it, low-speed engagement, rev-matching and heel-toe were "much improved".
  - Source: [Mustang7G "Peak Torque Limiter"](https://www.mustang7g.com/forums/threads/clutch-hydraulic-line-peak-torque-limiter.172641/)
- **German Fiesta ST:** vendors say only that reinforced kits raise "Ausrückkraft (Pedalkraft)", with no numbers — [Puma-Schmiede PTB kit](https://www.puma-schmiede.de/shop/Fiesta-MK7-ST180-ST200-PTB-Kupplungskit-bis-650Nm) (via search excerpt). Sachs Performance Mk7 ST: about 15% more torque than OE (no pedal figure) — [CDT-Shop](https://www.cdt-shop.de/produkt/sachs-performance-kupplungssatz-ford-fiesta-st-mk7/) (via search excerpt)
- Focus ST forum threads ("Clutch pedal travel", "Heavy clutch pedal") and planet-9 Boxster threads all returned JavaScript/Cloudflare walls; S2KI bans the reader's network. Contents unverified — [focusst.org](https://www.focusst.org/threads/clutch-pedal-travel.170080/); [focusstoc.com](https://www.focusstoc.com/threads/heavy-clutch-pedal.502569/); [planet-9](https://www.planet-9.com/threads/seeking-advice-986-boxster-clutch-concern.66359/)
- German "Pedalkraft Kupplung gemessen" searches return only instrument vendors (HKM, PCE, AHS pedal-force meters) and a generic formula page, with no car data — [kfz-tech.de Kupplungspedal](https://www.kfz-tech.de/Biblio/Formelsammlung/PedalkraefteKupplung.htm)

### Inferences
- **986:** the "heaviest of the group" reputation may partly be wear plus dry linkage. A healthy 986 S is probably heavier than the non-S (a different clutch for more torque), but not by the margin worn cars suggest. Keep 160–200 N EST for a stock S, with lower confidence on the top end.
- **S650:** the damped pedal return the owner describes is what a re-engagement flow restrictor feels like from the foot (see section 3). The TPS anecdote warns that throttle tip-in calibration, not the clutch, may cause some of the "on/off" complaints. A BeamNG Mustang profile should not overstate CDV lag.

### Gaps
- No scale or load-cell number for the S650, S550, Focus ST, Fiesta ST, 986, E36 or E30 anywhere reachable. The planet-9 "Heavy Clutch" luggage-scale thread (round 1, tollbit-blocked) remains unverified.

---

## 3. Clutch delay valves: measured timings and presence on the target cars

### Takeaway
No new timing measurement exists beyond round 1's two data sets: Civic/Integra 99 ms stock vs 62 ms deleted (owner high-speed video), and BMW G8x 162 vs 94 ms (ECS). Presence is now better resolved:
- **E36 M3:** only the 1996–99 3.2 L cars have a CDV; the 3.0 L M3 and other E36s do not.
- **ZN6 86/BRZ:** the delay is built into the master cylinder.
- **S650:** almost certainly has Ford's "peak torque limiter" restrictor elbow, though nobody has dissected or timed it.
- **Focus ST, Fiesta ST, ND:** threads about a CDV exist, but every one was blocked, so their status is still unconfirmed.

### Cited Findings
- **BMW E36 (UUC) [VENDOR]:** "the 1996–1999 M3/MZ3 3.2l (including Euro cars) … have this part… **M3s with the 3.0l engine do not have this part, nor do any other E36**." BMW calls it a "lock valve"; UUC says it slows engagement on release and causes "momentary excessive clutch slippage" on power shifts, worse with light flywheels. It lists F30, F10, E9x, E8x, E53, E46, E39, Z4, E36 M3, Z8, Z3M — [UUC CDV tech tip](https://store.uucmotorwerks.com/articles/techtip_cdv_removal.htm).
  - This contradicts round 1's inference from BimmerWorld's "E36 325i/M3, Z3" CDV-delete line.
  - Wikipedia dates BMW CDVs from 1997 (E39/E46) — [Wikipedia](https://en.wikipedia.org/wiki/Clutch_delay_valve).
  - **E30:** not in any CDV list [inference: no CDV].
- **86/BRZ (ZN6) [OWNER]:** "Yes it does have a delay valve, but unfortunately it's built into the master cylinder." An ex-'06 S2000 owner said the BRZ "kinda feels" like it has one — [FT86Club](https://www.ft86club.com/forums/showthread.php?t=8611). This is consistent with round 1's Clutch Masters master cylinder sold as removing the factory delay valve for 2013–2025 including the GR86.
- **Mustang S550/S650 [OEM TSB via forum, OWNER]:**
  - Ford TSB 22-2302 (MT82) calls for replacing the "Peak Torque Limiter", the 90° hydraulic elbow at the transmission, after stock-clutch failures (sheared DMF rivets, failed pressure-plate straps) linked to wheel hop on aggressive launches — [Mustang6G TSB thread](https://www.mustang6g.com/tsb-22-2302-mt82-peak-torque-limiter-replacement-for-stock-clutch-failure-related-to-excessive-wheel-hop/).
  - A Mach 1 owner says that in this system "a hollow joint could limit fluid flow".
  - An S650 owner (Nov 2025) is "pretty certain" the S650 has the same elbow. No one in the thread had removed or dissected it. Vendors say the Dark Horse TR-3160 line is different and no kit exists for it; a McLeod MT-82 line plus bleeder-elbow kit exists — [Mustang7G](https://www.mustang7g.com/forums/threads/clutch-hydraulic-line-peak-torque-limiter.172641/).
  - Another S650 member calls the slow pedal return a "clutch delay valve… in Ford speak… a peak torque limiter" — [Mustang7G](https://www.mustang7g.com/forums/threads/smooooth-sticky-clutch.159982/).
- **Subaru [VENDOR]:** PERRIN's CDV delete fits the 2008–10 Impreza, 2005–09 Legacy/Outback, 2006–21 STI and 2006–24 WRX. PERRIN says Subaru fits the valve "to prevent excessive drivetrain shock from someone who side-steps the clutch". No timing given — [PERRIN FAQ](https://perrin.com/blogs/news/faq-clutch-delay-valve-delete)
- **VW [VENDOR]:** the OEM delay valve sits in the bleeder block, and on release "the pressure plate will gradually clamp down… slowly building up to full clamping load". No timing given — [ECS VW Stage 2 PDF](https://assets.ecstuning.com/edoc/PDF_29008_VW_Stage_2_Clutch_System_Bleeding_and_Break-In.pdf)
- **Generic timing claim, unreliable:** Grokipedia states a CDV delay "typically ranges from 0.2 to 0.5 seconds, depending on the orifice size". It is AI-generated and its cited sources were not checked; it is ~2–5× the two measured data sets — [Grokipedia](https://grokipedia.com/page/clutch_delay_valve) (via search excerpt)
- **Honda (re-confirmed):** the Integra Forums cross-post of the CivicXI analysis is titled "eliminates about 1/10th second of lag per shift" — [IntegraForums](https://www.integraforums.com/clutch-delay-valve-delete-analysis-and-how-to-eliminates-1-10th-second-of-lag-delay-per-shi) (via search excerpt)
- **Existing but unreadable threads:**
  - Focus ST "Clutch Line Delay Valve" and "clutch line. do I remove these?" — [focusst.org 110385](https://www.focusst.org/threads/clutch-line-delay-valve.110385/); [focusst.org 174626](https://www.focusst.org/threads/clutch-line-do-i-remove-these.174626/)
  - Fiesta ST "Mk8 ST clutch delay valve" — [Reddit](https://www.reddit.com/r/FiestaST/comments/11oeu9e/mk8_st_clutch_delay_valve/)
  - Miata "Clutch Delay Valve" and "Clutch Master Cylinder Delay Valve" — [miata.net 708601](https://forum.miata.net/vb/showthread.php?t=708601); [miata.net 784070](https://forum.miata.net/vb/showthread.php?t=784070)
  - S2000 "Clutch Delay Orifice Mechanism" — [S2KI](https://www.s2ki.com/forums/s2000-under-hood-22/clutch-delay-orifice-mechanism-483907/)
  - All returned 403, JavaScript walls, Cloudflare or ASN bans to this session.

### Inferences
- **CDV status per target car:**
  - **Yes:** stock 11th-gen Si/Type R (CDV plus damper), AP2 S2000 (from MY04), 05–06 RSX/06+ Si K-series slaves, E36 M3 3.2 (96–99), ZN6 and probably ZN8 86/BRZ (in the master cylinder).
  - **Probable:** S650, S550 (peak torque limiter elbow).
  - **No:** AP1 S2000, E36 M3 3.0, non-M E36, E30, 02–04 RSX/EP3.
  - **Unknown:** Focus ST, Fiesta ST, ND, 986, AE86.
- **Sim modelling:** keep τ ≈ 60–100 ms of release-only lag, scaled from the two measured systems, for "yes" cars; use ~0 for "no" cars. For the S650, use a short lag (≈30–60 ms) because Ford's part is sized for launch shock rather than every shift, and owners describe a damped pedal return rather than a slipping engagement [EST]. Do not use the 0.2–0.5 s Grokipedia figure.

### Gaps
- No orifice size or timing for any target car's valve.
- Whether the Focus ST/Fiesta ST/ND have a restrictor needs either the blocked forum threads or a parts-catalogue diagram (Ford clutch-line part numbers listing a "valve" or "damper").

---

## 4. BeamNG mod verification (official repository and beamng.com forum)

### Takeaway
Every target-car entry on the official BeamNG repository turned out to be an Automation (car-designer game) export: an approximate body with generated physics, not a rip, but not a faithful replica either. These are the FK8 Type R, 11th-gen Civic, "Festia ST", ND MX-5, S2000 (two) and NA MX-5. The beamng.com forum adds nothing better for any target car, apart from an MX-5 engines-and-transmissions pack that puts the ND 2.0 engine and 6MT into the Hirochi CCF. Every true-shaped FL5, FK8, Focus ST, Fiesta ST, 986, DC5/RSX, EP3, GR86 and S650 mod lives only on re-upload sites or behind paid Boosty/Patreon tiers. So round 2's "none found" verdicts stand, now checked against the repository itself.

### Cited Findings
All repository pages below are in category "Mods › Automation" (read from each page's breadcrumb).

- **Civic Type R FK8:** "Honda Type R Collection" v2.1 by Ewanc, first release 26 Jul 2018, last update 2 Aug 2018, 50,647 downloads, 5.00★ from 4 ratings. It contains a 2018 Civic Type R (306 hp 2.0T, 1,400 kg) and a 2002 NSX-R; the author says he "gathered 1000's of real world stats". It is eight years old, with no update since 0.13-era BeamNG — [repo 4700](https://www.beamng.com/resources/honda-type-r-collection.4700/)
- **Civic Type R FL5:** no repository or forum mod. In the forum thread "Honda Civic Type R mods?" (Feb 2024–Mar 2025), users say the only FL5 versions are on Modland, "leaked mods… a no-go" — [forum 96753](https://www.beamng.com/threads/honda-civic-type-r-mods.96753/). Re-uploads only: Modland "23' Honda Civic Type R", modsgaming FL5 v1.0 (0.34), mod-nest FL5 V2.0, CrashMods FL5 pack — [Modland](https://www.modland.net/beamng.drive-mods/cars/23honda-civic-type-r.html); [mod-nest](https://mod-nest.org/beamng/mods/beamng-honda-civic-type-r-fl5-v2-0)
- **Civic Si FE1 / 11th gen:** "All New Honda Civic Gen 11" v1.1 by BRIGHT, marked **Outdated**. First release 18 May 2021, last update 19 Aug 2021, 14,369 downloads, 1 rating. Tagline "Civic 2022 VTEC 1.5 Turbo and Tuned (400 hp)", so not an Si and with no 6MT claim — [repo 18205](https://www.beamng.com/resources/all-new-honda-civic-gen-11.18205/). Round 2's ext-z WIP 11th-gen Covet remains the only serious project.
- **Focus ST Mk3:** forum "WIP - 2013 Ford Focus" by LegitDejan, started 9 May 2023. A first-time modder planned S/SE/SEL/Titanium/**ST** trims for "September to November" 2023; the thread is two pages and no release was found — [forum 92101](https://www.beamng.com/threads/2013-ford-focus.92101/). Re-upload only: "Ford Focus ST (DYB) 2013" — [Modland](https://www.modland.net/beamng.drive-mods/ford-focus-st-dyb-2013.html)
- **Fiesta ST:** "Doferto Festia ST" (Beta) by Martin.S, Automation, 23 Mar 2020, 764 downloads, tagline "Ford Fiesta ST 2020", i.e. a **Mk8** replica, not the Mk7 — [repo 11740](https://www.beamng.com/resources/doferto-festia-st.11740/). Re-uploads only: Modland "Ford Fiesta ST (MK8) v3.70", "Ford Fiesta ST V1.0", "2012-2017 Ford Fiesta Release" — [Modland Fiesta search](https://www.modland.net/beamng.drive-mods/search/ford-fiesta)
- **Porsche 986 Boxster:** no repository or forum mod. Re-uploads: "Porsche Boxter S (986) v1.0 (0.38.x)" on vgtimes and Modland, plus an older v1 for 0.20.2 — [vgtimes](https://vgtimes.com/games/beamng.drive/files/96625-porsche-boxter-s-986-v1-0-0-38-x.html). The forum "Volcanic Boxer" (techaaiden2, Dec 2022) is a fictional Automation car inspired by the GR86/Boxster, with 7-speed manual trims — [forum 89379](https://www.beamng.com/threads/volcanic-boxer.89379/)
- **Acura RSX / Integra DC5:** no repository or forum mod. The forum "Make an Acura Rsx" (Oct 2022) is only a request — [forum 88602](https://www.beamng.com/threads/make-an-acura-rsx.88602/). Paid options:
  - Kenemation "Honda Integra/Acura RSX DC5 Pack" on Boosty (small fix 3 May 2023); a reddit thread seeks a leak — [Boosty](https://boosty.to/kenemationmods/posts/b2ca1f31-c808-4229-8cb1-d6105e94d02a?locale=en_US) (via search excerpt)
  - 444WORKS "Integra DC5 Type R / RSX" on Patreon — [Patreon](https://www.patreon.com/444works/posts/honda-integra-r-176486865) (via search excerpt)
  - Re-uploads: "RSX revamped DC5 0.38", "Honda Integra DC5 V2.0" — [Modland](https://www.modland.net/beamng.drive-mods/cars/rsx-revamped-dc5.html)
- **Civic EP3:** re-uploads only ("Honda Civic Type-R (EP3) 2001") — [ModsHost](https://modshost.co/beamng/cars/honda-civic-type-r-ep3-2001/)
- **Honda S2000:**
  - "2000 Honda S2000 (AP1)" by xXThunder4323Xx, Automation, 19 Feb 2020, 10,694 downloads, F20C-style 2.0 NA — [repo 11341](https://www.beamng.com/resources/2000-honda-s2000-ap1.11341/)
  - "Donda S2000" (Beta) by "hundred kg thighs johnner", Automation, 27 Aug 2025, 7,232 downloads, 4.00★. The one review praises the handling but says the engine response "feels like an electric" car — [repo 35631](https://www.beamng.com/resources/donda-s2000.35631/)
  - Re-uploads: "Honda S2000 AP1-AP2", CrashMods "S2000 1999 Reworked" — [Modland](https://www.modland.net/beamng.drive-mods/cars/honda-s2000-ap1-ap2.html)
- **Mazda MX-5 ND:**
  - "Mazda MX-5 ND" v1.0 by HadACoolCar, Automation, 5 Dec 2018, 8,010 downloads; a review says "it weighs 1800 kilograms" — [repo 6684](https://www.beamng.com/resources/mazda-mx-5-nd.6684/). Plus round 2's "2018 MX-5 ND 2.0 Skyactiv G-160" (Automation, Jun 2020).
  - Forum "Mazda MX-5 Engines And Transmissions Pack" (Released) by Hell_Raiser_999, 20 Jan 2024. It adds the PE-VPR 2.0 (155 hp, 196 Nm, "2016–2022 MX-5") with **6-speed manual** and 6AT to the **Hirochi CCF** (repo mod), and the BP 1.8 with a 5MT to the vanilla Covet. Sounds are sampled from Forza Horizon — [forum 96378](https://www.beamng.com/threads/mazda-mx-5-engines-and-transmissions-pack.96378/)
  - "Mazda MX-5 'Miata' MK1" (NA) by Tokameda, Automation, Feb 2023, 2.00★ ("doesn't look accurate") — [repo 25448](https://www.beamng.com/resources/mazda-mx-5-miata-mk1.25448/)
- **Toyota GR86:**
  - Forum "IRL Cars Pack Part 2" by Axillarycat457, started 22 Aug 2025. Update 1.1 added a "Toyota GR86 2023" and 1.2 fixed it. The build method is not stated; the author takes requests "if I have the vehicle body" — [forum 106122](https://www.beamng.com/threads/irl-cars-pack-part-2-final-update.106122/)
  - Paid Kenemation "GR86 & BRZ" pack; reddit leak-request threads — [r/bngmods](https://www.reddit.com/r/bngmods/comments/14xz1vw/anyone_got_the_gr86_and_the_brz_pack_from/)
  - Re-uploads: "Toyota GR86 (FL) 3.4/3.7" — [Modland](https://www.modland.net/beamng.drive-mods/cars/toyota-gr86-fl-2.html)
- **Mustang S650:** no beamng.com thread. The Nexus Mods page "2025 Mustang S650 (V2.3.1 0.39 RoyalRenderings)" was uploaded 11 Aug 2026 by "bigblacklatina67", not by Royal Renderings. It lists "This author has not credited anyone else in this file" and has 24 endorsements, so it is a re-upload of Royal Renderings' mod — [Nexus 411](https://www.nexusmods.com/beamngdrive/mods/411). Other copies are on Modland and BeamNG Land — [BeamNG Land](https://beamngland.com/mod.php?id=60)

### Inferences
- Automation exports carry Automation's generic suspension and drivetrain physics: a fictional engine tuned to rated power, auto-generated gearing and a body that only approximates the real shape. Ewanc's FK8 author claims real-stat tuning, but every one of them needs the same ratio, final-drive and steering-lock patching as a vanilla stand-in, and most predate the 0.30+ physics changes. They are no better a base than the vanilla Vivace/Covet/BX or the Hirochi CCF. **Exception:** the Hirochi CCF plus Hell_Raiser_999's PE-VPR 6MT pack is the closest ND MX-5 drivetrain available from forum sources.
- The Kenemation (DC5, GR86/BRZ) and 444WORKS (DC5) paid mods are the only known true-shape options for those cars outside re-upload sites. Their provenance and physics quality were not verified.

### Gaps
- No version of any Automation export was test-loaded in 0.40. Whether the 2018–2021 ones still spawn is unknown.
- Kenemation/444WORKS content and Royal Renderings' original S650 distribution page (Patreon/Discord) were not reachable.

---

## 5. Updated per-car table and mod table

### Takeaway
Measured stock pedal forces now exist for 8 of the target variants: FL5 (round 2), DC5/K20 Type R, AP1, AP2, ZN6, ZN8, ND RF and ND soft top. The Mustang, Ford STs, 986, BMWs and AE86 remain estimates. No target car has a good BeamNG mod on the official repository or forum except the BMWs (round 2).

### Cited Findings
- Every number in the tables below is cited in sections 1–4, or in round 1/round 2 where marked "R1"/"R2".

### Inferences

**Per-car peak pedal force (stock)**

| Car | Peak pedal force, N | Source | Confidence |
|---|---|---|---|
| Civic Type R FL5 | 117 (111 plateau) | DE5 load cell, R2 [MEAS-owner] | Medium |
| Civic Type R FK8 | 115–130 EST | M&M boilerplate only; FL5 proxy | Low |
| Civic Si FE1 | 95–115 EST | R2 estimate | Low |
| Integra Type R DC5 / RSX-S (K20) | 157 (16 kgf) | ATS dev-car [MEAS-vendor] | Medium |
| Civic EP3 (K20A2) | ~157 inferred | DC5 row, same K20 family | Low |
| Honda S2000 AP1 | 157–167 | ATS 16 kgf; HKS 167 [MEAS-vendor] | Med-High |
| Honda S2000 AP2 | 147 | HKS [MEAS-vendor] | Medium |
| Mazda MX-5 ND soft top | 120 | R Magic push-pull [MEAS-shop] | Medium |
| Mazda MX-5 ND RF (series 3+) | 110 | R Magic [MEAS-shop] | Medium |
| Mazda MX-5 NA/NB | 177 (18 kgf), outlier | Maruha hook tester, gen unstated | Low |
| Toyota GR86 / BRZ ZN8/ZD8 | 143 | HKS [MEAS-vendor] | Medium |
| Toyota 86 / BRZ ZN6/ZC6 | 93–103 | ATS 9.5, Trust 9.6 kgf, HKS 103 | High |
| Toyota AE86 | 90–120 EST | none found | Very low |
| Mustang GT S650 | 130–160 EST | spring 130 lb/in only (R1) | Low |
| Focus ST Mk3 | 110–130 EST | none found | Low |
| Fiesta ST Mk7 | 90–110 EST | none found | Low |
| Porsche 986 Boxster S | 160–200 EST | owners: S heavier than non-S | Low |
| BMW E36 M3 | 130–150 EST | none found | Low |
| BMW E30 | 120–150 EST | none found | Very low |
| Calibration: FD3S / CP9A / SW20 | 147 / 157 / 147 | ATS [MEAS-vendor] | Medium |

Notes:
- Japanese vendor readings agree within about ±10% where two or more exist.
- None states pad position or press/release branch. Treat them as the press-branch peak for the round-2 parametric model.
- The round-2 FL5 curve shape (plateau from ~58% travel, ~2% drop-off) is the best template for scaling the Honda rows. Scale it ×1.34 for DC5/AP1 and ×1.26 for AP2 [derived].

**CDV per car (for the sim's release-lag term)**

| Car | CDV / restrictor | Source |
|---|---|---|
| FL5 / FE1 / FK8 | Yes, slave CDV + damper | R1 CivicXI (99 vs 62 ms) |
| S2000 AP1 / AP2 | No / yes (from MY04) | R1 S2KI, Hybrid Racing |
| DC5/EP3 02–04 vs 05–06 RSX | No vs restrictor slave | R1 Hybrid Racing |
| 86/BRZ ZN6 (and ZN8) | Yes, in master cylinder | FT86Club; Clutch Masters (R1) |
| E36 M3 3.2 (96–99) | Yes ("lock valve") | UUC |
| E36 M3 3.0, other E36, E30 | No | UUC (E30 inferred) |
| Mustang S550 / S650 | Probable "peak torque limiter" elbow | TSB 22-2302; Mustang7G |
| Focus ST, Fiesta ST, ND, 986, AE86 | Unconfirmed | threads blocked |

**Mod table**

| Car | Mod | Link | Quality |
|---|---|---|---|
| Civic Type R FK8 | Honda Type R Collection 2.1 (Ewanc, 2018) | [repo 4700](https://www.beamng.com/resources/honda-type-r-collection.4700/) | Automation export, old, 5★ |
| Civic Type R FL5 | None official; re-uploads only | [forum 96753](https://www.beamng.com/threads/honda-civic-type-r-mods.96753/) | Leaked/unverified |
| Civic Si FE1 | All New Honda Civic Gen 11 (BRIGHT, 2021) | [repo 18205](https://www.beamng.com/resources/all-new-honda-civic-gen-11.18205/) | Automation, Outdated, not Si |
| Focus ST Mk3 | 2013 Ford Focus WIP (LegitDejan, 2023) | [forum 92101](https://www.beamng.com/threads/2013-ford-focus.92101/) | Unreleased WIP |
| Fiesta ST | Doferto Festia ST (Martin.S, 2020) | [repo 11740](https://www.beamng.com/resources/doferto-festia-st.11740/) | Automation, Mk8 not Mk7 |
| Porsche 986/987 | None official; 986 re-upload only | [vgtimes](https://vgtimes.com/games/beamng.drive/files/96625-porsche-boxter-s-986-v1-0-0-38-x.html) | Unverified re-upload |
| Acura RSX / DC5 | Kenemation DC5 pack (paid); 444WORKS | [Boosty](https://boosty.to/kenemationmods/posts/b2ca1f31-c808-4229-8cb1-d6105e94d02a?locale=en_US) | Paid, unverified |
| Civic EP3 | None official; re-uploads only | [ModsHost](https://modshost.co/beamng/cars/honda-civic-type-r-ep3-2001/) | Unverified |
| Honda S2000 | 2000 S2000 AP1 (2020); Donda S2000 (2025) | [repo 11341](https://www.beamng.com/resources/2000-honda-s2000-ap1.11341/); [repo 35631](https://www.beamng.com/resources/donda-s2000.35631/) | Automation exports |
| Mazda MX-5 ND | MX-5 ND (2018) + ND 2.0 G-160 (2020) | [repo 6684](https://www.beamng.com/resources/mazda-mx-5-nd.6684/) | Automation, old |
| Mazda MX-5 ND (drivetrain) | MX-5 Engines & Transmissions Pack for CCF | [forum 96378](https://www.beamng.com/threads/mazda-mx-5-engines-and-transmissions-pack.96378/) | Good base; Forza-sampled audio |
| Toyota GR86 | IRL Cars Pack Part 2 GR86 (2025); Kenemation paid | [forum 106122](https://www.beamng.com/threads/irl-cars-pack-part-2-final-update.106122/) | Build method unstated |
| Mustang S650 | Royal Renderings S650 v2.3.1 (re-upload) | [Nexus 411](https://www.nexusmods.com/beamngdrive/mods/411) | Re-upload, no credits |
| Mustang S550 | GenexixsCz S550 (R2) | [forum 54863](https://www.beamng.com/threads/ford-mustang-s550-2015-present.54863/page-43) | Forza/CSR2 models |

### Gaps
- **Still needed:**
  - One instrumented pedal sweep on the user's own 2026 S650 GT at 12.7 mm steps, press and release. It remains the only way to anchor the Mustang row.
  - Any absolute number for the Focus ST, Fiesta ST, 986 and E36/E30. Every candidate source was a blocked forum.
- **Sources that could close remaining gaps but were blocked or image-only:**
  - focusst.org, fiestastforum, miata.net, planet-9 and s2ki (Cloudflare/JavaScript walls or network bans).
  - The X FD2 gauge post (values only in images).
