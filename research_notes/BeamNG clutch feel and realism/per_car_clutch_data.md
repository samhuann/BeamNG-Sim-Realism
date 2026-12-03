# Per-car clutch pedal data (effort, travel, bite, band, CDV, flywheel, feel) for BeamNG/MOZA tuning

Labeling convention used throughout: **[OEM]** = manufacturer spec or press material; **[MAG]** = magazine/road-test reviewer; **[MEAS]** = an instrumented or owner measurement with a stated method; **[OWNER]** = owner anecdote without a measurement; **[VENDOR]** = aftermarket seller claim (marketing); **[EST]** = my estimate, with reasoning given. "(via search excerpt)" means the claim came from a search-engine excerpt of that page because the page itself blocked direct fetching (403/429/tollbit redirect); treat those as one step less verified.

Bite-position convention for the tables: fraction of pedal travel measured **from the top** (0 = pedal fully up, 1 = floor). A "high" bite is a small number. Band width is the fraction of total travel over which the clutch goes from first drag to full lock-up.

---

## 1. Published or measured clutch pedal effort and pedal travel

### Takeaway
No OEM or major magazine publishes clutch pedal force or travel for any car on this list. The only hard numbers are a few owner measurements (mostly Porsches and a Corvette), industry design targets (about 85–125 N, 110–160 mm of travel), and the spring rates of the S650 Mustang's over-center assist spring. Every per-car effort and travel figure in the summary table is therefore an estimate anchored to those references plus the qualitative consensus from reviews.

### Cited Findings

