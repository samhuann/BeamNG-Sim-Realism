# Round 3: Stock BeamNG.drive 0.40.6 cars, their real gearboxes, ratio fidelity, and MOZA HGP shift-pattern maps

Scope: every vanilla 0.40.6 vehicle that ships an H-pattern manual (`manualGearbox`). This note builds on `beamng_clutch_model_and_settings.md` §5 (eight-car ratio table) and §7 (lockout wrapper), and on `round2_srp_lite2_hgp_rims.md` (HGP slot layout). It shares its slot convention with the parallel `round3_real_shift_patterns.md`, which covers the user's own cars.

Source tiers, strongest first:
- **[src]**: read-only extraction from the local game zips.
- **OEM**: press kits, spec sheets and owner's or service manuals.
- **vendor/rebuilder**: gearbox sellers and rebuild shops.
- **enthusiast/forum**: owner sites and forum threads.
- **Gearbox Wiki** ([GW](https://gearboxwiki.tmgps.org/)): community-built. Each row is marked "Corroborated" or "Lead".
- **Wikipedia**.
- **BeamNG fandom wiki**: community-edited.

Ratios are written R / 1st / 2nd … where R appears. In comparisons, "+x%" means the vanilla ratio is numerically higher, which means shorter gearing.

## Q1. Which vanilla 0.40.6 cars have an H-pattern manual, and what are their ratios, final drives and in-game gates?

### Takeaway
- 28 vehicle zips ship 95 `manualGearbox` parts across 33 drivable cars. The count includes the shared `common.zip` boxes: etk800/etkc use the ETK box, pickup/roamer use the D-Series box, and pigeon/wigeon use the Pigeon box.
- Every manual also has a shifter part with an `hPattern.gearCoordinates` table, so BeamNG's own idea of each gate is data, not a guess.
- Cars with no manual:
  - scintilla (7DCT and 6-speed sequential only)
  - citybus, dumptruck, racetruck, rockbouncer and wl40
  - utv and atv (CVT)

### Cited Findings
**[src]** These were read-only extractions from `GAME/content/vehicles/<car>.zip` and `common.zip`, using a relaxed-JSON jbeam parser (Python `zipfile`). Nothing was extracted into the game folder, and the game was not launched. GAME = `~/Library/Application Support/CrossOver/Bottles/Steam/drive_c/Program Files (x86)/Steam/steamapps/common/BeamNG.drive`.

How the race and Sunburst parts are shown:
- Race parts read their ratios from `$gear_N` variables, so the table shows the variable defaults (jbeam `variables` column 5), tagged "(var defaults)".
- Sunburst's box takes each gear from its own slot (`sunburst2_gearRatio_*`), so the table shows the slot defaults.
- The 10M truck boxes (md_series, us_semi) and the percheron 12M hold 5 or 6 lever gears. A separate `rangeBox` splitter multiplies them: md and us_semi use 1.0 / 0.78, percheron uses 1.0 / 0.79.

**All vanilla H-pattern manual gearboxes** [src]. The last column gives the jbeam file and line of the `gearRatios` entry.

| car (zip) | gearbox part | fwd | R | 1st / 2nd / … / top | file:line |
|---|---|---|---|---|---|
| autobello | `autobello_sbr_transaxle_6M` | 6 | 3.21 | 3.91 / 2.32 / 1.61 / 1.28 / 1.03 / 0.78 | autobello_sbr_transaxle.jbeam:29 |
| autobello | `autobello_sbr_transaxle_6M_race` (var defaults) | 6 | 2.95 | 3.91 / 2.32 / 1.61 / 1.28 / 1.03 / 0.78 | autobello_sbr_transaxle.jbeam:298 |
| autobello | `autobello_transaxle_4M` | 4 | 3.88 | 3.8 / 2.06 / 1.32 / 0.86 | autobello_transaxle.jbeam:23 |
| autobello | `autobello_transaxle_5M` | 5 | 3.61 | 3.091 / 1.889 / 1.318 / 1.04 / 0.793 | autobello_transaxle.jbeam:307 |
| autobello | `autobello_transaxle_5M_race` (var defaults) | 5 | 3.61 | 3.09 / 1.89 / 1.32 / 1.04 / 0.79 | autobello_transaxle.jbeam:601 |
| autobello | `autobuggy_sbr_transaxle_6M` | 6 | 3.21 | 3.91 / 2.32 / 1.61 / 1.28 / 1.03 / 0.78 | autobuggy_sbr_transaxle.jbeam:29 |
| autobello | `autobuggy_sbr_transaxle_6M_race` (var defaults) | 6 | 2.95 | 3.91 / 2.32 / 1.61 / 1.28 / 1.03 / 0.78 | autobuggy_sbr_transaxle.jbeam:140 |
| autobello | `autobuggy_transaxle_5M_race` (var defaults) | 4 | 3.61 | 3.09 / 1.89 / 1.32 / 1.04 | autobuggy_transaxle.jbeam:31 |
| barstow | `barstow_transmission_4M` | 4 | 2.71 | 2.67 / 1.84 / 1.33 / 1 | barstow_transmission.jbeam:20 |
| barstow | `barstow_transmission_5M` | 5 | 2.71 | 2.67 / 1.84 / 1.33 / 1 / 0.81 | barstow_transmission.jbeam:268 |
| barstow | `barstow_transmission_6M_race` (var defaults) | 6 | 2.9 | 2.66 / 1.78 / 1.3 / 1 / 0.74 / 0.55 | barstow_transmission.jbeam:527 |
| bastion | `bastion_transmission_6M` | 6 | 2.9 | 2.97 / 2.1 / 1.46 / 1 / 0.74 / 0.5 | bastion_transmission.jbeam:21 |
| bastion | `bastion_transmission_6M_race` (var defaults) | 6 | 3.05 | 3.2 / 2 / 1.45 / 1.1 / 0.9 / 0.74 | bastion_transmission.jbeam:195 |
| bluebuck | `bluebuck_transmission_3M` | 3 | 2.94 | 2.94 / 1.68 / 1 | bluebuck_transmission.jbeam:20 |
| bluebuck | `bluebuck_transmission_4M` | 4 | 2.64 | 2.56 / 1.91 / 1.48 / 1 | bluebuck_transmission.jbeam:105 |
| bluebuck | `bluebuck_transmission_4M_race` (var defaults) | 4 | 2.76 | 2.02 / 1.47 / 1 / 0.92 | bluebuck_transmission.jbeam:283 |
| bluebuck | `bluebuck_transmission_4M_sport` | 4 | 2.27 | 2.2 / 1.64 / 1.28 / 1 | bluebuck_transmission.jbeam:190 |
| bluebuck | `bluebuck_transmission_5M_race` (var defaults) | 5 | 2.76 | 2.92 / 1.67 / 1.26 / 1 / 0.87 | bluebuck_transmission.jbeam:385 |
| bolide | `bolide_transaxle_5M` | 5 | 3.14 | 3.305 / 2.27 / 1.63 / 1.2 / 0.88 | bolide_transaxle.jbeam:21 |
| bolide | `bolide_transaxle_5M_race` (var defaults) | 5 | 3.27 | 3.67 / 2.28 / 1.62 / 1.27 / 1 | bolide_transaxle.jbeam:161 |
| bolide | `bolide_transmission_5M_race` (var defaults) | 5 | 3.25 | 3.64 / 2.38 / 1.76 / 1.35 / 1.06 | bolide_transaxle4wd.jbeam:314 |
| bolide | `bolide_v6_transmission_5M` | 5 | 3.41 | 3.5 / 2.05 / 1.38 / 0.94 / 0.72 | bolide_transaxle4wd.jbeam:204 |
| burnside | `burnside_transmission_3M` | 3 | 2.95 | 2.85 / 1.41 / 1 | burnside_transmission.jbeam:20 |
| burnside | `burnside_transmission_4M` | 4 | 2.71 | 2.67 / 1.84 / 1.33 / 1 | burnside_transmission.jbeam:96 |
| burnside | `burnside_transmission_flathead_3M` | 3 | 2.95 | 2.37 / 1.41 / 1 | burnside_transmission_flathead.jbeam:20 |
| burnside | `burnside_transmission_flathead_4M` | 4 | 2.71 | 2.67 / 1.84 / 1.33 / 1 | burnside_transmission_flathead.jbeam:96 |
| bx | `bx_transmission_5M` | 5 | 3.35 | 3.32 / 1.9 / 1.31 / 1 / 0.84 | bx_transmission.jbeam:20 |
| bx | `bx_transmission_6M_race` (var defaults) | 6 | 3.05 | 3.2 / 2 / 1.45 / 1.1 / 0.9 / 0.74 | bx_transmission.jbeam:106 |
| common | `etk_transmission_6M` | 6 | 3.348 | 3.683 / 2.062 / 1.313 / 1 / 0.809 / 0.677 | etk_transmission.jbeam:21 |
| common | `etk_transmission_6M_diesel` | 6 | 3.727 | 4.11 / 2.248 / 1.403 / 1 / 0.802 / 0.659 | etk_transmission.jbeam:90 |
| common | `etk_transmission_6M_race` (var defaults) | 6 | 3.72 | 4.41 / 2.31 / 1.54 / 1.18 / 1 / 0.84 | etk_transmission.jbeam:473 |
| common | `etk_transmission_6M_sport` | 6 | 3.727 | 4.41 / 2.315 / 1.542 / 1.179 / 1 / 0.846 | etk_transmission.jbeam:159 |
| common | `pickup_transmission_5M` | 5 | 3.39 | 3.9 / 2.25 / 1.5 / 1 / 0.8 | pickup_transmission.jbeam:494 |
| common | `pickup_transmission_5M_diesel` | 5 | 4.66 | 5.08 / 2.6 / 1.53 / 1 / 0.77 | pickup_transmission.jbeam:661 |
| common | `pickup_transmission_6M_race` (var defaults) | 6 | 2.9 | 2.66 / 1.78 / 1.3 / 1 / 0.74 / 0.55 | pickup_transmission.jbeam:995 |
| common | `pigeon_i4_transmission_5M` | 5 | 3.466 | 3.65 / 1.95 / 1.36 / 1 / 0.795 | pigeon_transmission_1300.jbeam:20 |
| common | `pigeon_i4_transmission_5M_race` (var defaults) | 5 | 3.48 | 2.63 / 1.89 / 1.38 / 1 / 0.86 | pigeon_transmission_1300.jbeam:113 |
| common | `pigeon_transmission_3M` | 3 | 3.25 | 3.876 / 1.79 / 1 | pigeon_transmission.jbeam:20 |
| common | `pigeon_transmission_5M` | 5 | 3.26 | 3.478 / 2.02 / 1.352 / 1 / 0.79 | pigeon_transmission.jbeam:106 |
| covet | `covet_transaxle_R_5M` | 5 | 3.18 | 3.36 / 2.06 / 1.38 / 1.06 / 0.82 | covet_transaxle_R.jbeam:21 |
| covet | `covet_transaxle_R_5M_race` (var defaults) | 5 | 3.27 | 3.67 / 2.28 / 1.62 / 1.27 / 1 | covet_transaxle_R.jbeam:178 |
| covet | `covet_transmission_4M` | 4 | 3.545 | 3.727 / 2.048 / 1.321 / 0.903 | covet_transaxle.jbeam:126 |
| covet | `covet_transmission_5M` | 5 | 3.546 | 3.365 / 1.864 / 1.322 / 0.967 / 0.795 | covet_transaxle.jbeam:236 |
| covet | `covet_transmission_5M_ee` | 5 | 3.546 | 3.805 / 2.048 / 1.322 / 0.967 / 0.795 | covet_transaxle.jbeam:347 |
| covet | `covet_transmission_5M_sport` | 5 | 3.546 | 3.365 / 1.864 / 1.322 / 1.029 / 0.821 | covet_transaxle.jbeam:458 |
| covet | `covet_transmission_6M_race` (var defaults) | 6 | 3.58 | 3.27 / 2.13 / 1.52 / 1.15 / 0.92 / 0.74 | covet_transaxle.jbeam:579 |
| etki | `etki_transmission_5M` | 5 | 3.45 | 3.72 / 2.01 / 1.32 / 1 / 0.81 | etki_transmission.jbeam:123 |
| etki | `etki_transmission_6M_race` (var defaults) | 6 | 3.67 | 4.03 / 2.53 / 1.67 / 1.23 / 1 / 0.83 | etki_transmission.jbeam:382 |
| fullsize | `fullsize_transmission_5M` | 5 | 3.39 | 3.9 / 2.25 / 1.5 / 1 / 0.8 | fullsize_transmission.jbeam:161 |
| fullsize | `fullsize_transmission_6M_race` (var defaults) | 6 | 2.9 | 2.66 / 1.78 / 1.3 / 1 / 0.74 / 0.55 | fullsize_transmission.jbeam:247 |
| hopper | `hopper_transmission_5M` | 5 | 3.57 | 4 / 2.33 / 1.39 / 1 / 0.78 | hopper_transmission.jbeam:237 |
| hopper | `hopper_transmission_6M_race` (var defaults) | 6 | 3.58 | 3.27 / 2.13 / 1.52 / 1.15 / 0.92 / 0.74 | hopper_transmission.jbeam:324 |
| lansdale | `lansdale_transmission_4M` | 4 | 3.15 | 3.25 / 1.72 / 1.3 / 1 | lansdale_transaxle.jbeam:204 |
| lansdale | `lansdale_transmission_5M` | 5 | 3.46 | 3.64 / 2.06 / 1.39 / 1.02 / 0.82 | lansdale_transaxle.jbeam:305 |
| lansdale | `lansdale_transmission_5M_diesel` | 5 | 3.46 | 3.46 / 2.04 / 1.36 / 0.97 / 0.75 | lansdale_transaxle_diesel.jbeam:124 |
| lansdale | `lansdale_transmission_6M_race` (var defaults) | 6 | 3.25 | 3.64 / 2.38 / 1.76 / 1.35 / 1.06 / 0.84 | lansdale_transaxle.jbeam:416 |
| legran | `legran_transmission_4M` | 4 | 3.15 | 3.25 / 1.72 / 1.3 / 1 | legran_transaxle.jbeam:204 |
| legran | `legran_transmission_5M` | 5 | 3.41 | 3.5 / 2.05 / 1.38 / 0.94 / 0.72 | legran_transaxle.jbeam:305 |
| legran | `legran_transmission_6M_race` (var defaults) | 6 | 3.25 | 3.64 / 2.38 / 1.76 / 1.35 / 1.06 / 0.84 | legran_transaxle.jbeam:416 |
| md_series | `md_series_transmission_10M` | 5 | 8.59 | 8.59 / 4.99 / 2.84 / 1.66 / 1 | md_series_transmission.jbeam:54 |
| md_series | `md_series_transmission_10M_direct` | 5 | 8.59 | 8.59 / 4.99 / 2.84 / 1.66 / 1 | md_series_transmission.jbeam:318 |
| md_series | `md_series_transmission_5M` | 5 | 5.55 | 5.45 / 3.23 / 2.04 / 1.32 / 1 | md_series_transmission.jbeam:549 |
| midsize | `midsize_transmission_5M` | 5 | 3.17 | 3.31 / 1.83 / 1.23 / 0.97 / 0.76 | midsize_transaxle.jbeam:121 |
| midsize | `midsize_transmission_5M_V6` | 5 | 3.17 | 3.31 / 1.83 / 1.31 / 1.03 / 0.84 | midsize_transaxle.jbeam:229 |
| midsize | `midsize_transmission_6M_race` (var defaults) | 6 | 2.95 | 3.65 / 2.37 / 1.67 / 1.28 / 1.02 / 0.86 | midsize_transaxle.jbeam:347 |
| midtruck | `midtruck_transmission_diesel_5M` | 5 | 4.03 | 4.25 / 2.505 / 1.48 / 1 / 0.7 | midtruck_transmission.jbeam:157 |
| midtruck | `midtruck_transmission_petrol_5M` | 5 | 5.47 | 5.33 / 3.24 / 2.04 / 1.3 / 1 | midtruck_transmission.jbeam:21 |
| miramar | `miramar_transmission_4M` | 4 | 3.35 | 3.59 / 2.02 / 1.38 / 1 | miramar_transmission.jbeam:89 |
| miramar | `miramar_transmission_5M_race` (var defaults) | 5 | 3.48 | 2.63 / 1.89 / 1.38 / 1 / 0.86 | miramar_transmission.jbeam:181 |
| moonhawk | `moonhawk_transmission_3M` | 3 | 2.95 | 2.85 / 1.68 / 1 | moonhawk_transmission.jbeam:20 |
| moonhawk | `moonhawk_transmission_4M` | 4 | 2.71 | 2.67 / 1.84 / 1.33 / 1 | moonhawk_transmission.jbeam:96 |
| moonhawk | `moonhawk_transmission_5M` | 5 | 2.71 | 2.67 / 1.84 / 1.33 / 1 / 0.81 | moonhawk_transmission.jbeam:173 |
| moonhawk | `moonhawk_transmission_6M_race` (var defaults) | 6 | 2.9 | 2.66 / 1.78 / 1.3 / 1 / 0.74 / 0.55 | moonhawk_transmission.jbeam:260 |
| nine | `nine_transmission_flathead_3M` | 3 | 2.94 | 2.94 / 1.68 / 1 | nine_transmission_flathead.jbeam:114 |
| nine | `nine_transmission_flathead_3M_truck` | 3 | 3.78 | 3.11 / 1.77 / 1 | nine_transmission_flathead.jbeam:21 |
| nine | `nine_transmission_flathead_4M_race` (var defaults) | 4 | 2.27 | 2.2 / 1.64 / 1.28 / 1 | nine_transmission_flathead.jbeam:215 |
| nine | `nine_transmission_ohv_3M` | 3 | 2.94 | 2.94 / 1.68 / 1 | nine_transmission_ohv.jbeam:21 |
| nine | `nine_transmission_ohv_4M_race` (var defaults) | 4 | 2.27 | 2.2 / 1.64 / 1.28 / 1 | nine_transmission_ohv.jbeam:108 |
| percheron | `percheron_transmission_12M` | 6 | 11.44 | 12.21 / 7.43 / 4.56 / 2.68 / 1.63 / 1 | percheron_transmission.jbeam:77 |
| pessima | `pessima_transmission_5M` | 5 | 3 | 3.31 / 1.81 / 1.19 / 0.87 / 0.71 | pessima_transaxle.jbeam:152 |
| pessima | `pessima_transmission_5M_HX` | 5 | 3.1 | 3.25 / 1.65 / 1.03 / 0.81 / 0.64 | pessima_transaxle.jbeam:431 |
| pessima | `pessima_transmission_6M_race` (var defaults) | 6 | 2.95 | 3.65 / 2.37 / 1.67 / 1.28 / 1.02 / 0.82 | pessima_transaxle.jbeam:721 |
| sbr | `sbr_transaxle_6M` | 6 | 3.21 | 3.91 / 2.32 / 1.61 / 1.28 / 1.03 / 0.78 | sbr_transaxle.jbeam:30 |
| sbr | `sbr_transaxle_6M_race` (var defaults) | 6 | 2.95 | 3.91 / 2.32 / 1.61 / 1.28 / 1.03 / 0.78 | sbr_transaxle.jbeam:127 |
| sunburst2 | `sunburst2_transaxle_5M` (slot defaults) | 5 | 3.545 | 3.45 / 1.947 / 1.296 / 0.972 / 0.738 | sunburst2_transaxle_manual.jbeam:22 |
| us_semi | `us_semi_transmission_10M` | 5 | 8.59 | 8.59 / 4.99 / 2.84 / 1.66 / 1 | us_semi_transmission.jbeam:53 |
| van | `van_transmission_5M` | 5 | 3.39 | 3.9 / 2.25 / 1.5 / 1 / 0.8 | van_transmission.jbeam:159 |
| van | `van_transmission_5M_diesel` | 5 | 4.66 | 5.08 / 2.6 / 1.53 / 1 / 0.77 | van_transmission.jbeam:246 |
| vivace | `vivace_transmission_6M` | 6 | 4.86 | 4.45 / 2.59 / 1.63 / 1.11 / 0.81 / 0.62 | vivace_transaxle.jbeam:26 |
| vivace | `vivace_transmission_6M_diesel` | 6 | 4 | 4.11 / 2.11 / 1.36 / 0.97 / 0.73 / 0.59 | vivace_transaxle.jbeam:446 |
| vivace | `vivace_transmission_6M_i3` | 6 | 3.181 | 3.769 / 1.995 / 1.281 / 0.973 / 0.778 / 0.646 | vivace_transaxle.jbeam:306 |
| vivace | `vivace_transmission_6M_sport` | 6 | 4.87 | 2.559 / 1.777 / 1.321 / 1.028 / 0.837 / 0.714 | vivace_transaxle.jbeam:166 |
| wendover | `wendover_transmission_4M` | 4 | 3.15 | 3.25 / 1.72 / 1.3 / 1 | wendover_transaxle.jbeam:204 |
| wendover | `wendover_transmission_5M` | 5 | 3.41 | 3.5 / 2.05 / 1.38 / 0.94 / 0.72 | wendover_transaxle.jbeam:305 |
| wendover | `wendover_transmission_6M_race` (var defaults) | 6 | 3.25 | 3.64 / 2.38 / 1.76 / 1.35 / 1.06 / 0.84 | wendover_transaxle.jbeam:416 |

Sunburst per-gear options [src]:

| gear | options | default |
|---|---|---|
| 1st | 3.083 / 3.166 / 3.45 / 3.545 / 3.636 | 3.45 |
| 2nd | 1.882 / 1.947 / 2.062 / 2.111 | 1.947 |
| 3rd | 1.296 / 1.366 / 1.428 / 1.488 / 1.545 | 1.296 |
| 4th | 0.972 / 1.088 / 1.151 | 0.972 |
| 5th | 0.738 / 0.785 / 0.825 / 0.871 / 0.972 | 0.738 |
| R | 3.33 / 3.545 | 3.545 |

Stambecco driveline beyond the gearbox [src]:
- Portal hubs: 2.27.
- Range box: 0.88 / 1.69 by default. Options are 0.88/2.23, 1.061/2.452 and 1.188/2.746.

Autobello variants [src]:
- The autobuggy "race 5M" part actually has only 4 gears.
- The `autobuggy_baja` config overrides the race variables to 3.8 / 2.06 / 1.26 / 0.89, R 3.88, with a 6.0 final.

**Final-drive options** [src]
- These are the `<car>_finaldrive_*` parts, read from their `gearRatio`.
- The "slider default" column is the default of the `$finaldrive_*` variable, which only the adjustable "race" part uses.
- Factory configs pick fixed parts. Values used most often: covet 4.25 (5M) or 3.89 (4M); bx 4.08; sunburst2 4.11; bastion 3.07 or 2.81; etk 3.91 (6M) or 3.23 (sport/diesel); bolide 3.45, 2.90 or 3.97; vivace sport 4.187; legran 3.54; pickup 3.55; md 5.44 or 4.62; nine 4.45 or 5.06; moonhawk 3.08; bluebuck 3.36.

| car (zip) | final-drive part(s) | options (gearRatio) | slider default |
|---|---|---|---|
| autobello | `autobello_sbr_finaldrive_R`, `autobuggy_sbr_finaldrive_R` | 3.44 / 3.93 | 3.44 |
| barstow | `barstow_finaldrive_R` | 2.83 / 3.08 / 3.37 | 3.08 |
| autobello | `autobello_finaldrive_R` | 3.875 / 4.125 / 4.375 / 4.86 / 5.43 | (race part uses `$finaldrive_R`) |
| bastion | `bastion_finaldrive_F` | 2.56 / 2.81 / 3.07 / 3.23 / 3.91 | 3.23 |
| bastion | `bastion_finaldrive_R` | 2.62 / 2.81 / 3.07 / 3.23 / 3.7 / 3.91 | 3.23 |
| bluebuck | `bluebuck_finaldrive_R` | 2.73 / 3.08 / 3.36 / 3.55 / 3.73 / 4.11 | 3.08 |
| bolide | `bolide_finaldrive_F`, `bolide_finaldrive_RR` | 3.06 / 3.23 / 3.33 / 3.42 / 3.54 / 4.28 | 3.33 |
| bolide | `bolide_finaldrive_R` | 2.9 / 3.12 / 3.45 / 3.97 | 3.45 |
| burnside | `burnside_finaldrive_R` | 3.31 / 3.54 / 3.73 / 3.9 / 4.11 | 3.73 |
| bx | `bx_finaldrive_R` | 3.69 / 3.92 / 4.08 / 4.36 | 4.11 |
| common | `etk_finaldrive_F` | 2.81 / 3.154 / 3.23 / 3.462 / 3.91 | 3.23 |
| common | `etk_finaldrive_R` | 2.813 / 3.154 / 3.231 / 3.462 / 3.909 | 3.23 |
| common | `pickup_finaldrive_F`, `pickup_finaldrive_R`, `pickup_finaldrive_SFA` | 3.55 / 4.1 / 4.44 | 4.1 |
| common | `pigeon_finaldrive_R` | 4.22 / 4.56 / 4.78 / 5.13 | 4.56 |
| covet | `covet_3wheel_finaldrive` | 3.89 / 4.06 / 4.25 / 5.25 | 3.54 |
| covet | `covet_3wheel_hub_gears` | 2.54 | 3.54 |
| covet | `covet_finaldrive_F` | 3.89 / 4.06 / 4.25 / 5.25 | 4.39 |
| covet | `covet_finaldrive_R` | 3.58 / 3.89 / 4.1 | 3.45 |
| etki | `etki_finaldrive_F`, `etki_finaldrive_R` | 3.25 / 3.46 / 3.91 | 3.46 |
| fullsize | `fullsize_finaldrive_R` | 2.73 / 3.27 / 3.73 | 3.73 |
| hopper | `hopper_finaldrive_F`, `hopper_finaldrive_R` | 3.73 / 4.1 | 4.88 |
| lansdale | `lansdale_finaldrive_F`, `lansdale_finaldrive_R` | 3.06 / 3.23 / 3.33 / 3.43 / 3.54 / 3.61 / 3.91 / 4.28 / 4.44 | 3.33 |
| legran | `legran_finaldrive_F` | 3.06 / 3.23 / 3.33 / 3.42 / 3.54 / 4.28 | 3.33 |
| legran | `legran_finaldrive_R` | 3.06 / 3.23 / 3.33 / 3.42 / 3.54 / 4.288 | 3.33 |
| md_series | `md_series_finaldrive_F`, `md_series_finaldrive_R` | 3.9 / 4.17 / 4.62 / 5.44 | 4.62 |
| midsize | `midsize_finaldrive_F` | 4.11 / 4.23 | 4.23 |
| midtruck | `midtruck_finaldrive_F`, `midtruck_finaldrive_R`, `midtruck_finaldrive_RR_6w` | 2.81 / 2.85 | 3.23 |
| miramar | `miramar_finaldrive_R` | 3.7 / 3.9 / 4.11 / 4.56 | 4.11 |
| moonhawk | `moonhawk_finaldrive_R` | 2.64 / 2.83 / 3.08 / 3.38 / 3.55 / 3.73 / 4.1 | 3.38 |
| nine | `nine_finaldrive_R` | 3.27 / 3.54 / 3.78 / 4.11 / 4.33 / 4.45 / 5.06 | 4.11 |
| percheron | `percheron_finaldrive_F_2_planetary`, `percheron_finaldrive_F_planetary`, `percheron_finaldrive_R_1_planetary`, `percheron_finaldrive_R_2_planetary` | 1.11 / 1.29 / 1.5 / 1.71 | — |
| percheron | `percheron_finaldrive_R_1`, `percheron_finaldrive_R_2` | 3.08 / 3.36 / 3.7 / 4.11 / 4.63 | — |
| pessima | `pessima_finaldrive_F`, `pessima_finaldrive_R` | 4.06 / 4.27 | 4.27 |
| sbr | `sbr_finaldrive_F`, `sbr_finaldrive_R` | 3.44 / 3.93 | 3.44 |
| sunburst2 | `sunburst2_finaldrive_F`, `sunburst2_finaldrive_R` | 3.9 / 4.11 / 4.44 | 3.44 |
| us_semi | `us_semi_finaldrive_R_0`, `us_semi_finaldrive_R_1`, `us_semi_finaldrive_R_2` | 3.9 / 4.17 / 4.62 / 5.44 | — |
| van | `van_finaldrive_F`, `van_finaldrive_R`, `van_finaldrive_SFA` | 3.55 / 4.1 / 4.44 | 4.1 |
| vivace | `vivace_finaldrive_F`, `vivace_finaldrive_R` | 3.389 / 4.187 / 4.37 / 4.55 / 4.86 | 4.27 |
| wendover | `wendover_finaldrive_F`, `wendover_finaldrive_R` | 3.06 / 3.23 / 3.33 / 3.54 | 3.33 |

**In-game gates** [src]
- Source: the `hPattern.gearCoordinates` table, where x is the lane (−1…+1) and y > 0 is up/forward.
- Column shifters use `hPatternColumn`, which inverts the y sign. The table renders them so that up means up.
- Notation: lanes run left to right, separated by `|`. `^` is the top of a lane and `v` the bottom.

| gate (as drawn in game) | shifter parts / cars |
|---|---|
| `1^/2v\|3^/4v\|5^/Rv`: R bottom-right, beside 5th | covet M (lhd/rhd), bx M, lansdale 5M (floor and console), etki 5M, pessima 5M and HX, midsize M, hopper 5M, pickup, pickup facelift, roamer, roamer police, pigeon 5M, wigeon 5M, md_series (all five shifters, incl. armored and schoolbus), bolide, bluebuck floor (4M), burnside floor (4M) |
| `1^/2v\|3^/4v\|Rv`: 4-speed, R bottom of own 3rd lane | barstow 4M, moonhawk M, miramar M (floor and column) |
| `1^/2v\|3^/4v\|5^/6v\|Rv` and `1^/2v\|3^/4v\|5^\|Rv`: R in a separate far-right lane, bottom | moonhawk sport, van, sunburst2 |
| `1^/2v\|3^/4v\|R^` and `…\|5^/6v\|R^`: R top-right in own lane | lansdale 4M (floor and console), hopper 6-speed alt shifter |
| `R^\|1^/2v\|3^/4v\|5^/6v`: R top-left in own lane | every race 6M shifter, bastion, etk800, etkc, fullsize, legran (all three), wendover (both), vivace and ardente, nine 4M, miramar race 5M (`R^\|1^/2v\|3^/4v\|5^`), autobello SBR 6M, autobuggy race |
| `R^/1v\|2^/3v\|4^/5v`: dogleg, R over 1st | autobello 5M and race 5M, midtruck, us_semi conventional and cabover |
| `R^/1v\|2^/3v`: 3-speed, R over 1st | nine 3M (flathead and ohv), wigeon 3M; also the bluebuck, burnside and moonhawk column 3M (`hPatternColumn`) |
| `Rv\|1^/2v\|3^/4v…`: R bottom-left in own lane | autobello 4M, sbr, percheron 12M |
| `1^/2v\|3^/Rv` | pigeon 3M |

### Inferences
- Most stock road boxes follow a layout rule rather than real cars. 5-speeds get R bottom-right. Modern 6-speeds and every race box get R top-left in its own lane. Vintage 3-speeds get R over 1st. The exceptions are 4-speeds and a few trucks. So the in-game gate drawing is not, by itself, a guide to the real car.
- A slotMap keyed only by forward-gear count has only one known collision inside a car: bolide's 5-speed transaxle and the Gambler V6-swap 5-speed both have 5 gears. Pickup/van gas vs diesel and the covet MR Turbo also share a gear count, but their real layouts are either the same or unknown. Everywhere else, boxes with the same gear count in the same car share a real layout or are race parts.

### Gaps
- Two etk800/etkc exhaust jbeams failed to parse. They are irrelevant here, but the parser is not 100% complete.
- Which slot default a factory config actually loads was read from configs (`.pc`) only for the cars listed above.

## Q2. Which real car (and gearbox) is each vanilla car modelled on?

### Takeaway
- Most cars have a clear real-world parent on the community wiki. BeamNG's lead vehicle designer (gabester) confirmed the parent for only three: Moonhawk, Burnside and Bolide. He also made generic statements about the Pessima and an early Wendover render.
- For the gearbox itself, the strongest evidence is the ratio match. About a dozen vanilla boxes copy a real gearbox to two or three decimals, which pins the exact model even where the body inspiration is generic (Pessima → 1990 Accord).

### Cited Findings
Labels:
- **official**: attributed to a BeamNG developer (gabester) or the BeamNG devblog, as quoted on the wiki.
- **community**: BeamNG fandom wiki body text.
- **inference**: my inference from ratio matches (Q3/Q4).

Wiki pages are linked as `beamng.fandom.com/wiki/<Page>`.

| vanilla (zip) | real inspiration | label | source |
|---|---|---|---|
| covet | 4th-gen Honda Civic (EF, 1988–91). The MR Turbo variant draws on '80s Group B FWD homologation specials (Renault 5 Turbo). | community | [Ibishu Covet](https://beamng.fandom.com/wiki/Ibishu_Covet) |
| sunburst2 | 2nd-gen Subaru Impreza (GD/GG, 2004 "Blobeye"); Sport RS cues from WRX STi | community | [Hirochi Sunburst](https://beamng.fandom.com/wiki/Hirochi_Sunburst) |
| bx | Nissan S13 Silvia/180SX/240SX | community | [Ibishu BX-Series](https://beamng.fandom.com/wiki/Ibishu_BX-Series) |
| miramar | "heavily based on" the 3rd-gen Toyota Corona | community | [Ibishu Miramar](https://beamng.fandom.com/wiki/Ibishu_Miramar) |
| pessima (1988) | Generic Japanese sedan with "design cues from many models". The gearbox is the 1990 Honda Accord DX/LX (inference). | community + inference | [Ibishu Pessima](https://beamng.fandom.com/wiki/Ibishu_Pessima) |
| midsize (Pessima 1996) | gabester: generic late-'90s Japanese sedan "meant to look like a believable real car". The wiki says it resembles the 1998–2002 Mazda 626 (GF). | official (generic) + community | [Ibishu Pessima](https://beamng.fandom.com/wiki/Ibishu_Pessima) |
| hopper | Jeep Wrangler (YJ/TJ); the Hopper "takes most inspiration from" it | community, with a gabester dev thread cited | [Ibishu Hopper](https://beamng.fandom.com/wiki/Ibishu_Hopper) |
| pigeon | "probably inspired by" the Reliant Robin Mk2 (van), also Piaggio Ape | community | [Ibishu Pigeon](https://beamng.fandom.com/wiki/Ibishu_Pigeon) |
| wigeon | "mostly based on" the Bond Bug | community | [Ibishu Wigeon](https://beamng.fandom.com/wiki/Ibishu_Wigeon) |
| sbr | Chassis "heavily inspired by" the Porsche 911; body from the Nissan GT-R | community | [Hirochi SBR4](https://beamng.fandom.com/wiki/Hirochi_SBR4) |
| autobello (Piccolina) | Fiat 600 + VW Beetle. Race livery from the Fiat-Abarth 850 TC. The 5M looks like the Porsche 901/914 (inference). | community + inference | [Autobello Piccolina](https://beamng.fandom.com/wiki/Autobello_Piccolina) |
| midtruck (Stambecco) | "heavily based on" the Steyr-Puch Pinzgauer | community | [Autobello Stambecco](https://beamng.fandom.com/wiki/Autobello_Stambecco) |
| bolide | Per gabester, the shape is mainly the Ferrari 512 BB/308 and De Tomaso Pantera; Countach cues too | official (via wiki) | [Civetta Bolide](https://beamng.fandom.com/wiki/Civetta_Bolide) |
| etk800 / etkc | BMW 3-Series (gearboxes exactly F30) / "most closely resembling" BMW E63/E64 6-Series | community + inference | [ETK 800](https://beamng.fandom.com/wiki/ETK_800-Series), [ETK K](https://beamng.fandom.com/wiki/ETK_K-Series) |
| etki | Many German cars, "especially" BMW E30/E34 (also Audi 100/80, 190E Evo II) | community (page quotes gabester) | [ETK I-Series](https://beamng.fandom.com/wiki/ETK_I-Series) |
| vivace | Renault Mégane RS III/IV and Peugeot 308 II cues; PSA PureTech/BlueHDi engines | community | [Cherrier Vivace](https://beamng.fandom.com/wiki/Cherrier_Vivace) |
| percheron | Renault Trucks Magnum / Premium / Range T | community | [Cherrier Percheron](https://beamng.fandom.com/wiki/Cherrier_Percheron) |
| barstow | "predominantly" the 1967–69 Ford Torino/Fairlane; Ford-based engines | community | [Gavril Barstow](https://beamng.fandom.com/wiki/Gavril_Barstow) |
| moonhawk | Facelifted '77 Chevrolet Chevelle "according to its creator gabester"; the pre-facelift is based on earlier Chevelles | official (via wiki) | [Bruckell Moonhawk](https://beamng.fandom.com/wiki/Bruckell_Moonhawk) |
| bluebuck | 1963 Chevrolet Impala | community | [Gavril Bluebuck](https://beamng.fandom.com/wiki/Gavril_Bluebuck) |
| burnside | "According to its designer gabester", the DeSoto Firedome (1952–54) | official (forum, via wiki) | [Burnside Special](https://beamng.fandom.com/wiki/Burnside_Special) |
| nine | 1932 Ford, with a Chevrolet Standard Six grille | community | [Bruckell Nine](https://beamng.fandom.com/wiki/Bruckell_Nine) |
| bastion | "primarily based on the Dodge Charger"; S550 Mustang fascia; Hellcat-inspired supercharged engines. The gearbox is the Challenger's (inference). | community + inference | [Bruckell Bastion](https://beamng.fandom.com/wiki/Bruckell_Bastion) |
| fullsize (Grand Marshal) | "largely based on" the 1998–2012 Ford Crown Victoria; Caprice/Roadmaster cues | community | [Gavril Grand Marshal](https://beamng.fandom.com/wiki/Gavril_Grand_Marshal) |
| legran | GM A-body (Celebrity/6000/Ciera/Century) | community | [Bruckell LeGran](https://beamng.fandom.com/wiki/Bruckell_LeGran) |
| wendover | GM late-'80s/early-'90s E/H/C cars (4th-gen Toronado). The first render was based on the 1987–91 Bonneville (devblog). | community + official (devblog) | [Soliad Wendover](https://beamng.fandom.com/wiki/Soliad_Wendover) |
| lansdale | Chrysler NS (early) / RS (late) minivans | community | [Soliad Lansdale](https://beamng.fandom.com/wiki/Soliad_Lansdale) |
| pickup (D-Series) | Early = 1980–86 Ford F-Series; intermediate = GMT400; late = F-Series/GMT800 | community | [Gavril D-Series](https://beamng.fandom.com/wiki/Gavril_D-Series) |
| roamer | Pre-facelift = 1st-gen Explorer/Expedition; facelift = 2nd-gen GMC Yukon | community | [Gavril Roamer](https://beamng.fandom.com/wiki/Gavril_Roamer) |
| van (H-Series) | Shares the D-Series platform; manual listed as "Aftermarket: 5-speed manual" | community | [Gavril H-Series](https://beamng.fandom.com/wiki/Gavril_H-Series) |
| md_series | "a variety of medium-duty trucks": early ≈ Chevrolet Kodiak/GMC TopKick, late ≈ medium-duty F-Series | community | [Gavril MD-Series](https://beamng.fandom.com/wiki/Gavril_MD-Series) |
| us_semi (T-Series) | Freightliner FLC-120 cab, International 9370 fenders/lights; Western Star cues | community | [Gavril T-Series](https://beamng.fandom.com/wiki/Gavril_T-Series) |

### Inferences
- Pessima 1988: the body is generic, but its 5M is Honda's 1990 Accord box (Q3). Treat it as an Accord for the gate.
- ETK 800: the base, diesel and sport boxes are the F30 328i/320d/335i sets. Treat it as an F30, not the older E90.
- Wendover and Grand Marshal: the real cars never had a manual. Their manuals reuse the LeGran's Getrag 282 and the D-Series' Mazda M5OD-R2. Map them like those boxes.
- H-Series: a manual Econoline used the M5OD-R2 ([Wikipedia](https://en.wikipedia.org/wiki/Mazda_M5OD_transmission)). The vanilla van shares the D-Series ratios, so the van is mapped like an M5OD.

### Gaps
- No official BeamNG statement was found naming a donor *gearbox* for any car. Every gearbox identification below rests on ratio matching.
- The H-Series wiki text I fetched names no single body inspiration.

## Q3. What are the real gearboxes' ratios, final drives, reverse positions and lockouts?

### Takeaway
- Real reference ratios were found for 26 of the 33 cars (counting shared boxes). They are missing for the miramar, midsize, pigeon, wigeon, lansdale and burnside, and the vivace has only road speeds. Reverse positions were found for most from Gearbox Wiki rows marked "Corroborated", and from OEM manuals for the Jeep AX-15 and BMW.
- Three real layouts recur:
  - **R bottom-right beside 5th**: Japanese and US 5-speeds.
  - **R top-left**: BMW, GM Muncie 4-speeds, Porsche 987/997, Eaton/Fuller trucks (over 1st).
  - **Dogleg / R over 1st**: Ferrari 308, Porsche 901, Fuller and Eaton truck lever patterns.
- The Bastion is the lone R top-right (Tremec TR-6060).

### Cited Findings
**Japanese**
- **Covet → Honda Civic EF, L3 family** (forum ratio chart, [solblu](http://solblu.teamsolmokan.com/gearratiosdseries.htm)):
  - 4-speed: 3.250 / 1.650 / 1.033 / 0.823.
  - DX/LX 5-speed: 3.250 / 1.894 / 1.259 / 0.937 / 0.771.
  - Reverse 3.153. Final 3.888; Si 4.250.
  - CRX HF: 3.250 / 1.650 / 1.033 / 0.823 / 0.694, final 2.95.
  - JDM ZC Si: 3.250 / 1.944 / 1.346 / 1.033 / 0.878.
  - Economy references: Civic VX 3.250 / 1.761 / 1.066 / 0.853 / 0.702 (final 3.250). Civic HX '96–00: 3.250 / 1.782 / 1.172 / 0.909 / 0.702.
  - Reverse position: L3 5-speed, **bottom-right** (Civic EF/ED and CR-X, Corroborated) ([GW honda-l3](https://gearboxwiki.tmgps.org/gearboxes/honda-l3.html)). No lockout source found.
- **Sunburst → Subaru TY75x 5-speeds** (enthusiast code database, [legacypic.uk](https://legacypic.uk/transmission/index.php)):
  - GD/GG WRX TY754VG7AA: 3.454 / 1.947 / 1.366 / 0.972 / 0.738, R 3.333, final 4.111. GC8 WRX: same gears, final 3.900.
  - JDM GC8 WRX: 3.166 / 1.882 / 1.296 / 0.972 / 0.738.
  - GC8 STi close-ratio: 3.083 / 2.062 / 1.545 / 1.151 / 0.825.
  - Non-turbo: 3.545 / 2.111 / 1.448 / 1.088 / 0.780–0.871.
  - TM702: 3.636 / 2.105 / 1.428 / 1.093 / 0.825.
  - Forester 2.0 XT TY758VBZAA: 3.454 / 1.947 / 1.296 / 0.972 / 0.738, final 4.444.
  - Every listed 5-speed has R 3.333.
  - Reverse position: **bottom-right** on every TY75x WRX/Impreza row (Corroborated) ([GW TY754VW7AA](https://gearboxwiki.tmgps.org/gearboxes/subaru-ty754vw7aa.html), [GW TY754VA1AA](https://gearboxwiki.tmgps.org/gearboxes/subaru-ty754va1aa.html)).
- **BX → Nissan FS5W71C**: 3.3214 / 1.9023 / 1.3084 / 1.0000 / 0.8378 ([Ratsun forum](https://ratsun.net/topic/57864-fs5w71c-on-a-240sx/)). Reverse **bottom-right** ([GW FS5W71C](https://gearboxwiki.tmgps.org/gearboxes/nissan-fs5w71c.html)).
- **Pessima 1988 → 1990 Accord DX/LX 5-speed** ([OEM press kit, hondanews](https://hondanews.com/en-US/honda-automobiles/releases/release-1736b29dbfc20d6e1e8068004c34ca83-1990-honda-accord-specifications)): 3.307 / 1.809 / 1.185 / 0.870 / 0.685, R 3.000, final 4.062 (automatic final 4.285). Accord reverse position not directly sourced; Honda's L3 is bottom-right (above).
- **Midsize → Mazda 626 GF**: ratios not found. The G25M-R 5-speed in the 626 GF/GW is **bottom-right** (Corroborated) ([GW G25M-R](https://gearboxwiki.tmgps.org/gearboxes/mazda-g25m-r.html)).
- **Hopper → Jeep Wrangler**:
  - NV3550 (to 2004): 4.01 / 2.33 / 1.39 / 1.00 / 0.78, R 3.57. Synchronized except reverse ([Novak, vendor](https://www.novak-adapt.com/knowledge/transmissions/manual/nv3550.html)).
  - AX-15: 3.83 / 2.33 / 1.44 / 1.00 / 0.79, R 4.22 ([OEM service manual](https://www.jeepolog.com/UserFiles/downloads/Jeep_AX15_service_manual_Transmission.pdf)).
  - Reverse position: OEM manual says 5th and reverse are "in line at the extreme right", and the lever "must be moved through the Neutral detent" first. NV3550 TJ: **bottom-right** (Corroborated) ([GW NV3550](https://gearboxwiki.tmgps.org/gearboxes/new-venture-gear-nv3550.html)).
- **Miramar → Toyota Corona RT40**: no ratios found. Wikipedia lists a 3-speed manual for at least one early generation ([Wikipedia](https://en.wikipedia.org/wiki/Toyota_Corona)). Nearest-era Japanese 4-speed, the Datsun F4W71B (240Z/280Z): R **bottom-right** (Corroborated) ([GW F4W71B](https://gearboxwiki.tmgps.org/gearboxes/nissan-f4w71b.html)).
- **Pigeon/Wigeon**: the Reliant Robin and Bond Bug are 4-speed all-synchro ([Robin](https://en.wikipedia.org/wiki/Reliant_Robin), [Bug](https://en.wikipedia.org/wiki/Bond_Bug)). Ratios and reverse position not found.
- **SBR4 → Porsche 997 G97** (rebuilder, [GBOX 997](http://www.gboxweb.com/997specs.html)): 3.91 / 2.32 / 1.61 / 1.28 / 1.08 / 0.88, final 3.44. The 996 G96 is 3.82 / 2.20 / 1.52 / 1.22 / 1.02 / 0.84 ([GBOX 996](http://www.gboxweb.com/996specs.html)).
  - Reverse position: the 987 Boxster/Cayman 6-speed (G87-21) is **top-left** ([GW G87-21](https://gearboxwiki.tmgps.org/gearboxes/porsche-g87-21.html)).
  - The OEM knob 997.424.075.01 is listed for 2005–12 Carrera, Cayman and Boxster 6-speeds ([Suncoast Porsche parts](https://www.suncoastparts.com/product/99742407501.html)).

**European**
- **ETK 800/K → BMW F30** ([OEM press kit](http://s3.bimmerfile.com.s3.amazonaws.com/wp-content/uploads/2011/10/BMW_3er_specs.pdf)):
  - 328i: R 3.348 / 3.683 / 2.062 / 1.313 / 1.000 / 0.809 / 0.677, final 3.909.
  - 335i: R 3.727 / 4.110 / 2.315 / 1.542 / 1.179 / 1.000 / 0.846, final 3.231.
  - 320d: R 3.727 / 4.110 / 2.248 / 1.403 / 1.000 / 0.802 / 0.659, final 3.231. Automatics 3.154 and 2.813.
  - GS6-53BZ (N54, E9x): R 3.677 / 4.055 / 2.396 / 1.582 / 1.192 / 1.000 / 0.872 ([TAVEA](https://tavea.de/en/engine-encyclopedia/gearboxes/zf-gs6-53); [Wikipedia ZF S6-53](https://en.wikipedia.org/wiki/ZF_S6-53_transmission)).
  - Reverse position: **top-left**. Evidence: F30 GS6X45DZ ([GW](https://gearboxwiki.tmgps.org/gearboxes/getrag-gs6x45dz.html)), E9x/E60 GS6-53BZ ([GW](https://gearboxwiki.tmgps.org/gearboxes/zf-gs6-53bz.html)) and E63/E64 650i S6-53 ([GW](https://gearboxwiki.tmgps.org/gearboxes/zf-s6-53.html)), all Corroborated.
  - Lockout: the E90 owner's manual says to press left past "a slight resistance", a spring detent with no lift collar ([owner's manual](https://www.bavarianmw.com/guide-1589.html)).
- **ETK I → BMW E30/E34**:
  - Getrag 260 (E30/E34): 3.83 / 2.20 / 1.40 / 1.00 / 0.81. Reverse 3.71 on E30, 3.46 on E34 ([HandWiki](https://handwiki.org/wiki/Engineering:Getrag_260_transmission)).
  - 318is Getrag 260/5: R 3.71 / 3.72 / 2.02 / 1.32 / 1.00 / 0.80 ([strictlyeta](https://strictlyeta.net/technical/specifications/)).
  - Getrag 420G (E34 540i/M5, E36/E46 M3): R 3.746 / 4.227 / 2.528 / 1.669 / 1.226 / 1.000 / 0.828 ([TAVEA](https://tavea.de/en/engine-encyclopedia/gearboxes/getrag-420g)).
  - Reverse position: Getrag 260 in E28/E30/E34 is **top-left** (Corroborated) ([GW](https://gearboxwiki.tmgps.org/gearboxes/getrag-260.html)). The E30 M3's Getrag 265 is a **dogleg** ([GW](https://gearboxwiki.tmgps.org/gearboxes/getrag-265.html)).
- **Vivace → Mégane RS**:
  - Renault's RS 275 Trophy sheet gives only road speed per 1000 rpm: 9.04 / 14.30 / 20.07 / 27.13 / 34.13 / 41.31 km/h. Spread is 4.57 ([OEM spec](https://www.ausmotive.com/downloads/Renault/Megane-RS275-Trophy-R-tech-specs.pdf)). The gearbox is PK4 ([gt2i, parts seller](https://www.gt2i.com/en/short-final-drive/140048-couple-court-renault-megane-3-rs-boite-pk4.html)).
  - Reverse position for the PK4 not found. PSA BE4 rows disagree: Peugeot 206 bottom-right, 406 HDi top-left ([GW BE4](https://gearboxwiki.tmgps.org/gearboxes/psa-be4.html)).
- **Piccolina → VW Type 1 4-speed**: every code (AA–AP) is 3.80 / 2.06 / 1.26 / 0.89. Finals are 4.375 / 4.125 / 3.875 ([limebug code table](https://limebug.com/vw-aircooled-gearbox-code-reference-table/)).
  - Reverse **bottom-left with VW push-down lockout** (Corroborated) ([GW](https://gearboxwiki.tmgps.org/gearboxes/volkswagen-type-1-4-speed-transaxle.html); [vwvortex forum](https://www.vwvortex.com/threads/i-cant-get-beetle-into-reverse-what-am-i-doing-wrong.2622828/)).
  - The Porsche 901/914 5-speed is a **dogleg** ([GW](https://gearboxwiki.tmgps.org/gearboxes/porsche-901.html)); ratios not found. The Fiat 600 is a 4-speed without 1st-gear synchro ([Wikipedia](https://en.wikipedia.org/wiki/Fiat_600)).
- **Bolide → Ferrari 308 GTB**: R 3.247 / 3.418 / 2.353 / 1.693 / 1.244 / 0.918, final 3.71 ([308 owners' register](https://308gtb.de/technical-specifications/)).
  - 5-speed, fully synchronised, **dog-leg** gate ([Wikipedia](https://en.wikipedia.org/wiki/Ferrari_308_GTB/GTS)).
  - The Pantera/M1/Bora ZF 5DS-25 is also **dogleg** ([GW](https://gearboxwiki.tmgps.org/gearboxes/zf-5-ds-25.html)).
  - A FerrariChat thread notes that manual "ratios" can fold in the engine-to-gearbox transfer gear ([forum](https://www.ferrarichat.com/forum/threads/308-2v-stock-gear-ratios.175594/)).
- **Stambecco → Pinzgauer**:
  - 710M petrol ZF: R 5.47 / 5.33 / 3.24 / 2.04 / 1.30 / 1.00. Transfer 0.88 / 1.69, axle 2.846, hub 2.266 ([pinzi.us owner spec](https://pinzi.us/html/specifications.html)).
  - 716/718 diesel ZF S5-18/3: R 4.03 / 4.25 / 2.505 / 1.48 / 1.0 / 0.747 ([military spec sheet](https://www.haflingertechnik.com/wp-content/uploads/2019/09/Spec-Sheet-Pinzgauer-716-718.pdf)).
  - Reverse position not found.
- **Percheron → Renault Magnum**:
  - The ZF 16S-151/221 (Hino training manual) is a double-H with 8 lever positions × splitter. Steps are about 1.19 per split and 1.44 per lever. Reverse is 13.17 / 11.03 ([training manual](https://www.scribd.com/document/241087014/4-kpp-4)).
  - Magnums ran a ZF 16S or Renault's B18 ([video](https://www.youtube.com/watch?v=iPGhTlPLUxk), [video](https://www.youtube.com/watch?v=zxyQTG4LPFU)).
  - Reverse position not captured.

**US classic**
- **Barstow → Ford Toploader 4-speed**: wide (RUG) 2.78 / 1.93 / 1.36 / 1.00; close (HEH) 2.32 / 1.69 / 1.29 / 1.00. Built only as a 3- or 4-speed ([Wikipedia](https://en.wikipedia.org/wiki/Ford_Toploader_transmission); codes per [TB Trans archive](https://web.archive.org/web/2018/https://www.tbtrans.com/ford_toploader_4_speed_trans.htm)).
  - Reverse **bottom-left** on Fairlane/Torino 1962–73 (Corroborated) ([GW](https://gearboxwiki.tmgps.org/gearboxes/ford-toploader-4-speed.html)).
  - Ford 3-speeds of the era are **column shift** ([GW Ford three-speed](https://gearboxwiki.tmgps.org/gearboxes/ford-three-speed.html)).
- **Moonhawk → Chevelle**:
  - Saginaw 3-speed 2.85 / 1.68 / 1.00 ([Roadkill Customs chart](https://m.roadkillcustoms.com/transmission-gear-ratio-chart/)). The R 2.95 comes only from a snippet of a [C10 forum thread](https://www.c10trucks.com/threads/decoding-a-saginaw-3-spd-special-only-w-4-11s.2082/), which is weak.
  - Muncie M20 '66–74: 2.52 / 1.88 / 1.46 / 1.00, R 2.59. M21/M22: 2.20 / 1.64 / 1.28 / 1.00, R 2.26 ([chevellestuff](https://www.chevellestuff.net/qd/muncie.htm), [D&L](http://dandltransmission.com/muncieratio.html)).
  - Super T-10 W-code: 2.64 / 1.75 / 1.34 / 1.00 ([OnAllCylinders](https://www.onallcylinders.com/2017/10/27/manual-transmission-gear-ratio-chart-for-gmchevy-vehicles/)).
  - Muncie reverse **top-left** on GM A-bodies (Corroborated) ([GW M20](https://gearboxwiki.tmgps.org/gearboxes/gm-muncie-m20.html), [GW M21](https://gearboxwiki.tmgps.org/gearboxes/gm-muncie-m21.html)). A Hurst GM/Muncie knob is engraved "4 speed RUL", meaning reverse up-left ([core-shifters](https://core-shifters.com/products/hurst-4-speed-engraved-shift-knob-white-5-16-18-for-gm-chrome-shifters-muncie)).
  - Lockout: the '66 Corvette Muncie has a T-handle you lift, then move left and up ([CorvetteForum](https://www.corvetteforum.com/forums/c1-and-c2-corvettes/3567686-66-muncie-shifter-lock-out.html)).
  - The Saginaw 3-speed is **column shift** in GM cars and trucks ([GW](https://gearboxwiki.tmgps.org/gearboxes/gm-saginaw-3-speed-manual-column-shift.html)).
- **Bluebuck → 1963 Impala**: the 1963–65 Muncie M20 is 2.56 / 1.91 / 1.48 / 1.00, R 2.64 (2.63 per 5speeds). The M21 is 2.20 / 1.64 / 1.28 / 1.00, R 2.26 ([chevellestuff](https://www.chevellestuff.net/qd/muncie.htm), [5speeds](https://5speeds.com/muncie2.htm)). The Chevrolet Synchro-Mesh 3-speed is **column shift** (Verified, 1950–54) ([GW](https://gearboxwiki.tmgps.org/gearboxes/general-motors-chevrolet-synchro-mesh-3-speed.html)). 1962–63 3-speed ratios not found.
- **Burnside → DeSoto Firedome**: standard was a **column** 3-speed; Fluid Drive semi-automatic optional ([Wikipedia](https://en.wikipedia.org/wiki/DeSoto_Firedome)). No ratios found. Fallback: 1951–54 Ford 3-speed 2.78 / 1.62 / 1.00 ([Van Pelt](http://www.vanpeltsales.com/FH_web/flathead_trans-gearratios.htm)). Chrysler's A-745 / A-903 3-speeds are column shift ([GW A-745](https://gearboxwiki.tmgps.org/gearboxes/chrysler-a-745.html)).
- **Nine → 1932 Ford**: 3-speed sliding-gear ([Wikipedia](https://en.wikipedia.org/wiki/1932_Ford)). 1932–48 standard is 2.820 / 1.604 / 1.00; alternates are 3.114 / 1.773 and 3.520 / 1.899 ([Van Pelt](http://www.vanpeltsales.com/FH_web/flathead_trans-gearratios.htm)). Final 4.11 standard for 1932 ([Ford Barn](https://www.fordbarn.com/threads/32-gear-ratios.233688/)). Floor 3-speed gate not sourced.

**US modern**
- **Bastion → Challenger R/T and SRT 392 Tremec TR-6060**: R 2.90 / 2.97 / 2.10 / 1.46 / 1.00 / 0.74 / 0.50, final 3.90 ([OEM spec 2015](https://s3.amazonaws.com/chryslermedia.iconicweb.com/mediasite/specs/2015_DG_Challenger_SP.pdf)).
  - Hellcat: 2.26 / 1.58 / 1.19 / 1.00 / 0.77 / 0.63, final 3.70 ([OEM SRT spec](https://s3.amazonaws.com/chryslermedia.iconicweb.com/mediasite/specs/2015_DG_Challenger_SRT_SP.pdf)).
  - Wikipedia gives R 3.28 ([Wikipedia](https://en.wikipedia.org/wiki/Tremec_TR-6060_transmission)), which the OEM sheets contradict.
  - The OEM sheets list 2.62 as the automatic V6 final.
  - Reverse **top-right past 5th** (Corroborated) ([GW TR-6060](https://gearboxwiki.tmgps.org/gearboxes/tremec-tr-6060.html)).
  - Lockout: "1-4 skip shift and reverse inhibit solenoids" (OEM sheet); owners report spring resistance ([ChallengerTalk](https://www.challengertalk.com/threads/manual-trans-hard-to-slide-over-into-reverse.705377/)).
- **LeGran/Wendover → Getrag 282 (MG2, V6)**: R 3.41 / 3.50 / 2.05 / 1.38 / 0.94 / 0.72, final 3.61 ([Wikipedia](https://en.wikipedia.org/wiki/Getrag_282_transmission), citing a 1987 GM training manual). Reverse **bottom-right** on the Fiero V6 and Quad-4 Grand Am (Corroborated) ([GW](https://gearboxwiki.tmgps.org/gearboxes/getrag-built-at-gm-muncie-282.html)).
- **GM 4-speed FWD/MR transaxle reference**: Fiero M17 3.31 / 1.95 / 1.24 / 0.81, R 3.42, final 3.65 ([fastfieros](http://fastfieros.com/NEW_manual_transmission_ratios.htm)).
- **Lansdale → Chrysler NS/RS**: a 5-speed is confirmed for the Voyager IV 2.5 CRD ([auto-data](https://www.auto-data.net/en/chrysler-voyager-iv-2.5-crd-td-143hp-14827)). Ratios and reverse position not found.
- **D-Series/Roamer/H-Series → Mazda M5OD-R2**: R 3.39 / 3.90 / 2.25 / 1.49 / 1.00 / 0.80 ([f150hub](https://www.f150hub.com/trans/m5od-r2.html)). Reverse **bottom-right**, all gears synchronized (Corroborated) ([GW M5OD-R2](https://gearboxwiki.tmgps.org/gearboxes/mazda-m5od-r2.html)). Explorer M5OD-R1 reverse is also bottom-right ([GW M5OD-R1](https://gearboxwiki.tmgps.org/gearboxes/mazda-m5od-r1.html)).
- **Diesel D-Series/H-Series → Ford ZF S5-47 close-ratio**: R 4.66 / 5.08 / 2.60 / 1.53 / 1.00 / 0.77 ([dieselhub](https://www.dieselhub.com/transmission/zf-5-speed.html)). Reverse position not found (shown only as an image).

**Trucks**
- **MD-Series → Eaton Fuller T-905D**: R 5.55 / 5.45 / 3.23 / 2.04 / 1.32 / 1.00 ([Eaton ratio chart, reseller](https://www.globaltransmissionsupply.com/5-speed-eaton-fuller-transmission/5-speed-transmission-ratios)).
  - Eaton's mid-range 5-speed shift label (21789) reads "R 2 4 / 1 3 5", so **R is top-left, over 1st** ([PGT, image read](https://www.pgttruckparts.com/eaton-fuller-5-speed-transmission-21789/)).
- **T-Series → Fuller 10-speed**: RTO-11610 is R 7.73 low / 2.16 high; 1–5 = 7.83 / 6.00 / 4.63 / 3.57 / 2.81; 6–10 = 2.20 / 1.68 / 1.30 / 1.00 / 0.78 ([Eaton chart, reseller](https://www.globaltransmissionsupply.com/10-speed-eaton-fuller-transmission/10-speed-transmission-ratios)).
  - Label 20400: top row R, 2/7, 4/9; bottom row 1/6, 3/8, 5/10. **R up-left**, usable in either range.
  - Range is a lever on the knob. Pre-select it, and never change range while reversing ([PGT](https://www.pgttruckparts.com/eaton-fuller-shift-patterns/)).
  - Pattern definitions used throughout: column = "Reverse and second up, first and third down"; dogleg = "First sits down and left, under reverse"; 4-speed = "Reverse down and left, under first" or "Reverse out past third" ([GW patterns](https://gearboxwiki.tmgps.org/patterns.html)).

### Inferences
- **Honda 4-speed (Covet 4M)**: assumed R bottom-right in its own 3rd lane, by analogy with the Datsun F4W71B and Honda's 5-speed layout. Low confidence.
- **Accord 5-speed (Pessima)**: assumed to share the L3 Civic's bottom-right reverse. Medium confidence.
- **Porsche 997 (SBR)**: top-left, inferred from the shared 987/997 knob part plus the 987 G87-21 row. Medium confidence.
- **Ferrari 308 dogleg**: R sits forward-left over 1st, inferred from the gate geometry.
- **Eaton T-905D in the Kodiak/TopKick (MD-Series)**: that the label 21789 pattern applies is assumed. Which box those trucks actually shipped with is unverified.

### Gaps
- Ratios not found: Mazda 626 GF, Corona RT40, Reliant Robin/Bond Bug, Fiat 600, Porsche 901/914 5-speed, DeSoto 3-speed, 1962–63 Chevrolet 3-speed, Chrysler minivan 5-speeds, Mégane RS PK4 (only km/h per 1000 rpm), Renault B18.
- Reverse position not found: Renault PK4, ZF S5-47, Pinzgauer ZF, ZF 16S, Reliant/Bond, Honda 4-speed and Accord (inferred only), Corona, Toyota-era 4-speeds, NV4500.
- The 1932 Ford floor 3-speed gate is unsourced. The game draws R over 1st, which is the classic floor layout, but no citation was found.

## Q4. How do vanilla ratios compare, and which sets are unrealistic versus plausibly "inspired"?

### Takeaway
- About 14 vanilla boxes copy a real gearbox to within rounding.
- The clear outliers are:
  - the **Covet high-efficiency 5M**, which is geared shorter, not longer;
  - the **Covet 4M**;
  - the **Pessima HX** with its 4.27 final;
  - the **Vivace sport** 1st;
  - an apparent **ETK sport 1st-gear typo** (4.41 vs 4.110);
  - the **Burnside 3M** 2nd gear.
- Five stock gates also put reverse in the wrong place for the real car: Bastion, LeGran/Wendover, Bolide, MD-Series and ETK I-Series.

### Cited Findings
- Per-gear % = vanilla ÷ real − 1, computed from [src] ratios and the Q3 sources. "Overall" = gear × final, using the final of the most common factory config.
- Verdict key: **exact** (within rounding), **plausible** (within about ±6%, the same character), **unrealistic** (a structural or more-than-10% mismatch with no real counterpart).

| vanilla box | real reference | per-gear % (1st→top) | R | overall / notes | verdict |
|---|---|---|---|---|---|
| bx 5M | Nissan FS5W71C | 0 0 0 0 0 | n/a | — | exact |
| hopper 5M | NV3550 | 0 0 0 0 0 | 0 | — | exact |
| bastion 6M | Challenger TR-6060 | 0 0 0 0 0 0 | 0 | Factory configs use a 3.07 or 2.81 final vs a real 3.90: overall top 21–28% taller | exact box, tall final |
| legran/wendover 5M (and bolide V6 swap) | Getrag 282 MG2 | 0 0 0 0 0 | 0 | 3.54 final vs 3.61 (−2%) | exact |
| pickup/roamer/van/fullsize 5M | Mazda M5OD-R2 | 0 0 +1 0 0 | 0 | — | exact |
| pickup/van diesel 5M | ZF S5-47 close | 0 0 0 0 0 | 0 | — | exact |
| md_series 5M | Eaton T-905D | 0 0 0 0 0 | 0 | — | exact |
| etk 6M | F30 328i | 0 0 0 0 0 0 | 0 | 3.91 final exact | exact |
| etk 6M diesel | F30 320d | 0 0 0 0 0 0 | 0 | 3.23 final exact | exact |
| etk 6M sport (+ race default) | F30 335i | **+7** 0 0 0 0 0 | 0 | 4.41 vs 4.110 | typo-level error |
| etk sport as K-Series | GS6-53BZ 650i | +9 −3 −3 −1 0 −3 | +1 | — | plausible |
| bluebuck 4M / 4M sport | Muncie M20 '63–65 / M21 | 0 0 0 0 | 0 | — | exact |
| moonhawk 3M | Saginaw 3-spd | 0 0 0 | 0 (weak src) | — | exact |
| nine 3M truck | Ford 3.114 set | 0 0 0 | n/a | — | exact |
| midtruck petrol 5M | Pinzgauer 710 ZF | 0 0 0 0 0 | 0 | final 2.85 = axle 2.846; hubs 2.27 = 2.266 | exact |
| midtruck diesel 5M | ZF S5-18/3 | 0 0 0 0 **−6** | 0 | — | plausible |
| pessima 5M | 1990 Accord DX/LX | 0 0 0 0 +4 | 0 | 4.06/4.27 final; 4.06 exact | exact (5th +4%) |
| sunburst2 default | GD WRX TY754VG7AA | 0 0 **−5** 0 0 | +6 | Identical to the Forester 2.0 XT. R 3.545 is not a Subaru value. Options 1.488 and 0.785 are not real. | plausible hybrid |
| covet 5M | Civic EF DX/LX L3 | +4 −2 +5 +3 +3 | +12 | With the 4.25 final, overall +4/+3% vs Si | plausible |
| covet 5M_sport | JDM Si ZC | +4 −4 −2 0 −6 | n/a | — | plausible |
| covet 4M | Civic EF 4-spd | **+15 +24 +28 +10** | +12 | No Honda 4-speed has these ratios | unrealistic |
| covet 5M_ee ("high efficiency") | CRX HF | +17 +24 +28 +17 +15 | +12 | Overall 1st +61%, top +58% (4.06 vs 2.95 final). It is *shorter* than the regular 5M. | unrealistic (inverted) |
| pessima 5M_HX | CRX HF | 0 0 0 −2 −8 | −2 | 4.27 final vs 2.95: overall 1st +45%, top +33% | unrealistic (final) |
| sbr 6M (and autobello SBR) | Porsche 997 G97 | 0 0 0 0 −5 −11 | n/a | 3.44 final exact; top 11% taller | plausible |
| autobello 4M | VW Type 1 | 0 0 +5 −3 | n/a | Finals exact; the autobuggy baja config is exact | plausible |
| bolide 5M | Ferrari 308 GTB | −3 −4 −4 −4 −4 | −3 | Uniform ×0.965 (transfer gear folded in?). 3.45 final vs 3.71: overall top −11% | plausible |
| etki 5M | Getrag 260/5 (318is) | 0 0 0 0 +1 | −7 | Reverse is the E34's 3.46 | plausible (mixed E30/E34) |
| etki 5M | Getrag 260 (E34) | −3 −9 −6 0 0 | 0 | — | plausible |
| etki race 6M | Getrag 420G | −5 0 0 0 0 0 | −2 | — | plausible |
| barstow/moonhawk/burnside 4M | Toploader RUG | −4 −5 −2 0 | n/a | Also vs Super T-10 W: +1 +5 −1 0; vs Muncie M20 '66–74: +6 −2 −9 0 | plausible, no exact donor |
| barstow/moonhawk 5M | none (the Toploader was never a 5-speed) | — | — | restomod | n/a |
| nine 3M close | 1932–48 Ford std | +4 +5 0 | n/a | 4.11 final exact | plausible |
| burnside 3M | '51–54 Ford (fallback) | +3 **−13** 0 | n/a | The 1→2 step of 2.02 leaves 2nd far too tall; the flathead 2.37/1.41 matches nothing either | unrealistic |
| legran/wendover/lansdale 4M | Fiero M17 | −2 −12 +5 +23 | −8 | 1.00 top in a FWD transaxle; real ones have a 0.73–0.81 overdrive | unrealistic |
| us_semi / md 10M sequence | Fuller RTO-11610 | +10 +12 +8 +9 +1 +1 −1 0 0 0 | +11 | Splitter (Super-10 style) instead of a range box | plausible ratios, wrong structure for 1971–86 |
| vivace 6M sport | Mégane RS 275 (km/h per 1000 rpm) | **+26** +15 +10 +4 +2 −1 (as speed) | n/a | Computed with the 4.187 final and an assumed 235/35R19 tyre. 1st is 26% too tall; spread 3.58 vs 4.57. | unrealistic 1st |
| vivace 6M base | (no ratios for 1.2 PureTech) | spread 7.18 | n/a | Very wide for a 6-speed; not verifiable | unknown |
| percheron 12M | ZF 16S | 6 lever × 1.27 split vs 8 × 1.19 | n/a | Structurally different | unrealistic structure |

Stock gates that contradict the real car [src vs Q3]:

| car | in-game reverse | real reverse |
|---|---|---|
| bastion | top-left | top-right (TR-6060) |
| legran, wendover | top-left | bottom-right (Getrag 282) |
| bolide | bottom-right, standard H | dogleg (308 / ZF 5DS-25) |
| md_series | bottom-right | top-left over 1st (Eaton) |
| etki 5M | bottom-right | top-left (Getrag 260) |
| bluebuck / moonhawk 4M | bottom-right | top-left (Muncie) |
| barstow 4M | bottom-right | bottom-left (Toploader) |
| sbr | bottom-left | top-left (987/997) |

### Inferences
- The Covet high-efficiency box looks like an error of intent. A real HF-style box keeps the short 1st–3rd gears and stretches 4th–5th, and runs a 2.95 final. The vanilla box shortens 1st and 2nd and pairs them with a 4.06 final.
- Fix: use the CRX HF set (3.250 / 1.650 / 1.033 / 0.823 / 0.694) with a final of about 2.95–3.25. That needs a new final-drive part, since 3.89 is the lowest front final option.
- ETK sport: change 1st from 4.41 to 4.110 (and race `$gear_1` likewise). Every other gear and the final are F30-exact.
- Pessima HX: either fit the 4.06 final or, more faithfully, about 2.95–3.25. As shipped, it is shorter overall than the standard box.
- Vivace sport: a 1st of about 3.2 (vs 2.559) would match the RS 275's 9.04 km/h per 1000 rpm, assuming the same tyre and the 4.187 final. Its other gears are within 10%.
- Bastion: the box is Challenger-exact, but the factory configs use automatic-style axles (3.07/2.81). The real manual car runs 3.90 (3.91 is available in game).

### Gaps
- The Vivace comparison depends on an assumed tyre (235/35R19, the RS 275 Trophy fitment, not sourced here) and on the in-game sport box being meant as an RS. With a 245/35R19 tyre the result is nearly identical.
- No real reference is available for the pigeon/wigeon, miramar, midsize, lansdale, burnside, vivace base or md 10M sets.
- Reverse-ratio sources are weak for the Saginaw (forum snippet) and missing for the Toploader.

## Q5. How should each car's real pattern map onto the MOZA HGP?

### Takeaway
- Only five real layouts are needed:
  - R bottom-right beside 5th: 5-speeds.
  - R bottom-right in its own lane: 4-speeds.
  - R top-right: the TR-6060.
  - Dogleg / R over 1st: the Ferrari, Porsche 901, Pinzgauer and Eaton/Fuller trucks.
  - Column or classic 3-speed.
- Everything with R top-left (BMW, Muncie, Porsche 997, Renault/PSA-unknown) or R bottom-left (VW, Toploader) keeps the HGP default. The HGP has no bottom-left slot, and its top-left R slot sits on the correct side.

### Cited Findings
- HGP layout:
  - R top-left (push-down).
  - Lane 1 = 1 top, 2 bottom; lane 2 = 3/4; lane 3 = 5/6.
  - 7 top-right (push-down).
  - Input map: `button4→gearR`, `button5..11→gear1..gear7`. Both are recorded in `round2_srp_lite2_hgp_rims.md` and `GAME/settings/inputmaps/001e346e.json`.
- Slot convention, shared with `round3_real_shift_patterns.md`:
  - `hgpSlot` −1 = R slot; 1..6 = H gates (odd = top, even = bottom); 7 = top-right.
  - `gearIndex` −1 = reverse, 0 = neutral.
  - An entry is omitted when the real pattern already matches the HGP default.
- Pattern geometry sources:
  - [GW patterns](https://gearboxwiki.tmgps.org/patterns.html) for column, dogleg and 4-speed.
  - [PGT](https://www.pgttruckparts.com/eaton-fuller-shift-patterns/) and [PGT 21789](https://www.pgttruckparts.com/eaton-fuller-5-speed-transmission-21789/) for the trucks.
  - The per-car reverse positions are in Q3.

```lua
-- hgpSlot: -1 = HGP R slot (far-left, push-down); 1..6 = H gates (odd top, even bottom;
-- lanes 1-2 / 3-4 / 5-6); 7 = far-right push-down.  gearIndex: -1 = R, 0 = neutral, n = gear n.
-- Cars/gear-counts not listed keep the HGP default (R top-left).
local RB5  = {[-1]=0, [6]=-1, [7]=0}                                  -- 5-spd, R bottom-right beside 5th
local RB4  = {[-1]=0, [5]=0, [6]=-1, [7]=0}                           -- 4-spd, R bottom-right in own lane
local RTR6 = {[-1]=0, [7]=-1}                                         -- 6-spd, R top-right past 5th (TR-6060)
local DOG5 = {[-1]=0, [1]=-1, [2]=1, [3]=2, [4]=3, [5]=4, [6]=5, [7]=0} -- dogleg / Eaton 5 / Fuller 10 lever
local COL3 = {[-1]=0, [1]=-1, [2]=1, [3]=2, [4]=3, [5]=0, [6]=0, [7]=0} -- column or floor 3-spd, R over 1st

slotMaps = {  -- keyed by vehicle directory (zip) name, then forward gear count
  covet     = {[4]=RB4, [5]=RB5},   -- 4: inferred (low); 5: L3 corroborated
  sunburst2 = {[5]=RB5},
  bx        = {[5]=RB5},
  pessima   = {[5]=RB5},            -- 5M and HX
  midsize   = {[5]=RB5},
  hopper    = {[5]=RB5},            -- race 6M stays default
  miramar   = {[4]=RB4},            -- low confidence (Datsun-era analogy)
  legran    = {[5]=RB5},
  wendover  = {[5]=RB5},            -- real car had no manual; uses LeGran's Getrag 282
  lansdale  = {[5]=RB5},            -- low: real box unknown, mirrors the in-game gate
  pickup    = {[5]=RB5},            -- gas M5OD-R2 corroborated; diesel ZF unknown
  roamer    = {[5]=RB5},
  van       = {[5]=RB5},
  fullsize  = {[5]=RB5},            -- Crown Vic never had a manual; shares the M5OD set
  bastion   = {[6]=RTR6},           -- also applies to the race 6M (same gear count)
  bolide    = {[5]=DOG5},           -- also hits the Gambler V6 swap (real Getrag 282 = RB5)
  autobello = {[5]=DOG5},           -- 4M VW and 6M SBR keep default
  midtruck  = {[5]=DOG5},           -- low: Pinzgauer gate unsourced, mirrors in-game dogleg
  md_series = {[5]=DOG5},           -- 5M and 10M (5 lever gears x splitter)
  us_semi   = {[5]=DOG5},           -- Fuller 10 lever pattern; range/splitter stays on its own input
  moonhawk  = {[3]=COL3},
  bluebuck  = {[3]=COL3},
  burnside  = {[3]=COL3},
  nine      = {[3]=COL3},           -- floor 3-spd, low: gate unsourced
  -- default (omitted): etk800, etkc, etki, sbr, vivace, barstow, percheron, and the 4/6/7-speeds above
  -- unknown, optional mirror of in-game gate: pigeon = {[3]={[-1]=0,[4]=-1}}, wigeon = {[3]=COL3}
}
```

### Inferences
- The R-over-1st dogleg maps naturally to the HGP: R goes on lane-1 top and 1st on lane-1 bottom. The physical R slot is set to neutral, so a push-down left does nothing. That matches the feel of a real dogleg, which has no extra reverse lane.
- R top-right (Bastion) lands on the HGP's push-down slot 7. The real TR-6060 needs only spring force plus an electronic inhibit, so the push-down is extra resistance the real car does not have.
- R bottom-left (VW, Toploader, the in-game SBR gate) cannot be represented on the HGP. The default top-left R slot is the nearest, on the same side.
- Bolide is the one key collision: its stock 5-speed transaxle and the Gambler LeGran-V6 5-speed share gear count 5. Keying by gearbox part name (`bolide_v6_transmission_5M` → RB5) would fix it. Gear-count keying cannot.

### Gaps
- The Renault/PSA (Vivace) and ZF 16S (Percheron) reverse positions are unknown, so they keep the default. That default may be wrong.
- Pigeon and wigeon have no real 3- or 5-speed counterpart, so any map is a guess.
- These maps were not tested in-game, since the game was not launched in this session.

## Summary table

| vanilla car | gearbox part(s) | inspiration (label) | real gearbox | ratio mismatch summary | reverse position (real) | slotMap | confidence |
|---|---|---|---|---|---|---|---|
| covet (Covet) | transmission_4M | Civic EF (community) | Honda L3 4-spd 3.25/1.65/1.033/0.823 | +15/+24/+28/+10%: unrealistic | bottom-right, own lane (inferred) | `[4]=RB4` | low |
| covet | transmission_5M | Civic EF | L3 DX/LX 5-spd | ±5%, R +12%: plausible | bottom-right beside 5th (GW) | `[5]=RB5` | high |
| covet | transmission_5M_ee | CRX HF | L3 HF 3.25…0.694, final 2.95 | overall +61% 1st / +58% top: inverted | bottom-right | `[5]=RB5` | high (pattern) |
| covet | transmission_5M_sport | JDM Si ZC | L3 ZC 3.25/1.944/1.346/1.033/0.878 | within 6%: plausible | bottom-right | `[5]=RB5` | high |
| covet | transaxle_R_5M (MR Turbo) | Group B / R5 Turbo (community) | not researched | — | unknown | `[5]=RB5` (car-wide) | low |
| sunburst2 (Sunburst) | transaxle_5M | Impreza GD/GG (community) | TY754VG7AA WRX / Forester XT | 3rd −5%, R +6%; = Forester XT | bottom-right (GW) | `[5]=RB5` | high |
| bx (BX-Series) | transmission_5M | S13 240SX (community) | Nissan FS5W71C | exact | bottom-right (GW) | `[5]=RB5` | high |
| miramar (Miramar) | transmission_4M | Toyota Corona RT40 (community) | not found | n/a | bottom-right? (F4W71B analogy) | `[4]=RB4` | low |
| pessima (Pessima '88) | transmission_5M / 5M_HX | generic JDM; 1990 Accord (inference) | Accord DX/LX 5-spd (OEM) | 5M exact except 5th +4%; HX final +45% short | bottom-right (Honda, inferred) | `[5]=RB5` | medium |
| midsize (Pessima '96) | transmission_5M / 5M_V6 | Mazda 626 GF (community) | Mazda G25M-R | ratios not found | bottom-right (GW) | `[5]=RB5` | medium |
| hopper (Hopper) | transmission_5M | Wrangler YJ/TJ (community) | NV3550 (AX-15 alt) | exact | bottom-right (GW, AX-15 OEM) | `[5]=RB5` | high |
| pigeon / wigeon | transmission_3M / 5M | Reliant Robin / Bond Bug (community) | 4-spd, ratios not found | no counterpart | unknown | omit | low |
| sbr (SBR4) + autobello SBR swap | sbr_transaxle_6M | Porsche 911 chassis (community) | Porsche 997 G97 | 5th −5%, 6th −11% | top-left (987/997, inferred) | omit | medium |
| autobello (Piccolina) | transaxle_4M | VW Beetle / Fiat 600 (community) | VW Type 1 | 3rd +5%, 4th −3%; finals exact | bottom-left, push-down (GW) | omit | high |
| autobello | transaxle_5M | Porsche 901/914-style (inference) | not found | n/a | dogleg (901, GW) | `[5]=DOG5` | low-medium |
| midtruck (Stambecco) | petrol_5M / diesel_5M | Pinzgauer (community) | ZF 710 / ZF S5-18/3 | petrol exact; diesel 5th −6% | unknown (in-game dogleg) | `[5]=DOG5` | low |
| bolide (Bolide) | transaxle_5M | Ferrari 308/512BB (official) | Ferrari 308 GTB 5-spd | uniformly −3–4%; overall top −11% | dogleg (Wikipedia; GW 5DS-25) | `[5]=DOG5` | medium |
| bolide | v6_transmission_5M | LeGran V6 swap | Getrag 282 | exact | bottom-right | collides with DOG5 | medium |
| etk800 / etkc | etk_transmission_6M / diesel / sport | BMW F30 / E63 (community) | F30 328i/320d/335i (OEM) | exact; sport 1st 4.41 vs 4.110 (typo) | top-left (GW, OEM manual) | omit | high |
| etki (I-Series) | transmission_5M | BMW E30/E34 (community) | Getrag 260/5, 260 | ≤9%; R from E34 | top-left (GW) | omit | high |
| vivace (Vivace) | 6M / sport / i3 / diesel | Mégane RS / 308 (community) | Renault PK4 (no ratios) | sport 1st +26% too tall | unknown | omit | low |
| percheron (Percheron) | transmission_12M | Renault Magnum (community) | ZF 16S / Renault B18 | structurally different | unknown | omit | low |
| barstow (Barstow) | transmission_4M / 5M | '67–69 Torino (community) | Ford Toploader RUG | −4/−5/−2%; 5M has no factory twin | bottom-left (GW) | omit | medium-high |
| moonhawk (Moonhawk) | transmission_3M | '77 Chevelle (official) | Saginaw 3-spd column | exact | column, R up-near | `[3]=COL3` | medium |
| moonhawk | transmission_4M | '77 Chevelle | Muncie M20 / Super T-10 | +6/−2/−9%: no donor | top-left (GW, Hurst knob) | omit | medium-high |
| bluebuck (Bluebuck) | transmission_3M | '63 Impala (community) | Chevy 3-spd column (ratios n/f) | unverified | column | `[3]=COL3` | medium |
| bluebuck | transmission_4M / 4M_sport | '63 Impala | Muncie M20 / M21 '63–65 | exact | top-left (GW) | omit | medium-high |
| burnside (Special) | transmission_3M / flathead_3M | DeSoto Firedome (official) | column 3-spd (ratios n/f) | 2nd −13% vs Ford: unrealistic | column (Wikipedia) | `[3]=COL3` | medium |
| burnside | transmission_4M | — | anachronistic | n/a | n/a | omit | low |
| nine (Nine) | flathead_3M / 3M_truck / ohv_3M | 1932 Ford (community) | Ford 3-spd 2.82/1.604; 3.114 set | truck exact; close +4/+5% | floor, R over 1st (unsourced) | `[3]=COL3` | low |
| bastion (Bastion) | transmission_6M | Charger/Challenger (community) | Tremec TR-6060 (OEM) | exact; configs' 3.07/2.81 final 21–28% tall | top-right, solenoid inhibit (GW, OEM) | `[6]=RTR6` | high |
| legran / wendover | transmission_5M | GM A-body / E-body (community) | Getrag 282 MG2 | exact | bottom-right (GW) | `[5]=RB5` | high / medium |
| legran / wendover / lansdale | transmission_4M | GM A-body | Fiero M17 ref. | 1.00 top: unrealistic | unknown | omit | low |
| lansdale (Lansdale) | transmission_5M / 5M_diesel | Chrysler NS/RS (community) | not found | n/a | unknown | `[5]=RB5` | low |
| pickup / roamer / van / fullsize | pickup/van/fullsize_transmission_5M | F-Series / Explorer / Econoline / Crown Vic (community) | Mazda M5OD-R2 | exact | bottom-right (GW) | `[5]=RB5` | high (pickup), medium (others) |
| pickup / van | transmission_5M_diesel | Ford diesel trucks | ZF S5-47 close | exact | unknown | `[5]=RB5` (shared key) | low |
| md_series (MD-Series) | transmission_5M / 10M | Kodiak / F-650 (community) | Eaton T-905D / no 10M match | 5M exact | top-left over 1st (Eaton label) | `[5]=DOG5` | medium |
| us_semi (T-Series) | transmission_10M | FLC-120 / 9370 (community) | Fuller RTO-11610 | low half +8–12%; splitter vs range | top-left, R over 1/6 (Eaton label) | `[5]=DOG5` | high (pattern) |
