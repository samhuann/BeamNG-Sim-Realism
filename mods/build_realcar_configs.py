"""Build the realcar_configs mod folder and zip from vanilla blocks (game zips are only read).

Run:  python3 build_realcar_configs.py   (then: python3 test_realcar_configs.py)
"""
import json, os, re, shutil, subprocess, zipfile
from functools import lru_cache
from test_realcar_configs import GAME, loads  # relaxed jbeam parser + game path, shared with the test

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "realcar_configs")
AUTH = "BeamNG (base part), realcar_configs"
RPM_TO_AV, TORQUE_TO_HP, LBFT = 0.104719755, 0.0001404345295653085, 1.3558179483  # combustionEngine.lua

# key: (vehicle folder, base pc, config name, display name, description,
#       gearbox src, gearbox new, gearbox label, ratios,
#       steering slot, steering src, steering new, turns,
#       finaldrive slot, race finaldrive part, finaldrive var, final,
#       extra edits)
CARS = [
    dict(car="s650", veh="bastion", base="sport_M", cfg="realcar_s650_gt",
         title="RealCar: 2024+ Mustang GT 6MT (S650)",
         desc="Stand-in for the 2024-2026 Ford Mustang GT (S650) with the Getrag MT-82-D4 6-speed: OEM ratios 3.23/2.10/1.42/1.00/0.81/0.62, R 3.32, 3.55 final drive, 7,500 rpm rev limit, ~2.8 turns lock-to-lock (1008 deg, estimate). Engine: an APPROXIMATE Gen-4 Coyote 5.0 torque curve hitting Ford's 480 hp @ 7,150 rpm and 415 lb-ft @ 4,900 rpm (the shape between those points is estimated, not a published curve) on the vanilla Bastion 5.7 V8's inertia, friction, thermals and sound. Chassis and tires are the vanilla Bastion 5.7 Sport.",
         gb_src="bastion_transmission_6M", gb_new="realcar_s650_transmission_6M",
         gb_label="RealCar 6-Speed Manual (S650 GT, MT-82-D4 ratios)",
         ratios=[-3.32, 0, 3.23, 2.10, 1.42, 1.00, 0.81, 0.62],
         st_slot="bastion_steering", st_src="bastion_steering", st_new="realcar_s650_steering", turns=2.8,
         fd_slot="bastion_finaldrive_R", fd_part="bastion_finaldrive_R_race", fd_var="$finaldrive_R", final=3.55,
         ecu=dict(slot="bastion_v8_ecu", src="bastion_v8_ecu_sport", new="realcar_s650_v8_ecu",
                  label="RealCar ECU (S650 GT, 7,500 rpm limiter)", limiter=7500, add_maxrpm=1100),
         engine=dict(slot="bastion_engine", src="bastion_engine_v8", new="realcar_s650_engine_coyote",
                     label="RealCar 5.0L V8 (S650 GT Gen-4 Coyote, approximate torque curve)",
                     muffler="bastion_muffler_sport")),
    dict(car="fl5", veh="vivace", base="vivace_S_310_M", cfg="realcar_fl5_type_r",
         title="RealCar: 2023+ Civic Type R 6MT (FL5)",
         desc="Stand-in for the 2023+ Honda Civic Type R (FL5): OEM ratios 3.625/2.115/1.529/1.125/0.911/0.734, R 3.757, 3.842 final drive, 2.1 turns lock-to-lock (756 deg). Engine, chassis and tires are the vanilla Vivace S 310 (its 7,000 rpm limit already matches the FL5 redline).",
         gb_src="vivace_transmission_6M_sport", gb_new="realcar_fl5_transmission_6M",
         gb_label="RealCar 6-Speed Manual (FL5 Type R ratios)",
         ratios=[-3.757, 0, 3.625, 2.115, 1.529, 1.125, 0.911, 0.734],
         st_slot="vivace_steering_wide", st_src="vivace_steering_wide_sport", st_new="realcar_fl5_steering_wide", turns=2.10,
         fd_slot="vivace_finaldrive_F", fd_part="vivace_finaldrive_F_race", fd_var="$finaldrive_F", final=3.842),
    dict(car="fe1", veh="vivace", base="ardente_230_M", cfg="realcar_fe1_civic_si",
         title="RealCar: 2022+ Civic Si 6MT (FE1)",
         desc="Stand-in for the 2022-2025 Honda Civic Si sedan (FE1): OEM ratios 3.643/2.080/1.361/1.024/0.830/0.686, R 3.673, 4.350 final drive, 2.17 turns lock-to-lock (781 deg). Engine, chassis and tires are the vanilla Vivace Ardente (sedan) 230; its limiter is 6,500 rpm vs the Si's 6,600.",
         gb_src="vivace_transmission_6M_sport", gb_new="realcar_fe1_transmission_6M",
         gb_label="RealCar 6-Speed Manual (FE1 Civic Si ratios)",
         ratios=[-3.673, 0, 3.643, 2.080, 1.361, 1.024, 0.830, 0.686],
         st_slot="vivace_steering_wide", st_src="vivace_steering_wide_sport", st_new="realcar_fe1_steering_wide", turns=2.17,
         fd_slot="vivace_finaldrive_F", fd_part="vivace_finaldrive_F_race", fd_var="$finaldrive_F", final=4.350),
    dict(car="focusst", veh="vivace", base="vivace_S_270_M", cfg="realcar_focus_st",
         title="RealCar: 2013-18 Focus ST 6MT (Mk3)",
         desc="Stand-in for the 2013-2018 Ford Focus ST (Mk3). The real box has two final drives (4.063 for 1st-4th, 2.955 for 5th/6th/R); here everything runs on 4.063 and 5th, 6th and reverse are rescaled by 2.955/4.063 so every overall ratio matches: 3.231/1.952/1.321/1.029/0.821/0.686, R 3.346. ~1.8 turns lock-to-lock (648 deg). Engine, chassis and tires are the vanilla Vivace S 270.",
         gb_src="vivace_transmission_6M_sport", gb_new="realcar_focusst_transmission_6M",
         gb_label="RealCar 6-Speed Manual (Focus ST Mk3, single-final equivalent)",
         ratios=[-3.346, 0, 3.231, 1.952, 1.321, 1.029, 0.821, 0.686],
         st_slot="vivace_steering_wide", st_src="vivace_steering_wide_sport", st_new="realcar_focusst_steering_wide", turns=1.8,
         fd_slot="vivace_finaldrive_F", fd_part="vivace_finaldrive_F_race", fd_var="$finaldrive_F", final=4.063),
    dict(car="fiestast", veh="covet", base="15gtz_turbo_M", cfg="realcar_fiesta_st",
         title="RealCar: 2014-19 Fiesta ST 6MT (Mk7)",
         desc="Stand-in for the 2014-2019 Ford Fiesta ST (Mk7, B6 6-speed): OEM ratios 3.727/2.098/1.357/1.030/0.821/0.690, R 3.818, 3.82 final drive, 2.32 turns lock-to-lock (835 deg). The vanilla Covet only has a 5-speed street box, so this part adds a 6th gear. Engine, chassis and tires are the vanilla Covet 1.5 GTz Turbo.",
         gb_src="covet_transmission_5M_sport", gb_new="realcar_fiestast_transmission_6M",
         gb_label="RealCar 6-Speed Manual (Fiesta ST Mk7 ratios)",
         ratios=[-3.818, 0, 3.727, 2.098, 1.357, 1.030, 0.821, 0.690],
         st_slot="covet_steering", st_src="covet_steering_sport", st_new="realcar_fiestast_steering", turns=2.32,
         fd_slot="covet_finaldrive_F", fd_part="covet_finaldrive_F_race", fd_var="$finaldrive_F", final=3.82),
    dict(car="986s", veh="sbr", base="base_RWD_M", cfg="realcar_986_boxster_s",
         title="RealCar: 2000-04 Boxster S 6MT (986)",
         desc="Stand-in for the 2000-2004 Porsche Boxster S (986, G86/20 6-speed): ratios 3.818/2.20/1.516/1.216/1.024/0.841, 3.444 final drive, ~2.98 turns lock-to-lock (1073 deg, 996 rack data). Reverse ratio was not found, so the vanilla SBR reverse is kept. Note the SBR is rear-engined, the 986 is mid-engined. Engine, chassis and tires are the vanilla SBR4 base RWD.",
         gb_src="sbr_transaxle_6M", gb_new="realcar_986s_transaxle_6M",
         gb_label="RealCar 6-Speed Manual Transaxle (986 Boxster S G86/20 ratios)",
         ratios=[-3.21, 0, 3.818, 2.20, 1.516, 1.216, 1.024, 0.841],
         st_slot="sbr_steering", st_src="sbr_steering", st_new="realcar_986s_steering", turns=2.98,
         fd_slot="sbr_finaldrive_R", fd_part="sbr_finaldrive_R_race", fd_var="$finaldrive_R", final=3.444),
    dict(car="s2000", veh="bx", base="200bx_type_ls_M", cfg="realcar_s2000_ap1",
         title="RealCar: 2000-03 S2000 6MT (AP1)",
         desc="Stand-in for the 2000-2003 Honda S2000 (AP1): ratios 3.133/2.045/1.481/1.161/0.970/0.810 with the gearbox's internal 1.160 reduction folded into the final drive (4.10 x 1.160 = 4.756), 2.4 turns lock-to-lock (864 deg). Reverse ratio was not found, so the vanilla BX reverse is kept. Engine is the vanilla 200BX Type-LS 2.0 (7,000 rpm, not the F20C's 9,000).",
         gb_src="bx_transmission_5M", gb_new="realcar_s2000_transmission_6M",
         gb_label="RealCar 6-Speed Manual (S2000 AP1 ratios)",
         ratios=[-3.35, 0, 3.133, 2.045, 1.481, 1.161, 0.970, 0.810],
         st_slot="bx_steering", st_src="bx_steering", st_new="realcar_s2000_steering", turns=2.4,
         fd_slot="bx_finaldrive_R", fd_part="bx_finaldrive_R_race", fd_var="$finaldrive_R", final=4.756),
    dict(car="nd2", veh="bx", base="200bx_type_ls_M", cfg="realcar_mx5_nd2",
         title="RealCar: 2019+ MX-5 6MT (ND2)",
         desc="Stand-in for the 2019+ Mazda MX-5 Miata (ND2, 2.0): OEM ratios 5.087/2.991/2.035/1.594/1.286/1.000, R 4.696, 2.866 final drive, 2.7 turns lock-to-lock (972 deg). Engine, chassis and tires are the vanilla 200BX Type-LS (7,000 rpm vs the ND2's 7,500).",
         gb_src="bx_transmission_5M", gb_new="realcar_nd2_transmission_6M",
         gb_label="RealCar 6-Speed Manual (MX-5 ND2 ratios)",
         ratios=[-4.696, 0, 5.087, 2.991, 2.035, 1.594, 1.286, 1.000],
         st_slot="bx_steering", st_src="bx_steering", st_new="realcar_nd2_steering", turns=2.7,
         fd_slot="bx_finaldrive_R", fd_part="bx_finaldrive_R_race", fd_var="$finaldrive_R", final=2.866),
    dict(car="gr86", veh="bx", base="240bx_coupe_lx_M", cfg="realcar_gr86",
         title="RealCar: 2022+ GR86 6MT (ZN8)",
         desc="Stand-in for the 2022+ Toyota GR86 (ZN8): OEM ratios 3.626/2.189/1.541/1.213/1.000/0.767, R 3.438, 4.100 final drive (UK/AU sheets; US not confirmed), 2.5 turns lock-to-lock (900 deg). Engine, chassis and tires are the vanilla 240BX coupe 2.4.",
         gb_src="bx_transmission_5M", gb_new="realcar_gr86_transmission_6M",
         gb_label="RealCar 6-Speed Manual (GR86 ZN8 ratios)",
         ratios=[-3.438, 0, 3.626, 2.189, 1.541, 1.213, 1.000, 0.767],
         st_slot="bx_steering", st_src="bx_steering", st_new="realcar_gr86_steering", turns=2.5,
         fd_slot="bx_finaldrive_R", fd_part="bx_finaldrive_R_race", fd_var="$finaldrive_R", final=4.100),
]

