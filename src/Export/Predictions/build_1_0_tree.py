"""Build the predicted 1.0 passive tree (TreeData/1_0) from the 0.5 tree, the footage graph and spec_1_0.py.

Run from src/:  python -I Export/Predictions/build_1_0_tree.py
Writes TreeData/1_0/tree.json, TreeData/1_0/tree.lua and TreeData/1_0/predictions.txt (change log).
Images are not copied: GameVersions marks 1_0 with assetsFrom = "0_5".

Stages
  1. footage   footage_1_0.json (poe2extractor tools/treecmp): the parts of the 1.0 tree shown in the
               ExileCon 2026 keynote (two pans, the Warrior start, two centre frames, three close-ups) and
               in Gingerhair's Act 5 demo video (the Shadow's side at five zoom levels, a later build),
               registered node-by-node against 0.5 and corrected by hand where a tile-by-tile comparison
               with the footage showed a mismatch. Inside those areas nodes are kept, moved, deleted or
               added, and all connections come from the footage. 0.5 nodes the footage has no verdict on
               (outside the views, at a frame's edge, never drawn in game) keep their 0.5 connections.
  2. tooltips  notables/keystones whose tooltip was shown on the tree: the keynote close-ups, and the 29
               passives hovered in the Act 5 demo (spec.TOOLTIPS; the footage says which node each is).
  3. spec      tooltips shown off the tree and transcript-only items (placement guessed from a themed anchor,
               never within SEEN_MARGIN of anything the footage shows).
  4. rules     crit chance removal (never on a node whose tooltip was read), extra sockets outside the seen
               areas. 0.5 highway sockets follow the footage where it shows them; the ones no footage
               shows follow spec.HIGHWAY_SOCKETS_UNSEEN.
Every changed node gets predictionStatus / predictionNote; deleted 0.5 nodes go to tree.predictionRemoved and
the seen areas to tree.predictionCoverage, so the tree view can show the differences from 0.5.
"""
import collections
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
FOOTAGE = os.path.join(HERE, "footage_1_0.json")
STRAIGHT = 2147483647
MOVED_MIN = 60  # tree units; smaller shifts are layout nudges, reported as unchanged
ART_MIN_K = 0.95  # node art is only compared in views at least this sharp (1 = the first pan); allocated nodes glow and are skipped

tree = json.load(open(SRC, encoding="utf-8"))
F = json.load(open(FOOTAGE, encoding="utf-8"))
nodes = tree["nodes"]
groups = tree["groups"]  # list; node["group"] is a 1-based index
C = tree["constants"]
log = []
removed_ghosts = []
orig = copy.deepcopy(nodes)


def node(i):
    return nodes[str(i)]


def on_tree(n):
    return n is not None and "group" in n and not n.get("ascendancyName")


def pos_of(group_idx, orbit, idx):
    g = groups[group_idx - 1]
    a = C["orbitAnglesByOrbit"][orbit][idx]
    r = C["orbitRadii"][orbit]
    return g["x"] + math.sin(a) * r, g["y"] - math.cos(a) * r


def pos(n):
    return pos_of(n["group"], n["orbit"], n["orbitIndex"])


pos05 = {k: pos(v) for k, v in nodes.items() if on_tree(v)}


def kind(n):
    if n.get("classesStart"):
        return "start"
    if n.get("isKeystone"):
        return "keystone"
    if n.get("isJewelSocket"):
        return "socket"
    if n.get("isNotable"):
        return "notable"
    if n.get("isAttribute"):
        return "attribute"
    if n.get("isOnlyImage") or n.get("isMastery"):
        return "image"
    return "small"


def mark(k, status, note=None):
    n = nodes[k]
    n["predictionStatus"] = status
    if note:
        n["predictionNote"] = note


used_ids = set(int(k) for k in nodes)
_next_id = [61000]


def new_id():
    while _next_id[0] in used_ids:
        _next_id[0] += 1
    used_ids.add(_next_id[0])
    return _next_id[0]


def new_group(x, y):
    groups.append({"nodes": [], "orbits": [0], "x": round(x, 2), "y": round(y, 2)})
    return len(groups)


def detach_to(k, x, y):
    """Move node k into its own one-node group at (x, y)."""
    n = nodes[k]
    old = groups[n["group"] - 1]
    old["nodes"] = [m for m in old["nodes"] if str(m) != k]
    g = new_group(x, y)
    groups[g - 1]["nodes"].append(int(k))
    n["group"], n["orbit"], n["orbitIndex"] = g, 0, 0


def drop_node(k, reason, status="removed"):
    n = nodes.pop(k)
    g = groups[n["group"] - 1]
    g["nodes"] = [m for m in g["nodes"] if str(m) != k]
    if kind(n) != "image":
        x, y = pos05.get(k, (0, 0))
        removed_ghosts.append({"id": int(k), "name": n.get("name"), "x": round(x, 1), "y": round(y, 1), "type": kind(n),
                               "stats": n.get("stats", []), "icon": n.get("icon"), "reason": reason})
    for v in nodes.values():
        if v.get("connections"):
            v["connections"] = [c for c in v["connections"] if str(c["id"]) != k]


def connected(a, b):
    a, b = str(a), str(b)
    return any(str(c["id"]) == b for c in nodes[a].get("connections", [])) or any(str(c["id"]) == a for c in nodes[b].get("connections", []))


def connect(a, b, orbit=0, as_drawn=False):
    """Link a to b. orbit 0 = a straight line, unless as_drawn: then it is a 0.5 connection kept as PoB draws it
    (0 between two nodes on one orbit of one group is an arc along that orbit)."""
    a, b = str(a), str(b)
    if a == b or connected(a, b):
        return
    na, nb = nodes[a], nodes[b]
    if orbit == 0 and not as_drawn and na["group"] == nb["group"] and na["orbit"] == nb["orbit"] and na["orbit"] != 0:
        orbit = STRAIGHT
    na.setdefault("connections", []).append({"id": int(b), "orbit": orbit})


def make_node(x, y, ntype, name, stats, icon, status, note, string_id):
    nid = new_id()
    g = new_group(x, y)
    n = {"connections": [], "group": g, "icon": icon, "name": name, "orbit": 0, "orbitIndex": 0, "skill": nid,
         "stats": list(stats), "stringId": string_id}
    if ntype == "notable":
        n["isNotable"] = True
    elif ntype == "keystone":
        n["isKeystone"] = True
    elif ntype == "socket":
        n.update(isJewelSocket=True, icon=socket_template["icon"], name="Jewel Socket", stats=[])
    elif ntype == "attribute":
        n.update(isAttribute=True, icon=attr_template["icon"], name="Attribute", options=copy.deepcopy(attr_template["options"]),
                 stats=list(attr_template["stats"]))
    nodes[str(nid)] = n
    groups[g - 1]["nodes"].append(nid)
    mark(str(nid), status, note)
    return str(nid)


attr_template = next(v for v in nodes.values() if v.get("isAttribute") and on_tree(v))
socket_template = next(v for v in nodes.values() if v.get("isJewelSocket") and on_tree(v))

# 0.5 nodes grouped by icon, for "this new node looks like ..." guesses
by_icon = collections.defaultdict(list)
for k, v in nodes.items():
    if on_tree(v) and v.get("icon"):
        by_icon[(kind(v), v["icon"])].append(k)


def point_in_poly(poly, x, y):
    inside = False
    j = len(poly) - 1
    for i in range(len(poly)):
        xi, yi = poly[i]
        xj, yj = poly[j]
        if (yi > y) != (yj > y) and x < (xj - xi) * (y - yi) / (yj - yi + 1e-12) + xi:
            inside = not inside
        j = i
    return inside


seen_polys = [c["poly"] for c in F["coverage"]]  # every registered view, close-ups included


def seen(x, y):
    return any(point_in_poly(p, x, y) for p in seen_polys)


SEEN_MARGIN = 350  # tree units; the edge strip of each view is visible in the footage but too close to the border to extract


def near_seen(x, y, margin=SEEN_MARGIN):
    """In a seen area or within `margin` of one: no guesses go here, the footage shows what is (and is not) there."""
    if seen(x, y):
        return True
    for r in (margin / 2, margin):
        for i in range(12):
            a = i * math.pi / 6
            if seen(x + r * math.cos(a), y + r * math.sin(a)):
                return True
    return False


# ======================================================================= 1. footage
fn = {n["key"]: n for n in F["nodes"]}
key_to_id = {}
# class starts are drawn as start art, not as a node the detector can find; they always stay
deleted = set(str(i) for i in F["removed"] if not nodes.get(str(i), {}).get("classesStart")) & set(nodes)
type_changed = {}
for n in F["nodes"]:
    if n["status"] == "type" and n["id05"] and str(n["id05"]) in nodes:
        type_changed[str(n["id05"])] = n
        deleted.add(str(n["id05"]))
kept_ids = {str(n["id05"]) for n in F["nodes"] if n["status"] in ("same", "moved") and n["id05"]}
for k in kept_ids & set(type_changed):
    del type_changed[k]
deleted -= kept_ids
# Nodes the Oracle's The Unseen Path reveals are hidden in game, so no footage can show them: they stay as in 0.5
oracle_hidden = {k for k, v in nodes.items() if (v.get("unlockConstraint") or {}).get("ascendancy") == "Oracle"}
deleted -= oracle_hidden
# a node seen twice as a type change only needs one replacement
F["nodes"] = [n for n in F["nodes"] if not (n["status"] == "type" and str(n["id05"]) in kept_ids)]
_dup = set()
for n in list(F["nodes"]):
    if n["status"] == "type":
        if n["id05"] in _dup:
            F["nodes"].remove(n)
        _dup.add(n["id05"])
