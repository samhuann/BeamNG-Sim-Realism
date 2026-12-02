#!/usr/bin/env python3
"""Offline checks for the realcar_configs mod (no game launch; vanilla zips are only read).

Run:  python3 test_realcar_configs.py      (or: pytest test_realcar_configs.py)
"""
import copy
import json
import math
import re
import zipfile
from functools import lru_cache
import os
from pathlib import Path

HERE = Path(__file__).resolve().parent
MOD = HERE / "realcar_configs"
MOD_ZIP = HERE / "realcar_configs.zip"
def _game_dir():  # BEAMNG_DIR, else default Steam folder on Windows, else a CrossOver bottle on macOS
    for d in (os.environ.get("BEAMNG_DIR"), "C:/Program Files (x86)/Steam/steamapps/common/BeamNG.drive",
              str(Path.home() / "Library/Application Support/CrossOver/Bottles/Steam/drive_c/Program Files (x86)/Steam/steamapps/common/BeamNG.drive")):
        if d and (Path(d) / "lua").exists():
            return Path(d)
    return Path("/nonexistent")


GAME = _game_dir() / "content/vehicles"

# Real-car specs, restated from research_notes (round2_beamng_mods_for_target_cars.md Q3,
# per_car_steering_shifter_brake.md Q1) plus the Fiesta ST and 986 gaps filled from Ford's 2014 Fiesta ST
# supplement and G86/20 tooth counts. rev=None: not found, so the vanilla reverse must be kept.
# finals: per-gear finals for dual-final boxes; internal: reduction folded into the final drive.
SPEC = {
    "realcar_s650_gt": dict(veh="bastion", base="sport_M", turns=2.8, final=3.55, rev=3.32,
                            gears=[3.23, 2.10, 1.42, 1.00, 0.81, 0.62], limiter=7500, swaps=5,
                            # Ford's Gen-4 Coyote rating (net, crank): 415 lb-ft @ 4,900, 480 hp @ 7,150
                            coyote=dict(lbft=415, lbft_rpm=4900, hp=480, hp_rpm=7150)),
    "realcar_fl5_type_r": dict(veh="vivace", base="vivace_S_310_M", turns=2.10, final=3.842, rev=3.757,
                               gears=[3.625, 2.115, 1.529, 1.125, 0.911, 0.734]),
    "realcar_fe1_civic_si": dict(veh="vivace", base="ardente_230_M", turns=2.17, final=4.350, rev=3.673,
                                 gears=[3.643, 2.080, 1.361, 1.024, 0.830, 0.686]),
    "realcar_focus_st": dict(veh="vivace", base="vivace_S_270_M", turns=1.8, final=4.063, rev=4.600,
                             gears=[3.231, 1.952, 1.321, 1.029, 1.129, 0.943],
                             finals=[4.063] * 4 + [2.955] * 2, rev_final=2.955),
    "realcar_fiesta_st": dict(veh="covet", base="15gtz_turbo_M", turns=2.32, final=3.82, rev=3.818,
                              gears=[3.727, 2.098, 1.357, 1.030, 0.821, 0.690]),
    "realcar_986_boxster_s": dict(veh="sbr", base="base_RWD_M", turns=2.98, final=3.444, rev=None,
                                  gears=[3.818, 2.20, 1.516, 1.216, 1.024, 0.841]),
    "realcar_s2000_ap1": dict(veh="bx", base="200bx_type_ls_M", turns=2.4, final=4.10, internal=1.160, rev=None,
                              gears=[3.133, 2.045, 1.481, 1.161, 0.970, 0.810]),
    "realcar_mx5_nd2": dict(veh="bx", base="200bx_type_ls_M", turns=2.7, final=2.866, rev=4.696,
                            gears=[5.087, 2.991, 2.035, 1.594, 1.286, 1.000]),
    "realcar_gr86": dict(veh="bx", base="240bx_coupe_lx_M", turns=2.5, final=4.100, rev=3.438,
                         gears=[3.626, 2.189, 1.541, 1.213, 1.000, 0.767]),
    # Challenger R/T and SRT 392 (2015 OEM spec, round3 notes Q3): vanilla box is the exact TR-6060, only the
    # final drive changes (3.90); steering stays vanilla (turns=None).
    "realcar_challenger_rt": dict(veh="bastion", base="sport_M", turns=None, final=3.90, rev=2.90,
                                  gears=[2.97, 2.10, 1.46, 1.00, 0.74, 0.50], swaps=1),
    "realcar_challenger_392": dict(veh="bastion", base="sport_gt_M", turns=None, final=3.90, rev=2.90,
                                   gears=[2.97, 2.10, 1.46, 1.00, 0.74, 0.50], swaps=1),
}