# Bastion = Challenger: its 6M is already the exact Tremec TR-6060 (2.97/2.10/1.46/1.00/0.74/0.50, R 2.90), but the
# factory configs use automatic-style axles. The real manual R/T and SRT 392 run a 3.90 (2015 Challenger OEM spec).
CHALLENGERS = [
    dict(cfg="realcar_challenger_rt", base="sport_M",
         title="RealCar: 2015-23 Challenger R/T 5.7 6MT",
         desc="Stand-in for the 2015-2023 Dodge Challenger R/T 5.7 with the Tremec TR-6060 6-speed. The vanilla Bastion 6-speed already has the exact TR-6060 ratios (2.97/2.10/1.46/1.00/0.74/0.50, R 2.90); this config only swaps the factory 3.07 final drive for the real manual car's 3.90. Everything else is the vanilla Bastion 5.7 Sport (374 PS vs the R/T's 375 hp)."),
    dict(cfg="realcar_challenger_392", base="sport_gt_M",
         title="RealCar: 2015-23 Challenger SRT 392 6MT",
         desc="Stand-in for the 2015-2023 Dodge Challenger SRT 392 with the Tremec TR-6060 6-speed. The vanilla Bastion 6-speed already has the exact TR-6060 ratios (2.97/2.10/1.46/1.00/0.74/0.50, R 2.90); this config only swaps the factory 3.07 final drive for the real manual car's 3.90. Everything else is the vanilla Bastion GT (488 PS vs the 392's 485 hp)."),
]

