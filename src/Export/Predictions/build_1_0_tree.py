"""Build the predicted 1.0 passive tree (TreeData/1_0) from the 0.5 tree plus spec_1_0.py.

Run from src/:  python -I Export/Predictions/build_1_0_tree.py
Writes TreeData/1_0/tree.json, TreeData/1_0/tree.lua and TreeData/1_0/predictions.txt (change log).
Images are not copied: GameVersions marks 1_0 with assetsFrom = "0_5".
"""
import copy
import json
import math
import os
import re
import sys

sys.dont_write_bytecode = True  # keep src/Export free of __pycache__
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import luawriter  # noqa: E402
import spec_1_0 as spec  # noqa: E402

SRC = os.path.join("TreeData", "0_5", "tree.json")
OUT_DIR = os.path.join("TreeData", "1_0")

tree = json.load(open(SRC, encoding="utf-8"))
nodes = tree["nodes"]
groups = tree["groups"]  # list; node["group"] is a 1-based index
C = tree["constants"]
log = []


def node(i):
    return nodes[str(i)]


def pos_of(group_idx, orbit, idx):
    g = groups[group_idx - 1]
    a = C["orbitAnglesByOrbit"][orbit][idx]
    r = C["orbitRadii"][orbit]
    return g["x"] + math.sin(a) * r, g["y"] - math.cos(a) * r


def pos(n):
    return pos_of(n["group"], n["orbit"], n["orbitIndex"])


def on_tree(n):
    return "group" in n and not n.get("ascendancyName")


main_positions = {k: pos(v) for k, v in nodes.items() if on_tree(v)}


def clearance(p, ignore=()):
    best = 1e18
    for k, q in main_positions.items():
        if k in ignore:
            continue
        best = min(best, math.hypot(p[0] - q[0], p[1] - q[1]))
    return best


# Neighbour map (connections are stored on one side only)
adj = {}
for k, v in nodes.items():
    for c in v.get("connections", []):
        o = str(c["id"])
        adj.setdefault(k, set()).add(o)
        adj.setdefault(o, set()).add(k)


def edge_samples():
    """Points along every drawn connection: straight lines, or both candidate arcs for curved ones."""
    pts = []
    for k, v in nodes.items():
        if k not in main_positions:
            continue
        a = main_positions[k]
        for c in v.get("connections", []):
            b = main_positions.get(str(c["id"]))
            if not b:
                continue
            d = math.dist(a, b)
            r = C["orbitRadii"][abs(c["orbit"])] if 0 < abs(c["orbit"]) < len(C["orbitRadii"]) else 0
            if not r or r < d / 2:
                pts += [(a[0] + (b[0] - a[0]) * t / 12, a[1] + (b[1] - a[1]) * t / 12) for t in range(1, 12)]
                continue
            mx, my = (a[0] + b[0]) / 2, (a[1] + b[1]) / 2
            h = math.sqrt(r * r - d * d / 4)
            ux, uy = -(b[1] - a[1]) / d, (b[0] - a[0]) / d
            for s in (1, -1):
                cx, cy = mx + ux * h * s, my + uy * h * s
                a0 = math.atan2(a[1] - cy, a[0] - cx)
                a1 = math.atan2(b[1] - cy, b[0] - cx)
                da = (a1 - a0 + math.pi) % (2 * math.pi) - math.pi
                pts += [(cx + r * math.cos(a0 + da * t / 12), cy + r * math.sin(a0 + da * t / 12)) for t in range(1, 12)]
    return pts


EDGE_GAP = 130


def segment_dist(q, a, b):
    """Distance from point q to segment a-b."""
    dx, dy = b[0] - a[0], b[1] - a[1]
    t = max(0.0, min(1.0, ((q[0] - a[0]) * dx + (q[1] - a[1]) * dy) / (dx * dx + dy * dy or 1)))
    return math.hypot(q[0] - a[0] - t * dx, q[1] - a[1] - t * dy)
_edges = None


def edge_clearance(p):
    global _edges
    if _edges is None:
        _edges = edge_samples()
    return min(math.hypot(p[0] - q[0], p[1] - q[1]) for q in _edges)