# Corrected copies of clearly-wrong stock parts, offered as alternatives in the parts selector
# (round3_stock_cars_real_ratios_patterns.md Q3/Q4). new part: (mod folder, vanilla part, real gearRatios or final)
FIXES = {
    "realcar_covet_transmission_5M_ee": ("covet", "covet_transmission_5M_ee",  # Honda CRX HF (L3)
                                         [-3.153, 0, 3.250, 1.650, 1.033, 0.823, 0.694]),
    "realcar_covet_finaldrive_F_295": ("covet", "covet_finaldrive_F_406", 2.95),  # CRX HF final
    "realcar_covet_transmission_4M": ("covet", "covet_transmission_4M",  # Civic EF 4-speed (L3)
                                      [-3.153, 0, 3.250, 1.650, 1.033, 0.823]),
    "realcar_pessima_finaldrive_F_295": ("pessima", "pessima_finaldrive_F_427", 2.95),  # HF-style final for 5M_HX
    "realcar_etk_transmission_6M_sport": ("common", "etk_transmission_6M_sport",  # BMW F30 335i
                                          [-3.727, 0, 4.110, 2.315, 1.542, 1.179, 1.000, 0.846]),
}
RPM_TO_AV, TORQUE_TO_HP, LBFT = 0.104719755, 0.0001404345295653085, 1.3558179483  # combustionEngine.lua

# ---------------------------------------------------------------- relaxed jbeam/json parser
# Vanilla files are looser than JSON: // and /* */ comments, trailing commas, and MISSING commas
# (e.g. bastion_transmission.jbeam triangles, sbr base_RWD_M.pc). Commas are therefore treated as whitespace.
_TOK = re.compile(r'(?P<ws>\s+|,)|(?P<lc>//[^\n]*)|(?P<bc>/\*.*?\*/)|(?P<str>"(?:[^"\\]|\\.)*")'
                  r'|(?P<num>[-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?)|(?P<lit>true|false|null)|(?P<p>[{}\[\]:])', re.S)


def loads(text):
    toks, pos = [], 0
    while pos < len(text):
        m = _TOK.match(text, pos)
        assert m, f"unparseable text at {pos}: {text[pos:pos + 40]!r}"
        pos, kind = m.end(), m.lastgroup
        if kind == "num":  # vanilla has numbers like "1." and "+5" that JSON rejects
            num = m.group(kind)
            toks.append(("v", float(num) if re.search(r"[.eE]", num) else int(num)))
        elif kind in ("str", "lit"):
            toks.append(("v", json.loads(m.group(kind))))
        elif kind == "p":
            toks.append(("p", m.group(kind)))
    i = 0

    def value():
        nonlocal i
        kind, v = toks[i]
        i += 1
        if kind == "v":
            return v
        if v == "{":
            d = {}
            while toks[i] != ("p", "}"):
                key = toks[i][1]
                assert toks[i][0] == "v" and isinstance(key, str) and toks[i + 1] == ("p", ":"), f"bad key {key!r}"
                i += 2
                d[key] = value()
            i += 1
            return d
        assert v == "[", f"unexpected {v!r}"
        arr = []
        while toks[i] != ("p", "]"):
            arr.append(value())
        i += 1
        return arr

    out = value()
    assert i == len(toks), "trailing tokens"
    return out