# Corrected copies of clearly-wrong stock parts, offered as alternatives in the parts selector (no configs).
# Source: research_notes/BeamNG clutch feel and realism/round3_stock_cars_real_ratios_patterns.md, Q3/Q4.
# (mod folder, vanilla part, new gearRatios [R, N, 1st..] or new final-drive ratio, what changed)
FIXES = [
    ("covet", "covet_transmission_5M_ee", [-3.153, 0, 3.250, 1.650, 1.033, 0.823, 0.694],
     "gearRatios = Honda CRX HF (L3) 3.250/1.650/1.033/0.823/0.694, R 3.153; pair with the 2.95 final below"),
    ("covet", "covet_finaldrive_F_406", 2.95,
     "gearRatio = CRX HF 2.95 final (vanilla's lowest front final is 3.89)"),
    ("covet", "covet_transmission_4M", [-3.153, 0, 3.250, 1.650, 1.033, 0.823],
     "gearRatios = Civic EF 4-speed (L3) 3.250/1.650/1.033/0.823, R 3.153; the stock 3.89 final already matches 3.888"),
    ("pessima", "pessima_finaldrive_F_427", 2.95,
     "gearRatio = 2.95, an HF-style final for the High Efficiency 5-speed (its default 4.27 makes it shorter than the standard box)"),
    ("common", "etk_transmission_6M_sport", [-3.727, 0, 4.110, 2.315, 1.542, 1.179, 1.000, 0.846],
     "gearRatios 1st 4.41 -> 4.110 (BMW F30 335i; every other gear was already exact)"),
]