fn = {n["key"]: n for n in F["nodes"]}

# A "new" notable/keystone whose art matches a 0.5 one that disappeared from the seen area is that node, moved.
claimed = set()
moved_by_art = {}
for n in sorted(F["nodes"], key=lambda n: -(n["icons"][0][1] if n["icons"] else 0)):
    if n["status"] != "new" or n["type"] not in ("notable", "keystone") or not n["icons"] or n.get("k", 1) < ART_MIN_K or n.get("alloc"):
        continue
    best = None
    icon = n["icons"][0][0]
    same_art = by_icon.get((n["type"], icon), [])
    if len(same_art) <= 4:  # only distinctive art identifies a node
        for k in same_art:
            if k in deleted and k not in claimed and k not in type_changed:
                d = math.dist(pos05[k], (n["x"], n["y"]))
                if d < 3000 and (best is None or d < best[1]):
                    best = (0, d, k)
    if best:
        claimed.add(best[2])
        moved_by_art[n["key"]] = best[2]

# A "new" node right next to a vanished 0.5 node of the same type is that node, nudged (its cluster shifted
# more than the matcher allowed for)
NUDGE = {"notable": 230, "keystone": 300, "socket": 160, "small": 110, "attribute": 110}
pairs = []
deleted_by_type = collections.defaultdict(list)
for k in deleted:
    if k in nodes and k not in claimed and k not in type_changed:
        deleted_by_type[kind(nodes[k])].append(k)
for n in F["nodes"]:
    if n["status"] != "new" or n["key"] in moved_by_art:
        continue
    for k in deleted_by_type.get(n["type"], []):
        d = math.dist(pos05[k], (n["x"], n["y"]))
        if d < NUDGE[n["type"]]:
            pairs.append((d, n["key"], k))
pairs.sort()
nudged = {}
taken_keys = set()
for d, key, k in pairs:
    if key in taken_keys or k in claimed:
        continue
    taken_keys.add(key)
    claimed.add(k)
    nudged[key] = k

# Group shifts for kept 0.5 nodes
disp = collections.defaultdict(list)
for n in F["nodes"]:
    if n["status"] in ("same", "moved") and n["id05"] and str(n["id05"]) in nodes:
        k = str(n["id05"])
        px, py = pos05[k]
        disp[nodes[k]["group"]].append((k, n["x"] - px, n["y"] - py, n))