used_ids = set(int(k) for k in nodes)
_next_id = [61000]


def new_id():
    while _next_id[0] in used_ids:
        _next_id[0] += 1
    used_ids.add(_next_id[0])
    return _next_id[0]


def connect(a, b):
    global _edges
    _edges = None  # re-sample on next use so the new line is avoided too
    node(a).setdefault("connections", []).append({"id": int(b), "orbit": 0})
    adj.setdefault(str(a), set()).add(str(b))
    adj.setdefault(str(b), set()).add(str(a))


by_name = {}


def resolve(anchor):
    return by_name[anchor] if isinstance(anchor, str) else anchor


# ---------------------------------------------------------------- new notables
MIN_GAP = 210  # notables draw ~220 units across and small passives ~110; keep them from touching
for entry in spec.NOTABLES:
    anchor_id = resolve(entry["anchor"])
    a = node(anchor_id)
    ap = pos(a)
    # Slots on any orbit of the anchor's group, then of its neighbours' groups
    group_order = [a["group"]] + sorted({node(o)["group"] for o in adj.get(str(anchor_id), ()) if on_tree(node(o))} - {a["group"]})
    best = None
    # Strict spacing first; relax only where the tree is too crowded
    for min_gap, edge_gap, link_gap in ((MIN_GAP, EDGE_GAP, 120), (180, 100, 90), (150, 80, 70)):
        for gidx in group_order:
            for orbit in range(1, len(C["skillsPerOrbit"])):
                for idx in range(C["skillsPerOrbit"][orbit]):
                    p = pos_of(gidx, orbit, idx)
                    d = math.hypot(p[0] - ap[0], p[1] - ap[1])
                    if d < 150 or d > 1100 or (best is not None and d >= best[0]):
                        continue
                    if clearance(p) < min_gap or edge_clearance(p) < edge_gap:
                        continue
                    # the new link to the anchor must not run through other passives
                    if any(segment_dist(q, p, ap) < link_gap for k, q in main_positions.items() if k != str(anchor_id)):
                        continue
                    best = (d, gidx, orbit, idx, p)
            if best:
                break
        if best:
            break
    if best is None:
        raise SystemExit("no free slot near %s for %s" % (a["name"], entry["name"]))
    _, gidx, orbit, idx, p = best
    nid = new_id()
    nodes[str(nid)] = {
        "connections": [],
        "group": gidx,
        "icon": a["icon"],
        "isNotable": True,
        "name": entry["name"],
        "orbit": orbit,
        "orbitIndex": idx,
        "skill": nid,
        "stats": list(entry["stats"]),
        "stringId": "predicted_" + re.sub(r"\W+", "_", entry["name"].lower()),
    }
    g = groups[gidx - 1]
    g["nodes"].append(str(nid)) if g["nodes"] and isinstance(g["nodes"][0], str) else g["nodes"].append(nid)
    if orbit not in g["orbits"]:
        g["orbits"] = sorted(g["orbits"] + [orbit])
    connect(nid, anchor_id)
    main_positions[str(nid)] = p
    by_name[entry["name"]] = nid
    log.append("notable  %-26s id %d next to %s  [%s]" % (entry["name"], nid, a["name"], entry["evidence"]))