# ---------------------------------------------------------------- vanilla + mod lookups
@lru_cache(None)
def vanilla_names(zname):
    with zipfile.ZipFile(GAME / f"{zname}.zip") as z:
        return frozenset(z.namelist())


@lru_cache(None)
def vanilla_parts(veh):
    """All parts visible to vehicle `veh`: its own zip plus common.zip."""
    parts = {}
    for zname in ("common", veh):
        with zipfile.ZipFile(GAME / f"{zname}.zip") as z:
            for n in z.namelist():
                if n.endswith(".jbeam"):
                    parts.update({k: v for k, v in loads(z.read(n).decode("utf-8", "replace")).items()
                                  if isinstance(v, dict)})
    return parts


def vanilla_file(veh, name):
    with zipfile.ZipFile(GAME / f"{veh}.zip") as z:
        return loads(z.read(f"vehicles/{veh}/{name}").decode("utf-8", "replace"))


@lru_cache(None)
def mod_parts(veh):
    """Mod parts visible to vehicle `veh`: its own folder plus vehicles/common (the game loads both)."""
    parts = {}
    for folder in ("common", veh):
        for f in sorted((MOD / "vehicles" / folder).glob("*.jbeam")):
            parts.update(loads(f.read_text()))
    return parts


def mod_pc(cfg):
    return json.loads((MOD / "vehicles" / SPEC[cfg]["veh"] / f"{cfg}.pc").read_text())


def part(veh, name):
    return mod_parts(veh).get(name) or vanilla_parts(veh)[name]


def strip(p):
    """Part minus the values we deliberately change (to compare a copy with its vanilla source)."""
    p = copy.deepcopy(p)
    p.pop("information", None)
    p.get("gearbox", {}).pop("gearRatios", None)
    for sec in p.values():
        if isinstance(sec, dict):
            sec.pop("gearRatio", None)
    for r in steering_hydros(p):
        r[2].pop("steeringWheelLock")
    for k in ("revLimiterRPM", "$+maxRPM", "torque"):
        p.get("mainEngine", {}).pop(k, None)
    return p


def catmull_rom(rows):
    """The game's createCurve (ve_utils.lua): uniform Catmull-Rom through [rpm, value] rows, one value per rpm."""
    out = {}
    for i in range(len(rows) - 1):
        (_, y0), (x1, y1), (x2, y2), (_, y3) = rows[max(i - 1, 0)], rows[i], rows[i + 1], rows[min(i + 2, len(rows) - 1)]
        c1, c2, c3 = 3 * (y1 - y2) + y3 - y0, 2 * y0 - 5 * y1 + 4 * y2 - y3, y2 - y0
        for x in range(int(x1), int(x2) + 1):
            t = (x - x1) / (x2 - x1)
            out[x] = y1 + 0.5 * t * (c3 + (c1 * t + c2) * t)
    return out


def slot_types(p):
    st = p.get("slotType")
    return set(st) if isinstance(st, list) else {st}


def steering_hydros(p):
    return [r for r in p.get("hydros", []) if isinstance(r, list) and len(r) > 2
            and isinstance(r[2], dict) and "steeringWheelLock" in r[2]]


