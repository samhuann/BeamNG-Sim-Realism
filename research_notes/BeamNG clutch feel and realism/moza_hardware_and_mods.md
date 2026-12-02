# MOZA rig hardware, firmware and mod levers for real-manual-car feel (SR-P Lite pedals + HGP shifter + R5/ES, BeamNG under CrossOver on Apple Silicon)

Research date: 2026-12-02. Prices in USD unless the source only gave another currency (then shown as given). "Official" = MOZA/vendor page or manual; "retailer" = reseller listing; "community" = forum/Printables/review opinion; "repo" = Boxflat source code read directly from github.com/Lawstorant/boxflat (main branch, last push 2026-11-17). MOZA's own store (mozaracing.com and regional subdomains) sits behind a Cloudflare challenge and could not be fetched directly. Facts from MOZA pages therefore come from search-result excerpts or retailer copies, and are marked that way.

Context from the user's own setup notes (not an external source): the rig is an R5 base (USB 346E:0004), ES rim, SR-P Lite two-pedal set (no clutch) on the base's pedal port, and an HGP shifter enumerating as its own USB device (346E:001E, own serial port). BeamNG 0.40.6 runs in a CrossOver 26.3 bottle. Base settings are already written and read back over USB serial with Python scripts built from Boxflat's serial.yml.

---

## 1. SR-P Lite: mechanism, specs, official add-ons (clutch, performance kits) and newer MOZA pedals

### Takeaway
The stock SR-P Lite is a very basic pedal. Both pedals use a Hall (magnetic, position) sensor on a single linear spring. Spring tension cannot be adjusted, and the brake has no load cell. MOZA publishes no travel in mm and no force figures. The official SR-P Lite Clutch (RS19, about $40) is a Hall-sensor pedal on the same linear-spring design, with no bite-point mechanism. As of December 2026 it is listed as end-of-life or out of stock at major retailers. In July 2026 MOZA moved the R5 bundle to the "SRP Lite2" pedals. The Lite2 has its own $40 clutch and its own throttle/clutch performance kit, and that kit is explicitly not compatible with the original SR-P Lite. The only MOZA clutch with a mechanical, tool-free adjustable bite point is the CRP2 clutch, which works only with the CRP2 pedal set.

