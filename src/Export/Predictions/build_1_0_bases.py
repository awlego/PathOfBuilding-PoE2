"""Build Data/Bases/predicted.lua: best-guess 1.0 item bases for the two weapon classes the Shadow brings, daggers and traps.

Run from src/:  python -I Export/Predictions/build_1_0_bases.py
Writes Data/Bases/predicted.lua (loaded after the generated base files, so it can add to them and adjust them)
and prints the tables it derived, for checking.

What is known (spec_1_0.SEEN_BASES, exact tooltips):
  Medallion Trap   level 54, 28-47 physical, 10% crit, 1.70 attacks per second, 53 Dex / 53 Int, grants Shrapnel Trap
  Phantom Kris     level 49, 14-43 physical, 15% crit, 1.75 attacks per second, 57 Dex / 40 Int, +1 to Shade Limit
What the 0.5 game data already holds:
  daggers  14 bases with stats up to level 65, all with even Dex/Int requirements (Data/Bases/dagger.lua)
  traps    13 base names with no stats, levels or requirements (Data/Bases/traptool.lua, not loaded by PoB until now)
Everything else here is an estimate, derived from how the released weapon classes are built:
  - damage grows with level along one curve shared by the one-handed classes (fitted here, each class normalised at 54);
  - requirements follow the level through the same tables every class uses (read from the released bases);
  - every released class has an endgame tier at levels 67-79 worth about 1.16 times its level-65 base, under new names.
    Those names are unknown, so the endgame estimates are called "Expert <base>", as the game itself did in 0.1.
"""
import collections
import math
import os
import re
import sys

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import spec_1_0 as spec  # noqa: E402

BASES = os.path.join(HERE, "..", "..", "Data", "Bases")
ENTRY = re.compile(r'itemBases\["([^"]+)"\] = \{(.*?)\n\}', re.S)


def read(name):
    out = []
    for m in ENTRY.finditer(open(os.path.join(BASES, name + ".lua"), encoding="utf-8").read()):
        body = m.group(2)
        e = {"name": m.group(1), "body": body, "type": re.search(r'type = "([^"]*)"', body).group(1)}
        w = re.search(r"weapon = \{([^}]*)\}", body)
        e["weapon"] = {k: float(v) for k, v in re.findall(r"(\w+) = ([\d.]+)", w.group(1))} if w else None
        r = re.search(r"req = \{([^}]*)\}", body)
        e["req"] = {k: int(v) for k, v in re.findall(r"(\w+) = (\d+)", r.group(1))} if r else {}
        i = re.search(r'implicit = "([^"]*)"', body)
        e["implicit"] = i.group(1).split("\\n") if i else []
        t = re.search(r"tags = \{([^}]*)\}", body)
        e["tags"] = [x.split(" =")[0].strip() for x in t.group(1).split(",") if x.strip()] if t else []
        e["level"] = e["req"].get("level", 1)
        out.append(e)
    return out


def interp(table, level):
    """Piecewise-linear lookup in a sorted {level: value} table (clamped at the ends)."""
    ks = sorted(table)
    if level <= ks[0]:
        return table[ks[0]]
    if level >= ks[-1]:
        return table[ks[-1]]
    for a, b in zip(ks, ks[1:]):
        if a <= level <= b:
            return table[a] + (table[b] - table[a]) * (level - a) / (b - a)


# ---------------------------------------------------------------- tables from the released classes
weapons = {n: read(n) for n in ("axe", "claw", "dagger", "flail", "mace", "spear", "sword", "bow", "crossbow", "staff")}
pure, even = collections.defaultdict(list), collections.defaultdict(list)
for lst in weapons.values():
    for e in lst:
        attrs = {k: v for k, v in e["req"].items() if k != "level"}
        if "runeforged" in e["tags"] or not attrs:
            continue
        if len(attrs) == 1:
            pure[e["level"]].append(list(attrs.values())[0])
        elif len(attrs) == 2 and len(set(attrs.values())) == 1:
            even[e["level"]].append(list(attrs.values())[0])