def resolve(cfg):
    """Return the config's gearbox and steering parts (+ the vanilla parts in those slots) and its final ratio."""
    s, pc = SPEC[cfg], mod_pc(cfg)
    veh, base = s["veh"], vanilla_file(s["veh"], f"{s['base']}.pc")
    base_parts = base.get("parts", base)
    out = {}
    for slot, name in pc["parts"].items():
        new = mod_parts(veh).get(name) or vanilla_parts(veh).get(name)
        if new is None:  # stale name inherited from vanilla (see STALE_INHERITED)
            continue
        src = vanilla_parts(veh)[base_parts[slot]]
        for key, hit in (("gb", "gearRatios" in new.get("gearbox", {})), ("st", bool(steering_hydros(new)))):
            if hit:
                assert key not in out, f"{cfg}: two {key} parts"
                out[key], out[key + "_src"] = new, src
    fds = [(slot, n) for slot, n in pc["parts"].items() if "finaldrive" in slot and n]
    assert len(fds) == 1, fds
    fd = part(veh, fds[0][1])
    ratio = next(sec["gearRatio"] for sec in fd.values() if isinstance(sec, dict) and "gearRatio" in sec)
    if isinstance(ratio, str):  # "$finaldrive_X": the config's var, clamped to the part's range like the game does
        row = next(r for r in fd["variables"][1:] if r[0] == ratio)
        ratio = min(max(pc["vars"].get(ratio, row[4]), min(row[5], row[6])), max(row[5], row[6]))
        assert ratio == pc["vars"][row[0]], f"{cfg}: final drive var missing or clamped"
    out["final"] = ratio
    return out


# ---------------------------------------------------------------- tests
STALE_INHERITED = {}


def test_mod_files_parse_and_do_not_shadow_vanilla():
    files = [f for f in MOD.rglob("*") if f.is_file()]
    assert files and all(f.suffix in (".jbeam", ".pc", ".json") for f in files), files
    for f in files:
        loads(f.read_text())
        if f.suffix in (".pc", ".json"):
            json.loads(f.read_text())  # what we generate is strict JSON
        rel = f.relative_to(MOD).as_posix()
        veh = rel.split("/")[1]
        assert re.match(r"(info_)?realcar_", f.name), f"name lacks realcar_ prefix: {rel}"
        assert rel not in vanilla_names(veh) and rel not in vanilla_names("common"), f"shadows vanilla: {rel}"
    assert {f.stem for f in MOD.rglob("*.pc")} == set(SPEC)


def test_new_parts_are_new_and_use_vanilla_slot_types():
    for veh in {f.parent.name for f in MOD.rglob("*.jbeam")}:
        vanilla = vanilla_parts(veh)
        known = set().union(*(slot_types(p) for p in vanilla.values()))
        for name, p in mod_parts(veh).items():
            assert name.startswith("realcar_") and name not in vanilla, f"{veh}: {name} would override vanilla"
            assert slot_types(p) <= known, f"{veh}: {name} slotType {p['slotType']} not in vanilla"


def test_pc_references_existing_parts_and_only_swaps_drivetrain_and_steering():
    for cfg, s in SPEC.items():
        pc, veh = mod_pc(cfg), s["veh"]
        base = vanilla_file(veh, f"{s['base']}.pc")
        base_parts, base_vars = base.get("parts", base), base.get("vars", {})
        assert pc["model"] == veh and pc["format"] == 2
        # Some vanilla stock configs name parts that no longer exist anywhere in the game (e.g. sport_M's
        # "bastion_driveshaft_R"); the game skips them. Those may only appear inherited unchanged from vanilla.
        missing = {s_: n for s_, n in pc["parts"].items()
                   if n and n not in mod_parts(veh) and n not in vanilla_parts(veh)}
        assert all(base_parts.get(s_) == n for s_, n in missing.items()), f"{cfg}: dangling part(s) {missing}"
        STALE_INHERITED[cfg] = sorted(missing.values())
        changed = {k for k in set(pc["parts"]) | set(base_parts) if pc["parts"].get(k) != base_parts.get(k)}
        for slot in changed:
            new = pc["parts"][slot]
            assert slot in slot_types(part(veh, new)), f"{cfg}: {new} not valid for slot {slot}"
            assert new.startswith("realcar_") or new.endswith("finaldrive_R_race") or new.endswith(
                "finaldrive_F_race"), f"{cfg}: unexpected swap {slot} -> {new}"
        assert len(changed) == s.get("swaps", 3), (cfg, changed)
        assert all(pc["vars"].get(k) == v for k, v in base_vars.items()), f"{cfg}: vanilla var lost"
        assert {k for k, v in pc["vars"].items() if base_vars.get(k) != v} <= {"$finaldrive_R", "$finaldrive_F"}


