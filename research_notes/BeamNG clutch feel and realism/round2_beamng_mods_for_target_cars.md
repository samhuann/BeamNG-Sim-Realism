# Round 2: BeamNG mods and vanilla stand-ins for the target cars, and how accurate their drivetrain and steering data are

Scope: BeamNG.drive 0.40 under CrossOver on the local Mac, MOZA R5 + HGP + pedals. Date of research: 2026-12-02.

Source tags used throughout:
- **[local jbeam]** = read from the installed zip with a read-only Python `zipfile` script; `file:line` is the path inside the zip. Nothing in the mods folder was extracted, modified or deleted.
- **[local game]** = read from the vanilla game install (`.../steamapps/common/BeamNG.drive/content/vehicles/*.zip` and `.../lua/`).
- **[kit]** = the user's curated list repo `the BeamNG-Mods repo/` (lists dated Nov 30 2026).
- **[OEM]** = manufacturer spec sheet / press release; **[OEM-snip]** = OEM document seen only as a search excerpt; **[wiki]**, **[owner]**, **[forum]**, **[database]** as named.
- Steering: `steeringWheelLock` in jbeam is HALF the rotation in degrees. Full lock-to-lock = 2 × lock. "Lock to match real" = real total degrees ÷ 2.

---

## Q1. Which target cars are already installed or listed locally

### Takeaway
Only two of the thirteen target cars are installed as real-car mods: the BMW E36 (adamplg "E36 Revamp") and the BMW E30 (matissator). The curated kit also lists usable entries for the AE86, first-gen BRZ/GT86, NA Miata, E30 M3, EK Civic / Civic Ferio / Del Sol, Focus RS and the S550 Mustang (browser-click only). It lists nothing for the S650, FE1 Si, FL5 Type R, Focus ST, Fiesta ST, 986 Boxster, EP3/RSX/DC5, S2000, ND MX-5 or GR86.