# the most common value per level (a few bases deviate, e.g. Greatbow)
PURE = {lv: collections.Counter(v).most_common(1)[0][0] for lv, v in pure.items()}
EVEN = {lv: collections.Counter(v).most_common(1)[0][0] for lv, v in even.items()}
PURE[1] = EVEN[1] = 0


def dps(e):
    w = e["weapon"]
    return (w["PhysicalMin"] + w["PhysicalMax"]) / 2 * w["AttackRateBase"]


def ladder(lst, one_hand_type):
    """the 13-base ladder of a class: physical-only, not runeforged, levels up to 65, in file order until the level drops"""
    out, last = [], 0
    for e in lst:
        if e["type"] != one_hand_type or not e["weapon"] or "runeforged" in e["tags"] or "not_for_sale" in e["tags"]:
            continue
        if e["level"] < last:
            break                                   # the advanced tier starts (levels restart at 45)
        last = e["level"]
        if e["weapon"].get("PhysicalMin", 0) > 0 and not any(k.endswith("Min") and k != "PhysicalMin" for k in e["weapon"]):
            out.append(e)                           # elemental bases are left out of the damage curve
    return out


LADDERS = {"dagger": ladder(weapons["dagger"], "Dagger"), "claw": ladder(weapons["claw"], "Claw"), "flail": ladder(weapons["flail"], "Flail"),
           "mace": ladder(weapons["mace"], "One Hand Mace"), "spear": ladder(weapons["spear"], "Spear"), "sword": ladder(weapons["sword"], "One Hand Sword"),
           "axe": ladder(weapons["axe"], "One Hand Axe")}
# growth curve: damage per second against level, each class divided by its own value at level 54, pooled, straight-line fit
pts = []
for name, lad in LADDERS.items():
    lad = [e for e in lad if e["level"] > 1 or e["req"] == {}]
    if len(lad) < 8:
        continue
    table = {e["level"]: dps(e) for e in lad}
    at54 = interp(table, 54)
    pts += [(lv, v / at54) for lv, v in table.items() if lv <= 65]
n = len(pts)
sx, sy = sum(p[0] for p in pts), sum(p[1] for p in pts)
sxx, sxy = sum(p[0] ** 2 for p in pts), sum(p[0] * p[1] for p in pts)
SLOPE = (n * sxy - sx * sy) / (n * sxx - sx ** 2)
ICPT = (sy - SLOPE * sx) / n


def growth(level):
    """damage of a base at `level` relative to the same kind of base at level 54"""
    return (ICPT + SLOPE * level) / (ICPT + SLOPE * 54)


EXPERT = 1.16     # endgame tier (levels 77-79) against the level-65 base: Helix Spear -> Flying Spear 1.17, Torment Club -> Marauding Mace 1.15
EXPERT_PURE = interp(PURE, 77)


def split(lo, hi, avg):
    """a damage range with the given average and the min:max shape of lo-hi"""
    s = lo + hi
    return max(1, round(avg * 2 * lo / s)), max(2, round(avg * 2 * hi / s))


# ---------------------------------------------------------------- traps
SEEN = spec.SEEN_BASES
med = SEEN["Medallion Trap"]
TRAP_NAMES = [e["name"] for e in read("traptool")]
TRAP_LEVELS = spec.TRAP_LADDER_LEVELS
assert len(TRAP_NAMES) == len(TRAP_LEVELS) and TRAP_LEVELS[TRAP_NAMES.index("Medallion Trap")] == med["level"]
med_avg = (med["weapon"][0] + med["weapon"][1]) / 2
out = []          # (name, fields, comment)


def weapon_block(lo, hi, crit, rate, rng):
    return "{ PhysicalMin = %d, PhysicalMax = %d, CritChanceBase = %s, AttackRateBase = %s, Range = %d, }" % (lo, hi, ("%g" % crit), ("%g" % rate), rng)


def req_block(level, **attrs):
    parts = (["level = %d" % level] if level > 1 else []) + ["%s = %d" % (k, v) for k, v in attrs.items() if v]
    return "{ " + "".join(p + ", " for p in parts) + "}"