# Gen-4 Coyote 5.0 (2024+ Mustang GT), Ford rating: 480 hp @ 7,150 rpm, 415 lb-ft @ 4,900 rpm (net, crank).
# APPROXIMATION: no published crank curve was found. Shape anchors: a stock 2024 GT chassis dyno (Middleton
# Motorsports via mustangspecs.com: 408.75 whp @ 7,250, 359.6 lb-ft @ 5,020), a stock Gen-1 Coyote engine dyno
# (325 lb-ft @ 2,700 = 80 % of peak, onallcylinders.com) and Gen 4 trading low-end torque for top end vs Gen 3.
# Net torque as a fraction of peak below 4,900 (calibration knob); above it a cubic pinned so power peaks at 7,150.
COYOTE_LOW = {0: 0, 500: 0.40, 1000: 0.60, 1500: 0.69, 2000: 0.75, 2500: 0.785, 3000: 0.815, 3500: 0.855,
              4000: 0.93, 4500: 0.99}


def coyote_table(friction, dyn_friction, exhaust):
    """Gross jbeam torque table: target net curve + the engine's friction - the config's muffler torque mod."""
    tpk, n0, d = 415 * LBFT, 7150, 7150 - 4900
    r = 480 / TORQUE_TO_HP / n0 / tpk          # net torque at 7,150 as a fraction of peak
    y = d * r / n0 - 2 * (1 - r)               # from T(n0) = r and d(T*n)/dn = 0 at n0
    x = 1 - r - y
    xs, ys = [p[0] for p in exhaust], [p[1] for p in exhaust]
    rows = [[0, 0]]
    for n in range(500, 8001, 500):
        s = (n - 4900) / d
        f = COYOTE_LOW[n] if n < 4900 else 1 - x * s * s - y * s ** 3
        exh = next((ys[i] + (ys[i + 1] - ys[i]) * (n - xs[i]) / (xs[i + 1] - xs[i])
                    for i in range(len(xs) - 1) if xs[i] <= n <= xs[i + 1]), ys[-1])
        rows.append([n, round(f * tpk + friction + dyn_friction * n * RPM_TO_AV - exh)])
    return rows + [[8500, 0]]