### Cited Findings
**Stock SR-P Lite mechanism**
- The SR-P Lite pedals are "spring-loaded with Hall sensors", and the spec table lists a "Hall-effect sensor" with no load cell. The reviewer calls them "extremely linear" and "very easy to press". Throttle and brake have the same activation pressure, and the spring tension cannot be adjusted on either pedal. The pedals slide closer or farther apart and can be detached for rig mounting. The bundle leaves room for a clutch that is sold separately. Cons: "pedals are very basic". (Review published 2025-10-02, updated 2026-10-05.) — [Notebookcheck, Moza R5 Racing Bundle review](https://www.notebookcheck.net/Moza-R5-Racing-Bundle-review-Old-but-mostly-gold.1130239.0.html)
- The Lite's brake is "linear application rather than a load-cell or some form of a resistor". The Lite was sold only as part of the R5 bundle (community guide, via search excerpt). — [simracingsetup.com guide](https://simracingsetup.com/?p=5832251)
- A third-party mod-maker also says the stock Lite brake uses a Hall sensor, not a load cell. — [3DRap, "What can I use to improve the MOZA SR-P and SR-P Lite pedals?"](https://3drap.it/what-can-i-use-to-improve-the-moza-sr-p-and-sr-p-lite-pedals)
- Official MOZA R3 manual (covers the SR-P Lite set). It lists the sensing method as "Hall Sensor". Travel is adjusted in software only, with travel reversal and output curve supported. Spacing is adjusted by sliding the pedal and re-screwing. Plate height is adjusted with a 2.5 mm hex key and a 7 mm spanner. The manual does not mention angle adjustment or spring options. The set connects to the base's PEDAL port by cable (the manual excerpt mentions RJ45). Wire harnesses and a cable clip mount under the pedal base, and the spacing/height steps apply to "throttle, brake, and clutch alike". — [MOZA R3 manual on ManualsLib](https://www.manualslib.com/manual/3660075/Moza-R3.html)
- No source gave pedal travel in mm or degrees, or any force or spring-rate numbers, for the SR-P Lite (searched retailer pages, the R3 manual and reviews). See Gaps.
- Conflicting spec: GT Omega's "SRP Lite clutch specs" page lists "Braking: Pressure + Angle Sensor, Max Range of Pressure Sensor: 75kg, Angle Sensor Resolution: 16-Bit (65536ppr), Pedal Connection Port: USB". — [GT Omega spec page](https://www.gtomega.co.uk/pages/moza-srp-lite-clutch-specs). This contradicts the reviews above (no load cell). It reads like the full-size SR-P spec, which MOZA support lists as "load cell + angle sensor, 100KG", 15-bit/32768 ppr. — [MOZA SR-P support article (via search)](https://support.mozaracing.com/en/support/solutions/articles/70000668981-moza-sr-p-pedals-support). Treat the GT Omega Lite page as unreliable.

**Official SR-P Lite Clutch (RS19)**
- Add-on for the SR-P Lite set in the R3/R5 bundles. It has a high-precision Hall sensor, adjustable spacing and height, an anti-slip surface, and curves in Pit House. It is not compatible with the full SR-P pedals. — [Scan UK listing](https://www.scan.co.uk/products/moza-racing-sr-p-lite-clutch-hall-sensor-anti-slip-adjustable); [Currys UK](https://www.currys.co.uk/products/moza-racing-srp-lite-rs19-clutch-pedal-10262014.html)
- **Availability in December 2026:** Scan UK marks it "End of life… no longer available to purchase". — [Scan](https://www.scan.co.uk/products/moza-racing-sr-p-lite-clutch-hall-sensor-anti-slip-adjustable). Newegg shows it out of stock. — [Newegg](https://www.newegg.com/p/N82E16874961008). MOZA's US store showed $39.90 on sale ($42.90 regular) in a search excerpt, with no stock date. — [MOZA US (search excerpt)](https://mozaracing.com/products/srp-lite-clutch?currency=USD). Other prices: LDLC €49.95 ("in stock in over 15 days"); Computer Lounge NZ $79 NZD. — [LDLC](https://www.ldlc.com/en/product/PB00698953.html); [Computer Lounge](https://computerlounge.co.nz/products/moza-sr-p-lite-clutch-pedal)
- **Connection:** GT Omega says the clutch "is for use with the SR-P Lite 2-pedal set", which implies it plugs into the pedal set's harness and not the base. — [GT Omega](https://www.gtomega.co.uk/products/moza-srp-lite-clutch). The R3 manual describes connecting "the connecting cable to the corresponding mounting connector" with the clip under the pedal base. — [ManualsLib R3](https://www.manualslib.com/manual/3660075/Moza-R3.html). One retailer instead claims a USB connection. — [Scan UK (URL variant with "usb")](https://www.scan.co.uk/products/moza-racing-sr-p-lite-clutch-hall-sensor-anti-slip-adjustable-usb). The sources conflict, but most of the evidence points to a daisy-chain into the pedal set, then through the base.
- **Spring feel:** no source describes the clutch spring, force or any bite mechanism. Reviews of the set call the springs linear and non-adjustable. — [Notebookcheck](https://www.notebookcheck.net/Moza-R5-Racing-Bundle-review-Old-but-mostly-gold.1130239.0.html)

**Official SR-P Lite Brake Performance Kit (RS22), plus a third-party load cell for the Lite**
- It is a molded spring plus a damping block that gives "increased rebound resistance" and a "non-linear braking response". It installs with "two screws on top and slot the base into the lower groove". It fits the Lite brake only, not the SR-P. Price is £28.99, and it was on pre-order "overdue since 20 November 2026" at Scan. No numeric force data. — [Scan UK RS22](https://www.scan.co.uk/products/moza-performance-kit-for-sr-p-lite-moulded-spring-progressive-realistic-feel-non-linear)
- About $29 USD to $45 CAD on MOZA regional stores (search summary). User reviews say it is stiffer at first and needs a solid rig. — [Simracewebshop listing](https://www.simracewebshop.com/products/moza-racing-sr-p-lite-brake-performance-kit); [MOZA srp-lite-kit](https://mozaracing.com/products/srp-lite-kit)
- **No official MOZA load cell exists for the Lite.** The third-party "Alien Mods SRP Lite Load Cell Kit" costs $86.95, requires the RS22 Performance Kit, and works with SR-P Lite pedals from the R3/R5 bundles (search excerpt; the page itself was rate-limited). — [SimMotion / Alien Mods](https://simmotion.com/products/alien-mods-load-cell-kit)

**SRP Lite2 (new in 2026) and its add-ons**
- The R5 Pro bundle (announced around 2026-07-28, $399, shipping from mid-August 2026) ships with "SR-P Lite2" Hall-effect steel pedals. The SR-P Lite2 Clutch is a $40 add-on. — [Notebookcheck, R5 Pro bundle](https://www.notebookcheck.net/Moza-R5-Pro-bundle-brings-upgraded-torque-improved-feedback-and-more.1353805.0.html); [Scan UK R5 Pro bundle (ES Lite wheel + SRP Lite2)](https://www.scan.co.uk/products/moza-r5-pro-racing-simulator-bundle-r5-pro-wheelbase-es-lite-steering-wheel-srp-lite2-pedals-6nm-pro)
- SRP Lite2 Clutch: Hall sensor, anti-slip, adjustable spacing, travel and curves in Pit House. It does not work with the SRP2 series. Prices: €42.90 (Caseking), £39.98 (Scan), A$89 (JB Hi-Fi). MOZA listed "estimated dispatch mid-August 2026". — [GTPlanet RigBuilder](https://www.gtplanet.net/rigbuilder/products/srp-lite2-clutch-pedal/); [Scan](https://www.scan.co.uk/products/moza-srp-lite2-clutch-pedal-hall-sensor-anti-slip-adjustable); [JB Hi-Fi](https://www.jbhifi.com.au/products/moza-srp-lite2-clutch-pedal); [MOZA (search excerpt)](https://mozaracing.com/products/srp-lite2-clutch-pedal)
- "SRP Lite2 Throttle/Clutch Performance Kit" (RS113) costs about $29 at Apex and up to A$69. Apex says it is "only compatible with SRP Lite2 pedal sets and is not compatible with the original SR-P Lite pedals". — [Apex Sim Racing](https://www.apexsimracing.com/products/moza-racing-srp-lite2-throttle-clutch-performance-kit); [Canada Computers RS113](https://www.canadacomputers.com/en/racing-simulator-pedals/291494/moza-srp-lite2-throttle-clutch-performance-kit-rs113.html). An "SRP Lite2 Brake Performance Kit" (RS108) also exists. — [Canada Computers RS108](https://www.canadacomputers.com/en/racing-simulator-pedals/291493/moza-srp-lite2-brake-performance-kit-rs108.html); [Micro Center](https://www.microcenter.com/product/712700/moza-srp-lite2-brake-performance-kit)

**Bigger MOZA pedals and their clutches**
- SR-P (full size): 100 kg load cell + angle-sensor brake. A separate SR-P Clutch (RS111) is not interchangeable with the Lite. — [MOZA support SR-P](https://support.mozaracing.com/en/support/solutions/articles/70000668981-moza-sr-p-pedals-support); [Currys RS111](https://www.currys.co.uk/products/moza-racing-srp-rs111-clutch-pedal-10261991.html). MOZA's SR-P accessory kit adds springs and a damper for "six different foot feel combinations", for the brake (search excerpt). — [MOZA EU SR-P page](https://eu.mozaracing.com/products/srp-pedals)
- SRP2: "Hybrid Load Cell and Angle Sensor" 100 kg brake, with its own clutch. — [MOZA SRP2 page (search excerpt)](https://mozaracing.com/pages/srp2-pedals); [JB Hi-Fi SRP2 clutch](https://www.jbhifi.com.au/products/moza-srp2-clutch-pedal)
- **CRP2 Clutch (RS067):** two spring options with "infinite adjustment", travel adjustable from 15 to 25 degrees, and a bite point retailers describe as "adjustable without tools". About $199 (currency varies by retailer). Only for the CRP2 pedal system. — [MOZA CRP2 support article](https://support.mozaracing.com/en/support/solutions/articles/70000668979-moza-crp2-pedals-support); [Computer Lounge NZ](https://computerlounge.co.nz/products/moza-crp2-clutch-pedal); [Currys](https://www.currys.co.uk/products/moza-racing-crp2-racing-clutch-pedal-10276662.html). The CRP2 accessory kit (RS069) contains springs labelled White 1.6, Black 2.0, Blue 2.6, Red 3.3 and Purple 4.0 (×2 each), 8 damping blocks and 4 aluminium blocks, and is aimed at the brake. Other retailers list fewer springs. — [Umart](https://www.umart.com.au/product/moza-racing-crp2-performance-kit-90537); [PB Tech NZ](https://www.pbtech.co.nz/product/GAMMZA70636/MOZA-CRP2-Accessory-Kit)

### Inferences
- The user's pedals report as "SR-P Lite" in their notes. If the bundle was bought after August 2026 as an "R5 Pro" bundle, it may actually be a Lite2. That decides which clutch and which throttle/clutch kit fit, so check the label on the pedal base before ordering.
- Because the original RS19 clutch is end-of-life at Scan and out of stock at Newegg, the realistic ways to get one in December 2026 are MOZA's own store (check stock), used listings, or other resellers. If the set turns out to be a Lite2, use the Lite2 clutch instead.
- Several facts point the same way: the Alien Mods load-cell kit exists for the Lite, Boxflat/Pit House expose a brake "angle vs load cell" blend on the pedal controller, and GT Omega's (probably mis-copied) spec says "Pressure + Angle". Together they suggest the Lite's pedal controller shares firmware or electronics with the SR-P and can read a load cell. This is unconfirmed.
- No official MOZA product for the SR-P Lite or Lite2 creates a clutch bite point or force drop. Any "real clutch" feel on this rig has to come from community or third-party mechanics (section 2).

### Gaps
- Pedal travel (mm or degrees), spring rates and forces for the SR-P Lite throttle, brake and clutch are unpublished. Nobody measured them in any review found. The user could measure at home (luggage scale + ruler).
- Whether the SRP Lite2 clutch physically and electrically fits the original SR-P Lite base is unconfirmed. Only the Lite2 performance kit is explicitly marked incompatible.
- MOZA's US store stock for RS19 on today's date could not be checked (Cloudflare block).
- CRP (first-gen) clutch details were not researched.

---

## 2. Community and third-party clutch mods (MOZA-specific, plus generic designs from other pedals)

### Takeaway
There is at least one free, printable bite-point mechanism made for the SR-P and SR-P Lite clutch: a slide-in cam plate with a spacer-adjustable ramp (Printables 1266399). There is also one commercial mechanical kit, the 3DRap Throttle/Clutch PRO Kit (€36.90–64.90). It uses a bearing on a profiled track with a torsion spring and gives "double-clutch"/two-stage feel, but it was listed as sold out. Cheaper levers are a printable TPU replacement spring and pedal-angle spacers. Generic over-centre and over-cam designs from Fanatec, Logitech and Thrustmaster mods show the standard way to make a force drop.

### Cited Findings
**MOZA SR-P / SR-P Lite specific**
- Printables "MOZA R3 to R12 & SRP pedals SimRig Mods" (#1266399) includes "SRP & SRP-Lite Cam Clutch and Brake Mods". The cam plate is "a simple slide-in change", and "a spacer for the ramp" adjusts the bite point. The original spring stays in place. Parts are threaded for M3 bolts, or can be drilled out to use bolts as dowels. The author reports it has worked reliably for a couple of months but calls it a work in progress. The same model also has a brake spring/spacer tweak and a haptic-motor mount (via search excerpts; Printables blocked direct fetch). — [Printables 1266399](https://www.printables.com/model/1266399-moza-r3-to-r12-srp-pedals-simrig-mods)
- MakerWorld #2356140 is a TPU return spring for SR-P and SR-P Lite, usable on clutch or brake. Stiffness depends on infill and print settings, and the spring can be flipped. Suggested settings are 5–6 walls and 50% infill in 90A/95A TPU (search excerpt). — [MakerWorld 2356140](https://makerworld.com/en/models/2356140)
- Printables "Moza SRP Pedals and Spacers" (#1092845) adds angle spacers and alternative faces using M4 screws of at least 8 mm. The author used 12° spacers on brake and clutch and a 6° spacer on the throttle. — [Printables 1092845](https://www.printables.com/model/1092845-moza-srp-pedals-and-spacers). There is also a "Moza SRP / SRP Lite Pedal" face. — [Printables 1131671](https://www.printables.com/model/1131671-moza-srp-pedal)
- 3DRap (Italy, commercial, printed and hardware parts):
  - **Throttle/Clutch PRO Kit for SR-P/SR-P Lite**, €36.90–64.90. It uses a radial bearing, a "layered torsion spring", a custom-profile track and a noise-reducing cam bearing. It has two profiles: "Vintage" for rally/drift and "Modern" for GT/Formula. The clutch mechanism gives a "double-clutch effect" with four adjustment combinations. It was listed as sold out at €36.90 in one excerpt.
  - **Pedal Excursion MOD**, €6.90: an eccentric end-stop that shortens throttle/clutch travel.
  - **Brake Pedal MOD for SR-P Lite**, €34.90: elastomers from linear to progressive, with adjustable travel.
  - **Zero Noise MOD**, €6.90–15.90.
  - **"Feeling PRO" haptic kit**, €169–389: 4 × 12 V rumble motors, SimHub-driven. Its product title lists SR-P, but the body text targets Logitech.
  - Sources: [3DRap article](https://3drap.it/what-can-i-use-to-improve-the-moza-sr-p-and-sr-p-lite-pedals); [3DRap MOZA mods index (search excerpt)](https://www.3drap.it/simracing-mods-devices/moza-mod-upgrades); [3DRap product (redirects to 3drap.com; rate-limited)](https://3drap.com/products/moza-sr-p-sr-p-lite-throttle-clutch-pedal-mod-pro-kit-pc-xbox). A similar 3DRap "MOD Pro-Kit" exists for the SRP2: in the clutch, a two-stage travel phase recreates the bite point, and moving the bearing switches profiles. — [Simufy listing](https://simufy.com/en/products/mod-pro-kit-pedales-moza-srp2-acelerador-y-embrague)
- eBay has generic "Throttle+Brake+Clutch Upgrade Kit for MOZA SRP/SRP Lite" and "Throttle Hydraulic Damping Modification Upgrade Kit for MOZA SRP/SRP Lite" listings. No mechanism details were retrieved. — [eBay 156528988891](https://www.ebay.com/itm/156528988891); [eBay 156528996744](https://ebay.com/itm/156528996744)

**Generic clutch-feel mechanisms on other pedals (design references)**
- **Over-centre linkage** for the Fanatec CSL pedal (by Voxel3D_NL on Printables). The author says it uses "an over-center linkage design to have a true bitepoint", and warns that linkage orientation matters: a flipped linkage won't reach its tipping point (search excerpt; exact model URL not captured). — [search source: 3dgo index of Printables 1780187](https://3dgo.app/models/printables/1780187)
- **Printables #154004 "sim racing clutch pedal"** (remix for an SRT accelerator base). It is an over-cam design with a "tipper" whose fulcrum mounting options set different bite points, plus preload and bearings. — [Printables 154004](https://www.printables.com/model/154004-sim-racing-clutch-pedal)
- **Thrustmaster T3PA** single-spring PETG clutch-feel design. V3 was planned for better strength and bite-point adjustability. — [3dgo (Thingiverse 4974636)](https://3dgo.app/models/thingiverse/4974636)
- **Logitech G25 degressive clutch mod.** It reuses the old brake spring with a 10 mm spacer. The author notes "you have to adjust your game settings if you want the in game clutch biting point to match this mod". — [STLFinder](https://www.stlfinder.com/model/logitech-g25-degressive-clutch-mod-rK32D8rb/1994786). OverTake thread: "Digressive clutch for Logitech pedals". — [OverTake](https://www.overtake.gg/threads/digressive-clutch-for-logitech-pedals.207726/)
- **Counter-opinions (community):** one OverTake user found a clutch mod "not worth the hassle" because the bite point "is mainly not felt in the pedal but in the sound and vibration of the engine". A GTPlanet user found a stiffer G29 clutch spring caused fatigue on long runs. On the Fanatec forum, users argued that a stiffer spring without the cam changes the clutch's character. (All via search excerpts.) — [OverTake G25/G27/G29 thread](https://www.overtake.gg/threads/g25-g27-g29-pedal-mods-what-to-do-with-the-throttle-spring.188697/); [GTPlanet G29 pedal mod feedback](https://www.gtplanet.net/forum/threads/g29-pedal-mod-users-feedback.374571); [Fanatec forum](https://forum.fanatec.com/discussion/comment/51859)

### Inferences
- The cheapest real "force drop at bite point" for this exact pedal is the Printables cam clutch: free files, M3 hardware and printer time. It is the only one found that is designed for the SR-P Lite clutch arm and keeps the stock spring. The 3DRap kit is the commercial equivalent if it comes back in stock.
- Any mechanical bite point must be matched in software. Set the clutch axis output (Pit House/Boxflat curve or range, plus BeamNG's clutch mapping) so the game's engagement window sits just after the mechanical force drop. The G25 mod author says the same.
- The "bite is felt through engine vibration" counterpoint argues for pairing the pedal mod with a bass shaker (section 6) rather than relying on pedal force alone.

### Gaps
- Bite-point travel percentages, forces, and print or hardware bills of materials for the Printables cam clutch could not be read, because Printables blocked direct fetches. Download and check the files before printing.
- Whether the Printables cam clutch or the 3DRap kit fit the SRP Lite2 clutch arm is unknown.
- No YouTube or Reddit demo specific to an SR-P Lite clutch mod was found.

---

## 3. How high-end pedals emulate a real clutch (target curve shapes and numbers)

### Takeaway
High-end pedals use one of three approaches. The first is a two-stage or regressive mechanism (Heusinkveld's pivoting-arm "regressive spring", Asetek's force peak then decline, Simagic's "concave clutch", Simucube Co-Pedal's S-shaped Arc profile). The second is fully programmable force (Simucube ActivePedal). The third is a stiff spring with a software bite point (Fanatec). The target shape is force rising to a peak or knee near the bite zone, then dropping or flattening toward the floor, which matches real diaphragm-spring clutches. The one concrete real-car-matched number set found is a Simucube ActivePedal profile for a BMW M2 drift car. Its clutch preload is about 9.7 kg with a flat curve to a maximum of about 40.7 kg over 49.9 mm, and these numbers come from search excerpts.

### Cited Findings
- **Heusinkveld Sprint clutch.** It uses a "regressive spring mechanism" with 3 force-curve configurations, configured in SmartControl. It costs £139.99 (Silver, HE-SPS1CB). — [Scan UK](https://www.scan.co.uk/products/heusinkveld-sprint-clutch-pedal-silver-regressive-spring-mechanism-3-force-curve-configurations). It is a two-stage pedal: an arm at the back pivots and changes the force needed through the travel. Spring preload is adjustable, force has three positions, and there is no throw adjustment. The bite point "can not be mechanically altered" but can be calibrated in SmartControl to match the sim. — [Boosted Media Sprint review p.4](https://boostedmedia.net/sim-racing/hardware-reviews/heusinkveld-sim-pedals-sprint/4)
- **Simucube ActivePedal.** The Tuner lets you edit the force curve by nodes, plus travel, curve maximum force and preload (the minimum force to move the pedal from rest). Curve presets are Linear, Squared, S-curve and Logarithmic A/B/C. There are also soft or hard end-stop, damping, and friction ("usually used in throttle"). — [Simucube docs, Pedal feel](https://docs.simucube.com/ActivePedal/Software/Pedal%20feel.html). Up to 20 control points (search excerpt). — [Simucube Tuner changelog](https://docs.simucube.com/Tuner/Changelog.html)
- **Simucube real-car profile.** Drifter Mika Keski-Korpi published brake, throttle and clutch profiles that mimic his BMW M2 race car. Search excerpts of that page give clutch preload ≈ 9.67 kg ("starts slipping the clutch after roughly 10 kg"), a curve flat from the middle to the end, max force ≈ 40.7 kg ("matches a race-car clutch"), travel 49.9 mm, and a bite-point haptic effect at a 50% trigger and 26% intensity. A "41 mm / 6.89 kg" pair on the same page probably belongs to another pedal. — [Simucube, "Mika Keski-Korpi's ActivePedal profile mimicking BMW M2"](https://simucube.com/?p=61473). **Caveat:** when the page was fetched directly, the article body did not render. These numbers come only from search-engine excerpts and are a race-car clutch, heavier than a road car's.
- **Simucube Co-Pedal** (passive, announced 2025-09-06). One unit becomes throttle or clutch by swapping the "Arc" profile. The clutch Arc gives an S-shaped force curve so the bite point is felt before full release. The clutch kit adds a pedal face, a stiffer spring and the clutch Arc. Launch price was $449 ex-tax; retail is $499 (Apex, TrakRacer). Shipping slipped into 2026 and one UK retailer still showed it as overdue in June 2026. — [Simucube Co-Pedal article](https://simucube.com/?p=63673); [Traxion](https://traxion.gg/simucube-unveils-2-in1-copedal-offering-clutch-and-throttle-functions); [Apex](https://www.apexsimracing.com/products/simucube-co-pedal); [Scan UK](https://www.scan.co.uk/products/simucube-co-pedal-modular-hall-effect-sensor-throttle-clutch-mode-fully-adjustable)
- **Asetek Invicta clutch.** It has a mechanical bite point with spring-loaded rebound "to mimic a race car clutch". Spring load, travel, pedal curve, deadzones and bite point are adjustable. "Each curve indicates mechanically where the real bite-point feeling occurs, at the peak of the force increase before the curve declines." It works with Forte sets (search excerpts of Asetek's knowledge base; direct fetch was 403). — [Asetek KB, Clutch adjustments](https://www.asetek.com/simsports/knowledge-base/clutch-adjustments/); [GT Omega Invicta clutch](https://www.gtomega.co.uk/products/asetek-simsports-invicta-clutch-system)
- **Simagic P2000/P1000.** The official P2000-R page cites a "Concave Clutch Design" that "offers an augmented feeling when hitting the bite point". The same page says both "4 spring options" and "3 spring options", which conflict. Deadzones and output curves are set in SimPro Manager. The clutch is a separate add-on (S447). Some pages claim a load-cell clutch sensor; treat that as unverified. — [Simagic P2000-R page](https://simagic.com/pages/details-p2000-r); [Caseking P2000 clutch](https://www.caseking.de/en/simagic-p2000-clutch-pedal-black/GAJO-1122.html). The P1000 manual lists "Concave clutch design" and "Quick clutch adjustment" with no numbers (read directly from the PDF). — [Simagic P1000 manual PDF](https://shop.simagic.com/cdn/shop/files/P1000_User_Manual.pdf)
- **Fanatec ClubSport V3.** The clutch has Hall sensing with 4× the V2's resolution, a spring-exchange procedure, and a "Strong spring clutch (black)" in the box. No mechanical bite-point or cam kit was found. — [Fanatec CSP V3 manual](https://www.fanatec.com/ww/en/explorer/products/pedals/csp-v3/); [Fanatec CSP V3 product](https://fanatec.com/us-en/pedals/clubsport-pedals-v3)
- **Real clutch physics (patents, for shape only).** A diaphragm-spring clutch's release-load curve peaks and then falls. "Peak-cut" clutches add an elastic member to flatten the pedal force, and release load rises as the friction lining wears. The application point shows as a "jog"/kink in the disengagement-force curve. — [US patent 6305520 et al. (USPTO PDFs)](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/6305520); [USPTO 7474950](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/7474950)

### Inferences
- A practical force target for a printed SR-P Lite mechanism is: preload and rising force over the first roughly 40–60% of travel, a perceptible drop or flattening (the over-centre or cam "knee"), then a lighter run to the floor. The game's engagement window should be mapped just above the knee on the return stroke. This mirrors Heusinkveld's and Asetek's descriptions and the diaphragm-spring shape.
- Road-car absolute forces (roughly 10–15 kg) are unlikely to be reachable on SR-P Lite hardware without a much stiffer spring. The M2 numbers (~40 kg peak) are race-car-heavy. Copy the shape, not the magnitude.

### Gaps
- No measured road-car clutch pedal force-vs-travel dataset was found in this pass. The patents give shape only. This may be covered by a parallel researcher.
- Heusinkveld clutch forces (kg) and travel are not published in the retrieved pages. Meca and VRS clutches were not researched.
- The Simucube M2 article body could not be read directly, so its numbers are not fully verified.

---

## 4. MOZA software levers: Pit House pedal settings, Boxflat serial commands, persistence, and R5/ES FFB (brief)

### Takeaway
Everything Pit House does for pedals can be done from the Mac over the R5's USB serial port with Boxflat's commands. For each pedal (including the clutch, once one is plugged in) that means:
- direction (reverse)
- range start and end
- a 5-point output curve
- calibration start and stop
- the brake's angle-vs-load-cell blend
- live output readout

Pedal values live in the pedal controller and are read back from it. MOZA notes that a firmware update can reset pedal min/max, which implies calibration is stored on the device. No official statement says all settings persist. The curve only reshapes position into output. It cannot add force feel. "Clutch paddle mode" and "bite point" commands exist, but they apply only to rims with dual clutch paddles.

### Cited Findings
**Protocol (repo):** frame = `0x7E, payload length, request group, device id, command id(s), value bytes (big-endian), checksum`. Checksum = (sum of bytes + 13) mod 256. In a reply, 0x80 is added to the group and the device-id nibbles are swapped. Commands can be chained. — [Boxflat moza-protocol.md](https://github.com/Lawstorant/boxflat/blob/main/moza-protocol.md)

**Pedals (device id 25 = 0x19; read group 35, write group 36), from serial.yml** — [Boxflat data/serial.yml](https://github.com/Lawstorant/boxflat/blob/main/data/serial.yml)

| Setting | Throttle id | Brake id | Clutch id | Type |
|---|---|---|---|---|
| direction (reverse) | 1 | 4 | 7 | int16 |
| range min (%) | 2 | 5 | 8 | int16 |
| range max (%) | 3 | 6 | 9 | int16 |
| curve Y1 (out @20% in) | 14 | 18 | 22 | float32 |
| curve Y2 (@40%) | 15 | 19 | 23 | float32 |
| curve Y3 (@60%) | 16 | 20 | 24 | float32 |
| curve Y4 (@80%) | 17 | 21 | 25 | float32 |
| curve Y5 (@100%) | 27 | 28 | 29 | float32 |
| live output (read group 37) | 1 | 2 | 3 | int16 |
| calibration start (write group 38) | 12 | 13 | 14 | int16 |
| calibration stop (write group 38) | 16 | 17 | 18 | int16 |

- Other pedal commands: `brake-angle-ratio` id 26 (float; 0% = angle sensor only, 100% = load cell only, default 50%; "Set to 100% if you have a load cell kit"). `compat-mode` id 13 (Forza Horizon 5 compatibility; "Disable on Linux"). `throttle-hid-source` id 30 and `throttle-hid-cmd` id 31 (undocumented). — [serial.yml](https://github.com/Lawstorant/boxflat/blob/main/data/serial.yml); [descriptions.yml](https://github.com/Lawstorant/boxflat/blob/main/data/descriptions.yml)
- The curve X points are fixed at 20/40/60/80/100%, with Y values in percent. Boxflat's presets are Linear [20,40,60,80,100], S-curve [8,24,76,92,100], Exponential [6,14,28,54,100] and Parabolic [46,72,86,94,100]. Boxflat's "Reset" writes linear, min 0, max 100, dir 0, and brake ratio 50. Calibration is "fully depress the pedal once" between start and stop. — [Boxflat panels/pedals.py](https://github.com/Lawstorant/boxflat/blob/main/boxflat/panels/pedals.py)
- Boxflat says its settings are a 1:1 match with Pit House and that it supports presets. — [Flathub Boxflat](https://flathub.org/apps/io.github.lawstorant.boxflat). The README says the protocol "is hardware agnostic" and EEPROM/firmware functions are not implemented: "just use Pit House on Windows" for firmware. — [Boxflat README](https://github.com/Lawstorant/boxflat/blob/main/README.md)
- **Persistence:** a MOZA troubleshooting guide notes that a firmware update can reset pedal travel bounds, and you then redo Set Max/Set Min in Pit House. That implies calibration is stored on the device. — [simracingcockpit.gg MOZA troubleshooting](https://simracingcockpit.gg/moza-troubleshooting/). A MOZA forum thread suggests Pit House *presets* (profiles) live on the PC. — [MOZA support forum](https://support.mozaracing.com/support/discussions/topics/70000509478)

**Wheel-rim clutch paddles (repo):** `paddles-mode` (read group 64, write group 63, id 3; Combined/Split/Buttons) and `clutch-point` (id 9; "bite point for the split clutch paddles", 5–95%, default 50%). — [serial.yml](https://github.com/Lawstorant/boxflat/blob/main/data/serial.yml); [descriptions.yml](https://github.com/Lawstorant/boxflat/blob/main/data/descriptions.yml)

**R5 base FFB settings relevant to car matching (repo defaults and ranges; device 19, read group 40, write group 41):**

| Setting | Range | Default |
|---|---|---|
| limit/max-angle | 90–2700° | 900° |
| torque | 50–100% | 100% |
| ffb-strength | 0–100% | not captured |
| damper | 0–100% | 40% |
| friction | 0–100% | 25% |
| inertia | 100–500 | 250 |
| spring | 0–100% | 0% |
| speed | 0–200% | 100% |
| road-sensitivity | 0–10 | 10 (5 "balanced") |
| natural-inertia (hands-off) | 100–4000 | 1100 |
| speed-damping and point | 0–100% / 0–400 kph | 0% / 120 kph |

- The base also has a 5-point FFB curve with x/y points, an equalizer (6 bands), soft-limit and ffb-reverse. The R5 is 5.5 Nm with up to 2700° of rotation. — [descriptions.yml](https://github.com/Lawstorant/boxflat/blob/main/data/descriptions.yml); [Notebookcheck R5 review](https://www.notebookcheck.net/Moza-R5-Racing-Bundle-review-Old-but-mostly-gold.1130239.0.html)
- MOZA lists the R5 as PC (Windows 10/11) only. — [MOZA R5 support](https://support.mozaracing.com/en/support/solutions/articles/70000668745-moza-r5-wheel-base-support)

### Inferences
- With a clutch connected, the Mac-side recipe has four steps. (1) Run clutch calibration (group 38, ids 14 then 18) to set the physical end-points. (2) Use clutch min/max (ids 8/9) to put a small deadzone at the top, so a foot resting on the pedal doesn't slip the clutch. (3) Write clutch curve Y1–Y5 (ids 22–25, 29) so the output change around the game's engagement zone lines up with any mechanical bite (from section 2). (4) Verify the result with live output (group 37 id 3), or with BeamNG's OutGauge clutch field (section 6).
- On an angle-only Lite brake, `brake-angle-ratio` at its 50% default may be harmless or may halve the effective input. Read it back first. Set it to 0% only if brake output looks wrong; set it to 100% after an Alien Mods load-cell install. This is unverified on Lite hardware.
- The ES rim has two shift paddles, not dual clutch paddles (from general product knowledge, not checked this session), so `paddles-mode`/`clutch-point` are probably irrelevant to this rig.
- Because the values are stored in hardware, settings written over serial on the Mac persist into CrossOver/BeamNG with no Pit House running. This matches the user's verified behaviour for base settings.

### Gaps
- No official MOZA statement says which pedal settings (curve, range, direction) are kept in non-volatile memory versus RAM. The test is to unplug, re-plug and read back over serial.
- The units for pedal min/max (percent of raw travel versus raw counts) are taken from Boxflat's UI (0–100%). Not verified on hardware.
- The meaning of `throttle-hid-source`/`throttle-hid-cmd` (ids 30/31) is unknown. It may relate to the blip or combined-axis routing.

---

## 5. MOZA HGP shifter: throw, stiffness, adjustability, mods, limitations

### Takeaway
The HGP is an H-pattern-only shifter (7 forward + reverse). It has no sequential mode; MOZA's sequential is the separate SGP. It has no user-adjustable springs, gate force or throw. It is described as stiff, metal-clicky and loud, with included noise dampers. Reverse and 7th are engaged by pushing the lever down; that is the only lockout. Throw length is unpublished. The useful levers are a rigid mount, an aftermarket knob or extension (standard thread; size not officially stated), correct calibration, and rev-matching handled in the game. The HGP's "auto-blip" is a Pit House feature, and in Boxflat it is done in host software, so it isn't available on the Mac.

### Cited Findings
- Official support page: "7 forward + 1 reverse (H-pattern)" with a 15-bit non-contact angle sensor and no maintenance. Connection is "USB-B to PC, or RJ11 to compatible MOZA wheelbase". Knob thread is "Standard (supports most aftermarket knobs)", with no size given. It mounts to aluminium-profile rigs with M6 holes, or a desk with the separate Universal Mounting Plate. Nothing about adjustable resistance or throw. — [MOZA support, HGP](https://support.mozaracing.com/en/support/solutions/articles/70000684329)
- Size and weight: 100 × 140 × 250 mm and 1.8 kg (MOZA product page via search excerpt). The intelligent downshift throttle blip can be enabled and adjusted in Pit House. GT Omega cites a "patented shock-absorbing damping system". — [MOZA HGP product page](https://mozaracing.com/products/hgp-shifter); [GT Omega](https://www.gtomega.co.uk/products/moza-racing-hgp-shifter)
- Review (simracingcockpit.gg):
  - H-pattern only, and it "does not offer a sequential shifting mode".
  - Push down for reverse and for 7th.
  - "Stiffer than the SQ, by some margin".
  - Metal-to-metal engagement can be loud; dampers are included.
  - Calibration is "not well documented".
  - Pit House quirks.
  - A Reddit note says some games didn't map gears 4–7 (newer firmware may fix this).
  - About $150.
  - Mounts used: a Sim-Lab shifter mount, and a custom profile bracket built by SRG.
  - Source: [simracingcockpit.gg HGP review](https://simracingcockpit.gg/moza-hgp-shifter/)
- The MOZA SGP (sequential) is documented with an M12 × 1.5 knob thread. Don't assume the HGP uses the same thread. — [MOZA SGP page (search excerpt)](https://mozaracing.com/products/sgp-shifter)
- MOZA also sells an "Active Shifter Knob" (haptic; not researched in detail). — [MOZA active shifter knob](https://mozaracing.com/products/active-shifter-knob)
- Boxflat H-pattern commands (device 26; read group 81, write group 82):
  - `hid-mode` id 1, `shifter-type` id 2, `direction` id 5, `paddle-sync` id 6
  - live X/Y output: read group 83, ids 1/2
  - calibration: write group 84, id 3 start / id 4 stop, with the sequence "Shift into R > 7th > R > Neutral"
  - Source: [serial.yml](https://github.com/Lawstorant/boxflat/blob/main/data/serial.yml); [panels/h_pattern.py](https://github.com/Lawstorant/boxflat/blob/main/boxflat/panels/h_pattern.py)
- Boxflat's "Auto Downshift Throttle Blip" (level 0–100%, 0–1000 ms, "100–300 ms typical") is done in host software. Boxflat watches the gear and writes a virtual evdev/UInput throttle device on Linux; it is not a firmware register. — [Boxflat hid_handler.py](https://github.com/Lawstorant/boxflat/blob/main/boxflat/hid_handler.py); [descriptions.yml](https://github.com/Lawstorant/boxflat/blob/main/data/descriptions.yml)
- Throw length in mm: no source found. A shifter round-up says it measured throw but published no numbers. — [Kiddofspeed shifter guide](https://www.kiddofspeed.com/?p=101763)

### Inferences
- The "H-pattern + sequential" in the brief appears to be a misunderstanding for this model. The HGP's serial command set shares device id 26 with MOZA's sequential module, and `shifter-type` id 2 exists, but no source says the HGP itself can switch to sequential. Reading `shifter-type` over serial would settle it.
- Plugged straight into the Mac over USB (as now), the HGP's own serial port should accept the same group-84 calibration commands. Device-id addressing may differ when it is connected directly instead of through the base, so try 26 and, as Boxflat does for USB-direct devices, check replies.
- Throw-at-knob changes with lever length: a taller knob or extension lengthens throw and lowers the hand force needed. That is a cheap way to make it feel more like a long-throw road car. A shorter knob gives a short-shifter feel.
- Since the HGP has no adjustable springs, the force character (the detent "click", spring centring into the 3–4 plane) can only change through a rigid mount (removes rig flex) and the knob's mass and height. No community spring-swap mod for the HGP was found.
- On the Mac, rev-matching has to come from BeamNG (driver assists or the vehicle's auto-blip, a parallel researcher's scope) or from the driver heel-and-toeing. Pit House/Boxflat's blip won't run.

### Gaps
- Throw (mm or degrees), shift force (N), and the knob thread size are unpublished. Measure with calipers (try M10 × 1.5, M12 × 1.5 and M12 × 1.25 nuts).
- No HGP spring or detent mods were found on Printables, Thingiverse, MakerWorld or Reddit in this pass.
- Whether Pit House's HGP blip is firmware-side when the HGP is chained through the base is unknown.

---

## 6. Mac/Wine-compatible tools, telemetry and haptics

### Takeaway
There is no official macOS software for MOZA racing hardware, and Pit House is Windows-only. Configuration on the Mac works through direct USB serial (Boxflat's protocol), which is the user's current method. No reports were found of SimHub running under CrossOver on macOS. A community guide does show SimHub (including ShakeIt bass shakers) running under Wine/Proton on Linux with dotnet48. BeamNG's OutGauge carries throttle, brake, clutch, gear and rpm, and its MotionSim protocol carries accelerations and rotation rates. Both are UDP streams a native Mac script can read to drive a bass shaker through CoreAudio, or MOZA rev LEDs over serial. "Torqer" could not be found by web search.

### Cited Findings
- **BeamNG protocols (official).** Enable them in "Options > Other > Protocols > OutGauge UDP protocol".
  - OutGauge uses the Live For Speed layout: speed in m/s; throttle, brake and clutch as 0–1 floats; rpm; gear (R=0, N=1, 1st=2…); dash-light bitmasks (shift light, handbrake, TC, ABS…). Some fields are N/A.
  - MotionSim packets start with "BNG1" and carry position, velocity, acceleration (excluding gravity), the up vector, roll/pitch/yaw and their rates and accelerations. They carry no pedal or rpm data.
  - Custom protocols can be added as Lua in `lua/vehicle/protocols/`.
  - No default port is stated.
  - Source: [BeamNG docs, Protocols](https://docs.beamng.com/modding/protocols/)
- Community port conventions: OutGauge 5555 in one GitHub project, SimHub's BeamNG setup uses 63392 (Simucube guide), and SimTools MotionSim uses 4123 (forum). Only one app can listen on a UDP port, so put OutGauge and MotionSim on separate ports. — [out-gauge-cluster (GitHub)](https://github.com/fuelsoft/out-gauge-cluster); [Simucube BeamNG guide](https://docs.simucube.com/TunerSoftware/games/BeamNG.html); [BeamNG forum motionSim thread](https://www.beamng.com/threads/motionsim-enabled.66137)
- **SimHub on Linux/Wine (community).** Install dotnet48 into the prefix, then run the installer in that prefix. Confirmed on SimHub 9.4.1; other versions may fail. One user ran bass shakers via a sound card plus an Arduino wind sim, and "sometimes need[s] to re-enable the audio interface". — [SimHub forum, "Guide: SimHub on Linux"](https://www.simhubdash.com/community-2/simhub-support/guide-simhub-on-linux/). ShakeIt routes effects to audio interfaces, up to 8 channels each. — [SimHub wiki, ShakeIt for bass shakers](https://github.com/zegreatclan/SimHub/wiki/Shake-It-for-bass-shakers)
- **SimHub on macOS/CrossOver:** no reports found (several searches). — [CodeWeavers forum search results, none SimHub-specific](https://www.codeweavers.com/support/forums/general/?forumcurPos=5&t=27)
- **Monocoque** is an open-source SimHub alternative for Linux. It drives bass shakers (portaudio/libpulse), tachometers, sim lights and wind over USB/Arduino, generates pulses from telemetry (rpm, gear changes, tyre slip), and lists the MOZA R5 among supported devices. macOS is not addressed. — [Monocoque (GitHub mirror)](https://github.yxlr123.workers.dev/Spacefreak18/monocoque); [simapi shaker docs](https://spacefreak18.github.io/simapi/shakers)
- **Pit House** is described only as Windows software. MOZA's macOS/Linux force-feedback announcement (FFB-Bridge) covers MOZA *Flight* hardware (for example the AB9 base with X-Plane on Apple Silicon) "rather than MOZA Racing wheel bases". — [MOZA blog, FFB-Bridge macOS/Linux](https://mozaracing.com/blogs/news/moza-ffb-bridge-macos-linux-force-feedback); [BoxThisLap](https://boxthislap.org/moza-flight-linux-macos-force-feedback/)
- **Boxflat** is distributed for Linux (Flathub). It talks to the base over the serial interface. — [Flathub](https://flathub.org/apps/io.github.lawstorant.boxflat); [computingforgeeks Linux wheel guide](https://computingforgeeks.com/best-racing-wheel-linux/)
- Other Mac FFB tools found: `fffb`, an open-source macOS FFB plugin for Logitech wheels in ETS2/ATS. — [eddieavd/fffb](https://awesome.ecosyste.ms/projects/github.com%2Feddieavd%2Ffffb)
- **Pedal haptics:** 3DRap Feeling PRO is SimHub-driven, €169–389. — [3DRap article](https://3drap.it/what-can-i-use-to-improve-the-moza-sr-p-and-sr-p-lite-pedals). MOZA's "mBooster" active pedal is a separate product. — [MOZA mBooster support](https://support.mozaracing.com/en/support/solutions/articles/70000672500-moza-mbooster-active-pedal-support). A MOZA haptic seat or butt-kicker exists only as a user feature request. — [MOZA support forum idea](https://support.mozaracing.com/support/discussions/topics/70000509602)

### Inferences
- The most reliable Mac haptics path is native, not Wine. Have BeamNG (in CrossOver) send OutGauge and MotionSim to 127.0.0.1. A small native Python/Swift listener then synthesises low-frequency audio: engine-rpm hum scaled by load, a clutch-engagement shudder keyed on the clutch value plus the rpm/speed mismatch, and gear-change thumps. The audio goes to a USB audio interface feeding an amplifier and a bass shaker on the pedal deck or seat. The user's rev-light script already uses the same OutGauge-to-native pattern; that it receives packets from the Wine bottle is assumed, not confirmed in their notes.
- SimHub under CrossOver may work, given the Linux Wine guide (dotnet48 prefix, version-sensitive), but nobody has reported it, and ShakeIt depends on Wine's audio path to CoreAudio. Treat it as an experiment, not a plan.
- Torqer is not indexed by web search. Its R5 support and price come only from the user's own earlier notes and cannot be independently verified here.

### Gaps
- No source confirms that BeamNG UDP output from inside CrossOver reaches native macOS listeners. Expected from Wine's socket mapping but untested here.
- No source on Monocoque compiling on macOS.
- No bass shaker, amplifier or audio-interface prices were gathered in this pass.

---

## 7. Ranked lever list (synthesis)

### Takeaway
The single biggest realism gain is getting any clutch pedal onto the rig. A mechanical bite-point mod on that clutch comes second, and matching the clutch axis curve over USB serial on the Mac comes third. The brake kit and HGP mount/knob changes are cheap secondary gains. Haptics (a bass shaker driven from BeamNG UDP) is the best way to "feel" clutch engagement on the Mac, but it requires DIY software.

### Cited Findings
- Costs and compatibility are as cited in sections 1–6. For example: the RS19 clutch is about $40 and end-of-life at Scan ([Scan](https://www.scan.co.uk/products/moza-racing-sr-p-lite-clutch-hall-sensor-anti-slip-adjustable)). The RS22 brake kit is £28.99 ([Scan](https://www.scan.co.uk/products/moza-performance-kit-for-sr-p-lite-moulded-spring-progressive-realistic-feel-non-linear)). The 3DRap throttle/clutch kit is €36.90–64.90 ([3DRap](https://3drap.it/what-can-i-use-to-improve-the-moza-sr-p-and-sr-p-lite-pedals)). The Alien Mods load cell is $86.95 ([SimMotion](https://simmotion.com/products/alien-mods-load-cell-kit)). The Printables cam clutch is free ([Printables 1266399](https://www.printables.com/model/1266399-moza-r3-to-r12-srp-pedals-simrig-mods)). The Boxflat commands are free ([serial.yml](https://github.com/Lawstorant/boxflat/blob/main/data/serial.yml)).

### Inferences

| # | Lever | Cost (USD, approx.) | Effort | Realism gain | Mac-compatible? | Notes |
|---|---|---|---|---|---|---|
| 1 | Add a clutch: SR-P Lite Clutch RS19 (or the Lite2 clutch if the pedals are Lite2) | ~$40–43 new; used varies | Low (bolt on, plug into pedal-set harness) | Very high (no clutch → clutch) | Yes. Appears as an axis through the R5; calibrate and configure over serial | RS19 end-of-life at Scan, out of stock at Newegg. Check MOZA US and used listings. Confirm Lite vs Lite2 first. |
| 2 | Mechanical bite point on that clutch: Printables 1266399 cam clutch (DIY) | ~$0–10 (filament + M3 screws) | Medium (print, fit, tune the ramp spacer) | High (real force drop at the bite) | Mechanical; N/A | Work in progress per the author; stock spring kept. Bite position set by the spacer. |
| 2b | Commercial alternative: 3DRap Throttle/Clutch PRO Kit (SR-P/SR-P Lite) | €36.90–64.90 + shipping | Low–medium | High (two-stage "double clutch", 4 settings) | N/A | Listed sold out; not confirmed for Lite2. |
| 3 | Clutch axis calibration, top deadzone and 5-point curve written over USB serial (Boxflat ids 8/9, 22–25/29, group 38 ids 14/18) | Free | Low (extend the existing Python script) | Medium–high (aligns game engagement with the mechanical knee) | Yes. Native Mac serial; values stored on the pedal controller | Verify via live output (group 37 id 3) or the OutGauge clutch field. |
| 4 | Brake Performance Kit RS22 (progressive spring + damping block) | ~$29 | Low (2 screws) | Medium (progressive brake helps heel-toe) | N/A | Lite brake only; stiff at first, needs a rigid rig. |
| 5 | Alien Mods SR-P Lite load cell (needs RS22), then set brake-angle-ratio to 100% over serial | ~$87 + RS22 | Medium | High for braking (force-based brake) | Yes (ratio is a serial setting) | Third-party; electrical details unverified. |
| 6 | Bass shaker on the pedal plate or seat, driven by a native Mac script from BeamNG OutGauge/MotionSim UDP | Shaker + amp + USB audio (not priced here) | Medium–high (write the synth script) | Medium–high (clutch slip, engine load, gear thumps felt) | Yes if native. SimHub under CrossOver unproven | Community view: bite point is "felt in sound and vibration". |
| 7 | HGP: rigid mount + taller/heavier aftermarket knob or extension | ~$10–40 | Low | Low–medium (longer throw, less flex, more road-car feel) | N/A | Thread size unconfirmed; measure first. No spring adjustment exists. |
| 8 | HGP calibration over serial (group 84 ids 3/4: R > 7th > R > N) | Free | Low | Low (correctness; avoids missed gears) | Yes (HGP's own USB serial) | Do once after mounting. |
| 9 | TPU replacement spring (MakerWorld 2356140) on clutch or brake | ~$1–3 filament | Low–medium | Low–medium (tunable stiffness via infill) | N/A | No force data; print-setting dependent. |
| 10 | 3DRap Pedal Excursion MOD (shorter travel) / pedal-angle spacers (Printables 1092845) | €6.90 / ~$0–5 | Low | Low (ergonomics, travel feel) | N/A | Recalibrate after changing travel. |
| 11 | R5 FFB realism (low damper/friction, spring 0, rotation matched to car) | Free | Low (already done) | Medium (already captured) | Yes (serial) | Already tuned in the user's profile. |
| 12 | Platform upgrade (CRP2 with adjustable-bite clutch; Heusinkveld Sprint; Simucube Co-Pedal; Asetek Invicta) | ~$140–500+ for the clutch alone, plus the matching pedal set | High | Very high | Partly: axes as USB HID work, vendor configuration software is Windows-only | CRP2 clutch only works with CRP2. Heusinkveld/Simucube/Asetek clutches are standalone pedals with their own Windows tools. |

### Gaps
- The realism-gain ratings are judgment calls synthesised from the cited mechanism descriptions, not measured results.
- Bass-shaker hardware cost was not researched.
- Whether the Lite2 clutch fits an original SR-P Lite set, and whether community cam mods fit the Lite2 arm, remain the key unknowns for the top two levers.