### Cited Findings
**Installed** (`.../AppData/Local/BeamNG/BeamNG.drive/current/mods/`, all active in `db.json`) — [local]
- `bmwe36_revamp_adamplg.zip` (424 MB): BMW E36 sedan/coupe/touring/cabrio/compact, includes M3 configs `M3-USA.pc` (S52), `M3-USA2.pc` (S50US-class), `M3-30.pc` (Euro 3.0), `M3-Coupe-3.2.pc` (Euro Evo), `m3_ltw.pc`, `M3-GT.pc`. A text file in the zip reads "If you downloaded file not from official page beamng.com, the mod has been stolen" (`vehicles/Revamp_by_AdamPLG.txt`). Kit line: `3_real_cars_forum.txt:35` (Google Drive link, thread https://www.beamng.com/threads/bmw-e36-revamp-1-7-2.84153/).
- `matissator_e30.zip` (184 MB): BMW E30 sedan/touring/coupe (`vehicles/mate30/`), newest file dated 10-26-2026, matching the forum's 26 Oct 2026 update. Kit line: `3_real_cars_forum.txt:34`.
- Other installed cars are not targets: `estr34` (R34), `tgr2020_remods` (A90 Supra 1.4), `fillman86_elfin_t5`, `Peugeot205JP`, `matcharger`; plus `ck_tires_repo` (tire pack) — [local `db.json`]
- User-saved configs exist for `BMW_E36`, `bx`, `midsize` in `current/vehicles/` (and a stray `ccf` folder with only `main.materials.json`, i.e. the Hirochi CCF was used before but is not currently installed) — [local]

**Listed in the kit but not installed** — [kit]
| Target | Kit entry (file:line) | Link |
|---|---|---|
| AE86 | `3_real_cars_forum.txt:392` Aug 2024 hotfix (auto) and `:393` ALT Mar 2026 live-axle build (commented out) | https://www.mediafire.com/file/enb97gnepkrgyag/toyotaAE86.zip/file ; thread https://www.beamng.com/threads/toyota-ae86-trueno-levin.52119/page-179 |
| GT86/BRZ (1st gen, ZN6) | `:362` | https://www.beamng.com/threads/subaru-brz-toyota-gt86-scion-frs-hotfix.66176/page-27 |
| MX-5 (NA "Refreshed Miata") | `:256` | https://www.beamng.com/threads/refreshed-miata-2023-update.54925/page-46 |
| E30 M3 (raiiiu revamp) | `:39` | https://www.beamng.com/threads/bmw-e30-m3-v1-0.10889/page-12 |
| EK Civic (raiiiu) | `:171` | https://www.beamng.com/threads/1999-2000-honda-civic.88124/ |
| EK Civic Ferio (meowcivic) | `:170` | https://www.beamng.com/threads/1998-2000-honda-civic-ferio.99902/ |
| CR-X del Sol SiR | `:172` | https://www.beamng.com/threads/honda-cr-x-del-sol-sir.104073/ |
| Focus RS Mk3 (no ST) | `:133` click-only | https://www.beamng.com/threads/2016-2018-ford-focus-rs.104437/page-2 |
| Mustang S550 | `:136` click-only | https://www.beamng.com/threads/ford-mustang-s550-2015-present.54863/page-43 |
| Repo analogs | `1_repo_cars.txt:4` Hirochi CCF; `:8` 1994 ETK K-Series; `:12` Blackpool Superlite | https://www.beamng.com/resources/2020-hirochi-ccf.29318/ ; https://www.beamng.com/resources/1994-etk-k-series.20482/ |

- The kit's source list is the community "IRL cars mod list" (kit header says "for v0.40, Nov 17 2026 update"); that thread was updated again on 28 Nov 2026 — [kit `3_real_cars_forum.txt:1`]; [IRL list thread](https://www.beamng.com/threads/the-irl-cars-mod-list-for-v0-40-28-11-2026-update.102506/)
- The IRL list has no S2000, no ND MX-5, no second-gen GR86, no Focus ST, no Fiesta ST, no Boxster/Cayman of any generation, and no Acura section — [IRL list thread](https://www.beamng.com/threads/the-irl-cars-mod-list-for-v0-40-28-11-2026-update.102506/) (read by a sub-agent)

### Inferences
- For 8 of the 13 cars the realistic path is a vanilla or repository fictional car patched to real numbers, not a real-car mod.

### Gaps
- The kit lists were not re-diffed against the 28 Nov 2026 IRL-list update.

---

## Q2. Best available BeamNG representation for each target car

### Takeaway
Real-car mods are good only for the BMWs. Everything else is either missing, a ripped and stale forum mod, or an unverified re-upload. The practical stand-ins are vanilla cars (Bastion for the Mustang, Vivace S for the Type R / Focus ST, Covet for Fiesta ST and EP3/RSX, BX for S2000/GR86/AE86) and the repository's Hirochi CCF for the ND MX-5 and GR86, each patched to OEM ratios and steering lock.

### Cited Findings
**Mustang GT S650**
- No beamng.com forum thread or IRL-list entry for an S650. Three S650 mods exist only on re-upload sites: Royal Renderings "2025 Ford Mustang S650 with CarPlay" v2.3 for 0.39 (credits Necronomic for engine internals) — [Modland](https://www.modland.net/beamng.drive-mods/cars/2025-ford-mustang-s650-with-carplay-fixed-for-039.html); Savior "Ford Mustang S650 2024" v2.0 for 0.35 — [vgtimes](https://vgtimes.com/games/beamng.drive/files/83216-ford-mustang-s650-2024-v2-0-0-35-x.html); truck125 "S650 V2" v2.3 for 0.38 (snippet only) — [Modland](https://www.modland.net/beamng.drive-mods/ford-mustang-s650-v2.html). Manual gearbox and model source unconfirmed for all three; Modland pages returned 403 to the sub-agent.
- S550 forum mod (GenexixsCz, updated by baarry5444): credits name Turn 10 (Forza Motorsport 7) and Playground Games (Forza Horizon 3/4) for models, updater says models come "from various games (Forza, CSR Racing 2…)"; last update 14 Apr 2023; one user note says V8 manual configs have no transmission; another complains steering lock is too small — [forum p.43](https://www.beamng.com/threads/ford-mustang-s550-2015-present.54863/page-43)
- A from-scratch S550 rewrite by Lovehorizon is in progress (~8 months as of Dec 2025, EcoBoost/V6 planned), unreleased as of 27 Nov 2026 — [forum post](https://beamng.com/goto/post?id=1893861); [p.106](https://www.beamng.com/threads/ford-mustang-s550-2015-present.54863/page-106)
- Vanilla stand-in: Gavril **Bastion** (front-V8 RWD coupe), manual configs `sport_M` (5.7 V8) and `sport_gt_M` / `battlehawk_M` (6.5 V8) — [local game `bastion.zip`]

**Civic Si FE1**
- No real-car mod. Closest: "WIP 2021-2028 Ibishu Covet" by ext-z, an 11th-gen-Civic-shaped car, ~80% scratch physics, 49% done, target "Early 2027", headed to the official repository; no Si trim/gearbox stated — [forum post](https://beamng.com/goto/post?id=1818429)
- Vanilla stand-in: none FWD with a matching gearbox; Covet (2.0 DOHC) or Vivace (1.6/2.0) patched.

**Civic Type R FL5**
- YusufModding "Honda Civic Type R FL5" for 0.40, uploaded 20 Nov 2026, 12 configs, no forum thread, no stated source/manual — [vgtimes](https://vgtimes.com/games/beamng.drive/files/100583-honda-civic-type-r-fl5-0-40-x.html). Older FL5 re-uploads for 0.36 and 0.31 exist — [modshost](https://modshost.co/beamng/cars/honda-civic-type-r-fl5/); [Modland](https://www.modland.net/beamng.drive-mods/cars/23honda-civic-type-r.html)
- FK8: only an unreleased Automation-built pack (last post Nov 2024) — [forum](https://www.beamng.com/goto/post?id=1769897)
- Vanilla stand-in: **Cherrier Vivace S 310 M** (FWD 2.0 turbo, Sport 6M, 4.187 final, wide-track sport steering) — [local game `vivace.zip` `vivace_S_310_M.pc`]

**Focus ST Mk3**
- No Focus ST mod anywhere on the IRL list. Focus RS mod by XOpotatoboyOX (first mod, v3.1 May 2025, manual + DSG, wrong 5-cyl sound, broken damage, jbeam needs cleanup, RS trims only; a helper "found" the exterior model, so rip status unknown) — [forum p.2](https://www.beamng.com/threads/2016-2018-ford-focus-rs.104437/page-2)
- Vanilla stand-in: **Vivace S 270 M** (FWD 2.0 turbo, same Sport 6M and 4.187 final) — [local game `vivace_S_270_M.pc`]

**Fiesta ST Mk7**
- None found (not on IRL list; dedicated web search could not be run after the session's web-search cap was hit).
- Vanilla stand-in: Ibishu **Covet** (small FWD hatch, round-1 notes call it Fiesta/Civic-like) — round-1 `beamng_clutch_model_and_settings.md` §5.

**Porsche 986 Boxster S**
- None found; the IRL list's Porsches are only 908/3, 992.2, 911 GT2 and 944 — [IRL list](https://www.beamng.com/threads/the-irl-cars-mod-list-for-v0-40-28-11-2026-update.102506/)
- Vanilla Hirochi **SBR** is Porsche-like but REAR-engined: its flat-4 engine nodes sit at y = 1.40–1.69 m, at/behind the rear hub nodes at y = 1.225–1.40 m — [local game `sbr_engine.jbeam` L194-196; `sbr_suspension_R.jbeam` L46-50]. So it is a 911-layout car, not a mid-engine Boxster. Mid-engine alternatives: the Covet's mid-engine body variant (`covet_body_midengine.jbeam`) or the repo Blackpool Superlite — [local game]; [kit `1_repo_cars.txt:12`]

**EP3 / RSX / DC5, K-swapped EG/EK/Del Sol**
- No EP3, RSX or DC5 mod; no K20 swap option in any Civic mod — [IRL list](https://www.beamng.com/threads/the-irl-cars-mod-list-for-v0-40-28-11-2026-update.102506/)
- raiiiu "1999-2000 Honda Civic" beta V15, thread marked Outdated, built on a reshaped vanilla Sunburst (not a rip), known issues: gauges off, mirrors without physics, wobbly headlights — [forum](https://www.beamng.com/threads/1999-2000-honda-civic.88124/)
- "1998-2000 Honda Civic Ferio" (meowcivic) by baldmtn/Meowbah, Aug 2024, model by Hachirato (not a rip), LX/VTi/SiR/Vi-RS trims, "actual V-TEC"; no gearbox details; unanimated shifter — [forum](https://www.beamng.com/threads/1998-2000-honda-civic-ferio.99902/)
- "Honda CR-X del Sol SiR" re-upload by slapchopp (Apr 2025) of an old scratch-built mod (Mythbuster, Dummiesman, SoHigh00); permission disputed; animated manual shifter — [forum](https://www.beamng.com/threads/honda-cr-x-del-sol-sir.104073/)
- Vanilla stand-in for EP3/RSX: **Covet** 2.0 DOHC (FWD, 7000 rpm) patched — [local game `covet_engine_2.0.jbeam` L322-323]

**Honda S2000**
- No forum thread or IRL entry. Paid "2003 Honda S2000 AP1" v1.1 by Jamie599 for 0.26 (about 3 years old, unverified) — [Modland](https://www.modland.net/beamng.drive-mods/cars/paid-2003-honda-s2000-ap1.html); an old repo page "2000 Honda S2000 (AP1)" — [repo](https://www.beamng.com/resources/2000-honda-s2000-ap1.11341); clones "Yomatsu M2000" (Automation) — [repo](https://www.beamng.com/resources/yomatsu-m2000.10763)
- Stand-ins: repo **Hirochi CCF** (RWD roadster) or vanilla **BX** (front-engine RWD, 2.0 I4 to 7000 rpm) patched.

**Mazda MX-5 ND**
- Only ND mod found is an Automation-built "2018 Mazda MX-5 ND 2.0 Skyactiv G-160" v1.0 (Jun 2020, unrated) — [repo](https://beamng.com/resources/2018-mazda-mx-5-nd-2-0-skyactiv-g-160.13040/updates)
- "Refreshed Miata" is an NA (pop-up headlights), maintained by ST4RBUCK from a Russian mod by KG Benz; author lists wobbly steering, bouncy rear, no working dash; 2024 posts report broken plastics, missing textures, dead links — [forum](https://www.beamng.com/threads/refreshed-miata-2023-update.54925/); [p.46](https://www.beamng.com/threads/refreshed-miata-2023-update.54925/page-46)
- **Hirochi CCF** (repo): Theo Wilkinson, Rework 1.2.5.2 dated 13 Nov 2026, 4.95/5 from 417 ratings, 2.66 M downloads; author says it draws on the MX-5, GR86 and some Porsche; RWD, manual and automatic, 190-4 to 280-6S petrol trims plus EVs; ratios not stated — [repo](https://www.beamng.com/resources/2020-hirochi-ccf.29318/)

**Toyota GR86 (ZN8)**
- No dedicated forum thread. "Toyota GR86" by Frosteezy v1.1 for 0.38 seen only as a Modland snippet — [Modland](https://www.modland.net/beamng.drive-mods/cars/toyota-gr86-7.html). Fictional "Aurora" (GR86/BRZ-based, no interiors, 7 Mar 2024) — [repo](https://beamng.com/resources/aurora.27344/updates)
- 1st-gen BRZ/GT86/FR-S by yannis01186 (Oct 2019, on hold): 3D model credited to EA (Need for Speed), sounds to Forza, physics based on the stock 200BX; rear jitter, floaty handling; a community remaster stalled 31 Mar 2025 and its link was reported dead 27 Oct 2025 — [forum](https://www.beamng.com/threads/subaru-brz-toyota-gt86-scion-frs-hotfix.66176/); [p.27](https://www.beamng.com/threads/subaru-brz-toyota-gt86-scion-frs-hotfix.66176/page-27)
- Stand-ins: **Hirochi CCF** or vanilla **BX**.

**BMW E36 M3** (installed)
- adamplg "E36 Revamp": forum first post says 1.8 (engine remake), last edited 17 Sep 2026, thread started 9 Jan 2022, free (Google Drive), needs D-Troxx wheel pack. Lineage: SMOUK2's Russian body-over-physics ("meshslap") mod, then Woitekas (compact), kimaq (touring physics), MarekPrzelot (engines, brakes, steering racks, transmissions), matissator (sounds) and others; original model provenance not stated — [forum](https://www.beamng.com/threads/bmw-e36-revamp-1-7-2.84153/)
- The forum summary says the US S52 is not included, but the installed zip DOES contain `E36_engine_s52b32` ("B32", `E36_engine.jbeam:6149`) and an `M3-USA.pc` that selects it with a Siemens MS41 ECU — [local jbeam]. The local file is authoritative for the installed version.

**BMW E30** (installed)
- matissator E30: latest update 26 Oct 2026; coupe released (V3.0), cabrio (V4.0) and M3 (V5.0) not yet; S14 engine available; free base, paid V10 add-on; laser-scanned body but credits include Turn10 (Forza), CSR2, EA and DriftCE for models/textures and Turn10 for sounds — [forum](https://www.beamng.com/threads/bmw-e30-sedan-touring-with-m3-coupe-and-cab-in-work-v10-dlc-update-16-12-2024.101779/)
- E30 M3 by Ky (v1.0, Dec 2014): mesh/textures ripped from Forza Motorsport 3, sound from Assetto Corsa; raiiiu revamp 2021; 2022 fix made it manual-only; 2023 reports of invisible spawns; called heavily outdated — [forum p.12](https://www.beamng.com/threads/bmw-e30-m3-v1-0.10889/page-12)

**Toyota AE86**
- schumacher's AE86 (Jan 2018, free): physics from the stock 200BX, Turn 10 credited for model/textures; author notes the rear "acts like an independent"; kept alive by hotfixes 17.5/17.6 and Taku-chan's Aug 2024 fix; mixed reports on 0.39; 7 Nov 2026 user says hotfix 17.6 still works — [forum](https://www.beamng.com/threads/toyota-ae86-trueno-levin.52119/); [p.179](https://www.beamng.com/threads/toyota-ae86-trueno-levin.52119/page-179); [post](https://beamng.com/posts/1943776/)
- A paid "Redline Auto" (RLA) AE86 appeared Aug 2026 (one poster: "200bx meshslap", $15/month; another: has a live axle); Gabriele 11111 working on a new version (Nov 2026) — [p.197](https://www.beamng.com/threads/toyota-ae86-trueno-levin.52119/page-197)
- Vanilla stand-in: Ibishu **BX** (the AE86 mod's own physics donor).

**Repo fictional analogs (one line each)**
- 1994 ETK K-Series: LucasBE v1.5 (12 Nov 2026), 4.94/5 from 361, RWD roadster, Z3-like (inferred from ETK = BMW-style brand) — [repo](https://www.beamng.com/resources/1994-etk-k-series.20482/)
- Gavril Vertex NA2: Focus-like but "its own thing", 11 engines, not a sports car — [repo](https://www.beamng.com/resources/gavril-vertex-na2.13061/)
- Hirochi Mistral: based on the 5th-gen Mitsubishi Mirage/Colt, not a Civic — [repo](https://www.beamng.com/resources/hirochi-mistral.23527/)
- 1980's Ibishu 300BX: Z31 300ZX analog (from reviews), RWD by inference — [repo reviews](https://beamng.com/resources/1980s-ibishu-300bx.19834/reviews)

### Inferences
- Re-upload sites (Modland, vgtimes, modshost) give no thread, no changelog and no provenance; treat their S650/FL5/GR86 entries as unverified and probably ripped or leaked until a forum thread appears.
- None of the real-car threads (other than matissator's, which names its gearboxes) claims accurate gear ratios, so every stand-in should be checked with the console dumps in Q5.

### Gaps
- Dedicated web searches for Civic Si FE1, Focus ST, Fiesta ST, 986 Boxster, EP3/RSX/DC5 were cut off by the session's web-search cap; those "none found" verdicts rest on the IRL list plus a few searches.
- Patreon/Gumroad/Discord-only mods were not searched in depth.
- The "Mar 2026 live-axle AE86 community build" in the kit (`3_real_cars_forum.txt:393`) could not be confirmed on the web.
- Hirochi CCF gearbox ratios and steering lock could not be read (not installed locally).

---

## Q3. How accurate are the installed mods and vanilla stand-ins against the real cars

### Takeaway
The E36 Revamp's US M3 (S52) gearbox is an exact match to the ZF 5-speed, its steering lock (3.2 turns) matches a 1996+ M3, and its engine curves land within a few percent of OEM once BeamNG's friction is subtracted; the Euro M3 3.2 gearbox is slightly wrong (1st and 6th about 3% off) and the US final drive may be 3.23 where BMW data says 3.15. The E30's Getrag 260 is an exact match, but its US 325i final drive (3.45) looks too tall, and its steering is quicker than a real E30. The vanilla stand-ins are off by 8–30% in gearing and need a patch.

### Cited Findings
**OEM reference specs (for patching)**
| Car | Gears 1st→top | Rev | Final drive | Power / torque | Steering | Source |
|---|---|---|---|---|---|---|
| Mustang GT 2026 (Getrag MT-82) | 3.23 / 2.10 / 1.42 / 1.00 / 0.81 / 0.62 | 3.32 | 3.55 LSD; 3.73 Torsen with Perf Pack (manual); auto 3.15 | 480 hp @ 7,150 (486 active exhaust); 415 lb-ft @ 4,900 | 15.5:1 EPAS; 37.8 ft turning circle | [OEM: Ford 2026 Mustang Technical Specs PDF](https://www.fromtheroad.ford.com/content/dam/fordmediasite/us/en/library/2026/specs/2026_Mustang_Technical_Specs.pdf) (text extracted and read directly) |
| Mustang Dark Horse (TR-3160) | 3.25 / 2.23 / 1.61 / 1.24 / 1.00 / 0.63 | 2.95 | 3.73 Torsen | 500 hp @ 7,250; 418 lb-ft @ 4,900 | 15.5:1 | same PDF |
| Civic Si FE1 (2025) | 3.643 / 2.080 / 1.361 / 1.024 / 0.830 / 0.686 | 3.673 | 4.350 | 200 hp @ 6,000; 192 lb-ft @ 1,800–5,000; redline 6,600 | 2.17 turns | [OEM: Honda 2025 Civic Si](https://hondanews.com/en-US/honda-automobiles/releases/release-410d07897fdd63d8043cb7275002c6b3-2025-honda-civic-si-specifications-features) |
| Type R FL5 (2023) | 3.625 / 2.115 / 1.529 / 1.125 / 0.911 / 0.734 | 3.757 | 3.842 | 315 hp @ 6,500; 310 lb-ft @ 2,600–4,000; redline 7,000 | 2.10 turns | [OEM: Honda 2023 Civic Type R](https://hondanews.com/en-US/honda-automobiles/releases/2023-honda-civic-type-r-specifications-features) |
| Focus ST Mk3 (2013) | 3.231 / 1.952 / 1.321 / 1.029 / 1.129 / 0.943 | 4.600 | TWO finals: 4.063 (1st–4th), 2.955 (5th, 6th, R) | 252 hp / 270 lb-ft | ~1.8 turns (round 1, MAG) | [OEM-snip: 2013 Focus ST owner supplement](https://www.manualowl.com/am/Ford/2013-Focus/Manual/7550?page=8); [Carvana](https://www.carvana.com/buy/2013-ford-focus-st/) |
| Fiesta ST Mk7 (2014 US) | 3.727 / 2.10 / 1.36 / 1.03 / (5th n/f) / 0.690 | n/f | 3.82 | n/f | 2.32 turns (round 1, owner) | [OEM-snip: 2014 Fiesta ST supplement](https://manualshive.com/en/manual/ford/2014-fiesta-st/2318048?page=30); [carspecs](https://www.carspecs.us/cars/2014/ford/fiesta/94600) |
| 986 Boxster S (G86/20) | (1st n/f) / 2.20 / 1.516 / 1.216 / 1.024 / 0.841 | n/f | 3.444 | 250 PS (2000–02), 258 PS (2003–04) | 2.98 turns (round 1, owner) | [Pelican forum](https://forums.pelicanparts.com/porsche-engine-conversion-tech-forum/865934-porsche-boxster-996-997-gearboxes.html); [Stuttcars](https://stuttcars.com/?p=431707); [Wikipedia 986](https://en.wikipedia.org/wiki/Porsche_Boxster_(986)) |
| RSX Type-S 2002–04 | 3.267 / 2.130 / 1.517 / 1.147 / 0.921 / 0.738 | 3.583 | 4.389 | 200 hp @ 7,400; 142 lb-ft @ 6,000; redline 7,900 | 2.64 turns | [OEM: 2003 RSX](https://hondanews.com/en-US/releases/release-213ecdccccb00457c01e65004c34c6a5-2003-acura-rsx-specifications) |
| RSX Type-S 2005–06 | same ratios | 3.583 | 4.765 | 201 hp @ 7,800; 140 lb-ft @ 7,000; redline 8,100 | 2.59 turns | [OEM: 2006 RSX](https://hondanews.com/en-US/releases/release-0daa64f6d63e67bca17317004c34c18f-2006-acura-rsx-rsx-type-s-specifications) |
| Civic Si EP3 (5MT) | 3.062 / 1.769 / 1.212 / 0.921 / 0.738 | 3.583 | 4.764 | 160 hp @ 6,500; 130–132 lb-ft (split) | n/f | [OEM-snip: 2003 Civic Si](https://hondanews.com/en-US/releases/release-c202fbee8edf4363d5b11e004c34c6c6-2003-honda-civic-si-specifications) |
| S2000 AP1 | 3.133 / 2.045 / 1.481 / 1.161 / 0.970 / 0.810 + internal reduction 1.160 | n/f | 4.100 | n/f | 2.4 turns (round 1, OEM) | [OEM-snip: S2000 transmission](https://hondanews.com/en-US/releases/release-4a111fc377fd37d93a2f73004c34c870-honda-s2000-transmission); [s2ki](https://www.s2ki.com/forums/s2000-talk-1/tranmission-differences-between-mys-578429/page3/) |
| S2000 AP2 (2006) | 3.133 / 2.045 / 1.481 / 1.161 / 0.942 / 0.763 + internal reduction 1.208 | 2.8 | 4.1 | 237 hp @ 7,800; 162 lb-ft @ 6,800 | 2.6 turns | [OEM: 2006 S2000](https://hondanews.com/en-US/releases/release-5a35f67b82f245d1db31c6004c34c121-2006-honda-s2000-specifications) |
| MX-5 ND2 (2019) | 5.087 / 2.991 / 2.035 / 1.594 / 1.286 / 1.000 | 4.696 | 2.866 | 181 hp @ 7,000; 151 lb-ft @ 4,000; redline 7,500 | 2.7 turns, 15.5:1 | [OEM: Mazda 2019 MX-5 specs PDF](https://www.mazdausa.com/siteassets/pdf/owners-optimized/2019/mx-5-miata-st/2019_mazda_mx5_features_specs.pdf) |
| GR86 ZN8 | 3.626 / 2.189 / 1.541 / 1.213 / 1.000 / 0.767 | 3.438 | 4.100 manual (UK/AU sheets) | UK 234 PS @ 7,000, 250 Nm @ 3,700; US 228 hp / 184 lb-ft | 2.5 turns | [OEM: Toyota UK GR86 tech spec](https://media.toyota.co.uk/wp-content/uploads/sites/5/pdf/220523M-GR86-Tech-Spec.pdf); [Toyota AU table](https://autoexpert.com.au/s/GTP_006514-GR86_Spec-Table_SEPTEMBER-2022.pdf) |
| E36 M3 US (ZF 5-speed) | 4.21 (4.20 in repair data) / 2.49 / 1.67 / 1.24 / 1.00 | 3.85 | 3.15 per BMW workshop table | n/f | ~3.0 ('95) / ~3.2 ('96+) (round 1, wiki) | [Wikipedia ZF S5-31](https://en.wikipedia.org/wiki/ZF_S5-31_transmission); [BMW TIS mirror](https://workshop-manuals.com/bmw/3_series_e36/320i_m52_coupe/3_technical_data/33__rear_axle/10__final_drive/6_td__final_drive__ratio_e36_coup/) |
| E36 M3 3.2 Evo (Getrag 420G) | 4.227 / 2.528 / 1.669 / 1.226 / 1.000 / 0.828 | 3.746 | n/f | n/f | as above | [Wikipedia Getrag 420G](https://en.wikipedia.org/wiki/Getrag_420G_transmission) |
| E30 325i (Getrag 260) | 3.83 / 2.20 / 1.40 / 1.00 / 0.81 | 3.46 (or 3.71) | 3.73 (one source) | n/f | ~4 turns (round 1, owner, low confidence) | [e30zone wiki](https://www.e30zone.net/e30wiki/index.php/Drivetrain); [strictlyeta](https://strictlyeta.net/specifications/) |
| AE86 (T50) | 3.587 / 2.022 / 1.384 / 1.000 / 0.861 | 3.48 | 4.30 (club article: 4.33) | 124 hp @ 6,600; 145 Nm @ 5,200; 7,700 rpm max (market unstated) | 3.5 turns manual rack (round 1, owner) | [aeu86 specs](https://www.aeu86.org/?p=142); [aeu86 diff article](https://www.aeu86.org/2014/09/25/ae86-the-lsd-and-crown-wheel-pinion-approach/) |

**E36 Revamp (installed) vs real** — all [local jbeam] paths inside `bmwe36_revamp_adamplg.zip`, `vehicles/BMW_E36/`
- **US M3 1996-99 config `M3-USA.pc`** selects: engine slot `E36_coupe_slot_s52` → `E36_engine_s52b32`; gearbox `E36_coupe_transmission_ZF310`; final `E36_finaldrive_R_323`; flywheel `E36_flywheel_dmf`; clutch `E36_clutch_240`; steering `E36_steering_sport`; ECU `E36_engine_ecu_siemens_ms41s52`.
- Gearbox `coupe/E36_coupe_transmission.jbeam:314` `"gearRatios":[-3.85, 0, 4.21, 2.49, 1.67, 1.24, 1.00]` = exact match to the ZF 5-speed [wiki] including reverse 3.85.
- Final drive 3.23 (`E36_differential_R.jbeam:353`) vs 3.15 in the BMW workshop table [TIS mirror]. The same 3.23 is used by `M3-USA2.pc` (S50-class '95 car) and `M3-Coupe-3.2.pc`; `M3-30.pc` uses 3.15 (`:223`). Mod ships 2.56–4.44 fixed finals plus "Race Adjustable" 2.0–6.0 (`:422-436`).
- Euro M3 3.2 `M3-Coupe-3.2.pc` uses `E36_coupe_transmission_Getrag420` `:436` `[-3.926, 0, 4.35, 2.496, 1.665, 1.234, 1.00, 0.851]` vs OEM 420G 4.227 / 2.528 / 1.669 / 1.226 / 1.000 / 0.828, R 3.746 [wiki] → 1st +2.9%, 2nd −1.3%, 6th +2.8%, reverse +4.8%. The E30 mod by matissator already contains a part with the exact OEM 420G ratios (`mate30_transmission.jbeam:1425` `[-3.746, 0, 4.227, 2.528, 1.669, 1.226, 1.00, 0.828]`) — usable as donor values.
- S52 engine `E36_engine.jbeam:6168-6194`: gross table peak 347.6 N·m @ 4000, `inertia` 0.15, `friction` 16, `dynamicFriction` 0.023, `maxRPM` 7200; ECU limiter 7000 (`:6677`). Net after BeamNG friction ≈ 322 N·m (237.5 lb-ft) @ 4000 and ≈ 246 hp @ 6000 — [computed from local jbeam with the game formula in `combustionEngine.lua` L43].
- S50US-class `E36_engine_s50usb30` (`:5302-5346`): gross 339.8 @ 4500, inertia 0.17, friction 21 → net ≈ 308 N·m (227 lb-ft) @ 4500, ≈ 244 hp @ 6000. S50B32 (`:5867-5912`): gross 381.6 @ 4000 → net ≈ 351 N·m @ 3500 and ≈ 324 hp @ 7000; Bosch M3.3 limiter 7600 (`:6587`).
- Flywheel/clutch (`E36_engine.jbeam:7160-7300`): single-mass `additionalEngineInertia` 0.14 / `clutchMass` 10; **DMF 0.18 / 14 (used by all M3 configs)**; lightened 0.10/7.2, 0.08/5.7, 0.06/4.25, race 0.02/3.5. Clutch discs set `lockTorque` 325 (215 mm), 370 (228 mm), 420 (240 mm, M3), 1200 (ceramic). Total S52 + DMF engine-side inertia = 0.15 + 0.18 = 0.33 kg·m². No `clutchFreePlay`/`lockSpringCoef` overrides (game defaults 0.125 / 1).
- Real E36 M3 uses a dual-mass flywheel (Turner sells "direct replacements for the stock dual-mass flywheels") — [round 1 `per_car_clutch_data.md` §4, citing Turner](https://www.turnermotorsport.com/BMW-E36-M3-Parts/c-36-bmw-clutch-flywheel)
- Steering `E36_suspension_F.jbeam`: `E36_steering` 612 (`:963`) → 1224° = 3.4 turns; **`E36_steering_sport` ("M3 Steering") 576 (`:1046-1047`) → 1152° = 3.2 turns**; race 360; drift 576 with larger factor. Real E36 M3 ~3.0 turns ('95, variable rack) / ~3.2 ('96+) [round 1, wiki]. `E36_power_steering` sets `powerSteering` strengthFast 1.0 / strengthSlow 0.12 (`:1226-1235`).

**matissator E30 (installed) vs real** — [local jbeam] inside `matissator_e30.zip`, `vehicles/mate30/`
- 325i configs (`325i.pc`, `325iUSbis.pc`, `325i_coupe.pc`) use `mate30_transmission_5M_alt` "Getrag 260 5-Speed" `engine/mate30_transmission.jbeam:923` `[-3.46, 0, 3.83, 2.20, 1.40, 1.00, 0.81]` = exact match to the e30zone Getrag 260 listing (reverse 3.46 matches one of the two quoted values).
- Final drive for 325i configs is 3.45 (`325i.pc:53`, `325iUSbis.pc:58`) and 3.64 for M-Tech configs; the mod has no 3.73 part (fixed finals 2.93, 3.23, 3.25, 3.45, 3.64, 3.91, 4.10, 4.27 at `parts/mate30_differential_R.jbeam:242-334`) but has "Race Adjustable" 2.0–6.0 at `:337-353`. One source gives 3.73 for the 325i — [e30zone/strictlyeta via sub-agent].
- `325is_coupe.pc` and `325i_coupe_boiserie.pc` use the "Getrag 265 'Dogleg'" `:1169` `[-3.46, 0, 3.717, 2.403, 1.766, 1.263, 1.00]`; the OEM sources found list only the Getrag 260 for the 325i/is — [e30zone]. Other boxes: Getrag 240 `:454` `[3.74, 2.325, 1.612, 1.229, 1.0]`, Getrag 242 4M `:691`, ZF 260Z `:208` `[5.09, 2.80, 1.76, 1.25, 1.0]`, Getrag 420G `:1425` (exact E36 M3 Evo ratios), race 6M/sequential with sliders.
- M20 engine `engine/m20_engine.jbeam:25-52` base table × B25 long-block multiplier (`:314-335`, ×1.285 @ 4000, ×1.29 @ 6000, `$+maxRPM` 250): gross ≈ 253 N·m @ 4000, `inertia` 0.115, friction 15, dynamicFriction 0.034, `maxRPM` 6500(+250). Net ≈ 224 N·m (165 lb-ft) @ 4000 and ≈ 172 hp @ 6000 — [computed, game formula].
- Flywheel `mate30_flywheel` `mate30_transmission.jbeam:2161-2171`: `additionalEngineInertia` 0.10, `clutchMass` 5 (single option for stock; light and ultra-light variants exist).
- Steering `parts/mate30_suspension_F.jbeam`: stock `mate30_steering` 550 (`:928-929`) → 1100° = 3.06 turns; sport 450 (900°); race 360; rally 270; drift 450. Real E30 with PS ~4 turns (~1440°) [round 1, owner, low confidence] → the mod's stock rack is about 25% quicker than real.

**Vanilla stand-ins vs real** — [local game] (round-1 §5 gave their gearboxes and locks; new extraction here)
- **Bastion vs S650 GT**: 6M `bastion_transmission.jbeam:21` `[-2.9, 0, 2.97, 2.10, 1.46, 1.0, 0.74, 0.50]` vs OEM 3.23/2.10/1.42/1.00/0.81/0.62 R 3.32 → 1st −8%, 3rd +3%, 5th −9%, 6th −19%. `sport_M`/`sport_gt_M` use final 3.07 vs 3.55 (fixed options 2.62, 2.81, 3.07, 3.23, 3.70, 3.91 + race adjustable). Overall: Bastion 1st 9.12 vs S650 11.47 (−20%), 6th 1.54 vs 2.20 (−30%). Engine 5.7 V8 (`common.zip` `engines/bastion/bastion_engine_v8_small.jbeam` L48-51): gross 596 @ 4500, inertia 0.21, maxRPM 6400 → net ≈ 557 N·m (411 lb-ft) @ 4500, very close to the Coyote's 415 lb-ft, but the Coyote makes peak power at 7,150 rpm, above the Bastion's 6,400 maxRPM. 6.5 V8 net ≈ 636 N·m (469 lb-ft), too strong. Flywheel 0.10/5 kg; heavy 0.12/6; sport 0.07/4.25; race 0.02/3.5 (`bastion_transmission.jbeam` L956-996). Steering stock 495 (`bastion_suspension_F.jbeam:1286-1287`) → 990° = 2.75 turns vs S650 estimated ~2.8 turns (round 1, estimate; Ford gives 15.5:1 but not turns).
- **Vivace S 270 M / S 310 M vs Focus ST / FL5**: `vivace_transmission_6M_sport` `vivace_transaxle.jbeam:166` `[-4.87, 0, 2.559, 1.777, 1.321, 1.028, 0.837, 0.714]`, final 4.187 → overall 10.71 / 7.44 / 5.53 / 4.30 / 3.50 / 2.99 vs FL5 13.93 / 8.13 / 5.87 / 4.32 / 3.50 / 2.82 and Focus ST 13.13 / 7.93 / 5.37 / 4.18 / 3.34 / 2.79 → Vivace 1st is ~20% tall, upper gears close. Steering `vivace_steering_wide_sport` 470 (`vivace_suspension_F_wide.jbeam:493-494`) → 940° vs FL5 756° / Focus ST ~650°. Flywheel 0.10/4.3 kg (`vivace_transaxle.jbeam:1009-1010`).
- **Covet vs Fiesta ST / EP3 / RSX**: engines 1.5 DOHC (gross 161 N·m, 7500 rpm, inertia 0.07) and 2.0 DOHC (206 N·m @ 4000, 7000 rpm, inertia 0.09) — [`covet_engine.jbeam` L332-335; `covet_engine_2.0.jbeam` L322-323]; flywheel 0.08/4 kg; steering stock 540 (1080°), quick 450, race 400 (800°) [round 1]. RSX needs 950° (lock 475), Fiesta ST 835° (418), FE1 781° (390).
- **BX vs S2000 / GR86 / AE86**: 2.0 I4 gross 216.5 @ 4400, 7000 rpm, inertia 0.09; 2.4 I4 246 @ 4000 — [`bx_engine_i4.jbeam` L44-45; `bx_engine_i4_large.jbeam` L45-46]; 5M 3.32/1.90/1.31/1.00/0.84, stock lock 550 (1100°) [round 1].
- **SBR**: flat-4 2.0 (248 N·m gross, 7200 rpm, inertia 0.11) and 2.5 (291 N·m, inertia 0.125) — [`sbr_engine.jbeam` L47-49, L321-323]; REAR-engined (see Q2); 6M 3.91/2.32/1.61/1.28/1.03/0.78, lock 470 (940°) [round 1].
- **ETK I-Series (etki) vs E30**: 5M `etki_transmission.jbeam` L123 `[-3.45, 0, 3.72, 2.01, 1.32, 1.0, 0.81]`; finals 3.25/3.46/3.91 + race; 2.4 I6 gross 224 @ 4000 (inertia 0.12), 3.0 I6 289 (0.145); flywheel 0.10/5; steering box 550 / sport 470 / race 360 / drift 450 (`etki_suspension_F.jbeam` L1460-1543).

**Gearing conversions needed for two real cars** (BeamNG `manualGearbox` has one ratio list and the differential has one `gearRatio`)
- Focus ST dual final drive: refer everything to 4.063 and scale 5th, 6th and reverse by 2.955/4.063 = 0.7273 → `gearRatios":[-3.346, 0, 3.231, 1.952, 1.321, 1.029, 0.821, 0.686]` with final 4.063 — [computed from OEM-snip ratios]
- S2000: fold the internal reduction into the final drive → AP1 final 4.10 × 1.160 = 4.756; AP2 4.1 × 1.208 = 4.953 (or multiply every gear instead). A mod that uses the published ratios with a plain 4.10 is ~16–21% too tall — [computed; reduction values from OEM-snip and s2ki]

### Inferences
- In BeamNG, peak torque in a jbeam table should be about OEM crank torque plus `friction + dynamicFriction × ω` (roughly 25–35 N·m for these engines). The E36 and E30 authors evidently did that; their net numbers land within a few percent of the commonly quoted figures (see Gaps for the unverified OEM values).
- Clutch-feel-relevant inertia: E36 M3 with DMF totals 0.33 kg·m² engine-side vs 0.215 for the E30 325i and 0.31 for the Bastion 5.7. These drive BeamNG's default `lockTorque` and lock-spring (round-1 §1), so the E36 will feel the "heaviest" to slip of the three.
- The vanilla Bastion's short 6,400 rpm ceiling is the bigger realism gap for an S650 than its ratios; raising `maxRPM` and extending the torque table to ~7,500 rpm is needed for the S650's top-end character.
- Steering locks: E36 sport rack is right; E30 stock rack is too quick for a PS E30 (but the "~4 turns" reference is low-confidence); Vivace/Covet are too slow for the modern Hondas and Fords and need locks of 378–418; Bastion (495) is about right for the S650.

### Gaps
- OEM power/torque for the E36 M3 (S50US/S52/S50B32) and E30 325i (M20B25) were not retrieved this round (web-search cap). Commonly quoted values (US S52 240 hp / 236 lb-ft; S50B32 321 hp / 350 N·m; M20B25 ~168–171 hp / 222 N·m) are NOT verified here; the mod net numbers are consistent with them.
- E36 M3 US final drive: BMW TIS mirror table says 3.15; enthusiast lore says 1996-99 US cars are 3.23. Not resolved. No source split '95 vs '96-99.
- E30 M3 Getrag 265 ratios, Euro M3 3.0 box, Boxster S 1st gear and torque, Fiesta ST 5th/reverse, F20C figures, GR86 US final drive (4.10 vs often-quoted 4.30) and redline were not found.
- Real steering lock-to-lock for the E30 and E36 rests on owner/wiki numbers from round 1.
- Pre-S650 MT-82 GT ratios (often quoted for the S550 as 3.66/2.43/1.69/1.32/1.00/0.65) were not verified this round; if the S550 forum mod uses them, it is not S650 gearing.

---

## Q4. How to patch a mod's jbeam safely, and where each value lives

### Takeaway
Never edit the original zip. Add a small overlay mod (a new zip, or a folder under `mods/unpacked/`) that defines NEW parts with new unique names and the same `slotType` as the parts you want to replace, then pick them in the part selector and save a `.pc` config. Final drive often needs no jbeam edit at all because most mods ship a "Race Adjustable Rear Final Drive" part with a 2.0–6.0 slider. Gear ratios, flywheel inertia and steering lock do need a jbeam part.

### Cited Findings
**Where the numbers live (verified in local files)**
- **Gear ratios**: the `gearbox` block of a transmission part, `"gearRatios":[-R, 0, 1st, 2nd, ...]` (reverse negative, neutral 0). E36 `coupe/E36_coupe_transmission.jbeam:314`; E30 `engine/mate30_transmission.jbeam:923`; vanilla `bastion_transmission.jbeam:21` — [local jbeam]
- **Final drive**: a `*_finaldrive_R_xxx` part setting `"differential_R": {"gearRatio": 3.23}`. E36 `E36_differential_R.jbeam:343-355`; E30 `parts/mate30_differential_R.jbeam:271-281` — [local jbeam]
- **Adjustable final drive**: `mate30_finaldrive_R_race` / E36 "Race Adjustable Rear Final Drive" expose `$finaldrive_R`, 2.0–6.0, step 0.01 (`mate30_differential_R.jbeam:337-353`; `E36_differential_R.jbeam:422-436`); vanilla cars have the same — [local jbeam]
- **Flywheel / clutch**: a flywheel part's `"clutch": {"additionalEngineInertia": x, "clutchMass": y}`; clutch-disc parts may set `"lockTorque"`. E36 `E36_engine.jbeam:7160-7300`; E30 `mate30_transmission.jbeam:2161-2171` — [local jbeam]
- **Engine**: `mainEngine` block in the engine part: `"torque"` table (rpm, N·m gross), `"inertia"`, `"friction"`, `"dynamicFriction"`, `"idleRPM"`, `"maxRPM"`; rev limiter usually in an ECU part (`"revLimiterRPM"`). E36 S52 `E36_engine.jbeam:6168-6194`, limiter `:6677` — [local jbeam]
- **Steering lock**: `"steeringWheelLock"` on BOTH steering hydros (left and right lines) inside the `*_steering*` part, which lives in `*_suspension_F.jbeam`. E36 `E36_suspension_F.jbeam:1046-1047` `{"factor":±0.165, "steeringWheelLock":576, "inRate":1.25, "outRate":1.25}`; E30 `parts/mate30_suspension_F.jbeam:928-929` (550); Bastion `bastion_suspension_F.jbeam:1286-1287` (495) — [local jbeam]
- The game takes the lock from the first hydro whose `inputSource` is `steering_input` (450 if none); a jbeam `"input"` section value (`v.data.input.steeringWheelLock`) takes priority if present — [local game `lua/vehicle/input.lua` L144-183]
- The cabin wheel follows `electrics.values.steering = -toInputSpace(...) * v.data.input.steeringWheelLock`, so it stays consistent after a lock change — [local game `lua/vehicle/hydros.lua` L408]
- Hydros are beams whose length is varied on demand; the documented steering example sets `factor`, `steeringWheelLock` (510), `inRate`, `outRate` — [BeamNG docs: Hydros](https://documentation.beamng.com/modding/vehicle/sections/hydros/); torsion-hydro steering uses the same key (example 570) — [BeamNG docs: Torsion Hydros](https://documentation.beamng.com/modding/vehicle/sections/torsionhydros/)
- `additionalEngineInertia` is added to engine inertia at load — [local game `combustionEngine.lua` L936]; torque table minus `friction + dynamicFriction × ω` is the curve you get — [`combustionEngine.lua` L43]; default clutch `lockTorque` = `maxTorque × 1.25 + maxRPM × inertia × π/30` — [`frictionClutch.lua` L174]; defaults `clutchFreePlay` 0.125, `lockSpringCoef` 1, `clutchMass` 10 — [`frictionClutch.lua` L272-274, L294]
- Race gearboxes give per-gear sliders (vanilla Bastion: `$gear_R`, `$gear_1`…`$gear_6`, 0.5–5.0, step 0.01) but also add `"clutchFreePlay":0.3` and `"transmissionShiftDelay":0.14` — [local game `bastion_transmission.jbeam` L180-221]

**Part/slot/config rules (official docs)**
- Part internal names must be unique "in order to avoid issues like parts overriding each other"; parts sharing a `slotType` appear as alternatives — [BeamNG docs: part/slot system](https://documentation.beamng.com/modding/vehicle/intro_jbeam/partslotsystem/)
- A config's `parts` table maps slot → part; "If a slot is not present in the configuration file, the default component will be used"; `vars` holds tuning values — [same page](https://documentation.beamng.com/modding/vehicle/intro_jbeam/partslotsystem/)
- Configs are made by picking parts then Save&Load → save; each has an `info_<config>.json`; when shipping a config in a mod, remove `paints` and `licenseName` — [BeamNG docs: Making configurations](https://documentation.beamng.com/modding/vehicle/tutorials/configs)
- Slots2 (0.31+) `[name, allowTypes, denyTypes, default, description]` and old `slots` can coexist in one vehicle; vanilla Bastion uses `slots2`, the E36/E30 mods use `slots` — [BeamNG docs: Slots2](https://documentation.beamng.com/modding/vehicle/sections/slots/slots2); [local jbeam]
- User-saved configs go to `.../BeamNG.drive/current/vehicles/<model>/` (the user already has `BMW_E36`, `bx`, `midsize` there) — [local]

**Procedure (worked example: E36 M3, all in one overlay file)**
1. Create `mods/unpacked/zz_realism_patch/vehicles/BMW_E36/zz_realism_patch.jbeam` (the user already runs an unpacked mod at `mods/unpacked/macradio`). The vehicle folder name must match the mod's (`BMW_E36`, `mate30`, `bastion`, `vivace`, `covet`, …).
2. Copy the complete original part block (all of it: slots, powertrain, flexbodies, nodes/beams), rename it, keep its `slotType`, change only the target values and `information.name`.
   - Euro M3 3.2 gearbox: copy `E36_coupe_transmission_Getrag420` → `E36_coupe_transmission_Getrag420G_oem`, set `"gearRatios":[-3.746, 0, 4.227, 2.528, 1.669, 1.226, 1.00, 0.828]`.
   - Steering, e.g. E30: copy `mate30_steering` → `mate30_steering_oem`, set both hydro lines to `"steeringWheelLock":720` (if you accept ~4 turns as the real value).
3. In game: Vehicle Config → Parts → choose the new parts; for a missing final drive choose "Race Adjustable Rear Final Drive" and set it in Tuning; Save&Load → save (e.g. `M3_Evo_oem.pc`).
4. Keep the original mod enabled and untouched. If the author renames a slot type in an update, the overlay part silently disappears from the list — re-check after updates.

**Per-car patch values (lock = real total degrees ÷ 2)**
| Car (stand-in) | gearRatios to enter | Final | steeringWheelLock |
|---|---|---|---|
| S650 GT (Bastion 6M) | [-3.32, 0, 3.23, 2.10, 1.42, 1.00, 0.81, 0.62] | 3.55 (3.73 PP) | ~504 (estimate; 495 stock is close) |
| FE1 Si (Covet/Vivace) | [-3.673, 0, 3.643, 2.080, 1.361, 1.024, 0.830, 0.686] | 4.350 | 390 |
| FL5 Type R (Vivace S 310 M) | [-3.757, 0, 3.625, 2.115, 1.529, 1.125, 0.911, 0.734] | 3.842 | 378 |
| Focus ST (Vivace S 270 M) | [-3.346, 0, 3.231, 1.952, 1.321, 1.029, 0.821, 0.686] | 4.063 | ~325 |
| Fiesta ST (Covet) | 3.727, 2.10, 1.36, 1.03, (5th n/f), 0.690 | 3.82 | ~418 |
| 986 Boxster S | (1st n/f), 2.20, 1.516, 1.216, 1.024, 0.841 | 3.444 | ~536 |
| RSX Type-S (Covet) | [-3.583, 0, 3.267, 2.130, 1.517, 1.147, 0.921, 0.738] | 4.389 / 4.765 | 475 |
| S2000 AP1 (BX/CCF) | [.., 3.133, 2.045, 1.481, 1.161, 0.970, 0.810] | 4.756 (folded) | 432 |
| MX-5 ND2 (CCF) | [-4.696, 0, 5.087, 2.991, 2.035, 1.594, 1.286, 1.000] | 2.866 | 486 |
| GR86 (BX/CCF) | [-3.438, 0, 3.626, 2.189, 1.541, 1.213, 1.000, 0.767] | 4.100 (verify US) | 450 |
| E36 M3 US (mod) | already exact | 3.15 vs 3.23 (verify) | 576 already right |
| E36 M3 Evo (mod) | [-3.746, 0, 4.227, 2.528, 1.669, 1.226, 1.00, 0.828] | n/f | 576 |
| E30 325i (mod) | already exact | 3.73 (one source) | ~720 (low confidence) |
| AE86 (mod/BX) | [-3.48, 0, 3.587, 2.022, 1.384, 1.000, 0.861] | 4.30 | ~630 (manual rack) |

### Inferences
- Shadowing a whole file (same path in another zip) probably also works, but replaces the author's whole file and breaks silently on updates; the docs warn against duplicate part names. New part names avoid the question.
- Do not use a race gearbox just to get sliders for street ratios: its 0.3 rad driveline lash and shift delay change clutch feel, which is exactly what this project is tuning.
- Raising `steeringWheelLock` keeps the maximum road-wheel angle (set by the hydro `factor` and geometry), so turning circle is unchanged and only the ratio slows — inferred from `hydros.lua` L320 (`h.cmd = input × inputFactor`).

### Gaps
- No official statement found on which file wins when two mod zips contain the same path (web-search cap reached before that query).
- The overlay was not built or run in game here; field names and paths were verified against the installed 0.40 files only.
- A lighter alternative (a tiny part that only sets `"input": {"steeringWheelLock": X}`) needs a free slot to hang from; untested.

---

## Q5. How to verify the numbers in game

### Takeaway
Open the console with the tilde key, switch the context dropdown to "BeamNG - Current Vehicle", and dump the powertrain devices; compare against what you wrote in the jbeam.

### Cited Findings
- Tilde is bound to `toggleConsoleNG` — [local game `settings/inputmaps/keyboard.json` L163]
- The console's context dropdown labels the vehicle context "BeamNG - Current Vehicle …" — [local game `lua/ge/extensions/ui/console.lua` L1185]
- Forum users dump devices with `dump(powertrain.getDevice("mainEngine"))` and list keys with `for k,v in pairs(powertrain.getDevice("mainEngine")) do print(k) end` — [BeamNG forum post](https://www.beamng.com/posts/1372357); `getDevice` is exported at local `lua/vehicle/powertrain.lua` L909/L1157
- Field names checked in local 0.40 Lua: gearbox `gearRatios` (`manualGearbox.lua` L519), differential `gearRatio` (`differential.lua` L303), engine `inertia` (incl. flywheel, `combustionEngine.lua` L936), `maxTorque`/`maxPower` (net, L1432-1434), clutch `lockTorque`, `clutchFreePlay`, `lockSpringCoef` (`frictionClutch.lua` L96, L272-274), steering `v.data.input.steeringWheelLock` (`input.lua` L176-182)

```lua
-- vehicle context ("BeamNG - Current Vehicle")
for k,_ in pairs(powertrain.getDevices()) do print(k) end      -- real device names
dump(powertrain.getDevice("gearbox").gearRatios)
print(powertrain.getDevice("differential_R").gearRatio)        -- "differential_F" on FWD; names vary by mod
local e = powertrain.getDevice("mainEngine"); print(e.inertia, e.maxTorque, e.maxPower, e.maxRPM)
local c = powertrain.getDevice("clutch"); print(c.lockTorque, c.clutchFreePlay, c.lockSpringCoef)
print(v.data.input.steeringWheelLock)                          -- x2 = full rotation for the MOZA base
```

### Inferences
- `e.maxTorque` is net (after friction), so it should match OEM crank torque; 8–10% above OEM means the modder typed OEM torque into the gross table.

### Gaps
- Commands were not run in the live game from here.

---

## Summary table

### Takeaway
Two cars (E36 M3, E30) have installed, maintained, mostly accurate mods; everything else needs a vanilla or repository stand-in patched with the OEM numbers above.

### Cited Findings
Sources for every cell are in Q1–Q3. "Lock" = full rotation in degrees (2 × `steeringWheelLock`).

| Real car | Best BeamNG stand-in | Installed? | Ratios match? | Lock in game vs real | Fixes needed | Link |
|---|---|---|---|---|---|---|
| Mustang GT S650 | Vanilla Bastion sport_M (S650 mods: re-uploads only) | Vanilla yes | No: 1st −8%, 6th −19%, final 3.07 vs 3.55 | 990° vs ~1000° est | Ratios, final, maxRPM to ~7.5k | [Ford spec](https://www.fromtheroad.ford.com/content/dam/fordmediasite/us/en/library/2026/specs/2026_Mustang_Technical_Specs.pdf) |
| Civic Si FE1 | Vanilla Covet/Vivace; watch ext-z 11th-gen Covet | Vanilla yes | No (fictional) | 1080/1120° vs 781° | Ratios, final 4.35, lock 390 | [WIP Covet](https://beamng.com/goto/post?id=1818429) |
| Civic Type R FL5 | Vanilla Vivace S 310 M (FL5 re-upload unverified) | Vanilla yes | No: 1st ~20% tall | 940° vs 756° | Ratios, final 3.842, lock 378 | [vgtimes FL5](https://vgtimes.com/games/beamng.drive/files/100583-honda-civic-type-r-fl5-0-40-x.html) |
| Focus ST Mk3 | Vanilla Vivace S 270 M | Vanilla yes | No | 940° vs ~650° | Folded ratios, final 4.063, lock ~325 | [Focus RS thread](https://www.beamng.com/threads/2016-2018-ford-focus-rs.104437/page-2) |
| Fiesta ST Mk7 | Vanilla Covet | Vanilla yes | No | 1080° vs 835° | Ratios, final 3.82, lock ~418 | none found |
| 986 Boxster S | Covet mid-engine or repo Superlite; SBR is rear-engine | Vanilla yes | No | SBR 940° vs ~1073° | Ratios, final 3.444, lock ~536 | none found |
| EP3 / RSX / DC5, K-swap EK | Vanilla Covet 2.0; EK: Ferio / raiiiu Civic | Listed, not installed | No; no K20 anywhere | 1080° vs 950° | Ratios, final, 8.1k rpm K20 engine part | [Ferio](https://www.beamng.com/threads/1998-2000-honda-civic-ferio.99902/) |
| Honda S2000 | Repo Hirochi CCF or vanilla BX | BX yes; CCF not now | No | BX 1100° vs 864° | Ratios, folded final 4.756, lock 432 | [CCF](https://www.beamng.com/resources/2020-hirochi-ccf.29318/) |
| Mazda MX-5 ND | Repo Hirochi CCF | No (used before) | Unknown (not readable) | Unknown vs 972° | Check, then patch to ND2 | [CCF](https://www.beamng.com/resources/2020-hirochi-ccf.29318/) |
| Toyota GR86 | CCF or vanilla BX; old BRZ mod is an NFS rip | BRZ listed only | No | BX 1100° vs 900° | Ratios, final 4.10, lock 450 | [BRZ thread](https://www.beamng.com/threads/subaru-brz-toyota-gt86-scion-frs-hotfix.66176/page-27) |
| BMW E36 M3 | adamplg E36 Revamp (M3-USA, M3-Coupe-3.2) | Yes | US ZF exact; Evo 420G ~3% off | 1152° vs ~1150° (96+) | Evo ratios; check US final 3.15 vs 3.23 | [thread](https://www.beamng.com/threads/bmw-e36-revamp-1-7-2.84153/) |
| BMW E30 325i | matissator E30 (325i, 325i coupe) | Yes | Getrag 260 exact; final 3.45 vs 3.73 | 1100° vs ~1440° (low conf.) | Final 3.73; lock ~720; 325is box | [thread](https://www.beamng.com/threads/bmw-e30-sedan-touring-with-m3-coupe-and-cab-in-work-v10-dlc-update-16-12-2024.101779/) |
| Toyota AE86 | schumacher AE86 + hotfix 17.6 (Forza-ripped) | Listed, not installed | Not stated | Unknown vs ~1260° | Check T50 + 4.30 after install | [thread p.179](https://www.beamng.com/threads/toyota-ae86-trueno-levin.52119/page-179) |

### Inferences
- The fastest wins for the user's own cars: Bastion as the S650 (patch ratios, final and rev ceiling; steering is already close), and the E36/E30 mods for the BMWs (small fixes only).

### Gaps
- Hirochi CCF and AE86 numbers can only be checked after installing them; S650 lock-to-lock is still an estimate (measure on the user's own car).