def fmt(x):
    s = repr(float(x)) if not isinstance(x, int) else str(x)
    return s[:-2] if s.endswith(".0") and x != 0 else s


def sub1(pattern, repl, text, count_expected=1):
    new, n = re.subn(pattern, repl, text)
    assert n == count_expected, (pattern, n)
    return new


def rename(block, old, new, label):
    block = sub1(r'^"' + re.escape(old) + r'"', '"' + new + '"', block)
    block = sub1(r'"authors"\s*:\s*"BeamNG"', '"authors":"' + AUTH + '"', block)
    block = sub1(r'("information"\s*:\s*\{[^}]*?"name"\s*:\s*)"[^"]*"', r'\g<1>"' + label + '"', block)
    return block


def raw_block(text, pname):
    """Exact source text of top-level part `pname` ("name": {...}), skipping strings and comments."""
    m = re.search(r'^\s*"' + re.escape(pname) + r'"\s*:\s*\{', text, re.M)
    if not m:
        return None
    depth, j = 0, text.index("{", m.start())
    while True:
        c = text[j]
        if c == '"':
            j += 1
            while text[j] != '"':
                j += 2 if text[j] == "\\" else 1
        elif text.startswith("//", j):
            j = text.index("\n", j)
        elif text.startswith("/*", j):
            j = text.index("*/", j) + 1
        elif c in "{}":
            depth += 1 if c == "{" else -1
            if depth == 0:
                return text[m.start():j + 1].lstrip("\n")
        j += 1


@lru_cache(None)
def jbeam_texts(zname):
    with zipfile.ZipFile(os.path.join(GAME, zname + ".zip")) as z:
        return [z.read(n).decode("utf-8", "replace") for n in z.namelist() if n.endswith(".jbeam")]


def block_of(veh, part):
    for zn in dict.fromkeys((veh, "common")):
        for t in jbeam_texts(zn):
            b = raw_block(t, part)
            if b:
                return b
    raise KeyError(part)