# ---------------------------------------------------------------- new keystones
for entry in spec.KEYSTONES:
    anchor_id = resolve(entry["anchor"])
    a = node(anchor_id)
    ax, ay = pos(a)
    base = math.atan2(ax, -ay)  # angle measured like the tree's orbits (0 = up)
    best = None
    for dist in (450, 550, 650, 800):
        for k in range(0, 24):
            ang = base + (k // 2 + (k % 2)) * (1 if k % 2 else -1) * math.pi / 12
            p = (ax + math.sin(ang) * dist, ay - math.cos(ang) * dist)
            gap = clearance(p)
            if gap >= 260 and edge_clearance(p) >= 110:
                best = p
                break
        if best:
            break
    if best is None:
        raise SystemExit("no room for keystone %s" % entry["name"])
    groups.append({"nodes": [], "orbits": [0], "x": round(best[0], 2), "y": round(best[1], 2)})
    gidx = len(groups)
    nid = new_id()
    stats = list(entry["stats"]) if "stats" in entry else list(node(entry["stats_from"])["stats"])
    n = {
        "connections": [],
        "group": gidx,
        "icon": node(entry["icon_from"])["icon"],
        "isKeystone": True,
        "name": entry["name"],
        "orbit": 0,
        "orbitIndex": 0,
        "skill": nid,
        "stats": stats,
        "stringId": "predicted_keystone_" + re.sub(r"\W+", "_", entry["name"].lower()),
    }
    if entry.get("flavourText"):
        n["flavourText"] = entry["flavourText"]
    nodes[str(nid)] = n
    groups[gidx - 1]["nodes"].append(nid)
    connect(nid, anchor_id)
    main_positions[str(nid)] = best
    by_name[entry["name"]] = nid
    log.append("keystone %-26s id %d off %s  [%s]" % (entry["name"], nid, a["name"], entry["evidence"]))

# ---------------------------------------------------------------- reworks
for nid, entry in spec.REWORKS.items():
    n = node(nid)
    log.append("rework   %-26s %s -> %s  [%s]" % (n["name"], " / ".join(n["stats"]), " / ".join(entry["stats"]), entry["evidence"]))
    n["stats"] = list(entry["stats"])

# ---------------------------------------------------------------- crit chance
CRIT_LINE = re.compile(r"Critical Hit Chance")
KEEP_CRIT = re.compile(r"^(Enemies|Hits have|Hits against you)|reduced Critical Hit Chance|gain Critical Hit Chance as they travel|equal to their Critical Hit Chance")


def crit_to_damage(s):
    """Rewrite a crit-chance line as the matching crit-damage line, or None if there is no clean equivalent."""
    m = re.match(r"^(Minions have |Invocated Spells have |Projectiles have |Allies in your Presence have )?(\d+)% increased (Ballista |Melee |Attack )?Critical Hit Chance(.*)$", s)
    if not m:
        return None
    who, val, kind, rest = m.groups()
    rest = {" for Attacks": " for Attack Damage", " for Spells": " for Spell Damage"}.get(rest, rest)
    if kind == "Attack ":
        kind, rest = "", rest + " for Attack Damage" if not rest else rest
    return "%s%s%% increased %sCritical Damage Bonus%s" % (who or "", val, kind or "", rest)


if spec.REMOVE_CRIT_CHANCE:
    removed = converted = 0
    for k, n in nodes.items():
        if not on_tree(n) or n.get("isJewelSocket") or n.get("isKeystone"):
            continue
        stats = n.get("stats", [])
        # Leave stats that wrap across lines alone; dropping half of one breaks the other half
        if any(s[:1].islower() or re.search(r"(:|up to|affected)$", s) for s in stats):
            continue
        crit = [s for s in stats if CRIT_LINE.search(s) and not KEEP_CRIT.search(s)]
        if not crit:
            continue
        rest = [s for s in stats if s not in crit]
        if rest:
            n["stats"] = rest
            removed += len(crit)
        else:
            new = [crit_to_damage(s) for s in crit]
            new = [s for s in new if s]
            if not new:
                continue
            n["stats"] = new
            converted += 1
            n["name"] = n["name"].replace("Critical Hit Chance", "Critical Damage").replace("Critical Chance", "Critical Damage")
    log.append("crit     removed %d Critical Hit Chance lines from mixed nodes; turned %d crit-chance-only nodes into Critical Damage Bonus  [said, Day2 6:10:20]" % (removed, converted))

# ---------------------------------------------------------------- jewel sockets
attr_template = next(v for v in nodes.values() if v.get("isAttribute") and on_tree(v))
old_sockets = [k for k, v in nodes.items() if v.get("isJewelSocket") and on_tree(v) and v["name"] == "Jewel Socket"]
for k in old_sockets:
    n = nodes[k]
    nodes[k] = {
        "connections": n.get("connections", []),
        "group": n["group"],
        "icon": attr_template["icon"],
        "isAttribute": True,
        "name": "Attribute",
        "options": copy.deepcopy(attr_template["options"]),
        "orbit": n["orbit"],
        "orbitIndex": n["orbitIndex"],
        "skill": int(k),
        "stats": list(attr_template["stats"]),
        "stringId": "predicted_attribute_" + k,
    }
remaining = [k for k, v in nodes.items() if v.get("isJewelSocket") and on_tree(v)]
socket_template = nodes[remaining[0]] if remaining else None
want = spec.TARGET_SOCKETS - len(remaining)

# Candidate clusters: groups with a notable and at least 5 nodes, no class start or socket.
members = {}
for k, v in nodes.items():
    if on_tree(v):
        members.setdefault(v["group"], []).append(k)
candidates = []
for gidx, ks in members.items():
    vs = [nodes[k] for k in ks]
    if len(ks) < 5 or not any(v.get("isNotable") for v in vs):
        continue
    if any(v.get("classesStart") or v.get("isJewelSocket") or v.get("isKeystone") for v in vs):
        continue
    small = [k for k in ks if not (nodes[k].get("isNotable") or nodes[k].get("isAttribute") or nodes[k].get("isMastery") or nodes[k].get("isOnlyImage"))]
    if not small:
        continue
    g = groups[gidx - 1]
    # Most-connected small node (stays on a path), then closest to the cluster centre.
    pick = max(small, key=lambda k: (len(adj.get(k, ())), -math.hypot(*(a - b for a, b in zip(main_positions[k], (g["x"], g["y"]))))))
    candidates.append((gidx, pick, (g["x"], g["y"])))

# Farthest-point sampling spreads the sockets over the whole tree, seeded away from existing sockets.
chosen = []
taken = [main_positions[k] for k in remaining]
for _ in range(max(want, 0)):
    best = max(candidates, key=lambda c: min((math.hypot(c[2][0] - p[0], c[2][1] - p[1]) for p in taken), default=1e18))
    candidates.remove(best)
    chosen.append(best)
    taken.append(best[2])

for gidx, k, _ in chosen:
    n = nodes[k]
    nodes[k] = {
        "connections": n.get("connections", []),
        "group": n["group"],
        "icon": socket_template["icon"] if socket_template else "Art/2DArt/SkillIcons/passives/MasteryBlank.dds",
        "isJewelSocket": True,
        "name": "Jewel Socket",
        "orbit": n["orbit"],
        "orbitIndex": n["orbitIndex"],
        "skill": int(k),
        "stats": [],
        "stringId": "predicted_jewel_slot_" + k,
    }
old_set = set(int(k) for k in old_sockets)
tree["jewelSlots"] = [s for s in tree["jewelSlots"] if s not in old_set] + [int(k) for _, k, _ in chosen]
log.append("sockets  %d highway sockets -> attribute nodes; %d new sockets inside clusters; main tree now has %d  [said, Day1 2:57:05]"
           % (len(old_sockets), len(chosen), len(remaining) + len(chosen)))

# ---------------------------------------------------------------- write
xs = [p[0] for p in main_positions.values()]
ys = [p[1] for p in main_positions.values()]
tree["min_x"] = min(tree["min_x"], math.floor(min(xs)))
tree["max_x"] = max(tree["max_x"], math.ceil(max(xs)))
tree["min_y"] = min(tree["min_y"], math.floor(min(ys)))
tree["max_y"] = max(tree["max_y"], math.ceil(max(ys)))

os.makedirs(OUT_DIR, exist_ok=True)
with open(os.path.join(OUT_DIR, "tree.json"), "w", encoding="utf-8", newline="\n") as f:
    json.dump(tree, f, ensure_ascii=False, separators=(",", ":"))
with open(os.path.join(OUT_DIR, "tree.lua"), "w", encoding="utf-8", newline="\n") as f:
    f.write(luawriter.dumps(tree))
with open(os.path.join(OUT_DIR, "predictions.txt"), "w", encoding="utf-8", newline="\n") as f:
    f.write("Predicted PoE2 1.0 passive tree, generated by Export/Predictions/build_1_0_tree.py from TreeData/0_5.\n")
    f.write("Evidence: ExileCon 2026 livestreams (seen = tooltip on screen, said = transcript).\n\n")
    f.write("\n".join(log) + "\n")
print("\n".join(log))
