# Round 3: Real shift-gate patterns, and how to map them onto the MOZA HGP

Date: 2026-12-02. Purpose: make the H-shifter in BeamNG reproduce each real gearbox's gate (where reverse is, how it is locked out, where neutral rests), using the MOZA HGP (7+R).

This round checks the low-confidence reverse positions in `per_car_steering_shifter_brake.md` (Q3, lines ~99-160) against primary documents: owner's-manual text and shift diagrams, parts-catalog knob listings, and retailer knob listings that state the engraved pattern.

Evidence tags: **[OEM-MANUAL]** owner's manual or supplement; **[OEM-PR]** press release or OEM press image; **[OEM-PART]** OEM parts catalog or OEM-branded accessory; **[RETAILER]** retailer or vendor listing; **[MAG]** magazine or review; **[FORUM]** owner forum.

---

## 0. HGP slot conventions used below

The HGP gate (from round 2): reverse is top-left and 7th is top-right, and both need a push-down on the lever. Gears 1-6 are a normal H.

```
 HGP slot:   R   1   3   5   7        (R and 7 need a push-down)
             |   |   |   |   |
             +---+---+---+---+
                 |   |   |
                 2   4   6
 lane:       0   1   2   3   4
```

- The HGP has **no bottom slot in lane 0 or lane 4.** So a real reverse at the bottom-right (beside 5th on a 5-speed, or beside 6th in its own lane on a 6-speed) can only be placed on slot 6 (5-speeds) or slot 7 (6-speeds, wrong vertical direction).
- **Key convention for the Lua tables:** `hgpSlot` -1 = HGP R slot (top-left, push-down); 1..6 = the H gates; 7 = HGP 7th slot (top-right, push-down). `gearIndex` -1 = reverse, 0 = neutral, 1..6 = forward gear. Any HGP slot the car does not use is mapped to 0 (neutral), so a stray push into it does nothing.
- Every table is keyed by the gearbox's forward-gear count, as requested: `slotMap = {[forwardGearCount] = {[hgpSlot] = gearIndex}}`.

---

## 1. Ford

### 1.1 Mustang S650 GT, Getrag MT-82-D4 6MT (2024-26)

**Verdict: prior note CONFIRMED.** Reverse is far left and up (left of 1st, forward), behind a pull-up collar under the knob. Pattern `R 1 3 5 / 2 4 6`.