def parsed(block):
    return next(iter(loads("{" + block + "}").values()))


def write_jbeam(folder, fname, out_blocks):
    jb = ["{"]
    for src, changed, b in out_blocks:
        jb.append(f'// Copy of vanilla "{src}"; changed: {changed}.')
        jb.append(b + ",")
    jb.append("}")
    os.makedirs(os.path.join(OUT, "vehicles", folder), exist_ok=True)
    with open(os.path.join(OUT, "vehicles", folder, fname), "w", newline="\n") as f:
        f.write("\n".join(jb) + "\n")


def write_config(veh, base, cfg, swaps, fd, title, desc):
    """New .pc = vanilla `base` with parts swapped ({slot: (expected vanilla part, new part)}) + final-drive var."""
    z = zipfile.ZipFile(os.path.join(GAME, veh + ".zip"))
    pc = loads(z.read(f"vehicles/{veh}/{base}.pc").decode())
    new = {"format": 2, "model": veh}
    new.update({k: v for k, v in pc.items() if k not in ("format", "model")})
    parts = new["parts"]
    fd_slot, fd_part, fd_var, final = fd
    for slot, (old, part) in swaps.items():
        assert parts.get(slot) == old, (cfg, slot, parts.get(slot))
        parts[slot] = part
    parts[fd_slot] = fd_part
    new.setdefault("vars", {})[fd_var] = final
    for k in ("paints", "licenseName"):
        new.pop(k, None)
    with open(os.path.join(OUT, "vehicles", veh, cfg + ".pc"), "w", newline="\n") as f:
        f.write(json.dumps(new, indent=2, separators=(",", ":")) + "\n")

    base_info = loads(z.read(f"vehicles/{veh}/info_{base}.json").decode())
    info = {"Configuration": title, "Description": desc, "Config Type": "Custom"}
    for k in ("Body Style", "Drivetrain", "Transmission", "Propulsion", "Fuel Type", "Induction Type",
              "vehicleSelectorSubCluster", "vehicleSelectorSubGroup", "defaultPaintName1"):
        if k in base_info:
            info[k] = base_info[k]
    info["Population"] = 0
    with open(os.path.join(OUT, "vehicles", veh, f"info_{cfg}.json"), "w", newline="\n") as f:
        f.write(json.dumps(info, indent=2) + "\n")
    return pc["parts"]