old_trap = {e["name"]: e for e in read("traptool")}
# two-handed as the game data tags them (the demo's trap sits in the main hand with its own empty off-hand slot, like a bow);
# "weapon" gives them the affixes every weapon rolls, and Modules/Data.lua adds the ones bows share with other weapons
TRAP_TAGS = "{ default = true, predicted = true, trap = true, twohand = true, weapon = true, }"
for name, level in zip(TRAP_NAMES, TRAP_LEVELS):
    implicit = ["Grants Skill: Shrapnel Trap"] + old_trap[name]["implicit"]
    crit, rate = med["weapon"][2], med["weapon"][3]
    if name in SEEN:
        lo, hi, crit, rate = SEEN[name]["weapon"]
        note = SEEN[name]["evidence"]
    else:
        lo, hi = split(med["weapon"][0], med["weapon"][1], med_avg * growth(level))
        note = "estimate: the Medallion Trap scaled to level %d; the level itself is a guess from the base's place in the list" % level
    a = round(interp(EVEN, level))
    out.append((name, dict(type="TrapTool", socketLimit=4, tags=TRAP_TAGS, implicit=implicit,
                           weapon=weapon_block(lo, hi, crit, rate, 120), req=req_block(level, dex=a, int=a)), note))
# endgame tier
top = TRAP_NAMES[-1]
lo, hi = split(med["weapon"][0], med["weapon"][1], med_avg * growth(65) * EXPERT)
a = round(interp(EVEN, 77))
out.append(("Expert " + top, dict(type="TrapTool", socketLimit=4, tags=TRAP_TAGS, implicit=["Grants Skill: Shrapnel Trap"],
                                  weapon=weapon_block(lo, hi, med["weapon"][2], med["weapon"][3], 120), req=req_block(77, dex=a, int=a)),
            "estimate: an endgame-tier trap (placeholder name), %.2f times the level-65 base like the released classes" % EXPERT))

# ---------------------------------------------------------------- daggers
kris = SEEN["Phantom Kris"]
FD, FI = kris["req"]["dex"] / interp(PURE, kris["level"]), kris["req"]["int"] / interp(PURE, kris["level"])
DAGGER_TAGS = "{ dagger = true, default = true, one_hand_weapon = true, onehand = true, predicted = true, weapon = true, }"
daggers = [e for e in weapons["dagger"] if "not_for_sale" not in e["tags"]]
adjust = []       # (name, dex, int) for the daggers the game data already has
for e in daggers:
    if e["level"] > 1:
        adjust.append((e["name"], round(FD * interp(PURE, e["level"])), round(FI * interp(PURE, e["level"]))))
plain = {e["level"]: (e["weapon"]["PhysicalMin"] + e["weapon"]["PhysicalMax"]) / 2 for e in daggers
         if e["weapon"].get("PhysicalMin") and abs(e["weapon"]["AttackRateBase"] - 1.55) < 0.01 and not e["implicit"]}
out.append(("Phantom Kris", dict(type="Dagger", socketLimit=3, tags=DAGGER_TAGS, implicit=kris["implicit"],
                                 weapon=weapon_block(kris["weapon"][0], kris["weapon"][1], kris["weapon"][2], kris["weapon"][3], 10),
                                 req=req_block(kris["level"], dex=kris["req"]["dex"], int=kris["req"]["int"])), kris["evidence"]))