def test_new_parts_are_vanilla_copies_except_target_values():
    for cfg, s in SPEC.items():
        pc, veh = mod_pc(cfg), s["veh"]
        base = vanilla_file(veh, f"{s['base']}.pc")
        for slot, name in pc["parts"].items():
            if name.startswith("realcar_"):  # copied from exactly the part the stock config used in that slot
                src = vanilla_parts(veh)[base.get("parts", base)[slot]]
                assert strip(part(veh, name)) == strip(src), f"{cfg}: {name} differs from vanilla beyond targets"


def test_gear_ratios_and_final_drive_match_real_car():
    for cfg, s in SPEC.items():
        r = resolve(cfg)
        ratios, final = r["gb"]["gearbox"]["gearRatios"], r["final"]
        assert ratios[1] == 0 and ratios[0] < 0 and len(ratios) - 2 == len(s["gears"]), (cfg, ratios)
        internal = s.get("internal", 1.0)
        finals = s.get("finals", [s["final"]] * len(s["gears"]))
        assert math.isclose(final, round(s["final"] * internal, 3), abs_tol=1e-9), (cfg, final)
        for i, (ours, real, real_fd) in enumerate(zip(ratios[2:], s["gears"], finals), 1):
            # overall (gear x final) must match; the published ratio itself must match unless rescaled
            assert math.isclose(ours * final, real * real_fd * internal, rel_tol=5e-4), (cfg, i, ours, real)
            if real_fd == s["final"]:
                assert ours == real, (cfg, i, ours, real)
        if s["rev"] is None:
            assert ratios[0] == r["gb_src"]["gearbox"]["gearRatios"][0], f"{cfg}: unknown reverse must stay vanilla"
        else:
            assert math.isclose(-ratios[0] * final, s["rev"] * s.get("rev_final", s["final"]) * internal,
                                rel_tol=5e-4), (cfg, ratios[0])


def test_steering_lock_matches_real_rotation_and_road_wheel_angle_kept():
    for cfg, s in SPEC.items():
        if s["turns"] is None:
            continue
        r = resolve(cfg)
        new, src = steering_hydros(r["st"]), steering_hydros(r["st_src"])
        locks = {h[2]["steeringWheelLock"] for h in new}
        assert len(new) == len(src) == 2 and len(locks) == 1, (cfg, new)
        assert math.isclose(locks.pop() * 2, s["turns"] * 360, abs_tol=1e-6), cfg
        assert [h[2]["factor"] for h in new] == [h[2]["factor"] for h in src], f"{cfg}: road-wheel angle changed"
        assert "steeringWheelLock" not in r["st"].get("input", {}), f"{cfg}: input override would win over hydros"


def test_s650_rev_limit():
    pc = mod_pc("realcar_s650_gt")
    ecu = mod_parts("bastion")[pc["parts"]["bastion_v8_ecu"]]["mainEngine"]
    engine = part("bastion", pc["parts"]["bastion_engine"])["mainEngine"]
    assert ecu["revLimiterRPM"] == SPEC["realcar_s650_gt"]["limiter"]
    assert engine["maxRPM"] + ecu["$+maxRPM"] == ecu["revLimiterRPM"]  # else over-rev damage above maxRPM*1.05
    assert max(row[0] for row in engine["torque"][1:]) >= ecu["revLimiterRPM"]  # vanilla table already reaches it