- [OEM-MANUAL] 2024 Mustang Owner's Manual (CZJ, edition 202212), p.173 "Shifting Into Reverse": "1. Fully press the brake pedal. 2. Fully press the clutch pedal and shift into neutral. 3. Raise the collar and shift into reverse." The illustration (E99067) shows an arrow pulling the collar under the knob upward. — [2024 Mustang owner's manual PDF (mirror)](https://www.fordownersmanual.org/wp-content/uploads/pdf/2024-mustang.pdf). Ford's own copy is at fordservicecontent.com but blocks scripted downloads.
- [OEM-PR via MAG] The Drive on Ford's S650 announcement image: "The small detail confirms not only the fact the car will be a manual but also that it will have six speeds and a reverse gear up and to the left." — [The Drive](https://www.thedrive.com/news/next-gen-ford-mustang-will-keep-its-six-speed-manual-transmission)
- [RETAILER] Hurst 1630225 / 1631225 knob, titled "6-Speed Upper Left Reverse", is "specifically designed for the 2015-2024 Mustang, 2013-2018 Focus ST, 2016-2018 Focus RS, and 2014-2019 Fiesta ST with the factory 6-speed manual shifter" with "the correct factory Ford 6-speed shift pattern". — [Redline360 Hurst 1630225](https://shop.redline360.com/products/hurst-shift-knob-ford-mustang-focus-st-focus-rs-fiesta-st-14-23-6-speed-upper-left-reverse-m12-x-1-25-thread-1630225-white)
- [RETAILER] Steeda collar listing: "The all new Ford S550 / S650 Mustang shifter utilizes a reverse pull up collar rather than the previous push down method." (The 2011-14 S197 MT-82 used push-down.) — [Lethal Performance, Steeda 555-7081](https://www.lethalperformance.com/products/steeda-delrin-reverse-lockout-collar-2015-2026-mustang-gt-ecoboost-v6-555-7081)
- Neutral plane: not stated by Ford for the MT-82. Assume the usual 3-4 plane.
- Unusual: owners report the collar can bind or fail to return; MT-82 shift quality is a known complaint (see `per_car_steering_shifter_brake.md`). Nothing unusual about the gate itself.

### 1.2 Mustang Dark Horse, Tremec TR-3160 6MT (2024-26)

**Verdict: same gate as the GT.** Reverse far left and up, pull-up collar. The same factory knob pattern fits both cars.

- [OEM-PART] Ford Performance M-7213-T "Dark Horse" anodized-titanium knob. Product photos (AmericanMuscle images TL-386487 alt1-4) show the engraving `R 1 3 5` on top and `2 4 6` below, with R in its own lane left of 1st, at the top. Ford sells the same knob for "2015-2026" GT and Dark Horse manuals, which only works if both share the same pattern. — [AmericanMuscle M-7213-T](https://www.americanmuscle.com/ford-performance-mustang-dark-horse-6-speed-shift-knob-anodized-titanium-m-7213-t.html); [LMR M7213T](https://lmr.com/item/M7213T/ford-performance-mustang-dark-horse-titanium-knob-15-24) ("A factory six-speed shift pattern is engraved into the top")
- [FORUM] Dark Horse owner: "After pulling up on the reverse lockout, sometimes I have trouble getting it into reverse". — [mustang7g](https://www.mustang7g.com/forums/threads/dh-manual-difficult-getting-into-reverse.168533/)
- [RETAILER] Barton TR-3160 shifter (GT350/Mach 1/Dark Horse): "maintains factory Pull-Up reverse lockout feature. Featuring firm centering springs, you get a perfect 2-3 shift every time" — this implies the lever is sprung to centre on the 3-4 plane. — [LMR Barton BMDARK1](https://lmr.com/item/BTN-BMDARK1/barton-mustang-short-throw-shifter-tr-3160-15-25)
- [FORUM] On the GT350's TR-3160, a "reverse inhibiting solenoid" blocks reverse above about 3 mph. — [SVTPerformance](https://www.svtperformance.com/threads/gt350-tremec-tr3160.1045402/). Not confirmed for the Dark Horse.

### 1.3 Focus ST Mk3 6MT (2013-18; Ford 6-speed, MMT6 per vendor listings)

**Verdict: prior note CONFIRMED.** Reverse far left and forward, lift-up ring.

- [OEM-MANUAL] 2014 Focus ST Supplement, p.11 "Driving Your Focus ST": "5. To engage reverse, lift up on the reverse lockout ring located under the shift knob and move the transmission selector lever fully to the left and forward." (Page image viewed.) — [carmanualsonline, 2014 Focus ST Supplement](https://www.carmanualsonline.info/ford-focus-2014-3-g-st-supplement-manual/2); same wording in the 2015 supplement ("lift up on the reverse lockout ring found under the shift knob and move the transmission fully to the left and forward") — [manualzilla 2015 Focus ST Supplement](https://manualzilla.com/doc/6033790/2015-ford-focus-st-supplement)
- [OEM-PART] Ford Performance M-7213-FSTCF carbon knob "with a 6-Speed Pattern" fits both "2013-2018 Focus ST or 2014-2019 Fiesta ST" and "retains the factory reverse lockout feature". — [CJ Pony Parts M7213FSTCF](https://www.cjponyparts.com/ford-performance-shift-knob-carbon-fiber-with-6-speed-pattern-st-logo-focus-st-2013-2018-fiesta-st-2014-2019/p/M7213FSTCF/)
- [RETAILER] Hurst "6-Speed Upper Left Reverse" knob lists the 2013-2018 Focus ST (see 1.1).
- Neutral plane: same Ford 6-speed knob and diagram family as the Fiesta ST, which Ford draws resting in the 3-4 plane (see 1.4).

### 1.4 Fiesta ST Mk7 6MT (2014-19; Ford B6)

**Verdict: prior note CONFIRMED, with an OEM gate diagram.** Reverse far left and up, raise-the-collar lockout, neutral drawn in the 3-4 plane.

- [OEM-MANUAL] 2014 Fiesta ST Supplement, "Manual Transmission - 1.6L EcoBoost" (spec table: "Ford B6 6-speed manual"). The gate diagram (E144954) shows `R 1 3 5` across the top and `2 4 6` across the bottom. R sits in its own lane left of 1st, at the top, and a grey dot marks the lever at rest in the 3-4 plane. The text says: "3. Raise the collar below the transmission selector lever to select reverse gear. Note: This is a lockout feature which protects the transmission from accidentally engaging reverse gear when intending to select first gear." (Page images viewed.) — [carmanualsonline, 2014 Fiesta ST Supplement](https://www.carmanualsonline.info/ford-fiesta-2014-6-g-st-supplement-manual/2)
- The 2015 Focus ST supplement uses the same diagram number (E144954) on its manual-transmission page, per the manualzilla text above.
- Unusual: the supplement says to wait in neutral "at least three seconds before moving it to reverse". Reverse is unsynchronised.

---

## 2. Honda / Acura

**Big correction to the prior notes:** every Honda in this set puts reverse to the right of the 5/6 row and pulled back toward the driver (bottom-right). That includes the 10th/11th-gen Type R and Si, which the prior notes did not cover. **No Honda here uses a lift ring.** The lockouts come in three kinds:
- **Electric, speed-based (DC5, FG2/FA5, FK8, FL5, FE1):** a solenoid blocks the sideways move into the reverse lane above about 12 mph.
- **Mechanical push-down (S2000).**
- **A plain "no 5th-to-R" block (EP3 5MT).**

The electric lockout blocks the sideways move into the reverse lane, not the pull back into gear. The 2007 Civic Si service manual says: above 12 mph "the select lever can not rotate to the reverse select position"; "At a vehicle speed of 12 mph (20 km/h) or more… [the ECM] activates the reverse lockout solenoid… At… 9 mph (15 km/h) or less… the ECM turns off the reverse lockout solenoid." — [2007 Civic Si service manual (lemon-manuals mirror)](https://lemon-manuals.la/Honda/2007/Civic%20Si%20L4-2.0L/Repair%20and%20Diagnosis/Transmission%20and%20Drivetrain/Manual%20Transmission%2FTransaxle/Gear%20Lockout/Description%20and%20Operation/)

### 2.1 Civic Type R FL5 (2023+) 6MT

**Verdict: reverse bottom-right (beside 6th, pulled back). Speed-based lockout, no ring, no push-down.**
- [OEM-MANUAL] 2023 Civic Hatchback/Type R owner's manual (publication 31T40610). The p.509 knob drawing shows bottom row "2 4 6 R" (I viewed this image myself). p.512: "The manual transmission has a lockout mechanism that stops you from accidentally shifting into R from a forward gear while the vehicle is moving above a certain speed… 1. Depress the clutch pedal, move the shift lever all the way to the left, and shift to R." The "all the way to the left" step is the reset procedure (go to the 1-2 side first), not the direction of reverse. — [carmanualsonline, 2023 Civic owner's manual](https://www.carmanualsonline.info/honda-civic-2023-owners-manual/52)
- [FORUM] "go into the furthest gear away from Reverse, which is 1st gear for us, then go into Reverse." — [civicxi](https://www.civicxi.com/forum/threads/reverse-issues.53758/)
- Neutral: the diagram puts N on the 3-4 line. No sentence states it.

### 2.2 Civic Type R FK8 (2017-21) 6MT

**Verdict: same as the FL5.**
- [OEM-MANUAL] US 2020 Civic Hatchback manual, which covers the Type R (pp.464, 467): same lockout wording, and the diagram shows 1-3-5 over 2-4-6-R. — [Honda techinfo ATGG2020OM PDF](https://techinfo.honda.com/rjanisis/pubs/OM/AH/ATGG2020OM/enu/ATGG2020OM.PDF)
- [OEM-MANUAL] Honda UK 2017 Civic Type R manual (pp.506, 510): same wording and diagram. — [Honda UK 2017 Civic Type R manual PDF](https://www.honda.co.uk/content/dam/local/uk/cars/owners/manuals/2017%20Civic%20Type%20R%20Petrol%20Owners%20Manual.pdf)
- [FORUM] "Some cars have a lockout ring… but Honda doesn't use one." — [civicx](https://www.civicx.com/forum/threads/no-manual-reverse-lockout.56817/)

### 2.3 Civic Si FE1 (2022+) 6MT

**Verdict: same as the FL5.** In this manual's diagram, N sits at the 3-4 crossing, and the reverse branch runs right past the 5/6 lane and then back.
- [OEM-MANUAL] 2022 Civic Sedan manual (the only manual sedan that year is the Si): same reverse-lockout text. — [Honda techinfo 2022 Civic Sedan](https://techinfo.honda.com/rjanisis/pubs/OM/AH/AT202222IOM/enu/details/131229047-345963.html)

### 2.4 Acura RSX Type-S DC5 (2002-06) 6MT

**Verdict: prior note CONFIRMED (R far right, back). Lockout is an electric solenoid.**
- [OEM-MANUAL] 2004 RSX manual, p.138: "The 6-speed manual transmission has an electric lockout so you cannot accidentally shift from Fifth to Reverse instead of Sixth. If you cannot shift to Reverse when the vehicle is stopped: With the clutch pedal pressed, move the shift lever to the First/Second gear side of the Neutral gate, then shift to Reverse." — [carmanualsonline, 2004 RSX](https://www.carmanualsonline.info/acura-rsx-2004-owner-s-manual/15)
- [OEM service manual] 2002 RSX: the ECM grounds the reverse-lockout solenoid above 12 mph, and a return spring frees it below 9 mph. — [lemon-manuals 2002 RSX](https://lemon-manuals.la/Acura/2002/RSX%20L4-2.0L%20%28VTEC%29/Repair%20and%20Diagnosis/Transmission%20and%20Drivetrain/Manual%20Transmission%2FTransaxle/Gear%20Lockout/Description%20and%20Operation/)

### 2.5 Civic Si EP3 (2002-05) 5MT

**Verdict: prior note CONFIRMED.** Reverse is directly below 5th, in 5th's lane, pulled back: `1 3 5 / 2 4 R`. The only lockout is a mechanical block on going straight from 5th to R.
- [OEM-MANUAL] 2005 Civic Hatchback (Si), p.124: "It has a lockout so you cannot shift directly from Fifth to Reverse." The manual drawing of the knob reads 1-3-5 over 2-4-R. — [carmanualsonline, 2005 Civic Hatchback](https://www.carmanualsonline.info/honda-civic-hatchback-2005-7-g-owners-manual/12)
- Unusual: the lever comes out of the dashboard, not the floor.

### 2.6 Civic Si 8th gen FG2/FA5 (2006-11) 6MT

**Verdict: reverse bottom-right beside 6th. Electric speed lockout, no ring, no push-down.**
- [OEM-MANUAL] 2006 Civic Coupe, pp.195-197: "It has a lockout so you cannot shift directly from fifth to reverse. On vehicles with 6-speed manual transmission, the lockout system prevents you from shifting directly from any forward gear to reverse while the vehicle is moving at a certain speed." — [carmanualsonline, 2006 Civic Coupe](https://www.carmanualsonline.info/honda-civic-coupe-2006-8-g-owners-manual/20)
- [FORUM, search snippet only] "There is no lift-up or push-down release on reverse and it's so close to 6th." (8thcivic)

### 2.7 Honda S2000 (AP1/AP2) 6MT

**Verdict: prior note CONFIRMED on position (R far right, back, beside 6th). Lockout CORRECTED to push-down.** The prior notes called it "sideways pressure", from Honda's press release.
- [OEM-MANUAL] 2002 S2000, p.140: "The 6-speed manual transmission has a lockout so you cannot accidentally shift from Fifth to Reverse instead of Sixth. With the clutch pedal depressed, move the shift lever to the Reverse side of the Neutral gate. Then push the shift lever down and shift to Reverse." The 2004 and 2008 manuals say the same. — [carmanualsonline, 2002 S2000](https://www.carmanualsonline.info/honda-s2000-2002-1-g-owners-manual/14)
- [OEM-PR] "the shift-lever neutral position lies on the 3rd-gear/4th-gear axis… Reverse-gear lockout is a mechanical type, which can be released by pressing the shift lever to the side." — [Honda S2000 transmission release](https://hondanews.com/en-US/releases/release-4a111fc377fd37d93a2f73004c34c870-honda-s2000-transmission). Three model years of owner's manuals and owner consensus say push down, so the press release's "to the side" is probably loose wording.
- [OEM-PART photo / RETAILER] Genuine Honda S2000 Type S knob (54102-S2A-C00): the bottom row ends "4 6 R". — [photo](https://site.icbmotorsport.com/New3/JDM_S2000_TypeS_Knob.jpg). Core Shifters sells one knob for S2000, Civic Si and RSX Type-S as "6 speed shift pattern - Reverse lower right". — [core-shifters](https://core-shifters.com/products/6-speed-rdr-engraved-shift-knob-black-10mm-x-1-50-for-2000-2009-honda-s2000-civic-si-rsx-type-s)
- Unusual: reverse has a single-cone synchro.

---

## 3. Mazda / Toyota / Subaru

### 3.1 Mazda MX-5 ND (2016+) 6MT

**Verdict: prior note CONFIRMED.** R is top-left (left of 1st, forward), and you push the whole lever down. Pattern `R 1 3 5 / 2 4 6`, and the manual figure puts neutral on the 3-4 line.
- [OEM-MANUAL] "Your vehicle is equipped with a device to prevent shifting to R (reverse) by mistake. Push the shift lever downward and shift to R." — [Mazda USA 2020 MX-5 manual](https://www.mazdausa.com/static/manuals/2020/mx5/contents/05290100.html); [Mazda global ND manual](https://owners-manual.mazda.com/gen/en/mx-5/mx-5_8gu7ee18e/contents/05290100.html)
- Unusual: Mazda warns that too much sideways force on a 5th-to-4th shift can land in 2nd.

### 3.2 Mazda MX-5 NC (2006-15) 6MT and 5MT

**Verdict: 6MT is the same as the ND (R top-left, push-down). The 5MT is different: R bottom-right beside 5th, and you just have to pass through neutral.** Both figures put neutral on the 3-4 line.
- [OEM-MANUAL] 2012 MX-5 manual, pp.5-11/5-12. 6MT: "Vehicles with 6-speed transmission are equipped with a device to prevent shifting to R (reverse) by mistake. Push the shift lever downward and shift to R." 5MT (`1 3 5 / 2 4 R`): "A safety feature prevents accidental shifting from 5 to R (reverse). The shift lever must be put in neutral before being shifted to R." — [Mazda USA 2012 MX-5 manual PDF](https://www.mazdausa.com/siteassets/pdf/owners-optimized/2012/mx5-miata/2012-mx-5-owners-manual.pdf)

### 3.3 Toyota GR86 / Subaru BRZ (2nd gen 2022+, and 1st gen 86/FR-S/BRZ) 6MT

**Verdict: reverse top-left (left of 1st, forward), lift ring.** This settles the side the prior notes left open. Both generations are the same. The drawings put N on the 3-4 line.
- [OEM-MANUAL] 2022 GR86 manual, p.153: "Shift the shift lever to R while lifting up the ring section." — [Toyota OM18129U PDF](https://assets.sia.toyota.com/publications/en/om-s/OM18129U/pdf/OM18129U.pdf)
- [OEM-MANUAL] 2022 BRZ Getting Started Guide, p.29: "raise and hold the slider ring, move the lever into the 'R' position, then release the slider ring." The photo shows the knob `R 1 3 5 / 2 4 6` with R circled, top-left. — [Subaru MSA5B2206A PDF](https://techinfo.subaru.com/stis/doc/ownerManual/MSA5B2206A_STIS.pdf)
- [OEM-MANUAL] Scion FR-S manual (2015-16), p.145: same pattern and same ring. — [Toyota OM18027U PDF](https://assets.sia.toyota.com/publications/en/om-s/OM18027U/pdf/OM18027U.pdf)

### 3.4 Toyota AE86 (T50 5MT)

**Verdict: prior note CONFIRMED on position (R bottom-right, beside 5th, `1 3 5 / 2 4 R`). The lockout is uncertain; most likely the driver operates nothing.**
- [OEM-PART photo] Genuine Toyota knob 33504-24010-C1 reads "1 3 5 / 2 4 (R)". The parts catalog lists it for 1981-92 Corolla, including AE86 frame codes such as AE86L-ECMQFA. — [Cruiser Parts](https://shop.cruiserparts.net/index.php?main_page=product_info&products_id=33334); [ToyotaPartsDeal 33504-24010-C1](https://www.toyotapartsdeal.com/oem/toyota~knob~sub~assy~shift~lever~33504-24010-c1.html)
- [OEM service manual] The 1983-87 Corolla GT-S repair manual lists an internal "reverse restrict pin" in the T50. This probably shows up as spring resistance into the 5/R lane, but that is an inference. — [archive.org AE86 repair manual](https://archive.org/details/ae86-repair-manual)
- [FORUM, snippet only] "you need to lift to go into reverse for the older pre-AE86 T50s but the one that came in the AE86 you don't." (r/AE86)
- I could not obtain the owner's manual.

### 3.5 Toyota GR Supra A90/A91 6MT (2023+, ZF S6-53 per prior notes; designation not re-checked)

**Verdict: reverse top-left (left of 1st, forward). The lockout is a hard push left past a spring (BMW style), with no collar and no push-down.** Neutral is inferred to rest in the 3-4 plane, because the manual says to press right for 5th and 6th.
- [OEM-MANUAL] 2023 GR Supra manual, p.131: the diagram shows `R 1 3 5 / 2 4 6`. It says: "Reverse gear: Select only when the vehicle is stationary." and "When shifting into 5th or 6th gear, press the gearshift lever to the right." — [Toyota OM9A457U PDF](https://assets.sia.toyota.com/publications/en/om-s/OM9A457U/pdf/OM9A457U.pdf)
- [OEM-MANUAL, sister BMW] BMW M4 manual: "To overcome the resistance push the gearshift lever dynamically to the left and engage reverse gear with a forward shifting movement." Owners quote the same sentence from the 2022 Z4 manual. (Read on manualslib; URL not captured.)
- [FORUM] "to go into reverse you press hard to the left from neutral to get over the lockout and into the reverse zone, then move the shifter up." — [supramkv](https://www.supramkv.com/threads/manual-transmission-issue-with-reverse-2nd-gear.26664/)
- Unusual: on hard 3rd-to-2nd downshifts, owners report the lever overshooting into the reverse-lockout zone.

---

## 4. Porsche / BMW

None of these uses a lift collar or a push-down. Every documented lockout is extra sideways force against a spring, or (986 5MT) a block on going straight from 5th to R.

### 4.1 Porsche 986 Boxster S 6MT (G86/20)

**Verdict (new; the prior notes had nothing): reverse far left and forward, in its own lane left of 1st. Lockout is a hard push left against a spring.** Pattern `R 1 3 5 / 2 4 6`.
- [RETAILER photo] 986 Boxster S 6-speed knob. The engraving reads `R 1 3 5` over `2 4 6`, with R left of 1st at the top (photo viewed). — [MS Road Race](https://msroadrace.com/Porsche-986-Boxster-S-6-Speed-Shift-Knob-98642407506EAN-Black). Caveat: the listing's part number (98642407506EAN) is listed elsewhere as the 5-speed knob, but the photo clearly shows the 6-speed pattern.
- [FORUM] "If it's a 6 speed, clutch in, over HARD left and up." Another poster: "push harder..over to the left and up!" The model year isn't stated, so it could be a 986 or a 987. — [6speedonline](https://www.6speedonline.com/forums/boxster-cayman/130985-putting-boxster-into-reverse.html)
- [OEM-PART] The 986 parts catalogue lists separate shift rods for 1/2, 3/4, 5/6 and reverse. — [archive.org 986 bundle](https://archive.org/details/986_20251108)
- Neutral plane: not stated. Assume 3-4.
- I could not get a 986-era owner's manual. The 987 manual only says "The positions of the gears are shown on the shift diagram on the gearshift lever."

### 4.1b Porsche 986 Boxster (base) 5MT (G86/00, G86/01), for reference

**Reverse is in the OPPOSITE corner from the 6-speed:** bottom-right, below 5th in 5th's lane (`1 3 5 / 2 4 R`). There is a block on going straight from 5th to R.
- [RETAILER photo] 986 5-speed knob: `1 3 5 / 2 4 R`, with a break in the line between 5 and R (photo viewed). — [Redline Auto Parts BX062](https://www.redlineautoparts.com/porsche/1997-2004-boxster-996-911/1997-2004-porsche-986-boxster-5-speed-aluminum-look-shift-knob-w-boot-graphite-grey-bx062/)
- [OEM workshop manual] Group 34: "If the 5th and reverse gears stick or catch … first remove the lock for the 5th and reverse gears"; "Turn shift lever 'C' counterclockwise to the upper stop (shift gate 1/2)". — [archive.org 986 bundle](https://archive.org/details/986_20251108)

### 4.2 BMW E36 M3 US (1995-99) 5MT, ZF S5D 320Z

**Verdict: prior note CORRECTED. Reverse is far left and forward (`R 1 3 5 / 2 4`), not down-right.** Lockout: "slight resistance" to the left, from a spring detent. Neutral is in the 3-4 plane (stated by BMW).
- [OEM-MANUAL] 1999 E36 owner's manual (318i-328is, part no. 01 41 9 790 377), p.57. The illustration shows `R 1 3 5 / 2 4`. "The shift lever's neutral plane (dot in the illustration) is located between 3rd and 4th gears." "Reverse: Select only with the vehicle stationary. Press the shift lever to the left to overcome the slight resistance." — [archive.org BMW E36 owner's manual](https://archive.org/details/BMW_E36_owners_manual). This is the 328i book, and the 328i shares the ZF box with the US M3. I did not find the separate M3 handbook.
- [RETAILER] ZF detent repair kit "includes 5th & Reverse Gear Detents" for the box "used on the E36 328i/M3". — [BimmerWorld](https://www.bimmerworld.com/Driveline-Shifter/Transmissions-Accessories/ZF-Transmission-Detent-Repair-Kit.html)

### 4.3 BMW E36 M3 Euro 3.2 Evo (1996-99) 6MT, Getrag 420G

**Verdict: reverse far left and forward (`R 1 3 5 / 2 4 6`), push left against resistance.** Neutral is in the 3-4 plane, and the 5/6 plane needs a press to the right.
- [OEM-PART + photo] BMW M 6-speed knob 25 11 2 228 742 ("MSport-6Gang"), listed for "1997-1999 BMW M3 (E36)". The photo shows R beside 1 on the top row and 2 4 6 below (photo viewed by the agent). — [BMWPartsDeal 25112228742](https://www.bmwpartsdeal.com/parts/bmw-illuminated_leather_searstick_knob-25112228742.html)
- [OEM-MANUAL, same gearbox in the E46 M3] "Press the shift lever to the left to overcome the resistance." "When shifting gears in the 5th/6th gear plane, be sure to press the gearshift lever to the right in order to prevent inadvertent selection of a gear in the 3rd/4th gear plane." — [archive.org E46 M3 manual](https://archive.org/details/manualzilla-id-7299992)

### 4.4 BMW E30 325i 5MT, Getrag 260

**Verdict: prior note CONFIRMED.** Reverse far left and forward (`R 1 3 5 / 2 4`). Neutral springs back to the 3-4 plane. The lockout is a light reverse detent spring; the manual is silent on it.
- [OEM-MANUAL] 325i/325is/325iX owner's manual (US, 5/89), p.25. The illustration shows `R 1 3 5 / 2 4`. "The gear lever automatically slips back into neutral position between 3rd and 4th gears (indicated by the dot on the shift pattern)." — [shiftbmw.com E30 325i owner's manual PDF](https://shiftbmw.com/wp-content/uploads/2020/06/BMW-E30-325i-325is-owners-manual.pdf)
- [FORUM] Getrag 260 detent springs: "the short spring is for reverse and 5th". — [r3vlimited](https://www.r3vlimited.com/board/forum/e30-technical-forums/engine-drivetrain/transmission-driveline/85301-getrag-260-detent-springs)

### 4.5 BMW E30 M3, Getrag 265: dogleg is EURO-ONLY

**Verdict: correction to the brief. US E30 M3s did NOT have the dogleg.** They used the overdrive Getrag 265 with a normal H, with ratios identical to the 325i (3.83/2.20/1.40/1.00/0.81). The dogleg (`R` top-left with `1` directly below it, then straight 2-3 and 4-5 lanes) was European.
- [3RD/wiki] "North American-spec: Overdrive unit (shared with the E30 325i) with a standard 'H' layout". — [E30 Zone wiki](https://www.e30zone.net/e30wiki/index.php/M3)
- [OEM workshop manual] The M3 manual lists a "GETRAG 265/6 Five Speed Manual Transmission with Overdrive". — [e30archive](https://e30archive.com/documents/E30-M3-320is/index-all.html)
- [OEM-PART via RETAILER] BMW knob emblem 25111220955: "dogleg five-speed shift pattern (reverse is in the upper left corner, with 1st directly beneath it)". — [ECS Tuning](https://www.ecstuning.com/b-genuine-bmw-parts/dogleg-gearbox-shift-knob-emblem/25111220955/)
- [FORUM] "reverse and first being almost in the same line, and two more linear patterns (2-3, 4-5)." — [r3vlimited](https://www.r3vlimited.com/board/forum/e30-technical-forums/m3-technical-discussion/269224-dogleg-gear-box-identification)
- **US M3 pattern:** probably the same as the 325i (R top-left, neutral in 3-4). Medium confidence. One S14.net poster suggested `1 3 5 / 2 4 R` for the US car but said he wasn't sure, and the page could not be opened.
- **Dogleg lockout and neutral plane: not verified.** No source mentions a collar or push-down. Neutral in the 2-3 plane is the usual description of a dogleg, but no fetched source states it for this car.

---

## 5. What changed versus the prior notes (per_car_steering_shifter_brake.md, Q3 Inferences)

| Prior claim | Verdict | Correct version |
|---|---|---|
| S650: R up-left | Confirmed | Plus a pull-up collar |
| Dark Horse: pull-up lockout | Confirmed | Same gate as the GT |
| Focus/Fiesta ST: R left of 1st, collar | Confirmed | Fiesta neutral drawn in 3-4 |
| Honda 6MTs: R far right/down | Confirmed | Lockout is electric, ~12 mph |
| EP3 5MT: R right/down | Confirmed | 5th-to-R block only |
| S2000: sideways-pressure lockout | **Corrected** | Push lever DOWN (manuals) |
| ND: push down, R left/up | Confirmed | NC 5MT differs: R bottom-right |
| GR86: lift ring, side unknown | Resolved | R top-left |
| E36 M3: R down-right | **Wrong** | R top-left, spring resistance |
| E30 325i: R up-left | Confirmed | Neutral in 3-4 (manual) |
| E30 M3 dogleg (as US car) | **Corrected** | Dogleg is Euro; US = normal H |
| AE86: R down-right | Confirmed | Lockout unclear (none likely) |
| 986 S 6MT: unknown | Resolved | R top-left, hard push left |

---

## 6. Mapping onto the HGP

### 6.1 How each real gate fits

- **R top-left, 6-speed** (S650 GT and Dark Horse, Focus ST, Fiesta ST, ND, NC 6MT, GR86/BRZ, GR Supra, 986 S 6MT, E36 M3 Evo): **identity map.** The HGP R slot is in the same place. Its push-down stands in for the real lockout. It is an exact match on the MX-5 (push-down). On the Fords and GR86 the real action is a lift instead of a push. On the BMW, Porsche and Supra, the real action is a hard sideways push.
- **R top-left, 5-speed** (E36 M3 US, E30 325i, E30 M3 US): identity for R and 1-5. HGP slots 6 and 7 go to neutral.
- **R bottom-right in its own lane, 6-speed** (all the Honda 6MTs, S2000): there is **no bottom-right slot on the HGP.** The closest is **HGP slot 7** (the correct lane, right of 5/6, but at the top instead of the bottom). Its push-down actually mimics the S2000's push-down. HGP R goes to neutral.
- **R below 5th, 5-speed** (EP3, AE86, NC 5MT, 986 base 5MT): **HGP slot 6 is exactly where reverse is.** The HGP has no lockout there. To copy the real "no 5th-to-R" block, add a software rule: reverse is only accepted if the previous slot was neutral.
- **E30 M3 Euro dogleg:** there are two options.
  - **(A) Physically closest:** HGP 1 (top of lane 1) → R, HGP 2 → 1st, HGP 3/4 → 2nd/3rd, HGP 5/6 → 4th/5th, and HGP R → neutral. This puts R directly above 1st, makes 1→2 the dogleg diagonal, and makes 2-3 and 4-5 straight pulls, exactly like the car. It loses the push-down on reverse.
  - **(B) Keeps the push-down on R:** HGP R → R, HGP 1 → neutral, rest as (A). R is then one lane further left than on the car.
  - Use (A) unless accidental reverse selections become a problem.
- **Speed lockouts** (Honda electric; TR-3160 solenoid on the GT350, ~3 mph, not confirmed for the Dark Horse): the HGP cannot do these. Emulate them in Lua by refusing reverse above the lock speed.

### 6.2 Lua data

```lua
-- HGP slot keys: -1 = HGP "R" slot (top-left, push-down); 1..6 = H gates; 7 = HGP "7" slot (top-right, push-down)
-- gear values:   -1 = reverse, 0 = neutral, 1..6 = forward gear
-- Layout: slotMap = { [forwardGearCount] = { [hgpSlot] = gearIndex } }

local T6_RUL = { [6] = { [-1]=-1, [1]=1, [2]=2, [3]=3, [4]=4, [5]=5, [6]=6,  [7]=0  } } -- R top-left (identity)
local T6_RDR = { [6] = { [-1]=0,  [1]=1, [2]=2, [3]=3, [4]=4, [5]=5, [6]=6,  [7]=-1 } } -- R bottom-right own lane -> HGP 7
local T5_RUL = { [5] = { [-1]=-1, [1]=1, [2]=2, [3]=3, [4]=4, [5]=5, [6]=0,  [7]=0  } } -- R top-left, 5-speed
local T5_RDR = { [5] = { [-1]=0,  [1]=1, [2]=2, [3]=3, [4]=4, [5]=5, [6]=-1, [7]=0  } } -- R under 5th -> HGP 6 (exact)
local T5_DOGLEG      = { [5] = { [-1]=0,  [1]=-1, [2]=1, [3]=2, [4]=3, [5]=4, [6]=5, [7]=0 } } -- (A) closest
local T5_DOGLEG_LOCK = { [5] = { [-1]=-1, [1]=0,  [2]=1, [3]=2, [4]=3, [5]=4, [6]=5, [7]=0 } } -- (B) keeps push-down

-- Optional behaviour flags per gearbox:
--   requireNeutralBeforeR = true  -> ignore an R request unless the last slot was neutral (5th-to-R block)
--   reverseInhibit = { lockAboveKph = 20, unlockBelowKph = 15 } -> Honda electric lockout (12 / 9 mph)

local gearboxes = {
  ford_mustang_s650_gt_mt82   = { slotMap = T6_RUL, lockout = "lift_collar" },
  ford_mustang_darkhorse_3160 = { slotMap = T6_RUL, lockout = "lift_collar" },
  ford_focus_st_mk3           = { slotMap = T6_RUL, lockout = "lift_collar" },
  ford_fiesta_st_mk7_b6       = { slotMap = T6_RUL, lockout = "lift_collar" },
  honda_civic_typer_fl5       = { slotMap = T6_RDR, lockout = "electric", reverseInhibit = { lockAboveKph = 20, unlockBelowKph = 15 } }, -- FL5 speeds not published; uses DC5/FG2 values
  honda_civic_typer_fk8       = { slotMap = T6_RDR, lockout = "electric", reverseInhibit = { lockAboveKph = 20, unlockBelowKph = 15 } }, -- same caveat
  honda_civic_si_fe1          = { slotMap = T6_RDR, lockout = "electric", reverseInhibit = { lockAboveKph = 20, unlockBelowKph = 15 } }, -- same caveat
  acura_rsx_types_dc5         = { slotMap = T6_RDR, lockout = "electric", reverseInhibit = { lockAboveKph = 20, unlockBelowKph = 15 } },
  honda_civic_si_fg2_fa5      = { slotMap = T6_RDR, lockout = "electric", reverseInhibit = { lockAboveKph = 20, unlockBelowKph = 15 } },
  honda_civic_si_ep3_5mt      = { slotMap = T5_RDR, lockout = "no_5_to_R", requireNeutralBeforeR = true },
  honda_s2000                 = { slotMap = T6_RDR, lockout = "push_down" },
  mazda_mx5_nd_6mt            = { slotMap = T6_RUL, lockout = "push_down" },
  mazda_mx5_nc                = { slotMap = { [5] = T5_RDR[5], [6] = T6_RUL[6] }, lockout = { [5] = "no_5_to_R", [6] = "push_down" } },
  toyota_gr86_subaru_brz      = { slotMap = T6_RUL, lockout = "lift_collar" }, -- both generations
  toyota_ae86_t50             = { slotMap = T5_RDR, lockout = "none_or_spring" },
  toyota_gr_supra_6mt         = { slotMap = T6_RUL, lockout = "spring_left" },
  porsche_986                 = { slotMap = { [5] = T5_RDR[5], [6] = T6_RUL[6] }, lockout = { [5] = "no_5_to_R", [6] = "spring_left" } },
  bmw_e36_m3                  = { slotMap = { [5] = T5_RUL[5], [6] = T6_RUL[6] }, lockout = "spring_left" }, -- US 5MT / Euro Evo 6MT
  bmw_e30_325i_getrag260      = { slotMap = T5_RUL, lockout = "spring_left" },
  bmw_e30_m3_us_getrag265     = { slotMap = T5_RUL, lockout = "spring_left" },   -- medium confidence
  bmw_e30_m3_euro_dogleg      = { slotMap = T5_DOGLEG, lockout = "unknown" },    -- or T5_DOGLEG_LOCK
}
```

Notes on the data:
- The MX-5 NC, 986 and E36 M3 each came with a 5-speed and a 6-speed that use different gates. The `[forwardGearCount]` key picks the right one automatically.
- The E30 M3 US and Euro gearboxes are both 5-speeds, so the gear count **cannot** tell them apart. Pick by variant name.
- The FL5, FK8 and FE1 manuals only say "a certain speed". The 12/9 mph (20/15 km/h) thresholds come from the RSX and 2007 Civic Si service manuals.

---

## 7. Final table

`T6_RUL` etc. refer to the Lua templates in 6.2. "TL" = top-left, beyond 1st (forward). "BR" = bottom-right, pulled back.

| Gearbox | Reverse position | Lockout | Source | Confidence | slotMap |
|---|---|---|---|---|---|
| Mustang S650 GT, MT-82-D4 6MT | TL, own lane | Pull-up collar | Ford OM 2024 p.173 + Hurst knob | High | `T6_RUL` |
| Mustang Dark Horse, TR-3160 6MT | TL, own lane | Pull-up collar | Ford Perf. M-7213-T knob photo | High | `T6_RUL` |
| Civic Type R FL5 6MT | BR, own lane | Electric, speed-based | Honda OM 2023 p.509/512 | High | `T6_RDR` |
| Civic Type R FK8 6MT | BR, own lane | Electric, speed-based | Honda OM 2020 / UK 2017 | High | `T6_RDR` |
| Civic Si FE1 6MT | BR, own lane | Electric, speed-based | Honda OM 2022 Sedan | High | `T6_RDR` |
| RSX Type-S DC5 6MT | BR, own lane | Electric, ≥12 mph lock | Acura OM 2004 p.138 + SM | High | `T6_RDR` |
| Civic Si EP3 5MT | Below 5th | No 5th→R | Honda OM 2005 p.124 | High | `T5_RDR` |
| Civic Si FG2/FA5 6MT | BR, own lane | Electric, ≥12 mph lock | Honda OM 2006 + 2007 SM | High | `T6_RDR` |
| Focus ST Mk3 6MT | TL, own lane | Lift ring | Ford ST Suppl. 2014 p.11 | High | `T6_RUL` |
| Fiesta ST Mk7 B6 6MT | TL, own lane | Raise collar | Ford ST Suppl. 2014 diagram | High | `T6_RUL` |
| Porsche 986 S G86/20 6MT | TL, own lane | Hard push left | Knob photo + forum | Med-high | `T6_RUL` |
| Porsche 986 G86/01 5MT | Below 5th | No 5th→R | Knob photo + WSM | High | `T5_RDR` |
| Honda S2000 6MT | BR, own lane | Push lever down | Honda OM 2002/04/08 | High | `T6_RDR` |
| Mazda MX-5 ND 6MT | TL, own lane | Push lever down | Mazda OM (2020 + global) | High | `T6_RUL` |
| Mazda MX-5 NC 6MT | TL, own lane | Push lever down | Mazda OM 2012 | High | `T6_RUL` |
| Mazda MX-5 NC 5MT | Below 5th | Via neutral only | Mazda OM 2012 | High | `T5_RDR` |
| GR86 / BRZ (both gens) 6MT | TL, own lane | Lift ring | Toyota OM 2022 p.153 | High | `T6_RUL` |
| Toyota AE86 T50 5MT | Below 5th | None likely | Toyota knob 33504-24010 | Med (lockout low) | `T5_RDR` |
| GR Supra 6MT (ZF) | TL, own lane | Hard push left | Toyota OM 2023 p.131 | High / med | `T6_RUL` |
| BMW E36 M3 US ZF 5MT | TL, own lane | Slight left resistance | BMW E36 OM 1999 p.57 | High | `T5_RUL` |
| BMW E36 M3 Euro 420G 6MT | TL, own lane | Push left vs spring | BMW knob 25112228742 + E46 M3 OM | Med-high | `T6_RUL` |
| BMW E30 325i Getrag 260 | TL, own lane | Light spring detent | BMW E30 OM 1989 p.25 | High / med | `T5_RUL` |
| BMW E30 M3 Euro dogleg 265 | TL, 1st below it | Not verified | BMW emblem 25111220955 | High / low | `T5_DOGLEG` |
| BMW E30 M3 US 265 (OD) | TL, own lane (likely) | Likely spring | E30 Zone + M3 WSM | Medium | `T5_RUL` |

Neutral plane: every gearbox whose source states it rests in the 3-4 plane (Fiesta ST, ND, NC, GR86, S2000, E36, E30, and the 2022+ Honda diagrams). The dogleg is presumably 2-3 (unverified). The HGP's own centring lane is unpublished.

---

## 8. Gaps

- The 986 S 6MT knob photo is from one retailer, with a part number that conflicts. No 986-era owner's manual was obtained.
- AE86 T50: no owner's manual. The lockout feel is unknown.
- E30 M3 dogleg: lockout and neutral plane are unverified. The US E30 M3 pattern is inferred from the shared 325i gearbox.
- Unlock speeds for the 2017+ Honda electric lockouts are not published ("a certain speed").
- The HGP's neutral centring lane, throw and the force of its push-down are unpublished (see round 2).