**Industry baselines (useful anchors for every estimate)**
- [MEAS/industry] LuK (Schaeffler) 2006 symposium: a pedal load of about 110 N is achievable for engine torques up to 500 Nm with current passenger-car pedal travels of 120–160 mm; loads below 110 N are wanted for 400–500 Nm applications — [LuK Symposium 2006, Clutch and release system](https://www.schaeffler.com/remotemedien/media/_shared_media/08_media_library/01_publications/schaeffler_2/symposia_1/downloads_11/02_Clutch_and_release_system.pdf) (via search excerpt)
- [Study] Comfort window: 100–125 mm separation distance with an engagement-point force of 85–100 N "can satisfy the requirements of vehicle driving comfort better" — [Springer, Analysis of the Influence of Clutch Pedal to Vehicle Comfort](https://link.springer.com/chapter/10.1007/978-3-642-33744-4_2) (via search excerpt)
- [Study] 1997 clutch-comfort study: peak force at end of travel averaged about 32% above the force just before disengagement (i.e., an end-of-travel rise) — [Measurement of the Comfort of Automobile Clutch Pedal Actuation (1997)](https://hcdstudios.com/wp-content/uploads/2019/08/gb1997mot.pdf) (via search excerpt)
- [OWNER] StandardShift forum: one member puts passenger-car clutch force at 20–40 lb (89–178 N); another guesses 40–120 lb for stock clutches — shows how unreliable unmeasured guesses are — [StandardShift](https://www.standardshift.com/forum2/viewtopic.php?t=19143)

**Owner measurements found (the only per-car numbers)**
- [MEAS, owner, bathroom scale + 12-in PVC pipe] 981 Cayman GT4 stock: **65 lb (~289 N)**; 2005 Corvette (C6), same method: **35 lb (~156 N)** "maxed out"; GT4 after helper-spring modification: "just under 30 lb" (~133 N). User "Car 6" — [Rennlist GT4 thread](https://rennlist.com/forums/gt4-spyder/1160095-aftermarket-clutch-option-for-lighter-pedal-effort.html)
- [OWNER] Same thread: GT4 helper spring needs ~125 lb to reach lock-pin position; 911 helper spring 165 lb; another owner calls the GT4 "one of the lightest-to-operate clutches" he has owned, contradicting the 65 lb reading — [Rennlist GT4 thread](https://rennlist.com/forums/gt4-spyder/1160095-aftermarket-clutch-option-for-lighter-pedal-effort.html)
- [MEAS, owner, luggage scale] Porsche 928 GTS: **8.3 kg (18.3 lb, ~81 N)**; pedal location and peak/floor not stated — [Rennlist 928 thread](https://rennlist.com/forums/928-forum/1482165-clutch-pedal-leg-force.html)
- [OWNER, secondhand] Stock Mustang GT clutch "about 45 lb" (~200 N); generation not specified, other posters guessed lower — [Stangnet](https://stangnet.com/mustang-forums/threads/is-the-clutch-suppost-to-be-that-stiff.814611/)
- I found **no** luggage-scale/fish-scale measurement for any S650, S550, Civic Si FE1, Type R FL5, Focus ST, Fiesta ST, 986 Boxster S, K20, S2000, ND, GR86, E36/E30, or AE86 (searched forums and general web).

**S650 Mustang GT (MT-82-D4) — assist-spring data (the only quantitative pedal-mechanism data for any car here)**
- [VENDOR] "Your 2024+ Mustang comes with a **130 lb/in** clutch assist spring installed from the factory"; it "is what causes such a vague and disconnected clutch pedal feel… a non-linear and sometimes confusing pedal feel"; removing it without replacement makes the clutch "far too heavy especially if your Mustang is daily driven." Replacement spring is 35 lb/in; fits 2024–2026 GT and Dark Horse — [Steeda 555-7033](https://www.steeda.com/steeda-555-7033-ford-mustang-clutch-spring-assist)
- [VENDOR] Pedal geometry: the pedal travels in an arc with the assist spring mid-travel; the spring compresses first and then extends after the first ~30 degrees of travel — [Steeda 555-7033](https://www.steeda.com/steeda-555-7033-ford-mustang-clutch-spring-assist); [Steeda 2016 test](https://www.steeda.com/2016/04/29/test-steeda-mustang-clutch-assist-spring-great-results/)
- [VENDOR, subjective] On a 2014 S197 test car the stock spring was **185 lb/in**; with it the pedal felt "easy, then slightly stiffer, then easy again at the bottom of travel"; the 35 lb/in spring made mid-travel pressure more uniform with a modest overall change. Steeda says 2015+ S550s have a lighter clutch than the S197. No force numbers or graphs were published — [Steeda 2016 test](https://www.steeda.com/2016/04/29/test-steeda-mustang-clutch-assist-spring-great-results/)
- [OWNER] Two S650 owners on a Steeda-sponsored thread call the spring "a significant change in the feel"; no measurements — [Mustang7G thread](https://www.mustang7g.com/forums/threads/improve-your-s650s-clutch-feel-with-the-steeda-clutch-spring-assist-555-7033.177764/)

**S650 GT effort/travel, qualitative [MAG] (all via search excerpts)**
- Motor1: "progressive, tractable clutch pedal" — [Motor1](https://www.motor1.com/reviews/678478/2024-mustang-gt-review/)
- AutoGuide: Ford "made huge strides with the clutch pedal," with **fairly long travel** but smooth actuation and a clear bite point — [AutoGuide](https://AutoGuide.com/auto/manufacturers/ford/2024-ford-mustang-gt-review-first-drive-44607091)
- Motor Authority: "firm but not overly heavy" — [Motor Authority](https://www.motorauthority.com/news/1140297_2024-ford-mustang-gt-test-drive-review)
- Cars.com: "requires some effort, it's not overly heavy" — [Cars.com](https://www.cars.com/articles/is-the-2024-ford-mustang-gt-a-good-sports-car-6-pros-3-cons-475970)
- Autotrader.ca: "heavy-ish clutch pedal that relays what's happening" — [Autotrader.ca](https://www.autotrader.ca/editorial/expert-reviews/ford/mustang/2024-ford-mustang-gt-review-and-video/)
- SlashGear: "well-weighted," "reasonably soft," clear take-up point — [SlashGear](https://www.slashgear.com/1564488/2024-ford-mustang-gt-premium-review/)
- The Autopian: the S550 had "a weird, almost compound bow-like clutch pedal"; the S650's was reworked "to feel all natural" — [The Autopian](https://theautopian.com/the-2024-ford-mustang-gt-is-the-fast-agile-v8-coupe-youve-always-wanted)

**S550 MT-82 (contrast)**
- [OWNER] "The clutch felt heavy and the bite point is very vague"; the Steeda spring "was plenty of an upgrade" — [Mustang6G "numb" thread](https://www.mustang6g.com/forums/threads/would-you-say-the-mt-82-clutch-feel-is-numb-compared-to-other-cars.154057/)
- [MAG/press] 2018+ GT: the twin-disc clutch raises torque capacity while reducing the force needed on the pedal — [Ford Authority](https://fordauthority.com/2017/11/the-ford-mustang-gts-six-speed-manual-transmission-is-new-and-improved-for-2018/amp) (via search excerpt)
- [OWNER] Aftermarket McLeod RST twin-disc "feels almost lighter than stock" — [Mustang6G McLeod RST review](https://www.mustang6g.com/forums/threads/mcleoud-rst-review-fixing-the-mt82.186876/)

**Honda Civic Si (FE1) and Type R (FL5)**
- [MAG] Civic Si: "just-right effort… easy to modulate with a broad engagement zone" — [J.D. Power 2022 Civic Si](https://www.jdpower.com/cars/expert-reviews/2022-honda-civic-si-review-update) (via search excerpt)
- [MAG] Type R FL5: "clutch pedal is light"; "light with a well-defined bite point"; "traffic driving doesn't become too tiresome" — [SlashGear 2025 CTR](https://www.slashgear.com/2022028/2025-honda-civic-type-r-review/); [WapCar FL5](https://www.wapcar.my/news/review-2024-honda-civic-type-r-fl5--bonafide-everyday-superstar-but-why-do-we-miss-the-fk8-77411); [CarSifu FL5](https://www.carsifu.my/car-reviews/honda-civic-type-r-fl5-ride-on-the-wild-side) (via search excerpts)
- [MAG] Lighter flywheel makes the pedal feel "more feathery" — [Canadian Auto Review](https://canadianautoreview.ca/review-2023-honda-civic-type-r) (via search excerpt)

**Ford Fiesta ST (Mk7)**
- [MAG] 2014 Fiesta ST: "The pedal itself is incredibly light"; "about an inch and a half of travel at the top of the pedal that doesn't really do anything… the clutch gives you everything at once" (reviewer never fully adapted). Note: the article does not name the pedal explicitly in the "light" sentence, but it follows the clutch discussion — [IBTimes 2014 Fiesta ST](https://ibtimes.com/2014-ford-fiesta-st-review-raucous-hot-hatch-video-1643666)
- [MAG] evo: "precise but light clutch" (may refer to the Mk8; page generation not confirmed) — [evo Fiesta](https://evo.co.uk/ford/fiesta/ride-and-handling) (via search excerpt)
- [MAG] Ward's: one gripe was a **stiff** clutch pedal that became tiring over a few hours of back-road driving — [WardsAuto](https://www.wardsauto.com/news/archive-wards-fiesta-st-strikes-balance-between-power-handling/783897/) (via search excerpt) — contradicts IBTimes
- [MAG] Digital Trends: balance between heft and lightness, well-spaced throw — [Digital Trends 2015 Fiesta ST](https://digitaltrends.com/cars/2015-ford-fiesta-st-review) (via search excerpt)
- [OWNER] Removing the factory clutch assist spring made the pedal heavier but more consistent and shortened effective travel; with the spring the bite point felt "undefined and inconsistent" and the pedal non-linear — [Fiesta ST Forum, Clutch Spring Removal Experience](https://www.fiestastforum.com/goto/post?id=209552) (via search excerpt; direct fetch 403)

**Porsche 986 Boxster S**
- [OWNER] "The 986 had the stiffest clutch of any in the last 8 yrs in the Pcar line"; "the 996 is a tad lighter than the 986" — [Rennlist 997 clutch feel thread](https://rennlist.com/forums/997-forum/167162-clutch-feel-in-997s.html) (via search excerpt)
- [OWNER] Test drive after air-cooled cars: "steering, clutch and go pedal were all heavy and a bit numb" — [Pelican Parts](https://forums.pelicanparts.com/10279201-post11.html) (via search excerpt)
- [OWNER] PCA tech: "some Boxsters are just like this" (heavy pedal) and owners go tens of thousands of miles with it and a functioning clutch — [Rennlist 2003 Boxster S heavy clutch](https://rennlist.com/forums/boxster-and-boxster-s-986-forum/1150556-2003-boxster-s-heavy-clutch.html) (via search excerpt)
- [OWNER] A broken over-center clutch assist spring makes the pedal heavy (996 thread; same pedal concept) — [Rennlist 996 thread](https://rennlist.com/forums/996-forum/343297-improved-clutch-action-dramatically-32.html) (via search excerpt)

**K20 (RSX Type-S / EP3)**
- [MAG] 2005 RSX: "The clutch is smooth and light" — [Autoblog 2005 RSX](https://www.autoblog.com/2004/11/06/2005-acura-rsx-in-the-autoblog-garage-day-2/) (via search excerpt)
- [OWNER] Comparing a 2003 Acura CL-S 6MT to an RSX Type-S, the owner rated the RSX-S clutch better on "stroke, feel, precision, engagement"; the CL-S clutch was light with a high engagement point — [Acurazine](https://acurazine.com/forums/2g-cl-2001-2003-50/interesting-review-2003-6-speed-cl-s-434289) (via search excerpt)

**Mazda MX-5 ND, Toyota GR86**
- [MAG] ND: "light and linear" (Autoblog); "light and communicative" (Jalopnik); "progressive and easy" take-up (Yahoo long-term); "effortless clutch" (Consumer Reports) — [Autoblog](https://www.autoblog.com/buy/2016-Mazda-MX_5+Miata/review/); [Jalopnik](https://jalopnik.com/the-2016-mazda-miata-will-save-the-sports-car-1707333736); [Yahoo](https://autos.yahoo.com/2016-mazda-mx-5-miata-205000131.html); [Consumer Reports](https://www.consumerreports.org/mx-5-miata/2016-mazda-mx-5-miata-review) (via search excerpts)
- [MAG] GR86: clutch "light" while offering feel; "pedal effort that won't fatigue your leg too badly in traffic" — [Autoblog road test](https://www.autoblog.com/2022/04/26/2022-toyota-gr86-road-test/); [Autoblog review](https://www.autoblog.com/buy/2022-Toyota-GR86/review/) (via search excerpts)

**Others**
- I found no effort/travel descriptions specific enough to quote for the E36 M3, E30, AE86, S2000, or Dark Horse TR-3160 beyond those in later sections.

### Inferences
- Converting the few measurements: 289 N (GT4), 156 N (C6 Corvette), 133 N (GT4 with modified spring), 81 N (928 GTS) span the plausible range for this list. The bathroom-scale/PVC method probably reads high relative to the luggage-scale method, so the two sets should not be mixed when ranking.
- Industry targets (85–125 N at engagement, 120–160 mm travel) are the best prior for any car without a measurement. Light-clutch cars in reviews (ND, Fiesta ST, GR86, RSX-S) most likely sit at or below the low end (about 70–100 N); "firm"/"heavy" cars (S650/S550, 986 Boxster S) likely sit at 140–200 N.
- The S650 over-center assist spring (130 lb/in, softer than the 185 lb/in S197 spring) implies a force curve that rises in the first third, peaks mid-travel and falls toward the floor. That "hump then drop-off" is exactly what reviewers and owners describe as the S550's "compound bow" feel, and a sim pedal profile for the Mustang should include it.
- Relative ranking lightest to heaviest (qualitative consensus, not measured): ND Miata < Fiesta ST ≈ AE86 ≈ GR86 ≈ RSX-S/EP3 < Civic Si FE1 < Type R FL5 ≈ Focus ST ≈ S2000 < E36 M3 ≈ E30 < S650 GT < S550 GT < 986 Boxster S. Confidence is medium for the ends of the list and low for the middle.

### Gaps
- No published or measured force or travel exists, as far as I could find, for any of the twelve target cars. A luggage-scale or fish-scale test on the user's own 2026 GT (force at 25/50/75/100% travel plus travel with a tape measure) would be the single most valuable data point.
- Car and Driver, Motor Trend and Road & Track test sheets do not list clutch effort; I found no European (auto motor und sport, ADAC) pedal-force data for the Focus ST or Fiesta ST.
- The planet-9 "Heavy Clutch" Boxster thread (which a search excerpt suggested contained Boxster S/335xi/Outback luggage-scale readings of about 8/10/6 lb) redirected to a paywall (tollbit) and could not be verified; those numbers are excluded.

---

## 2. Where the bite point sits and how wide the engagement band is

### Takeaway
Reviewers and owners agree on a clear split: the Fords (MT-82 Mustangs, Focus ST, Fiesta ST) bite high with a narrow or vague band, the Hondas (Civic Si, Type R) and the ND Miata bite mid-travel with a broad, progressive band, and the GR86 bites in a noticeably tighter window than the Miata or Civic Si. None of this is measured. The only percentage figures are a buyer's guide saying "middle third" for the Type R and one owner saying it starts to engage around 50% of travel.

### Cited Findings

**Mustang S650/S550 (MT-82)**
- [OWNER] UK right-hand-drive Mach 1 owner: "Mine is right at the top of the pedal travel"; another poster argues a high bite lets you "stab down… and get to shifting faster" — [Mustang6G Tremec bite thread](https://www.mustang6g.com/forums/threads/tremec-and-clutch-biting-point.161667/page-3) (note: Mach 1 uses the TR-3160, not the MT-82)
- [OWNER] S550 MT-82: "the bite point is very vague" — [Mustang6G "numb" thread](https://www.mustang6g.com/forums/threads/would-you-say-the-mt-82-clutch-feel-is-numb-compared-to-other-cars.154057/)
- [OWNER] Aftermarket McLeod RST twin-disc: "the bite point is very high up" — [Mustang6G McLeod RST review](https://www.mustang6g.com/forums/threads/mcleoud-rst-review-fixing-the-mt82.186876/)
- [MAG] S650: "clear bite point" (AutoGuide), "clear take-up point" (SlashGear), "progressive" (Motor1) — sources in Section 1
- [OWNER, title only] An S650 forum thread asks whether the manual Hill Hold Assist changes the clutch bite point; content not read — [Mustang7G hill hold thread](https://www.mustang7g.com/forums/threads/manual-transmission-hill-hold-assist-changes-clutch-bite-point.158799/)
- [VENDOR] Steeda says the factory spring causes a "vague and disconnected" pedal and "inconsistent engagement feel" — [Steeda 555-7033](https://www.steeda.com/steeda-555-7033-ford-mustang-clutch-spring-assist)

**Civic Si FE1 / Type R FL5**
- [MAG] Si: "broad engagement zone" — [J.D. Power](https://www.jdpower.com/cars/expert-reviews/2022-honda-civic-si-review-update) (via search excerpt)
- [MAG] FL5: bite point "more predictable and broader than before, making it difficult to stall" — [Canadian Auto Review](https://canadianautoreview.ca/review-2023-honda-civic-type-r) (via search excerpt)
- [Buyer's guide] FL5 pedal "should feel consistent and progressive, with engagement occurring in the **middle third** of pedal travel" — [car-articles.co.uk FL5 buyer's guide](https://www.car-articles.co.uk/honda-civic-type-r-fl5-buyer-s-guide/) (via search excerpt)
- [OWNER] 11th-gen thread "Clutch Engages Very High": one owner finds engagement starts around **50% of travel**; owners adjusted the slave pushrod and pedal stop to move it — [CivicXI](https://www.civicxi.com/forum/threads/clutch-engages-very-high.55900/) (via search excerpt)
- [MAG] FL5 "progressive take-up zone that makes smooth launches repeatable" — [SlashGear 2025 CTR](https://www.slashgear.com/2022028/2025-honda-civic-type-r-review/) (via search excerpt)

**GR86 vs Miata vs Civic Si (the only direct three-way comparison found)**
- [MAG] "The short throws rival the iconically good gearboxes of the Mazda Miata and Honda Civic Si, even though the GR86's clutch catches in a **much tighter window** than either of those two" — [Motor1 2022 GR86](https://www.motor1.com/reviews/597481/2022-toyota-gr86-review/) (fetched and confirmed)
- [MAG] The old (first-gen) 86's "bite point was really far back" with an audible "clonk" at full depression; the GR86's clutch is "more intuitive, particularly with takeoffs" — [Jalopnik GR86 first drive](https://jalopnik.com/2022-toyota-gr-86-the-jalopnik-first-drive-1847478881) (via search excerpt)
- [MAG] GR86: "gradual clutch engagement… will pull away from a standstill without complaint" — [Autotrader NZ](https://autotrader.co.nz/car-reviews/2022-toyota-gr86-review) (via search excerpt)
- [MAG] ND: take-up "progressive and easy" — [Yahoo long-term ND](https://autos.yahoo.com/2016-mazda-mx-5-miata-205000131.html) (via search excerpt)

**Focus ST / Fiesta ST**
- [MAG] Focus ST: clutch engages high in the pedal travel, near the top — [IBTimes 2014 Focus ST](https://ibtimes.com/2014-ford-focus-st-review-americas-sweetheart-video-1687640) (via search excerpt)
- [MAG] Focus ST: "very small, tight engagement area" — [video review, Dailymotion](https://www.dailymotion.com/video/x8ph2eq) (via search excerpt)
- [MAG] Focus ST: "especially easy to control and smooth" — [DoubleClutch.ca](https://doubleclutch.ca/?p=8325) (via search excerpt)
- [OWNER] Focus owners (UK forum, generation unclear) say Focuses "are known for having a high bite usually" — [FocusSTOC High Biting Point](https://www.focusstoc.com/threads/high-biting-point-is-this-normal.487129/) (via search excerpt)
- [MAG] Fiesta ST: ~1.5 in (~38 mm) of top travel "that doesn't really do anything," then "everything at once" — [IBTimes 2014 Fiesta ST](https://ibtimes.com/2014-ford-fiesta-st-review-raucous-hot-hatch-video-1643666)
- [OWNER] Fiesta ST pedal is all plastic with no threaded adjuster, so take-up is essentially fixed — [Fiesta ST Forum, adjust pedal height](https://www.fiestastforum.com/threads/adjust-clutch-pedal-height.14354/latest) (via search excerpt)

**S2000**
- [OWNER] AP2: stock clutch "needed quite a bit of pedal travel to engage"; removing the CDV made hard shifts quicker to engage — [S2KI AP2 CDV thread](https://www.s2ki.com/forums/s2000-forced-induction-142/how-many-ap2s-removed-clutch-delay-valve-1175363/) (via search excerpt)
- [OWNER] CDV "creates sort of a 'dull' feel in the clutch vs a crisp engagement"; without it "more direct. Crisp." — [S2KI CDV feel thread](https://www.s2ki.com/forums/s2000-under-hood-22/how-does-slave-cylinder-delay-valve-affect-feeling-clutch-pedal-1190478/)

**Adjustment reference**
- [Guide] NA/NB Miata: one full turn of the master-cylinder pushrod moves engagement about 1/10 in (2.5 mm) — [miata.net clutch adjustment](https://www.miata.net/garage/adjust_clutch/) (older chassis, shown only as a scale reference)

### Inferences
- A "high, narrow" Ford band (Focus ST, Fiesta ST) plus top-of-travel dead zone means: in the sim, put roughly 25–30% top deadzone (free play), then a fast 0→1 engagement over roughly 10–12% of travel.
- "Vague" for the S550 MT-82 probably means the force cue (the over-center spring hump) does not line up with the engagement band, not that the band is especially wide. The S650 reviews suggest Ford reduced that mismatch. For the S650 I estimate a center around 30% from the top with a moderate (~20%) band.
- Honda's "broad" band and the "middle third" guide fit a center around 45–50% from the top with a 25–30% band. The 11th-gen "engages very high" complaint and the "middle third" claim are not necessarily contradictory if the band is wide: drag starts high but full lock-up arrives mid-travel.
- The GR86 band should be set clearly narrower (about 12%) than the ND or Civic Si (about 30%), per Motor1.

### Gaps
- No percentage or millimeter bite measurements exist for any car except the FL5's "middle third" and "about 50%" statements.
- Nothing found on bite position for the 986 Boxster S, E36 M3, E30, AE86, Dark Horse TR-3160, or S2000 AP1.
- The AP2 "needed quite a bit of pedal travel to engage" remark is ambiguous: it could mean a high bite (pedal must come far up) or CDV-induced lag.

---

## 3. Clutch delay valves (CDV), restrictors and dampers, and the community deletes

### Takeaway
The Hondas (11th-gen Si/Type R, AP2 S2000, 2005+ K-series), BMWs (E36 M3 and later) and the 86/BRZ family ship with a CDV or restrictor, and deleting it is a common, cheap mod. The S650 Mustang's hydraulic restrictor is unconfirmed, and its main feel-shaper is the over-center assist spring. The Focus ST and Fiesta ST restrictor situation is murky. The best quantitative data is an owner's high-speed-video test on an 11th-gen Civic: the CDV plus master-cylinder damper add about 99 ms per shift.

### Cited Findings

**Honda 11th-gen (Civic Si FE1, Type R FL5, Integra)**
- [MEAS, owner, ~1000 fps video, one test, 75°F] Clutch fork **initial phase begins full-speed travel at 63 ms stock vs 32 ms deleted** (attributed to the clutch-master-cylinder damper, assumed on both press and release = ~62 ms per shift). The **fork finishes travel in 99 ms stock vs 62 ms deleted** (attributed to the CDV, ~37% faster). The deleted setup is ~58% engaged when the stock one starts moving at full speed. Both settle at the same 0.563 in of fork travel. Estimated total delay of ~99 ms per shift. The author calls the stock feel disconnected and speed-dependent ("variable pedal pressure" at slow speeds) — [CivicXI CDV delete analysis](https://www.civicxi.com/forum/threads/clutch-delay-valve-delete-analysis-and-how-to.62611/)
- [OWNER] FL5 owner: a noticeable jolt on the 1-2 shift as the CDV "releases about a second after the clutch"; the delete eliminated it. A shop owner warns of drivetrain-warranty risk — [CivicXI CDV delete analysis](https://www.civicxi.com/forum/threads/clutch-delay-valve-delete-analysis-and-how-to.62611/)
- [VENDOR] Wunderladen sells a clutch **damper** delete for 2022+ Civic/Integra (FE/FL/DE) — [Two Step Performance](https://www.twostepperformance.com/collections/shifting-upgrades/products/wunderladen-racing-clutch-damper-delete-for-2022-honda-civic-acura-integra-fe-fl-de)
- [OWNER] Type R: "some people's 2nd gear grinds are helped from the delete"; try pedal adjustment and fluid first — [CivicX CTR CDV removal](https://www.civicx.com/forum/threads/ctr-clutch-delay-valve-removal.22065/latest) (via search excerpt)

**S2000**
- [Article] The CDV is built into the **AP2** slave; it "regulates the flow of clutch fluid in one direction" (fast disengage, metered re-engage); an AP1 slave is a direct bolt-on replacement — [S2KI, Demystifying the AP2 Drivetrain](https://www.s2ki.com/?p=4877)
- [VENDOR] "AP1 S2000 Slave Cylinder 46930-S2A-003 (no delay valve)" sold as an AP2 CDV delete — [Hybrid Racing](https://www.hybrid-racing.com/collections/all/products/ap1-s2000-slave-cylinder-no-delay-valve-46930-s2a-003)
- [OWNER] The CDV arrived with MY04 (thread title "MY04-05-06 clutch delay slave cylinder removal") — [S2KI](https://s2ki.com/forums/s2000-under-hood-22/my04-05-06-clutch-delay-slave-cylinder-removal-282205/page23)
- [OWNER] "At high rpm, quick shifts, with a CDV, the clutch will actually slip as it slowly engages"; a moderator says high-rpm slip happens with or without the CDV because of the heavy AP2 flywheel — [S2KI CDV feel thread](https://www.s2ki.com/forums/s2000-under-hood-22/how-does-slave-cylinder-delay-valve-affect-feeling-clutch-pedal-1190478/)

**K-series (K20 RSX / EP3 / 8th-gen Si)**
- [VENDOR] "Many new K-Series cars (05-06 RSX, 06+ Civic Si) use a slave cylinder that has an internal oil restrictor that further slows the movement of the fluid" — [Hybrid Racing clutch release system](https://www.hybrid-racing.com/collections/hide-universal/products/hybrid-racing-clutch-release-system-upgrade-k-swap-eg-dc-ek-02-06-rsx-02-15-civic-04-08-tsx) (via search excerpt; page returned 429)
- [VENDOR] Hybrid Racing's K-series slave that eliminates the valve lists RSX Type-S 2002–2004 as a direct fit — [Hybrid Racing slave](https://www.hybrid-racing.com/products/hybrid-racing-clutch-slave-cylinder-04-08-tsx-02-06-rsx) (via search excerpt)
- [VENDOR] K-Tuned: 2002–2006 RSX, 2002–2005 EP3, 2006–2011 Si, 2012–2015 Si, and 2004–2008 TSX "all have a known issue with their factory clutch master cylinders" — [K-Series Parts / K-Tuned CMC](https://www.kseriesparts.com/KTD-CMC-LHD.html) (via search excerpt)

**BMW (E36 M3, E30, modern)**
- [VENDOR] BimmerWorld sells a "Stainless Steel Clutch Line & CDV Delete – E36 325i/M3, Z3," implying a factory CDV on the E36 M3 — [BimmerWorld](https://www.bimmerworld.com/Driveline-Shifter/BimmerWorld-Stainless-Steel-Clutch-Line-100-23-536-0002.html)
- [OEM part] Genuine BMW clutch delay valve 21522283914 — [ECS Tuning](https://www.ecstuning.com/b-genuine-bmw-parts/clutch-delay-valve/21522283914/)
- [VENDOR] Turner/ECS: the restrictor dulls pedal feedback and slows shifts; stainless lines give "a firmer, more direct pedal" — [Turner E36 M3 clutch](https://www.turnermotorsport.com/BMW-E36-M3-Parts/c-36-bmw-clutch-flywheel)
- [VENDOR/MEAS, platform differs] On a BMW G8x, ECS reports engagement ~42% faster after a CDV delete (**94 ms deleted vs 162 ms stock**) — [ECS G8x CDV Delete](https://www.ecstuning.com/News/_BMW_G8x_Clutch_Delay_Valve_Delete/) (via search excerpt; page 403)
- [OWNER] M2 owner after delete: "The clutch is engaging at the same point in pedal travel every time regardless of how I'm driving" — [SupraMKV CDV removal thread](https://www.supramkv.com/threads/diy-clutch-delay-valve-cdv-removal.18268/post-459169) (via search excerpt)

**86/BRZ/GR86**
- [VENDOR] Clutch Masters' master cylinder for 2013–2025 BRZ/FR-S/86/GR86 is sold as giving a crisper pedal and "removing the factory delay valve" — [Subimods listing](https://subimods.com/products/clutch-masters-clutch-master-cylinders-hydraulics-2013-2025-brz-frs-86) (via search excerpt; page 429)

**Ford Focus ST / Fiesta ST / Focus RS**
- [OWNER] Mk3 **Focus RS**: Ford added "a new clutch line with a restrictor in it" during a recall to soften hard launches; "It's not a delay valve, just a restrictor, and it's in-line on the hydraulic line, near the gearbox end." Removal reportedly improves feel — [FocusRS.org](https://www.focusrs.org/threads/has-anyone-removed-their-clutch-delay-valve.33121/) (via search excerpt; this is the RS, not the ST)
- [OWNER] Fiesta ST forum reply: the Focus ST "does have some in-line flow restrictors"; location not stated — [Fiesta ST Forum, Clutch Line thread](https://www.fiestastforum.com/goto/post?id=48681) (via search excerpt; exact post not verified)
- [OWNER] Ford Owners Club: the CDV in Fords is "a small restrictor in the hydraulic line between master and slave cylinders" giving smoother pull-away — [Ford Owners Club](https://www.fordownersclub.com/forums/topic/75121-ecoboost-clutch/) (via search excerpt; model not specific)

**Mustang**
- [OWNER] S550: a TSB calls the clutch hydraulic elbow a "**Peak Torque Limiter**"; a poster suspects it works like a CDV; nobody in the thread confirmed removing it — [Mustang7G post](https://www.mustang7g.com/forums/goto/post?id=3450392) (via search excerpt; page 403)
- [VENDOR] Steeda quick-release clutch quadrant (555-7006, steeper ramp, less travel, "increases pedal effort slightly") is for cable-clutch Mustangs; S650 fitment not confirmed — [Steeda 555-7006](https://www.steeda.com/steeda-mustang-quick-release-clutch-quadrant-555-7006.html) (via search excerpt)

**Mazda ND, AE86**
- No source confirms whether the ND has a CDV; aftermarket ND lines are sold only as stainless replacements — [Goodridge ND line](https://www.autobarn.net/products/goodridge-goodridge-16-19-mazda-miata-mx-5-nd-clutch-line-t14-669433) (via search excerpt)
- [VENDOR] AE86 is hydraulic; Chase Bays says the stock rubber line "creates poor pedal feel" and offers an *optional* delay valve (implying none stock, unconfirmed) — [Chase Bays AE86](https://www.chasebays.com/products/chase-bays-clutch-line-toyota-ae86-corolla-sr5); [AEU86 forum](https://www.aeu86.org/forum/Thread-Hydraulic-Clutch)

### Inferences
- In BeamNG terms, a CDV is a re-engagement rate limiter (roughly 60–100 ms extra lag per the two timing data sets), not a pedal-force feature. It should be modeled as clutch input smoothing or lag on release only, and left out for "deleted" cars and the AP1 S2000.
- For a 2005 Civic K20 swap, a 2002–04 RSX-S/EP3 slave (or an aftermarket one) gives no restrictor; a 2005–06 RSX-S or 2006+ Si slave adds one, according to the vendor claim.

### Gaps
- Whether the S650 (or Dark Horse) has a hydraulic restrictor or "Peak Torque Limiter" elbow is unconfirmed.
- Focus ST and Fiesta ST restrictor presence is unconfirmed (the Focus RS recall line is documented by owners; the ST is not).
- ND and AE86 CDV status is unconfirmed. E30 CDV status was not found. 986 Boxster S restrictor status was not found.

---

## 4. Flywheel type, clutch type/size, clamp load, hydraulics

### Takeaway
Single-mass flywheels are on the Hondas (FE1 Si and FL5 Type R confirmed by Honda; S2000) and probably the ND, GR86 and AE86. Dual-mass flywheels are on the Mustang GT (2018+ twin-disc plus DMF), Focus ST, Fiesta ST (inferred), 986 Boxster S and E36 M3. The only published clamp load is the S2000's OEM pressure plate at about 1,300 lb.

### Cited Findings
- [OEM] 2022 Civic Si: "A new single-mass flywheel is **26 percent lighter** than the dual-mass unit used in the previous Si," with a **30% reduction in inertia** — [Honda News 2022 Civic Si](https://hondanews.com/en-US/releases/all-new-2022-honda-civic-si-brings-the-passionsets-new-benchmark-for-sport-compact-sedans) (fetched)
- [OEM] 2023 Type R: "a significantly lighter **single-mass flywheel** for quicker revving" — [Honda Info Center 2023 CTR What's New](https://www.hondainfocenter.com/2023/Civic-Type-R/Feature-Guide/Whats-New/) (fetched; no % given)
- [MAG/press] 2018+ Mustang GT MT-82: **twin-disc clutch with a dual-mass flywheel**, GT-specific; 2018 EcoBoost got a different diaphragm spring and cover for better pedal feel — [autoevolution](https://autoevolution.com/news/2018-ford-mustang-gt-features-upgraded-mt82-manual-transmission-121592.html) (via search excerpt)
- [VENDOR] 2018+ Mustang GT pilots the transmission in the flywheel rather than the crank, requiring a clutch redesign vs 2011–17 — [Speedzone](https://speedzone-web.com/en-ca/products/twin-disc-clutch-2018-mustang-gt-5-0l) (via search excerpt)
- [VENDOR] MT82-D4 (2018 update): upsized 1st–4th synchros, revised shift inertia — [CJ Pony Parts](https://www.cjponyparts.com/resources/mt82-transmission-specs) (via search excerpt)
- [VENDOR] Aftermarket twin-disc kits are listed for "2024–2026 GT and Dark Horse," and McLeod RXT kits for "MT82 and TR-3160" — [Steeda/McLeod RXT](https://www.steeda.com/mcleod-6339825hd-mustang-gt-rxt-1200-twin-disc-clutch-kit) (via search excerpt)
- [VENDOR] Focus ST: Clutch Masters' single-mass flywheel "eliminates the OEM Dual-Mass flywheel for the 2013–18 Focus ST" — [Modern Performance / Clutch Masters](https://modernperformance.com/product/clutch-masters-aluminum-or-steel-flywheel-focus-st/13-18-focus-st-drivetrain); OEM-replacement DMF sold as DMF064 — [Phoenix Friction](https://www.phoenixfriction.com/p-29971-dmf064-dual-mass-flywheel-ford-focus-focus-st.aspx)
- [VENDOR] Fiesta ST Mk7: single-mass **conversion** kits list a **228 mm**, 20-spline sprung disc — [Prospeed / Xtreme](https://www.prospeedracing.com.au/Xtreme-Heavy-Duty-Sprung-Organic-Clutch-Kit-w/Single-Mass-Flywheel-Ford-Fiesta-ST-WZ-13-18-KFD22627-1A); [FMIC.eu Xtreme](https://fmic.eu/351944-xtreme-clutch-ford-fiesta-1-6-st-2012-2017-single-mass-wheel-conversion-kfd22627-1a.html)
- [VENDOR] 986 Boxster S: clutch kits are listed "For Dual Mass (OEM) Flywheel" — [FVD](https://www.fvd.net/us-en/FVD116914/986s-00-996-02-sport-clutch-kit-600nm.html); Valeo sells a single-mass conversion — [ECS Valeo SMF](https://www.ecstuning.com/b-valeo-parts/single-mass-flywheel-conversion-kit/835115~val/)
- [OWNER] 986 dual-mass flywheel failure shows as transmission noise at idle, start, shut-off or load shifts (per a cited TSB), not as a heavy pedal — [Rennlist 2003 Boxster S heavy clutch](https://rennlist.com/forums/boxster-and-boxster-s-986-forum/1150556-2003-boxster-s-heavy-clutch.html) (via search excerpt)
- [Article] S2000 flywheel: **AP1 14 lb, AP2 22 lb** (~35% heavier); **OEM pressure plate ~1,300 lb** clamp vs ACT 2,600 lb — [S2KI](https://www.s2ki.com/?p=4877)
- [OWNER] S2000 OEM pressure plate rated ~220 Nm vs ACT ~400 Nm torque capacity — [S2KI CDV feel thread](https://www.s2ki.com/forums/s2000-under-hood-22/how-does-slave-cylinder-delay-valve-affect-feeling-clutch-pedal-1190478/)
- [VENDOR] E36 M3: Turner's flywheels are "direct replacements for the stock **dual-mass** flywheels" — [Turner E36 M3](https://www.turnermotorsport.com/BMW-E36-M3-Parts/c-36-bmw-clutch-flywheel) (via search excerpt)
- [VENDOR] K-series: the RSX Type-S and 2006–2011 Si use six-speed K20A2/K20Z1/K20Z3 clutches; the **2002–2005 EP3 Civic Si uses the K20A3 with a five-speed** and a different clutch — [Hybrid Racing Exedy OE 6-speed](https://www.hybrid-racing.com/products/exedy-oe-clutch-kit-for-02-06-rsx-type-s-06-11-civic-si); [Exedy OE 5-speed](https://www.hybrid-racing.com/products/exedy-oe-clutch-for-02-06-rsx-base-02-05-civic-si) (via search excerpts)
- [VENDOR] Twin-disc clutches generally offer more clamping in a smaller package and a lighter pedal than a large single-disc — [FordMuscle twin-disc article](https://www.fordmuscle.com/news/holding-with-a-vengeance-new-twin-disc-clutch-designs-for-mustangs) (via search excerpt)

### Inferences
- The FE1 Si and FL5 Type R single-mass flywheels plus rev-match produce fast-revving, "feathery" feel; in BeamNG this is engine inertia, not pedal settings.
- The S650 GT very likely carries over the 2018+ twin-disc plus DMF arrangement (same MT82-D4), but I found no Ford document confirming it for 2024+.
- Fiesta ST and Focus ST being DMF from the factory is inferred from the existence of "single-mass conversion" kits.

### Gaps
- OEM clutch disc diameters and clamp loads were not found for the S650 GT, Dark Horse, FE1 Si, FL5, Focus ST, 986 S, RSX-S/EP3, ND, GR86, E36 M3, E30 or AE86.
- Whether the 2002–04 RSX Type-S had a DMF (and 2005–06 a single-mass) is unresolved; listings conflict.
- A reported "18% lighter" FL5 flywheel and "10% quicker" rev-match came from unnamed reviews in search excerpts and could not be pinned to a source.
- ND, GR86, E30 and AE86 flywheel types are not sourced (single-mass is my strong prior).

---

## 5. Rev-matching and launch aids that change how the clutch is used

### Takeaway
The S650 GT, FE1 Civic Si and FL5 Type R all have standard, switchable auto rev-matching, so heel-toe is optional on all three. The Focus ST, Fiesta ST (Mk7), 986 Boxster, K20 cars, S2000, ND, GR86, E36/E30 and AE86 have none.

### Cited Findings
- [Press coverage] S650 GT: rev-matching standard on manual GTs; holds engine rpm when the clutch is engaged — [FordMuscle](https://www.fordmuscle.com/news/ford-preserves-the-manual-transmission-in-2024-s650-mustang-gt/) (via search excerpt)
- [OWNER] S650: one owner says rev matching "made me a sloppy shifter" and turned it off — [Mustang7G post](https://www.mustang7g.com/forums/goto/post?id=3300450) (via search excerpt)
- [OEM] 2022 Civic Si: "For the first time, Civic Si features a rev-matching system directly from the Civic Type R"; blips on detected downshifts; switchable in Sport mode; stated response "430 m/s" (likely a typo for ms) — [Honda News 2022 Si](https://hondanews.com/en-US/releases/all-new-2022-honda-civic-si-brings-the-passionsets-new-benchmark-for-sport-compact-sedans) (fetched)
- [OEM] 2023 Type R: standard rev-matching; the lighter single-mass flywheel makes it "work even better" — [Honda Info Center](https://www.hondainfocenter.com/2023/Civic-Type-R/Feature-Guide/Whats-New/); [Honda press kit](https://hondanews.com/en-US/releases/release-907c81858bdfe231c1cc3d0f70179fdc-2023-honda-civic-type-r-press-kit) (via search excerpt)
- [MAG] Focus ST: Edmunds' track test says a quick clutch engagement is needed for best launch; the car spins its wheels partway through first — [Edmunds track test](https://edmunds.com/car-reviews/track-tests/track-tested-2013-ford-focus-st.html) (via search excerpt)
- [MAG] FL5: progressive take-up makes smooth launches repeatable "even without electronic launch control" — [SlashGear 2025 CTR](https://www.slashgear.com/2022028/2025-honda-civic-type-r-review/) (via search excerpt)

### Inferences
- For sim realism, rev-match should be a toggle on the Mustang, Si and Type R profiles and absent elsewhere. BeamNG has an auto-blip option in some vehicles; otherwise it is a driver-aid choice rather than a pedal setting.

### Gaps
- S650 GT launch control or line-lock interaction with the clutch: not researched in depth. A Ford Performance Mustang Challenge TSB on rev-match exists — [Ford Performance TSB 14](https://performance.ford.com/content/dam/fordracing/series/mustang-challenge/Files/MC%20TSB%2014%208-23-2024%20Rev%20Match_CD003.pdf) — but I did not read it.

---

## 6. Sim-vendor "real car" clutch profiles

### Takeaway
I found no published, measured clutch force curve for any production car on this list from Simucube, Heusinkveld or others. The closest is a Simucube ActivePedal profile tuned by a drift driver to mimic his BMW M2 race car, which is a racing clutch and much heavier than any road car here.

### Cited Findings
- [Sim vendor] Mika Keski-Korpi's BMW M2 race-car clutch profile: preload ~**9.67 kg (~95 N)**, flat curve from mid-travel onward, maximum **40.7 kg (~399 N)**, **49.9 mm** pedal travel, no damping (his real clutch is "very responsive"). Another row lists 41 mm and 6.89 kg max, but which pedal it belongs to is unclear — [Simucube article](https://simucube.com/?p=61473) (via search excerpt; direct fetch returned a generic page)
- [Sim vendor] The Simucube Co-Pedal clutch uses an "Arc" profile creating an S-shaped force curve "to replicate the authentic feel of a clutch with a distinct bite point" — [Simucube Co-Pedal](https://simucube.com/?p=63673) (via search excerpt)
- [Docs] Simucube Tuner supports Linear/Squared/S-curve presets and user-added control points on the force curve — [Simucube Tuner changelog](https://docs.simucube.com/Tuner/Changelog.html) (via search excerpt)

### Inferences
- The universal real-car clutch shape (also the Simucube "Arc" idea) is: force rises from a preload, peaks somewhere between 40–70% of travel as the diaphragm spring goes over center (and, on the Mustang and Porsche, as the over-center assist spring flips), then drops toward the floor, with a hard rise at the end stop (about +30% per the 1997 study). On a passive load-cell or spring pedal like a MOZA, the force shape is set by the hardware spring, so realism mostly comes from the **input mapping**: top deadzone (free play), where the engagement band sits, and how wide it is.

### Gaps
- No vendor profile found for an S650, Civic, Focus/Fiesta ST, Porsche 986, S2000, ND, GR86, E36/E30 or AE86.
- MOZA's pedal software capabilities were not researched here.

---

## 7. Cross-car summary table (for plotting and sim tuning)

### Takeaway
Almost every number below is my estimate (marked EST). Each is anchored to the industry range (85–125 N, 120–160 mm), the few owner measurements, and the review consensus in Sections 1–2. Qualitative descriptors and CDV/flywheel columns are sourced where marked. Treat effort and travel as relative-ranking values for plotting, not absolutes.

### Cited Findings
- Sources for each cell are in Sections 1–5. The cells labeled OEM/MAG/OWNER/VENDOR are cited there; EST cells are my reasoning (see Inferences).

### Inferences

Bite = center of the engagement band, as a fraction of travel from the top. Band = width as a fraction of total travel.

| Car | Peak effort, N | Travel, mm | Bite (from top) | Band width | CDV / restrictor | Flywheel | Feel descriptors (source type) | Confidence |
|---|---|---|---|---|---|---|---|---|
| 2024–26 Mustang GT S650, MT-82-D4 | 130–160 EST | ~150 EST ("fairly long" MAG) | 0.30 EST | 0.20 EST | Unconfirmed; S550 has "Peak Torque Limiter" elbow (OWNER) | DMF, twin-disc (2018+ GT, inferred for S650) | Firm-moderate, progressive, clear bite (MAG); over-center 130 lb/in spring hump (VENDOR) | Low (numbers), Med (feel) |
| S550 GT MT-82 (contrast) | 150–190 EST (~200 N "45 lb" OWNER, gen unclear) | ~150 EST | 0.25 EST (high, OWNER) | 0.25 EST (vague) | "Peak Torque Limiter" elbow per TSB (OWNER) | 2015–17 single-disc; 2018+ twin-disc + DMF (press) | Heavy, vague, numb, "compound bow" pedal (OWNER/MAG) | Low |
| Dark Horse TR-3160 (contrast) | No data | No data | No data (Mach 1 TR-3160 owner: "right at the top") | No data | Unknown | Unknown | Not found | Very low |
| 2022–26 Civic Si FE1 | 100–120 EST | ~140 EST | 0.45 EST | 0.30 EST ("broad" MAG) | Yes: CDV in slave + CMC damper (OWNER) | SMF, 26% lighter, −30% inertia (OEM) | Just-right effort, easy to modulate, broad zone (MAG) | Med (feel), Low (numbers) |
| 2023–26 Type R FL5 | 110–130 EST | ~140 EST | 0.45–0.50 ("middle third"; "starts ~50%" OWNER) | 0.25 EST ("broader" MAG) | Yes: CDV + CMC damper; ~99 ms added per shift (MEAS, owner) | SMF, "significantly lighter" (OEM) | Light, progressive, well-defined, hard to stall (MAG) | Med |
| 2013–18 Focus ST Mk3 | 110–130 EST | ~140 EST | 0.20 EST (high, MAG) | 0.12 EST ("very small, tight" MAG) | Possible in-line restrictor (OWNER, weak) | DMF (VENDOR) | High bite, narrow, smooth/easy to control (MAG) | Low-Med |
| 2014–19 Fiesta ST Mk7 | 90–110 EST (light MAG; one "stiff" MAG) | ~130 EST; ~38 mm dead top (MAG) | 0.30 EST | 0.10 EST ("everything at once" MAG) | Unknown | DMF (inferred from SMF conversion kits); 228 mm disc (VENDOR, conversion kit) | Light, dead top travel, abrupt; non-linear assist spring (MAG/OWNER) | Low |
| 2000 Boxster S 986 | 160–200 EST (heaviest of the group) | ~150 EST | 0.45 EST | 0.20 EST | Not found | DMF (VENDOR) | Heavy, a bit numb; "stiffest Porsche clutch of its era" (OWNER) | Low |
| K20 swap (RSX-S 6MT / EP3 5MT) | 90–110 EST | ~130 EST | 0.35 EST | 0.20 EST | 02–04 RSX/EP3: none; 05–06 RSX, 06+ Si: restrictor (VENDOR) | Unresolved (RSX-S DMF vs SMF listings conflict) | Smooth and light (MAG) | Low |
| S2000 AP1 | 110–130 EST | ~130 EST | 0.40 EST | 0.15 EST | No (AP1 slave has no CDV, VENDOR) | SMF, 14 lb; ~1,300 lb clamp (article) | Crisp, direct (OWNER) | Low-Med |
| S2000 AP2 | 110–130 EST | ~130 EST | 0.40 EST | 0.20 EST (CDV-softened) | Yes, in slave from MY04 (article/OWNER) | SMF, 22 lb (article) | "Dull" take-up, slips on fast high-rpm shifts (OWNER) | Low-Med |
| Mazda MX-5 ND | 70–90 EST (lightest) | ~120 EST | 0.50 EST | 0.30 EST (wider than GR86, MAG) | Unknown | SMF (prior, unsourced) | Light, linear, progressive, communicative (MAG) | Med (feel), Low (numbers) |
| Toyota GR86 / BRZ (2nd gen) | 90–110 EST | ~130 EST | 0.40 EST | 0.12 EST ("much tighter window" MAG) | Yes, factory delay valve (VENDOR) | SMF (prior, unsourced) | Light, precise, tight engagement, intuitive (MAG) | Med (feel), Low (numbers) |
| BMW E36 M3 | 130–150 EST | ~140 EST | 0.40 EST | 0.20 EST | Yes (CDV-delete lines sold, VENDOR) | DMF (VENDOR) | Spongy-ish stock (rubber line + CDV per VENDOR) | Low |
| BMW E30 | 120–150 EST | ~140 EST | 0.40 EST | 0.20 EST | Unknown | SMF (prior, unsourced) | Not found | Very low |
| Toyota AE86 | 80–100 EST | ~130 EST | 0.45 EST | 0.20 EST | Probably none (optional aftermarket valve, VENDOR) | SMF (prior, unsourced) | Hydraulic; soft rubber line, vague feel (VENDOR) | Very low |
| Ref: BMW M2 race car (Simucube) | ~399 max, ~95 preload (sim) | 49.9 (sim pedal) | Flat from mid-travel | — | None (no damping) | Race | "Very responsive" | Med (as sim data) |

**Reasoning behind the estimates**
- **Effort:** anchored to LuK's ~110 N target and the 85–125 N comfort window. Cars called "light" sit at 70–110 N, cars called "firm/heavy" at 130–200 N. Higher-torque cars (FL5 at 420 Nm, Mustang at 650+ Nm) are nudged up because clamp load scales with torque, offset somewhat by twin-disc designs. The 986 is placed top based on the owner consensus and the measured 981 GT4 figure (289 N, a different car and a high-reading method).
- **Travel:** 120–160 mm industry band. "Long" (Mustang) at the top, small roadsters at the bottom.
- **Bite and band:** taken directly from the qualitative descriptions (high = 0.2–0.3, mid = 0.45–0.5; tight = ~0.10–0.12, broad = ~0.30).

**How to use this for BeamNG/MOZA (relative mapping)**
- Top deadzone (free play): Fiesta ST about 25–30% (the 38 mm "does nothing"); Focus ST and Mustang about 15–20%; Hondas and Miata about 10%.
- Engagement band: map so the car's clutch goes 0→1 over the band-width fraction centered at the bite value. In BeamNG the clutch axis is 0 = engaged, 1 = disengaged, so invert accordingly.
- CDV cars (stock Si/FL5, AP2, GR86, E36 M3, 05+ K-series): add ~60–100 ms release-only smoothing. Use none for "deleted" or AP1.
- Mustang S650: if the MOZA pedal allows a force-curve or elastomer change, add a mid-travel hump with a drop-off near the floor (over-center spring); otherwise keep a smooth progressive spring and a high, moderately wide band.

### Nissan Skyline GT-R R34 (BNR34, stock six-speed)

Nissan specifies 169–179 mm pedal height, 5–12 mm free play and a pedal height above 81 mm at clutch release. The service data gives an adjustment limit. It does not give the torque-capacity curve or a bite percentage. Pedal height above the floor and distance travelled by the pedal are different measurements. [Nissan Skyline R34 service supplement, SD-5](https://www.yariksteel.ru/manual/R34/R34_Service_supplement_1.pdf#page=192)

The factory profile for the stock six-speed in the `estr34` mod starts taking up drive at 60% pressed, reaches half capacity at 50%, and locks at 40%. This mid-travel estimate leaves room to modulate on launch. The race and sequential transmissions have the race curve, and the five-speed has the generic manual curve. A driver's saved bite preference takes precedence across all of them.

### Gaps
- The whole table should be recalibrated once the user has a luggage-scale force reading on their own 2026 GT (force at 25/50/75/100% travel, total travel in mm, and the pedal heights where drag starts and full lock-up occurs). A single real anchor would let every other row be scaled from the relative ranking.
- Sources that blocked fetching and may hold better owner data: planet-9.com (Boxster), focusst.org (Focus ST), fiestastforum.com, mustang7g.com S650 threads, ft86club.com (GR86), miata.net forums (ND), k20a.org.