def build(c):
    veh = c["veh"]
    lock = round(c["turns"] * 180, 3)
    out_blocks, swaps = [], {}

    gb = block_of(veh, c["gb_src"])
    gb_slot = parsed(gb)["slotType"]
    gb = rename(gb, c["gb_src"], c["gb_new"], c["gb_label"])
    gb = sub1(r'"gearRatios"\s*:\s*\[[^\]]*\]', '"gearRatios":[' + ", ".join(fmt(r) for r in c["ratios"]) + "]", gb)
    out_blocks.append((c["gb_src"], "information.name, gearRatios" +
                       (" (6th gear added)" if c["gb_src"].endswith("5M") or "5M_" in c["gb_src"] else ""), gb))
    swaps[gb_slot] = (c["gb_src"], c["gb_new"])

    st = block_of(veh, c["st_src"])
    st = rename(st, c["st_src"], c["st_new"],
                f"RealCar Steering ({fmt(c['turns'])} turns lock-to-lock, {fmt(round(lock * 2, 1))} deg)")
    st = sub1(r'("steeringWheelLock"\s*:\s*)[0-9.]+', r'\g<1>' + fmt(lock), st, 2)
    out_blocks.append((c["st_src"], "information.name, steeringWheelLock on both steering hydros (factor unchanged)", st))
    swaps[c["st_slot"]] = (c["st_src"], c["st_new"])

    if "ecu" in c:
        e = c["ecu"]
        ecu = rename(block_of(veh, e["src"]), e["src"], e["new"], e["label"])
        ecu = sub1(r'("revLimiterRPM"\s*:\s*)\d+,', r'\g<1>' + str(e["limiter"]) + ',\n        //raise the engine\'s physical max rpm (6400) to the new limiter\n        "$+maxRPM":' + str(e["add_maxrpm"]) + ',', ecu)
        out_blocks.append((e["src"], "information.name, revLimiterRPM, adds $+maxRPM", ecu))
        swaps[e["slot"]] = (e["src"], e["new"])

    if "engine" in c:
        e = c["engine"]
        eng = block_of(veh, e["src"])
        me = parsed(eng)["mainEngine"]
        exhaust = parsed(block_of(veh, e["muffler"]))["mainEngine"]["torqueModExhaust"][1:]
        rows = coyote_table(me["friction"], me["dynamicFriction"], exhaust)
        table = "".join(f"\n            [{n}, {t}]," for n, t in rows)
        eng = rename(eng, e["src"], e["new"], e["label"])
        eng = sub1(r'(?s)"torque"\s*:\s*\[\s*\["rpm",\s*"torque"\],.*?\],\s*\],',
                   '"torque":[\n            ["rpm", "torque"],' + table + "\n        ],", eng)
        out_blocks.append((e["src"], "information.name, mainEngine.torque = APPROXIMATE Gen-4 Coyote 5.0 curve "
                           "(net 480 hp @ 7,150 / 415 lb-ft @ 4,900 with the sport muffler; shape estimated, "
                           "see build_realcar_configs.py)", eng))
        swaps[e["slot"]] = (e["src"], e["new"])

    write_jbeam(veh, f"realcar_{c['car']}_parts.jbeam", out_blocks)
    base_parts = write_config(veh, c["base"], c["cfg"], swaps,
                              (c["fd_slot"], c["fd_part"], c["fd_var"], c["final"]), c["title"], c["desc"])
    if "engine" in c:
        assert base_parts.get("bastion_muffler") == c["engine"]["muffler"], "torque table assumes this muffler"
    print("built", c["cfg"], "lock", lock)


def build_fixes():
    by_folder = {}
    for folder, src, new_ratio, why in FIXES:
        b = block_of(folder, src)
        label = parsed(b)["information"]["name"]
        if isinstance(new_ratio, list):
            name = "realcar_" + src
            b = sub1(r'"gearRatios"\s*:\s*\[[^\]]*\]', '"gearRatios":[' + ", ".join(fmt(r) for r in new_ratio) + "]", b)
        else:
            name = "realcar_" + re.sub(r"_\d+$", f"_{round(new_ratio * 100)}", src)
            label = sub1(r"^[\d.]+:1", f"{new_ratio:.2f}:1", label)
            b = sub1(r'("gearRatio"\s*:\s*)[0-9.]+', r"\g<1>" + fmt(new_ratio), b)
        b = rename(b, src, name, label + " (real ratios)")
        by_folder.setdefault(folder, []).append((src, "information.name, " + why, b))
    for folder, blocks in by_folder.items():
        write_jbeam(folder, "realcar_stock_fixes.jbeam", blocks)
        print("built stock fixes for", folder, [b[0] for b in blocks])


if __name__ == "__main__":
    shutil.rmtree(os.path.join(OUT, "vehicles"), ignore_errors=True)
    for c in CARS:
        build(c)
    for c in CHALLENGERS:
        write_config("bastion", c["base"], c["cfg"], {},
                     ("bastion_finaldrive_R", "bastion_finaldrive_R_race", "$finaldrive_R", 3.90), c["title"], c["desc"])
        print("built", c["cfg"])
    build_fixes()
    if os.path.exists(OUT + ".zip"):
        os.remove(OUT + ".zip")
    subprocess.run(["zip", "-r", "-X", "-q", "../realcar_configs.zip", "vehicles", "-x", "*.DS_Store"], cwd=OUT, check=True)
    print("zipped", OUT + ".zip")