shifted_groups = 0
unshifted = []
for g, lst in disp.items():
    dx = sorted(d[1] for d in lst)[len(lst) // 2]
    dy = sorted(d[2] for d in lst)[len(lst) // 2]
    # Move the whole cluster (with the members and art the footage does not show) only when the footage shows it moved
    # as one: at least two seen members agree on the shift. Otherwise the cluster stays put and each seen member goes
    # to where it was seen.
    members = [m for m in groups[g - 1]["nodes"] if str(m) in nodes and kind(nodes[str(m)]) != "image"]
    agree = sum(1 for d in lst if math.hypot(d[1] - dx, d[2] - dy) <= 30)
    as_one = len(members) == 1 or (agree >= 2 and agree >= 0.5 * len(lst))
    if math.hypot(dx, dy) > 12 and as_one:
        groups[g - 1]["x"] = round(groups[g - 1]["x"] + dx, 2)
        groups[g - 1]["y"] = round(groups[g - 1]["y"] + dy, 2)
        shifted_groups += 1
    else:
        if math.hypot(dx, dy) > 12:
            unshifted.append((g, len(lst), len(members), round(dx), round(dy)))
        dx = dy = 0
    for k, ex, ey, n in lst:
        key_to_id[n["key"]] = k
        rx, ry = ex - dx, ey - dy
        if math.hypot(rx, ry) > 30:
            detach_to(k, n["x"], n["y"])
        dist = math.hypot(ex, ey)
        if dist > MOVED_MIN:
            mark(k, "moved", "Seen in %s, %d units from its 0.5 position%s" % (n["view"], dist, " (%s)" % n["note"] if n.get("note") else ""))
            nodes[k]["predictionFrom"] = [round(pos05[k][0], 1), round(pos05[k][1], 1)]
        elif n["type"] == "notable" and (n.get("icon05_rank") or 0) >= 5 and n["icons"] and n.get("k", 1) >= ART_MIN_K and not n.get("alloc"):
            mark(k, "art", "Seen in %s in the same place, but its art changed (looks like %s), so its stats probably changed too"
                 % (n["view"], os.path.basename(n["icons"][0][0])[:-4]))
        else:
            mark(k, "same", "Seen in %s%s" % (n["view"], " (shifted %d units)" % dist if dist > 25 else ""))

# Image-only nodes (cluster glows) follow their group; drop the glow of clusters that vanished. A cluster whose
# members were all placed one by one (seen, but not moved as one) is still there, so it keeps its glow.
orig_members = collections.defaultdict(list)
for k, v in orig.items():
    if on_tree(v) and kind(v) != "image":
        orig_members[v["group"]].append(k)
for k, v in list(nodes.items()):
    if kind(v) == "image" and on_tree(v) and seen(*pos05[k]):
        alive = [m for m in orig_members[v["group"]] if m in nodes and m not in deleted]
        if not alive:
            deleted.add(k)

# Resurrect nodes identified by art or by position, delete the rest
for key, k in list(moved_by_art.items()) + list(nudged.items()):
    deleted.discard(k)
    n = fn[key]
    detach_to(k, n["x"], n["y"])
    key_to_id[key] = k
    d = math.dist(pos05[k], (n["x"], n["y"]))
    how = "identified by its art" if key in moved_by_art else "nearest node of the same type"
    if d > MOVED_MIN:
        mark(k, "moved", "Moved %d units (%s in %s)" % (d, how, n["view"]))
        nodes[k]["predictionFrom"] = [round(pos05[k][0], 1), round(pos05[k][1], 1)]
    else:
        mark(k, "same", "Seen in %s" % n["view"])
for k in sorted(deleted, key=int):
    if k in nodes:
        v = nodes[k]
        why = "type changed (now a %s)" % type_changed[k]["type"] if k in type_changed else "not in the 1.0 footage"
        drop_node(k, why)


def guess_from_art(n, ntype):
    """Stats/name/icon for an unknown node from the 0.5 node whose art it matches, nearest first."""
    for icon, _ in n["icons"][:3]:
        cands = [k for k in by_icon.get((ntype, icon), [])]
        if cands:
            k = min(cands, key=lambda k: math.dist(pos05[k], (n["x"], n["y"])))
            src = orig[k]
            return src, icon
    return None, None


new_counts = collections.Counter()
for n in F["nodes"]:
    if n["key"] in key_to_id:
        continue
    if n["status"] not in ("new", "type"):
        continue
    t = n["type"]
    note_type = (" (a %s in 0.5)" % kind(orig[str(n["id05"])])) if n["status"] == "type" and str(n["id05"]) in orig else ""
    was = (" replaces 0.5 %s" % orig[str(n["id05"])].get("name")) if n["status"] == "type" and str(n["id05"]) in orig else ""
    if t in ("socket", "attribute"):
        k = make_node(n["x"], n["y"], t, None, [], None, "new",
                      "New %s seen in %s%s%s" % ("jewel socket" if t == "socket" else "attribute node", n["view"], was, " (%s)" % n["note"] if n.get("note") else ""),
                      "predicted_%s_%d" % (t, len(key_to_id)))
    else:
        src, icon = guess_from_art(n, t)
        if src is None:
            src = attr_template if t == "small" else next(v for v in orig.values() if v.get("isNotable"))
            icon = src["icon"]
        label = {"small": "Unknown Passive", "notable": "Unknown Notable", "keystone": "Unknown Keystone"}[t]
        name = "%s (%s?)" % (label, src.get("name")) if t != "small" else src.get("name")
        k = make_node(n["x"], n["y"], t, name, src.get("stats", []), icon, "new",
                      "New %s seen in %s%s. Stats are a guess copied from %s, whose art it looks like"
                      % (t if t != "small" else "passive", n["view"], was, src.get("name")),
                      "predicted_%s_%d" % (t, len(key_to_id)))
    key_to_id[n["key"]] = k
    new_counts[t] += 1

# Stats the user set by hand on new nodes (spec.NODE_STAT_OVERRIDES)
for fkey, stats in getattr(spec, "NODE_STAT_OVERRIDES", {}).items():
    v = nodes[key_to_id[fkey]]
    v["stats"] = list(stats)
    v["name"] = "Unknown Notable" if v.get("isNotable") else v.get("name")
    v["predictionNote"] = re.sub(r"\. Stats are a guess copied from .*$", "", v.get("predictionNote", "")) + ". Stats set by hand: " + " / ".join(stats)

# Connections inside the seen areas come from the footage
governed = set(key_to_id.values())
for k in governed:
    v = nodes[k]
    v["connections"] = [c for c in v.get("connections", []) if str(c["id"]) not in governed]
# (a 0.5 node the footage gave no verdict on - outside the views, in the margin of a frame, or never drawn in game -
# keeps its 0.5 connections, including those to nodes the footage does govern)
orig_conn = {}
for k, v in orig.items():
    for c in v.get("connections", []):
        orig_conn[frozenset((k, str(c["id"])))] = (k, c["orbit"])
n_edges = 0
for e in F["edges"]:
    a, b, o = e[0], e[1], e[2]
    if a not in key_to_id or b not in key_to_id:
        continue
    ia, ib = key_to_id[a], key_to_id[b]
    oc = orig_conn.get(frozenset((ia, ib)))
    # a 0.5 connection the footage confirmed keeps its 0.5 shape; one that was traced or corrected by hand uses the traced shape
    kept_as_is = len(e) < 4 or e[3] == "prior"
    if oc and kept_as_is and nodes[ia]["group"] == orig[ia]["group"] and nodes[ib]["group"] == orig[ib]["group"]:
        src, orbit = oc
        connect(src, ib if src == ia else ia, orbit, as_drawn=True)
    else:
        connect(ia, ib, o)
    n_edges += 1
# Links between a footage node and a 0.5 node the footage has no verdict on (review corrections)
for key, i, o in F.get("links05", []):
    if key in key_to_id and str(i) in nodes:
        connect(key_to_id[key], str(i), o)
log.append("footage  %d nodes re-identified by position; " % len(nudged) + "%d groups shifted, %d nodes moved by art, %d 0.5 nodes removed, new %s, %d connections from footage  [seen: %s]"
           % (shifted_groups, len(moved_by_art), len([g for g in removed_ghosts]), dict(new_counts), n_edges, "; ".join(F.get("views", []))))

# ======================================================================= 2. close-ups
spoiled = {}


def nearest_node(x, y, kinds, limit):
    best = None
    for k, v in nodes.items():
        if on_tree(v) and kind(v) in kinds:
            d = math.dist(pos(v), (x, y))
            if d < limit and (best is None or d < best[0]):
                best = (d, k)
    return best[1] if best else None


tooltip_log = collections.Counter()
for m in F["manual"]:
    if m["kind"] == "tooltip":
        # A tooltip hovered on the tree (Act 5 demo): the footage says which node, spec.TOOLTIPS gives the exact text
        entry = next(e for e in spec.TOOLTIPS if e["name"] == m["name"])
        kinds = {"notable": ("notable", "keystone"), "keystone": ("keystone", "notable"), "small": ("small", "attribute"),
                 "attribute": ("attribute", "small")}[entry["kind"]]
        k = nearest_node(m["x"], m["y"], kinds, 90)
        if k is None:
            raise SystemExit("no %s at (%d, %d) for the %s tooltip" % (entry["kind"], m["x"], m["y"], m["name"]))
        n = nodes[k]
        was = orig.get(k)
        unchanged = was is not None and was.get("name") == m["name"] and sorted(was.get("stats", [])) == sorted(entry["stats"])
        where = "Tooltip shown in the Act 5 demo (%s)" % m["evidence"]
        if unchanged:
            n["predictionNote"] = (n.get("predictionNote", "") + ". " if n.get("predictionNote") else "") + where + ": same as in 0.5"
            if not n.get("predictionStatus"):
                n["predictionStatus"] = "same"
            tooltip_log["confirmed unchanged"] += 1
        else:
            if was is not None and was.get("name") == m["name"]:
                note = "%s. Stats changed from 0.5 (%s)" % (where, " / ".join(was.get("stats", [])))
                tooltip_log["with changed stats"] += 1
            elif was is not None and sorted(was.get("stats", [])) == sorted(entry["stats"]):
                note = "%s. Renamed from 0.5 %s; its stats are unchanged" % (where, was.get("name"))
                tooltip_log["renamed"] += 1
            elif was is not None and kind(was) == entry["kind"]:
                note = "%s. Replaces 0.5 %s (%s)" % (where, was.get("name"), " / ".join(was.get("stats", [])))
                tooltip_log["replacing a 0.5 node"] += 1
            else:
                note = where
                tooltip_log["on a new node"] += 1
            # a node the footage found away from its 0.5 spot keeps that part of its note
            seen_note = n.get("predictionNote") if n.get("predictionStatus") == "moved" else None
            n["name"] = m["name"]
            n["stats"] = list(entry["stats"])
            n.pop("recipe", None)
            if entry["kind"] in ("notable", "keystone"):
                n["stringId"] = "predicted_" + re.sub(r"\W+", "_", m["name"].lower())
            mark(k, "spoiled", note + (". " + seen_note if seen_note else ""))
        spoiled[m["name"]] = k
        continue
    # a name read off the footage that the patch notes later changed is the spec entry's footage_name
    entry = next((e for e in spec.NOTABLES + spec.KEYSTONES if m["name"] in (e["name"], e.get("footage_name"))), None)
    if m["kind"] == "replace":
        # the tooltip sat on a node that exists in 0.5; if the footage re-identified that spot, take the notable there
        k = str(m["id05"])
        if k not in nodes:
            k = nearest_node(pos05[k][0], pos05[k][1], ("notable",), 200)
        old = orig[str(m["id05"])]["name"]
        nodes[k]["name"] = m["name"]
        nodes[k]["stats"] = list(entry["stats"])
        nodes[k].pop("recipe", None)
        mark(k, "spoiled", "Tooltip shown in the keynote (%s). Replaces 0.5 %s" % (m["evidence"], old))
        spoiled[m["name"]] = k
    else:
        t = m["kind"]
        stats = entry.get("stats") or orig[str(entry["stats_from"])]["stats"]
        icon = orig[str(entry["icon_from"] if entry.get("icon_from") else entry["anchor"])]["icon"]
        name = entry["name"]
        renamed = ". The 1.0 patch notes name it %s and give its text (seen as %s)" % (name, m["name"]) if name != m["name"] else ""
        k = nearest_node(m["x"], m["y"], ("notable", "keystone"), 160)
        if k is not None:
            n = nodes[k]
            n.update(name=name, stats=list(stats), icon=icon, stringId="predicted_" + re.sub(r"\W+", "_", name.lower()))
            n.pop("isNotable", None)
            n.pop("isKeystone", None)
            n.pop("recipe", None)
            n["isKeystone" if t == "keystone" else "isNotable"] = True
            mark(k, "spoiled", "Tooltip shown on the tree in the keynote (%s)%s" % (m["evidence"], renamed))
        else:
            k = make_node(m["x"], m["y"], t, name, stats, icon, "spoiled", "Tooltip shown on the tree in the keynote (%s)%s" % (m["evidence"], renamed),
                          "predicted_" + re.sub(r"\W+", "_", name.lower()))
            link = nearest_node(m["x"], m["y"], ("small", "attribute", "notable"), 900)
            if link:
                connect(k, link)
        if entry.get("flavourText"):
            nodes[k]["flavourText"] = entry["flavourText"]
        spoiled[name] = k
    log.append("closeup  %-26s [%s]" % (entry["name"] if entry else m["name"], m["evidence"]))

if tooltip_log:
    log.append("tooltips %d hovered in the Act 5 demo: %s  [seen, G 0:00:13-0:00:36]"
               % (sum(tooltip_log.values()), ", ".join("%d %s" % (v, k) for k, v in sorted(tooltip_log.items()))))

# ======================================================================= 3. spec items not placed by the footage
cur_pos = {}


def refresh_positions():
    cur_pos.clear()
    for k, v in nodes.items():
        if on_tree(v):
            cur_pos[k] = pos(v)


def clearance(p):
    return min(math.hypot(p[0] - q[0], p[1] - q[1]) for q in cur_pos.values())


def segment_dist(q, a, b):
    dx, dy = b[0] - a[0], b[1] - a[1]
    t = max(0.0, min(1.0, ((q[0] - a[0]) * dx + (q[1] - a[1]) * dy) / (dx * dx + dy * dy or 1)))
    return math.hypot(q[0] - a[0] - t * dx, q[1] - a[1] - t * dy)


def edge_clear(p):
    best = 1e18
    for k, v in nodes.items():
        if k not in cur_pos:
            continue
        for c in v.get("connections", []):
            q = cur_pos.get(str(c["id"]))
            if q:
                best = min(best, segment_dist(p, cur_pos[k], q))
    return best


def resolve_anchor(a):
    """Where to put a guessed node themed after 0.5 node a: a itself if it survived outside the seen area,
    otherwise the nearest surviving notable outside it (the footage shows the spot near a has no such node)."""
    a = str(a)
    if a in nodes and not near_seen(*cur_pos[a]):
        return a
    p = cur_pos.get(a, pos05[a])
    if all(near_seen(*q) for q in cur_pos.values()):
        raise SystemExit("no unseen area left and no unidentified node to take for anchor %s" % a)
    return min((k for k, v in nodes.items() if on_tree(v) and v.get("isNotable") and not near_seen(*cur_pos[k])), key=lambda k: math.dist(cur_pos[k], p))


def anchor_pos(a):
    a = str(a)
    return cur_pos[a] if a in cur_pos else pos05[a]


def claim_unknown(a, ntype, maxd=3000, near=None):
    """Since the poe2db whole-tree screenshot every spot of the tree is seen, so there is no free unseen spot to invent a node in.
    A notable or keystone known from a tooltip or the talks is then most likely one of the new nodes of that kind that
    nothing identifies yet: take the nearest one to the anchor's theme cluster."""
    p = near or anchor_pos(a)
    cands = [k for k, v in nodes.items() if on_tree(v) and v.get("predictionStatus") == "new" and kind(v) == ntype
             and str(v.get("name", "")).startswith("Unknown")]
    if not cands:
        return None
    k = min(cands, key=lambda k: math.dist(cur_pos[k], p))
    return k if math.dist(cur_pos[k], p) <= maxd else None


def place_guess(anchor, gaps):
    """Nearest free, unseen spot around the anchor, plus the unseen node to link it to (short, unobstructed link)."""
    ap = cur_pos[anchor]
    for min_gap, edge_gap in gaps:
        for r in (300, 400, 500, 650, 800, 1000, 1300, 1600, 2000, 2500, 3000, 3600):
            for step in range(24):
                ang = step * math.pi / 12
                p = (ap[0] + math.sin(ang) * r, ap[1] - math.cos(ang) * r)
                if near_seen(*p) or clearance(p) < min_gap or edge_clear(p) < edge_gap:
                    continue
                targets = sorted((math.dist(p, q), k) for k, q in cur_pos.items()
                                 if not seen(*q) and kind(nodes[k]) in ("small", "notable", "attribute"))[:6]
                for d, t in targets:
                    if d > 750:
                        break
                    if not any(segment_dist(q, p, cur_pos[t]) < 90 for kk, q in cur_pos.items() if kk != t):
                        return p, t
    return None, None


refresh_positions()
from_text = {}  # name -> node, for spec notables/keystones (1.0 text: the patch-note rules leave them alone)
for entry in spec.NOTABLES:
    if entry["name"] in spoiled:
        continue
    k = claim_unknown(entry["anchor"], "notable")
    if k is not None:
        n = nodes[k]
        n.update(name=entry["name"], stats=list(entry["stats"]), icon=orig[str(entry["anchor"])]["icon"])
        mark(k, "guess", (entry.get("note", "Tooltip shown in the keynote (%s)") % (entry["evidence"],)) + ". Assigned to the nearest unidentified new notable"
                         " to the 0.5 %s cluster; which node it is, is a guess" % orig[str(entry["anchor"])]["name"])
        log.append("notable  %-26s on the unidentified new notable at (%d, %d), nearest to %s  [%s]"
                   % (entry["name"], cur_pos[k][0], cur_pos[k][1], orig[str(entry["anchor"])]["name"], entry["evidence"]))
        from_text[entry["name"]] = k
        continue
    anchor = resolve_anchor(entry["anchor"])
    best, target = place_guess(anchor, ((210, 130), (180, 100), (150, 80)))
    if best is None:
        raise SystemExit("no free slot near %s for %s" % (nodes[anchor]["name"], entry["name"]))
    k = make_node(best[0], best[1], "notable", entry["name"], entry["stats"], nodes[anchor]["icon"], "guess",
                  entry.get("note", "Tooltip shown in the keynote (%s) but not on the tree") % (entry["evidence"],)
                  + "; placed as a guess near the 0.5 %s cluster" % nodes[anchor]["name"],
                  "predicted_" + re.sub(r"\W+", "_", entry["name"].lower()))
    connect(k, target)
    cur_pos[k] = best
    from_text[entry["name"]] = k
    log.append("notable  %-26s near %s (guessed spot, linked to %s)  [%s]" % (entry["name"], nodes[anchor]["name"], nodes[target]["name"], entry["evidence"]))

def swap_places(a, b):
    """Node a takes node b's place in the tree (position and links) and b takes a's."""
    na, nb = nodes[a], nodes[b]
    for f in ("group", "orbit", "orbitIndex"):
        na[f], nb[f] = nb[f], na[f]
    for n, other in ((na, b), (nb, a)):
        g = groups[n["group"] - 1]
        g["nodes"] = [int(n["skill"]) if str(m) == other else m for m in g["nodes"]]
    swap = {a: b, b: a}
    for v in nodes.values():
        for c in v.get("connections", []):
            if str(c["id"]) in swap:
                c["id"] = int(swap[str(c["id"])])
    na["connections"], nb["connections"] = nb.get("connections", []), na.get("connections", [])
    for n in (na, nb):
        n["connections"] = [c for c in n["connections"] if str(c["id"]) != str(n["skill"])]
    cur_pos[a], cur_pos[b] = pos(na), pos(nb)


def place_free(p, gaps=((260, 110), (220, 90), (180, 70))):
    """Nearest free spot around p anywhere on the tree (seen or not), plus a passive to link it to with a short,
    unobstructed line. For nodes the official notes require where the footage shows none."""
    for min_gap, edge_gap in gaps:
        for r in (0, 250, 350, 450, 600, 750, 900, 1100, 1300, 1600, 2000):
            for step in range(1 if r == 0 else 24):
                ang = step * math.pi / 12
                q = (p[0] + math.sin(ang) * r, p[1] - math.cos(ang) * r)
                if clearance(q) < min_gap or edge_clear(q) < edge_gap:
                    continue
                targets = sorted((math.dist(q, c), k) for k, c in cur_pos.items() if kind(nodes[k]) in ("small", "notable", "attribute"))[:6]
                for d, t in targets:
                    if d > 700:
                        break
                    if not any(segment_dist(c, q, cur_pos[t]) < 90 for kk, c in cur_pos.items() if kk != t):
                        return q, t
    return None, None


def relocate_keystone(k, near, why):
    """Leave an "Unknown Keystone" on keystone k's footage spot (taking over its group slot and links) and move k to a free spot."""
    n = nodes[k]
    ph = str(new_id())
    nodes[ph] = {"connections": [c for c in n.get("connections", [])], "group": n["group"], "icon": n["icon"], "isKeystone": True,
                 "name": "Unknown Keystone (%s?)" % n["name"], "orbit": n["orbit"], "orbitIndex": n["orbitIndex"], "skill": int(ph),
                 "stats": list(n.get("stats", [])), "stringId": "predicted_keystone_%s" % ph}
    g = groups[n["group"] - 1]
    g["nodes"] = [int(ph) if str(m) == k else m for m in g["nodes"]]
    for v in nodes.values():
        for c in v.get("connections", []):
            if str(c["id"]) == k:
                c["id"] = int(ph)
    mark(ph, "new", (n.get("predictionNote", "") + ". " if n.get("predictionNote") else "") + "Keystone seen here; the footage pass took it for %s" % n["name"])
    was = cur_pos[k]
    cur_pos[ph] = was
    del cur_pos[k]
    q, t = place_free(near)
    if q is None:
        raise SystemExit("no free spot near %s for %s" % (near, n["name"]))
    g2 = new_group(*q)
    groups[g2 - 1]["nodes"].append(int(k))
    n["group"], n["orbit"], n["orbitIndex"], n["connections"] = g2, 0, 0, []
    connect(k, t)
    cur_pos[k] = pos(n)
    n["predictionFrom"] = [round(pos05[k][0], 1), round(pos05[k][1], 1)]
    mark(k, "guess", why)
    log.append("keystone %-26s moved from the footage spot (%d, %d) to a guessed free spot (%d, %d), linked to %s  [guess]"
               % (n["name"], was[0], was[1], q[0], q[1], nodes[t].get("name")))


for nid, near, why in getattr(spec, "KEYSTONE_RELOCATE", []):
    relocate_keystone(str(nid), near, why)

for nid, (x, y), why in getattr(spec, "KEYSTONE_SWAPS", []):
    a = str(nid)
    b = min((k for k, v in nodes.items() if on_tree(v) and kind(v) == "keystone" and str(v.get("name", "")).startswith("Unknown")),
            key=lambda k: math.dist(cur_pos[k], (x, y)))
    assert math.dist(cur_pos[b], (x, y)) < 300, (nid, cur_pos[b])
    was = cur_pos[a]
    swap_places(a, b)
    mark(a, "guess", why)
    log.append("keystone %-26s moved from (%d, %d) to the unidentified new keystone at (%d, %d)  [guess]" % (nodes[a]["name"], was[0], was[1], cur_pos[a][0], cur_pos[a][1]))

for entry in spec.KEYSTONES:
    if entry["name"] in spoiled:
        continue
    stats = list(entry["stats"]) if "stats" in entry else list(orig[str(entry["stats_from"])]["stats"])
    k = claim_unknown(entry["anchor"], "keystone", 300 if entry.get("claim_near") else 6000, entry.get("claim_near"))
    if k is not None:
        n = nodes[k]
        n.update(name=entry["name"], stats=stats, icon=orig[str(entry["icon_from"])]["icon"])
        if entry.get("flavourText"):
            n["flavourText"] = entry["flavourText"]
        mark(k, "guess", "Keystone from the %s. Assigned to the nearest unidentified new keystone to %s;"
                         " which keystone it is, is a guess" % (entry["evidence"], "the position the notes give" if entry.get("claim_near") else orig[str(entry["anchor"])]["name"]))
        from_text[entry["name"]] = k
        log.append("keystone %-26s on the unidentified new keystone at (%d, %d), nearest to %s  [%s]"
                   % (entry["name"], cur_pos[k][0], cur_pos[k][1], orig[str(entry["anchor"])]["name"], entry["evidence"]))
        continue
    anchor = resolve_anchor(entry["anchor"])
    best, target = place_guess(anchor, ((260, 110),))
    if best is None:
        raise SystemExit("no room for keystone %s" % entry["name"])
    k = make_node(best[0], best[1], "keystone", entry["name"], stats, orig[str(entry["icon_from"])]["icon"], "guess",
                  "Mentioned in the keynote/creator panel (%s); placement near %s is a guess" % (entry["evidence"], nodes[anchor]["name"]),
                  "predicted_keystone_" + re.sub(r"\W+", "_", entry["name"].lower()))
    if entry.get("flavourText"):
        nodes[k]["flavourText"] = entry["flavourText"]
    connect(k, target)
    cur_pos[k] = best
    log.append("keystone %-26s near %s (guessed spot, linked to %s)  [%s]" % (entry["name"], nodes[anchor]["name"], nodes[target]["name"], entry["evidence"]))

for nid, entry in spec.REWORKS.items():
    k = str(nid)
    n = nodes[k]
    log.append("rework   %-26s %s -> %s  [%s]" % (n["name"], " / ".join(n["stats"]), " / ".join(entry["stats"]), entry["evidence"]))
    n["stats"] = list(entry["stats"])
    if n.get("predictionStatus") == "guess":  # moved by guess as well: keep that note
        n["predictionNote"] += ". Reworked: %s" % entry["evidence"]
    else:
        mark(k, "rule", "Reworked: %s" % entry["evidence"])

# ======================================================================= 4. rules
CRIT_LINE = re.compile(r"Critical Hit Chance")
KEEP_CRIT = re.compile(r"^(Enemies|Hits have|Hits against you)|reduced Critical Hit Chance|gain Critical Hit Chance as they travel|equal to their Critical Hit Chance")


def crit_to_damage(s):
    """Rewrite a crit-chance line as the matching crit-damage line, or None if there is no clean equivalent."""
    m = re.match(r"^(Minions have |Invocated Spells have |Projectiles have |Allies in your Presence have )?(\d+)% increased (Ballista |Melee |Attack )?Critical Hit Chance(.*)$", s)
    if not m:
        return None
    who, val, kind_, rest = m.groups()
    rest = {" for Attacks": " for Attack Damage", " for Spells": " for Spell Damage"}.get(rest, rest)
    if kind_ == "Attack ":
        kind_, rest = "", rest + " for Attack Damage" if not rest else rest
    return "%s%s%% increased %sCritical Damage Bonus%s" % (who or "", val, kind_ or "", rest)


if spec.REMOVE_CRIT_CHANCE:
    removed_lines = converted = 0
    for k, n in nodes.items():
        if not on_tree(n) or n.get("isJewelSocket") or n.get("isKeystone") or n.get("predictionStatus") == "spoiled":
            continue
        stats = n.get("stats", [])
        if any(s[:1].islower() or re.search(r"(:|up to|affected)$", s) for s in stats):
            continue
        crit = [s for s in stats if CRIT_LINE.search(s) and not KEEP_CRIT.search(s)]
        if not crit:
            continue
        rest = [s for s in stats if s not in crit]
        if rest:
            n["stats"] = rest
            removed_lines += len(crit)
        else:
            new = [s for s in (crit_to_damage(s) for s in crit) if s]
            if not new:
                continue
            n["stats"] = new
            converted += 1
            n["name"] = n["name"].replace("Critical Hit Chance", "Critical Damage").replace("Critical Chance", "Critical Damage")
        if not n.get("predictionStatus") or n["predictionStatus"] == "same":
            mark(k, "rule", (n.get("predictionNote", "") + ". " if n.get("predictionNote") else "") + "Crit chance removed from the tree (said, Day2 6:10:20)")
    log.append("crit     removed %d Critical Hit Chance lines from mixed nodes; turned %d crit-chance-only nodes into Critical Damage Bonus  [said, Day2 6:10:20]" % (removed_lines, converted))

# The 1.0 patch notes ("Passive Skill Tree Changes"): named notables, then rules over every other main-tree line. Nodes whose 1.0
# text was read (tooltips, close-ups, spec notables/keystones) already show it and are left alone.
def notes_mark(k, note, status="rule"):
    n = nodes[k]
    n["predictionNote"] = (n["predictionNote"] + ". " if n.get("predictionNote") else "") + "%s: %s" % (spec.PATCH_NOTES, note)
    # a node seen moved keeps "moved"; one only seen in place (or unseen) shows the rule
    if not n.get("predictionStatus") or n["predictionStatus"] in ("same", "art") or status == "spoiled" and n["predictionStatus"] in ("rule", "new"):
        n["predictionStatus"] = status


notes_counts = collections.Counter()
read_text = set(spoiled.values()) | set(from_text.values())
named = set()
for k, n in nodes.items():
    if not on_tree(n) or k in read_text or kind(n) not in ("notable", "small"):
        continue
    m = re.match(r"^(?:Unknown Notable \((.+)\?\)|(.+))$", n.get("name") or "")
    base = m.group(1) or m.group(2)
    ch = spec.NOTABLE_CHANGES.get(base)
    if not ch or kind(n) != "notable":
        continue
    was = list(n.get("stats", []))
    if "stats" in ch:
        new = list(ch["stats"])
    else:
        missing = [s for s in ch.get("replace", {}) if s not in was]
        assert not missing or base == "Arcane Mixtures" and missing == ["Mana Flasks gain 0.1 charges per Second"], (k, base, missing)
        new = [ch["replace"].get(s, s) if s in ch.get("replace", {}) else s for s in was]
        new = [s for s in new if s is not None] + list(ch.get("add", []))
    n["stats"] = new
    n.pop("recipe", None)
    named.add(k)
    notes_counts["named " + base] += 1
    notes_mark(k, "the %s notable (%s) now has: %s (was: %s)" % (ch["notes"], base, " / ".join(new), " / ".join(was)),
               "spoiled" if not n.get("name", "").startswith("Unknown") else "rule")
log.append("notes    %d notables named in the 1.0 patch notes changed (%d of them unidentified copies of a named one): %s  [%s]"
           % (len(named), sum(1 for k in named if nodes[k]["name"].startswith("Unknown")),
              ", ".join(sorted("%s=%s" % (b, spec.NOTABLE_CHANGES[b]["notes"]) for b in {re.sub(r"^Unknown Notable \((.+)\?\)$", r"\1", nodes[k]["name"]) for k in named})),
              spec.PATCH_NOTES))
_hit = {re.sub(r"^Unknown Notable \((.+)\?\)$", r"\1", nodes[k]["name"]) for k in named}
for b in sorted(set(spec.NOTABLE_CHANGES) - _hit - set(from_text)):  # spec.NOTABLES entries already carry the 1.0 text
    log.append("notes    %s (%s in the notes) is not on the predicted tree, so its change has no node  [%s]" % (b, spec.NOTABLE_CHANGES[b]["notes"], spec.PATCH_NOTES))


def stand_in_for(rule, m, nkind):
    si = rule["stand_in"]
    if m.lastindex and m.group(1) in si:
        si = si[m.group(1)]
    return si[nkind]


for i, rule in enumerate(spec.STAT_RULES):
    pat = re.compile(rule["match"])
    changed = lines = stood_in = 0
    for k, n in nodes.items():
        if not on_tree(n) or k in read_text or k in named or kind(n) not in rule["kinds"]:
            continue
        stats = n.get("stats", [])
        if rule.get("with") and not any(re.search(rule["with"], s) for s in stats):
            continue
        new, hit, last = [], False, None
        for s in stats:
            m = pat.search(s)
            if not m:
                new.append(s)
                continue
            hit, last = True, m
            lines += 1
            if rule["to"] is None:
                continue
            new.append(pat.sub(rule["to"], s) if isinstance(rule["to"], str) else rule["to"](m))
        if not hit:
            continue
        note = rule["note"]
        if not new:
            new = [stand_in_for(rule, last, kind(n))]
            stood_in += 1
            note += "; what replaced it is not given, so '%s' stands in (a guess)" % new[0]
        note += " (was: %s)" % " / ".join(stats)
        n["stats"] = new
        n.pop("recipe", None)
        changed += 1
        notes_mark(k, note)
    notes_counts["rule %d" % i] = changed
    log.append("notes    rule %-2d %3d nodes, %3d lines%s: %s  [%s]" % (i + 1, changed, lines, ", %d stand-ins" % stood_in if stood_in else "", rule["note"], spec.PATCH_NOTES))

# The first two Small Passives at the Monk start
ms = spec.MONK_START_SMALLS
start = next(k for k, v in nodes.items() if ms["start"] in (v.get("classesStart") or []))
adj1 = collections.defaultdict(set)
for k, v in nodes.items():
    for c in v.get("connections", []):
        adj1[k].add(str(c["id"]))
        adj1[str(c["id"])].add(k)
monk, frontier = [], [start]
while frontier and len(monk) < ms["count"]:
    nxt = []
    for k in frontier:
        for o in sorted(adj1[k]):
            if o in nodes and o not in monk and kind(nodes[o]) == "small" and nodes[o].get("stats") == [ms["from"]]:
                monk.append(o)
                nxt.append(o)
    frontier = nxt
assert len(monk) == ms["count"], monk
for k in monk:
    nodes[k]["stats"] = [ms["to"]]
    nodes[k]["name"] = "Attack Damage"
    notes_mark(k, "the first two Small Passives at the Monk start now grant %s (was %s)" % (ms["to"], ms["from"]))
log.append("notes    Monk start: %d small passives now %s (was %s)  [%s]" % (len(monk), ms["to"], ms["from"], spec.PATCH_NOTES))

flask_effect = 0
for k, n in nodes.items():
    if on_tree(n) and k not in read_text and kind(n) in ("small", "notable") and any(re.search(spec.FLASK_EFFECT_MATCH, s) for s in n.get("stats", [])):
        flask_effect += 1
        notes_mark(k, spec.FLASK_EFFECT_NOTE)
log.append("notes    %d nodes with bonuses during Flask Effect annotated (now a fixed duration, not given)  [%s]" % (flask_effect, spec.PATCH_NOTES))

# Jewel sockets. The footage shows sockets inside clusters. Of the 0.5 highway sockets, the keynote shows some as attribute
# nodes and some still as sockets; the Act 5 demo, a later build, shows only attribute nodes (spec.HIGHWAY_SOCKETS_UNSEEN).
refresh_positions()
hw_kept = [k for k, v in orig.items() if on_tree(v) and v.get("isJewelSocket") and v.get("name") == "Jewel Socket"
           and k in nodes and nodes[k].get("isJewelSocket") and nodes[k].get("predictionStatus") in ("same", "moved", "art")]
hw_unseen = [k for k, v in orig.items() if on_tree(v) and v.get("isJewelSocket") and v.get("name") == "Jewel Socket"
             and k in nodes and nodes[k].get("isJewelSocket") and nodes[k].get("predictionStatus") is None]
hw_gone = [g for g in removed_ghosts if g["type"] == "socket" and g["name"] == "Jewel Socket"]
for k in hw_kept:
    nodes[k]["predictionNote"] = ((nodes[k].get("predictionNote", "") + ". " if nodes[k].get("predictionNote") else "")
                                  + "0.5 highway jewel socket, still a socket in the keynote footage. The Act 5 demo, a later build, shows the"
                                  " north-east highway socket as an attribute node, so this one may be gone by then too")
hw_ruled = []
if getattr(spec, "HIGHWAY_SOCKETS_UNSEEN", "keep") == "attribute":
    for k in hw_unseen:
        n = nodes[k]
        n.pop("isJewelSocket", None)
        n.update(isAttribute=True, icon=attr_template["icon"], name="Attribute", options=copy.deepcopy(attr_template["options"]),
                 stats=list(attr_template["stats"]))
        mark(k, "rule", "0.5 highway jewel socket that no footage shows. Predicted to be an attribute node: every highway socket the"
                        " Act 5 demo shows is one, including one the keynote still showed as a socket (seen, G 0:00:13-0:00:37)")
    hw_ruled, hw_unseen = hw_unseen, []

main = [k for k, v in nodes.items() if on_tree(v) and kind(v) != "image"]
seen_nodes = [k for k in main if seen(*cur_pos[k])]
seen_sockets = [k for k in seen_nodes if nodes[k].get("isJewelSocket") and nodes[k].get("name") == "Jewel Socket"]
unseen_nodes = [k for k in main if not near_seen(*cur_pos[k])]
sockets_now = [k for k in main if nodes[k].get("isJewelSocket") and nodes[k].get("name") == "Jewel Socket"]
density = len(seen_sockets) / max(1, len(seen_nodes))
# "around 60 sockets" (said) for the whole tree; the footage density alone would give fewer, so the dev count wins
want = max(0, spec.TARGET_SOCKETS - len(sockets_now))

adj = collections.defaultdict(set)
for k, v in nodes.items():
    for c in v.get("connections", []):
        adj[k].add(str(c["id"]))
        adj[str(c["id"])].add(k)
members = collections.defaultdict(list)
for k in unseen_nodes:
    members[nodes[k]["group"]].append(k)
candidates = []
for g, ks in members.items():
    vs = [nodes[k] for k in ks]
    if len(ks) < 5 or not any(v.get("isNotable") for v in vs):
        continue
    if any(v.get("classesStart") or v.get("isJewelSocket") or v.get("isKeystone") or v.get("predictionStatus") in ("spoiled", "guess") for v in vs):
        continue
    small = [k for k in ks if kind(nodes[k]) == "small"]
    if not small:
        continue
    gx, gy = groups[g - 1]["x"], groups[g - 1]["y"]
    pick = max(small, key=lambda k: (len(adj[k]), -math.hypot(cur_pos[k][0] - gx, cur_pos[k][1] - gy)))
    candidates.append((g, pick, (gx, gy)))
taken = [cur_pos[k] for k in sockets_now]
chosen = []
for _ in range(want):
    if not candidates:
        break
    best = max(candidates, key=lambda c: min((math.dist(c[2], p) for p in taken), default=1e18))
    candidates.remove(best)
    chosen.append(best)
    taken.append(best[2])
for g, k, _ in chosen:
    n = nodes[k]
    nodes[k] = {"connections": n.get("connections", []), "group": n["group"], "icon": socket_template["icon"], "isJewelSocket": True,
                "name": "Jewel Socket", "orbit": n["orbit"], "orbitIndex": n["orbitIndex"], "skill": int(k), "stats": [],
                "stringId": "predicted_jewel_slot_" + k}
    mark(k, "guess", "Guessed jewel socket (replaces the small passive %s). Outside the footage, sockets are spread over clusters at the density seen inside it" % n.get("name"))
# The whole tree is seen now, so sockets still missing from the stated count (the footage missed them) are added as new nodes
# "behind Notables" (official 1.0 notes): behind the notable farthest from every socket, pointing away from the tree's centre.
behind = []
refresh_positions()
for _ in range(want - len(chosen)):
    taken = [cur_pos[k] for k, v in nodes.items() if on_tree(v) and v.get("isJewelSocket") and v.get("name") == "Jewel Socket"]
    cands = sorted(((min(math.dist(cur_pos[k], p) for p in taken), k) for k, v in nodes.items()
                    if on_tree(v) and kind(v) == "notable" and not v.get("ascendancyName") and len(adj[k]) <= 2
                    and math.hypot(*cur_pos[k]) > 3000), reverse=True)
    spot = None
    for _, a in cands:
        ax, ay = cur_pos[a]
        out = math.atan2(ax, -ay)  # angle as the tree measures it: 0 = up, clockwise
        for r in (220, 280, 340, 420):
            for da in (0, 20, -20, 40, -40, 60, -60):
                ang = out + math.radians(da)
                q = (ax + math.sin(ang) * r, ay - math.cos(ang) * r)
                if clearance(q) >= 170 and edge_clear(q) >= 70 and not any(segment_dist(c, q, cur_pos[a]) < 90 for kk, c in cur_pos.items() if kk != a):
                    spot = (q, a)
                    break
            if spot:
                break
        if spot:
            break
    if not spot:
        break
    q, a = spot
    k = make_node(q[0], q[1], "socket", None, [], None, "guess",
                  "Guessed jewel socket: the official 1.0 notes give 63 sockets 'appearing behind Notables', the footage shows %d; added"
                  " behind %s, the notable farthest from any socket" % (len(sockets_now), nodes[a].get("name")),
                  "predicted_jewel_slot_behind_%d" % len(behind))
    connect(k, a)
    cur_pos[k] = q
    adj[k].add(a)
    adj[a].add(k)
    behind.append(k)
    log.append("sockets  guessed socket behind %s at (%d, %d)  [official 1.0 notes: 63 sockets]" % (nodes[a].get("name"), q[0], q[1]))
sockets = sorted(int(k) for k, v in nodes.items() if on_tree(v) and v.get("isJewelSocket"))
tree["jewelSlots"] = sockets
sockets = [k for k in sockets if nodes[str(k)].get("name") == "Jewel Socket"]
log.append("sockets  %d seen in the footage (1 per %d nodes there, which would mean ~%d overall), %d guessed elsewhere to reach the stated ~%d; "
           "0.5 highway sockets: %d seen replaced (attribute node or gone), %d still a socket in the keynote only, %d not shown and predicted to be "
           "attribute nodes, %d not shown and left as in 0.5; %d in total  [seen + said, Day1 2:57:05; seen, Act 5 demo G 0:00:13-0:00:37]"
           % (len(seen_sockets), round(1 / density) if density else 0, round(density * len(main)), len(chosen), spec.TARGET_SOCKETS, len(hw_gone), len(hw_kept),
              len(hw_ruled), len(hw_unseen), len(sockets)))

# ======================================================================= connectivity
refresh_positions()
adj = collections.defaultdict(set)
for k, v in nodes.items():
    for c in v.get("connections", []):
        if str(c["id"]) in nodes:
            adj[k].add(str(c["id"]))
            adj[str(c["id"])].add(k)
starts = [k for k, v in nodes.items() if v.get("classesStart")]
reach = set(starts)
todo = list(starts)
while todo:
    k = todo.pop()
    for o in adj[k]:
        if o not in reach and on_tree(nodes[o]):
            reach.add(o)
            todo.append(o)
# nodes that are deliberately unconnected in 0.5 (e.g. Sinister Jewel Sockets granted by Voices) stay that way
orig_adj = collections.defaultdict(set)
for k, v in orig.items():
    for c in v.get("connections", []):
        orig_adj[k].add(str(c["id"]))
        orig_adj[str(c["id"])].add(k)
orig_reach = {k for k, v in orig.items() if v.get("classesStart")}
todo = list(orig_reach)
while todo:
    k = todo.pop()
    for o in orig_adj[k]:
        if o not in orig_reach and o in orig and on_tree(orig[o]):
            orig_reach.add(o)
            todo.append(o)
lost = [k for k in nodes if on_tree(nodes[k]) and kind(nodes[k]) != "image" and k not in reach and not (k in orig and k not in orig_reach)]
# Join each unreachable piece to the nearest reachable node (missed lines in the footage, or cut by deletions)
comps = []
left = set(lost)
while left:
    k = left.pop()
    comp, todo = {k}, [k]
    while todo:
        a = todo.pop()
        for o in adj[a]:
            if o in left:
                left.discard(o)
                comp.add(o)
                todo.append(o)
    comps.append(comp)
joined = 0
guessed_links = []
for comp in sorted(comps, key=len, reverse=True):
    best = None
    for a in comp:
        for b in reach:
            if kind(nodes[b]) == "image":
                continue
            d = math.dist(cur_pos[a], cur_pos[b])
            if best is None or d < best[0]:
                best = (d, a, b)
    if best and best[0] < 900:
        connect(best[1], best[2])
        reach |= comp
        joined += 1
        guessed_links.append("link     guessed: %s (%d, %d) to %s (%d, %d), reaching %d node%s"
                             % (nodes[best[1]].get("name"), cur_pos[best[1]][0], cur_pos[best[1]][1], nodes[best[2]].get("name"),
                                cur_pos[best[2]][0], cur_pos[best[2]][1], len(comp), "" if len(comp) == 1 else "s"))
        for a in comp:
            if not nodes[a].get("predictionStatus"):
                mark(a, "guess", "Link to the rest of the tree is a guess")
still = sum(len(c) for c in comps) - sum(len(c) for c in comps if c <= reach)
log.append("links    %d unreachable pieces joined to the nearest node (%d nodes left unreachable)" % (joined, still))
log.extend(guessed_links)

# ======================================================================= revealed ascendancies
# A new class on a shared start (Duelist with the Mercenary, Shadow with the Monk), with one ascendancy laid out over
# its own screenshot, which becomes the ascendancy background (make_ascendancy_art.py). An ascendancy whose "class" is a
# name joins that class, added by an earlier call (the Assassin joins the Infiltrator's Shadow).
added_classes = set()


def add_ascendancy(A, share_with, source):
    aa = A["ascendancy"]
    ax, ay = A["centre"]
    for c in tree["classes"]:
        for other_asc in c["ascendancies"]:
            bg = other_asc["background"]
            assert math.dist((ax, ay), (bg["x"], bg["y"])) > 3000, "%s overlaps %s" % (aa["id"], other_asc["id"])
    asc = {"id": aa["id"], "internalId": aa["internalId"], "name": aa["id"],
           "background": {"image": "Classes" + aa["id"], "section": "AscendancyBackground", "width": 1500, "height": 1500, "x": ax, "y": ay}}
    if isinstance(A["class"], str):
        assert A["class"] in added_classes, "%s is not a class added here" % A["class"]
        ac = next(c for c in tree["classes"] if c["name"] == A["class"])
        ac["ascendancies"].append(asc)
    else:
        ac = A["class"]
        assert not any(c["name"] == ac["name"] for c in tree["classes"]), "%s already in the source tree" % ac["name"]
        other = next(c for c in tree["classes"] if c["name"] == share_with)
        tree["classes"].append({
            "name": ac["name"], "integerId": ac["integerId"], "base_str": ac["base_str"], "base_dex": ac["base_dex"], "base_int": ac["base_int"],
            "background": copy.deepcopy(other["background"]),  # no class art of its own; the start is shared
            "ascendancies": [asc],
        })
        added_classes.add(ac["name"])
    start = next(k for k, v in nodes.items() if ac["name"] in (v.get("classesStart") or []))
    a_scale = 3000 / A["image_px"]  # tree units per screenshot pixel
    a_half = A["image_px"] / 2
    prefix = "Ascendancy" + aa["internalId"]
    # The screenshot (TreeData/1_0/<art>, resized with a circular mask) is a sprite drawn 1500 wide like other ascendancy art
    tree.setdefault("spriteCoords", {})[aa["art"]] = {"Classes" + aa["id"]: {"x": 0, "y": 0, "w": A["art_px"], "h": A["art_px"]}}
    frames = {size: {"alloc": "%sFrame%sAllocated" % (A["frame_art"], size), "path": "%sFrame%sCanAllocate" % (A["frame_art"], size),
                     "unalloc": "%sFrame%sNormal" % (A["frame_art"], size)} for size in ("Small", "Large")}
    ids = iter(range(A["first_id"], A["first_id"] + 100))

    def a_node(name, px, stats, icon, small, string_id, note, **flags):
        nid = next(ids)
        assert str(nid) not in nodes and nid not in used_ids, nid
        used_ids.add(nid)
        g = new_group(ax + (px[0] - a_half) * a_scale, ay + (px[1] - a_half) * a_scale)
        n = {"ascendancyName": aa["id"], "connections": [], "group": g, "icon": icon, "name": name,
             "nodeOverlay": copy.deepcopy(frames["Small" if small else "Large"]), "orbit": 0, "orbitIndex": 0, "skill": nid,
             "stats": list(stats), "stringId": string_id, "predictionStatus": "new", "predictionNote": note, "predictionFrom": source}
        n.update(flags)
        nodes[str(nid)] = n
        groups[g - 1]["nodes"].append(nid)
        return str(nid)

    key = {"start": a_node(aa["id"], A["start_px"], [], "Art/2DArt/SkillIcons/passives/damage.dds", True, prefix + "Start",
                           "%s ascendancy start" % aa["id"], isAscendancyStart=True)}
    groups[nodes[key["start"]]["group"] - 1]["isAscendancyStart"] = True
    for i, (k, name, nkind, px, stats, icon, evidence) in enumerate(A["nodes"]):
        flags = {}
        if nkind in ("notable", "choice"):
            flags["isNotable"] = True
        if nkind == "choice":
            flags["isMultipleChoice"] = True
        key[k] = a_node(name, px, stats, "Art/2DArt/SkillIcons/passives/%s.dds" % icon, nkind == "small",
                        "%s%s%d" % (prefix, "Small" if nkind == "small" else "Notable", i), "%s ascendancy: %s" % (aa["id"], evidence), **flags)
    for a, b in A["links"]:
        connect(key[a], key[b])
    for parent, direction, options in A["choices"]:
        p = nodes[key[parent]]
        ppx = next(n[3] for n in A["nodes"] if n[0] == parent)
        spread = 30 * (len(options) - 1)
        for j, (name, stats) in enumerate(options):
            angle = math.radians(direction - spread / 2 + 30 * j)
            opx = (ppx[0] + math.cos(angle) * A["choice_radius_px"], ppx[1] + math.sin(angle) * A["choice_radius_px"])
            o = a_node(name, opx, stats, p["icon"], True, "%s%sOption%d" % (prefix, parent.capitalize(), j + 1),
                       "%s ascendancy: option %d of %s; placed beside it (options are not drawn on the tree)" % (aa["id"], j + 1, p["name"]),
                       isMultipleChoiceOption=True)
            connect(key[parent], o)
    log.append("%-8s %s class on the %s start; %s ascendancy: %d nodes (%d choice options), %d links  [seen, %s]"
               % (aa["id"].lower()[:8], ac["name"], nodes[start].get("name"), aa["id"], len(A["nodes"]) + 1,
                  sum(len(c[2]) for c in A["choices"]), len(A["links"]) + sum(len(c[2]) for c in A["choices"]), source))


add_ascendancy(spec.KNIGHT, "Mercenary", "vaal.tools/release-1-0/knight")
add_ascendancy(spec.INFILTRATOR, "Monk", spec.SHADOW_NOTES)
add_ascendancy(spec.ASSASSIN, None, spec.SHADOW_NOTES)


# A 0.5 ascendancy changed in place: nodes keep their ids where they are the same passive, move to the revealed layout,
# get new stats, or go; the revealed links replace the 0.5 ones (a 0.5 link between two nodes that did not move keeps
# its drawn arc). Removed ascendancy nodes get no ghost: the ghost overlay only covers the main tree.
def rework_ascendancy(R, source):
    an = R["ascendancy"]
    asc = next(a for c in tree["classes"] for a in c["ascendancies"] if a["id"] == an)
    ax, ay = asc["background"]["x"], asc["background"]["y"]
    old_ids = {k for k, v in nodes.items() if v.get("ascendancyName") == an}
    used = {v[0] for v in R["nodes"].values() if v[0]} | set(R["removed"])
    assert used == old_ids, "every 0.5 %s node must be kept or removed: %s" % (an, sorted(old_ids ^ used))
    old_links = {}
    for k in old_ids:
        for c in nodes[k].get("connections", []):
            old_links[frozenset((k, str(c["id"])))] = (k, c["orbit"])
    for k in old_ids:
        nodes[k]["connections"] = []
    for k, reason in R["removed"].items():
        n = nodes.pop(k)
        groups[n["group"] - 1]["nodes"] = [m for m in groups[n["group"] - 1]["nodes"] if str(m) != k]
        log.append("%-8s removed %s (%s)" % (an.lower()[:8], n["name"], reason))
    overlay = {size: next(v["nodeOverlay"] for k, v in nodes.items() if k in old_ids and bool(v.get("isNotable")) == (size == "Large"))
               for size in ("Small", "Large")}
    ids = iter(range(R["first_id"], R["first_id"] + 50))

    def target(btn):
        left, top, width = btn
        return (ax + R["offset"][0] + (left + width / 2 - 50) * R["scale"], ay + R["offset"][1] + (top + width / 2 - 50) * R["scale"])

    def new_node(name, xy, small, icon, string_id, nid=None):
        nid = nid or next(ids)
        assert str(nid) not in nodes and nid not in used_ids, nid
        used_ids.add(nid)
        g = new_group(*xy)
        nodes[str(nid)] = {"ascendancyName": an, "connections": [], "group": g, "icon": icon, "name": name,
                           "nodeOverlay": copy.deepcopy(overlay["Small" if small else "Large"]), "orbit": 0, "orbitIndex": 0,
                           "skill": nid, "stats": [], "stringId": string_id}
        groups[g - 1]["nodes"].append(nid)
        return str(nid)

    key, stayed = {}, set()
    for i, (name, (old, btn, status, ch, evidence)) in enumerate(R["nodes"].items()):
        xy = target(btn)
        icon = ch.get("icon") and "Art/2DArt/SkillIcons/passives/%s/%s.dds" % (an, ch["icon"])
        if old:
            k = old
            if math.dist(xy, pos(nodes[k])) <= R["keep_units"]:
                stayed.add(k)
            else:
                detach_to(k, *xy)
        else:
            k = new_node(ch["name"], xy, ch["kind"] == "small", icon, "Ascendancy%sPredicted%d" % (an, i), ch.get("id"))
        n = nodes[k]
        n["name"] = ch.get("name", n["name"])
        if "stats" in ch:
            n["stats"] = list(ch["stats"])
        if icon:
            n["icon"] = icon
        if ch.get("kind") in ("notable", "choice"):
            n["isNotable"] = True
        if ch.get("kind") == "choice":
            n["isMultipleChoice"] = True
        n.update(predictionStatus=status, predictionNote="%s ascendancy: %s" % (an, evidence), predictionFrom=source)
        key[name] = k
    for a, b in R["links"]:
        a, b = key[a], key[b]
        was = old_links.get(frozenset((a, b)))
        if was and a in stayed and b in stayed:
            connect(was[0], b if was[0] == a else a, was[1], as_drawn=True)
        else:
            connect(a, b)
    for parent, direction, options in R["choices"]:
        p = nodes[key[parent]]
        px, py = pos(p)
        spread = 30 * (len(options) - 1)
        for j, (name, stats) in enumerate(options):
            angle = math.radians(direction - spread / 2 + 30 * j)
            o = new_node(name, (px + math.cos(angle) * R["choice_radius"], py + math.sin(angle) * R["choice_radius"]), True, p["icon"],
                         "Ascendancy%s%sOption%d" % (an, parent.capitalize(), j + 1))
            nodes[o].update(stats=list(stats), isMultipleChoiceOption=True, predictionStatus="new", predictionFrom=source,
                            predictionNote="%s ascendancy: option %d of %s; placed beside it (options are not drawn on vaal.tools)" % (an, j + 1, p["name"]))
            connect(key[parent], o)
    counts = collections.Counter(nodes[k].get("predictionStatus") or "same" for k in key.values())
    log.append("%-8s %s ascendancy reworked: %d nodes (%s), %d removed, %d links  [seen, %s]"
               % (an.lower()[:8], an, len(key), dict(counts), len(R["removed"]), len(R["links"]), source))


rework_ascendancy(spec.INFERNALIST, "vaal.tools/release-1-0/infernalist")


# A 0.5 ascendancy (or an Oracle hidden-path node) changed by the 1.0 patch notes, without a revealed layout: changed
# stats, removed nodes, new nodes put next to related ones (guessed spots), moved nodes and re-links, and new choices.
# Every new node has a fixed id so saved builds keep their nodes.
def patch_ascendancy(P):
    an, source = P["ascendancy"], P["source"]
    own = [k for k, v in nodes.items() if v.get("ascendancyName") == an]
    overlay = {small: copy.deepcopy(next(nodes[k]["nodeOverlay"] for k in own if bool(nodes[k].get("isNotable")) != small
                                         and not nodes[k].get("isAscendancyStart")))
               for small in (True, False)}

    def ref(r):  # a 0.5 id or a key of P["new"]
        return key.get(r, r)

    def place(at):  # (id) = that node's spot, (id, dx, dy) = an offset from it
        x, y = spots[at[0]] if at[0] in spots else pos(nodes[ref(at[0])])
        return (x + at[1], y + at[2]) if len(at) == 3 else (x, y)

    key = {}
    spots = {k: pos(nodes[k]) for k in list(P.get("removed", {})) + list(P.get("move", {}))}  # spots before the changes
    for k, (stats, evidence) in P.get("stats", {}).items():
        n = nodes[k]
        log.append("%-8s %s: %s -> %s  [%s]" % (an.lower()[:8], n["name"], " / ".join(n.get("stats", [])), " / ".join(stats), source))
        n["stats"] = list(stats)
        n.update(predictionStatus="spoiled", predictionNote="%s: %s (%s)" % (an, evidence, source))
        if n.get("ascendancyName"):  # on the main tree predictionFrom is a node's 0.5 position
            n["predictionFrom"] = source
    for k, (name, evidence) in P.get("names", {}).items():
        n = nodes[k]
        log.append("%-8s renamed %s -> %s  [%s]" % (an.lower()[:8], n["name"], name, source))
        note = "%s: %s (%s)" % (an, evidence, source)
        if n.get("predictionStatus") == "spoiled" and n.get("predictionNote") and k in P.get("stats", {}):
            note = n["predictionNote"] + "; " + note
        n.update(name=name, predictionStatus="spoiled", predictionNote=note, predictionFrom=source)
    for k, reason in P.get("removed", {}).items():
        n = nodes.pop(k)
        groups[n["group"] - 1]["nodes"] = [m for m in groups[n["group"] - 1]["nodes"] if str(m) != k]
        for v in nodes.values():
            if v.get("connections"):
                v["connections"] = [c for c in v["connections"] if str(c["id"]) != k]
        log.append("%-8s removed %s (%s)" % (an.lower()[:8], n["name"], reason))
    for a, b in P.get("unlink", []):
        a, b = ref(a), ref(b)
        for x, y in ((a, b), (b, a)):
            nodes[x]["connections"] = [c for c in nodes[x].get("connections", []) if str(c["id"]) != y]
    for k, (at, evidence) in P.get("move", {}).items():
        detach_to(k, *place(at))
        nodes[k].update(predictionStatus="guess", predictionNote="%s: %s" % (an, evidence), predictionFrom=source)
        log.append("%-8s moved %s (%s)  [guess]" % (an.lower()[:8], nodes[k]["name"], evidence))
    for name, d in P.get("new", {}).items():
        nid = d["id"]
        assert str(nid) not in nodes and nid not in used_ids, nid
        used_ids.add(nid)
        small = d["kind"] == "small"
        g = new_group(*place(d["at"]))
        icon = "Art/2DArt/SkillIcons/passives/%s.dds" % d["icon"]
        n = {"ascendancyName": an, "connections": [], "group": g, "icon": icon, "name": d["name"],
             "nodeOverlay": copy.deepcopy(overlay[small]), "orbit": 0, "orbitIndex": 0, "skill": nid, "stats": list(d["stats"]),
             "stringId": "Ascendancy%sPatch%d" % (re.sub(r"\W", "", an), nid), "predictionStatus": "guess",
             "predictionNote": "%s: %s" % (an, d["evidence"]), "predictionFrom": source}
        if not small:
            n["isNotable"] = True
        nodes[str(nid)] = n
        groups[g - 1]["nodes"].append(nid)
        key[name] = str(nid)
        log.append("%-8s new %s at a guessed spot (%s)  [%s]" % (an.lower()[:8], d["name"], d["evidence"], source))
    for a, b in P.get("links", []):
        connect(ref(a), ref(b))
    for parent, direction, radius, options in P.get("choices", []):
        k = ref(parent)
        p = nodes[k]
        p.update(isNotable=True, isMultipleChoice=True, stats=[])
        px, py = pos(p)
        spread = 30 * (len(options) - 1)
        for j, (nid, name, stats) in enumerate(options):
            assert str(nid) not in nodes and nid not in used_ids, nid
            used_ids.add(nid)
            angle = math.radians(direction - spread / 2 + 30 * j)
            g = new_group(px + math.cos(angle) * radius, py + math.sin(angle) * radius)
            nodes[str(nid)] = {"ascendancyName": an, "connections": [], "group": g, "icon": p["icon"], "name": name,
                               "nodeOverlay": copy.deepcopy(overlay[True]), "orbit": 0, "orbitIndex": 0, "skill": nid,
                               "stats": list(stats), "stringId": "Ascendancy%sPatch%d" % (re.sub(r"\W", "", an), nid),
                               "isMultipleChoiceOption": True, "predictionStatus": "spoiled", "predictionFrom": source,
                               "predictionNote": "%s: option %d of %s, from the 1.0 patch notes; placed beside it" % (an, j + 1, p["name"])}
            groups[g - 1]["nodes"].append(nid)
            connect(k, str(nid))
        log.append("%-8s %s is now a choice of %d  [%s]" % (an.lower()[:8], p["name"], len(options), source))


for _patch in spec.ASCENDANCY_PATCHES:
    patch_ascendancy(_patch)

# ======================================================================= write
tree["predictionRemoved"] = removed_ghosts
tree["predictionCoverage"] = [{"view": c["view"], "closeup": bool(c.get("closeup")), "poly": c["poly"]} for c in F["coverage"]]
xs = [p[0] for p in cur_pos.values()]
ys = [p[1] for p in cur_pos.values()]
tree["min_x"] = min(tree["min_x"], math.floor(min(xs)))
tree["max_x"] = max(tree["max_x"], math.ceil(max(xs)))
tree["min_y"] = min(tree["min_y"], math.floor(min(ys)))
tree["max_y"] = max(tree["max_y"], math.ceil(max(ys)))

status = collections.Counter(v.get("predictionStatus") for v in nodes.values() if on_tree(v) and kind(v) != "image")
log.append("status   %s; %d 0.5 nodes removed" % (dict(status), len(removed_ghosts)))
os.makedirs(OUT_DIR, exist_ok=True)
with open(os.path.join(OUT_DIR, "tree.json"), "w", encoding="utf-8", newline="\n") as f:
    json.dump(tree, f, ensure_ascii=False, separators=(",", ":"))
with open(os.path.join(OUT_DIR, "tree.lua"), "w", encoding="utf-8", newline="\n") as f:
    f.write(luawriter.dumps(tree))
with open(os.path.join(OUT_DIR, "predictions.txt"), "w", encoding="utf-8", newline="\n") as f:
    f.write("Predicted PoE2 1.0 passive tree, generated by Export/Predictions/build_1_0_tree.py from TreeData/0_5.\n")
    f.write("Evidence: ExileCon 2026 livestreams (seen = on screen, said = transcript).\n\n")
    f.write("\n".join(log) + "\n")
print("\n".join(log))