def test_s650_coyote_torque_curve():
    """Net crank curve the game builds for the S650 config (combustionEngine.lua: torque table + intake/exhaust
    torque mods of the config's parts, minus friction) hits Ford's published peaks within 3 %."""
    pc, s = mod_pc("realcar_s650_gt"), SPEC["realcar_s650_gt"]
    eng = part("bastion", pc["parts"]["bastion_engine"])
    assert "approximate" in eng["information"]["name"]
    me = eng["mainEngine"]
    used = [part("bastion", n) for n in pc["parts"].values()
            if n in mod_parts("bastion") or n in vanilla_parts("bastion")]
    assert not any("torqueModMult" in p.get("mainEngine", {}) for p in used)
    mods = [p["mainEngine"][k][1:] for p in used for k in ("torqueModIntake", "torqueModExhaust")
            if k in p.get("mainEngine", {})]
    assert mods, "expected the sport muffler's exhaust torque mod"
    base, mod_curves = catmull_rom(me["torque"][1:]), [catmull_rom(m) for m in mods]
    net = {}
    for rpm in range(int(me["idleRPM"] * 0.3) + 1, s["limiter"]):
        gross = base[rpm] + sum(c.get(rpm, m[-1][1]) for c, m in zip(mod_curves, mods))
        net[rpm] = gross - me["friction"] - me["dynamicFriction"] * rpm * RPM_TO_AV
    tq_rpm, hp_rpm = max(net, key=net.get), max(net, key=lambda r: net[r] * r)
    c = s["coyote"]
    assert math.isclose(net[tq_rpm] / LBFT, c["lbft"], rel_tol=0.03), net[tq_rpm] / LBFT
    assert math.isclose(tq_rpm, c["lbft_rpm"], rel_tol=0.03), tq_rpm
    assert math.isclose(net[hp_rpm] * hp_rpm * TORQUE_TO_HP, c["hp"], rel_tol=0.03), net[hp_rpm] * hp_rpm * TORQUE_TO_HP
    assert math.isclose(hp_rpm, c["hp_rpm"], rel_tol=0.03), hp_rpm
    assert max(base.values()) < me["maxTorqueRating"]  # no over-torque damage at full throttle


def test_stock_fixes_are_labelled_vanilla_copies_with_real_ratios():
    for name, (folder, src, real) in FIXES.items():
        new, old = mod_parts(folder)[name], vanilla_parts(folder)[src]
        assert new["information"]["name"].endswith(" (real ratios)"), name
        assert slot_types(new) == slot_types(old) and strip(new) == strip(old), f"{name} differs beyond ratios"
        if isinstance(real, list):
            assert new["information"]["name"] == old["information"]["name"] + " (real ratios)"
            assert new["gearbox"]["gearRatios"] == real, name
        else:
            assert [v["gearRatio"] for v in new.values() if isinstance(v, dict) and "gearRatio" in v] == [real], name
    used = {n for cfg in SPEC for n in mod_pc(cfg)["parts"].values() if n.startswith("realcar_")}
    every = set().union(*(mod_parts(d.name) for d in (MOD / "vehicles").iterdir()))
    assert every == used | set(FIXES), every ^ (used | set(FIXES))


def test_zip_matches_folder():
    with zipfile.ZipFile(MOD_ZIP) as z:
        zipped = {n: z.read(n) for n in z.namelist() if not n.endswith("/")}
    on_disk = {f.relative_to(MOD).as_posix(): f.read_bytes() for f in MOD.rglob("*") if f.is_file()}
    assert zipped == on_disk, "zip out of date (zip root must be the folder contents)"


if __name__ == "__main__":
    tests = [(n, f) for n, f in sorted(globals().items()) if n.startswith("test_")]
    for n, f in tests:
        f()
        print(f"PASS {n}")
    print(f"{len(tests)} tests passed")
    print("stale part names inherited unchanged from the vanilla stock configs (ignored by the game):")
    for cfg, names in STALE_INHERITED.items():
        print(f"  {cfg}: {', '.join(names) or '-'}")