by_name = {e["name"]: e for e in daggers}
top_dagger = max((e for e in daggers if e["level"] == 65), key=lambda e: e["level"])
top_avg = (top_dagger["weapon"]["PhysicalMin"] + top_dagger["weapon"]["PhysicalMax"]) / 2 * EXPERT
ed, ei = round(FD * EXPERT_PURE), round(FI * EXPERT_PURE)
for name, level, like, lo0, hi0, crit, rate, implicit in (
        ("Expert " + top_dagger["name"], 77, top_dagger["name"], top_dagger["weapon"]["PhysicalMin"], top_dagger["weapon"]["PhysicalMax"], 15, 1.55, []),
        ("Expert Skinning Knife", 78, "Skinning Knife", 8, 22, 13.5, 1.65, []),
        ("Expert Phantom Kris", 79, "Phantom Kris", kris["weapon"][0], kris["weapon"][1], 15, 1.75, kris["implicit"])):
    lv = kris["level"] if like == "Phantom Kris" else by_name[like]["level"]
    rel = (lo0 + hi0) / 2 / interp(plain, lv)          # this kind of dagger against a plain one of its level
    lo, hi = split(lo0, hi0, top_avg * rel)
    out.append((name, dict(type="Dagger", socketLimit=3, tags=DAGGER_TAGS, implicit=implicit, weapon=weapon_block(lo, hi, crit, rate, 10),
                           req=req_block(level, dex=ed, int=ei)),
                "estimate: an endgame-tier dagger (placeholder name) of the %s kind, %.2f times the level-65 tier like the released classes" % (like, EXPERT)))

# ---------------------------------------------------------------- write
L = ["-- Best-guess 1.0 item bases for daggers and traps. Generated by Export/Predictions/build_1_0_bases.py from spec_1_0.py:",
     "-- do not edit by hand. Loaded after the generated base files; delete it (and its loader line in Modules/Data.lua) when",
     "-- real 1.0 data arrives. Bases marked \"seen\" are exact tooltips; every other number is an estimate.",
     "", "return function(itemBases)", ""]
for name, f, note in out:
    L.append("-- " + note)
    L.append('itemBases["%s"] = {' % name)
    L.append('\ttype = "%s",' % f["type"])
    L.append("\tquality = 20,")
    L.append("\tsocketLimit = %d," % f["socketLimit"])
    L.append("\ttags = %s," % f["tags"])
    if f["implicit"]:
        L.append('\timplicit = "%s",' % "\\n".join(f["implicit"]))
    L.append("\timplicitModTypes = { %s}," % "".join("{  }, " for _ in f["implicit"]))
    L.append("\tweapon = %s," % f["weapon"])
    L.append("\treq = %s," % f["req"])
    L.append("}")
L += ["", "-- Daggers the 0.5 game data already has: their damage is kept, their requirements follow the split seen on the Phantom Kris",
      "-- (%d Dex / %d Int at level %d, where the 0.5 data has an even %d / %d)." % (kris["req"]["dex"], kris["req"]["int"], kris["level"],
                                                                                  round(interp(EVEN, kris["level"])), round(interp(EVEN, kris["level"]))),
      "local daggerReq = {"]
for name, d, i in adjust:
    L.append('\t["%s"] = { %d, %d },' % (name, d, i))
L += ["}", "for name, req in pairs(daggerReq) do", "\tlocal base = itemBases[name]", "\tif base then", "\t\tbase.req.dex, base.req.int = req[1], req[2]",
      "\tend", "end",
      "-- The Phantom Kris takes the place of the 0.5 data's level-%d Kris Knife: hidden from the base lists, still valid on existing items" % kris["level"],
      'if itemBases["Kris Knife"] then', '\titemBases["Kris Knife"].hidden = true', "end", "", "end", ""]
open(os.path.join(BASES, "predicted.lua"), "w", encoding="utf-8", newline="\n").write("\n".join(L))

print("requirement at level 49/54/65/77: one attribute %d/%d/%d/%d, two even %d/%d/%d/%d" % tuple(
    [round(interp(PURE, x)) for x in (49, 54, 65, 77)] + [round(interp(EVEN, x)) for x in (49, 54, 65, 77)]))
print("growth curve from %d bases of %d classes: damage(level) / damage(54) = %.3f + %.4f * level  (1: %.2f, 30: %.2f, 65: %.2f)" % (
    n, len(LADDERS), ICPT / (ICPT + SLOPE * 54), SLOPE / (ICPT + SLOPE * 54), growth(1), growth(30), growth(65)))
print("dagger requirement split: %.3f / %.3f of the one-attribute requirement" % (FD, FI))
for name, f, note in out:
    print("  %-22s %-78s %s" % (name, f["weapon"][2:-2], f["req"]))
