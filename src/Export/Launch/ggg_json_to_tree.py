"""Build a PoB TreeData/<version> folder from GGG's published passive tree JSON.

    python -I ggg_json_to_tree.py <ggg export dir> <baseline TreeData dir> <output TreeData dir> [--compare]

<ggg export dir>   a checkout of https://github.com/grindinggear/poe2-skilltree-export (data.json + assets/)
<baseline dir>     an existing dat-exported tree (e.g. src/TreeData/0_5). Its art sheets are reused and
                   per-node details the JSON does not carry (mastery art on notables, armour nodes,
                   ascendancy socket frames) are carried over by node id.
<output dir>       e.g. src/TreeData/1_0. tree.lua, tree.json and the art are written there.
--compare          do not write; convert and report differences against the baseline tree.json. Run it with
                   the JSON of the same game version as the baseline to check the converter.

This is the stopgap for when the tree JSON is out but the client data cannot be exported yet. The real
export (Scripts/passivetree.lua) replaces the output once the client is available. Art that the baseline
sheets lack (new icons, mastery patterns, ascendancy portraits) comes from GGG's half-resolution web sheets.

Handles both JSON layouts: 0.5 (top-level `edges`) and 1.0 (per-node `connections`, `variantEffects`).
"""
import json
import math
import re
import shutil
import sys
from pathlib import Path

ORBIT_RADII = [0, 82, 162, 335, 493, 662, 846, 251, 1080, 1322]
ATTRIBUTE_IDS = [26297, 14927, 57022]
STRAIGHT = 0x7FFFFFFF
ARC_ANGLE = {0: 0, 1: 0, 2: 12, 3: 24, 4: 36, 5: 48, 6: 60, 7: 72, 8: 84, 9: 96}
DISTANCE_TREE = 1332  # Ascendancy.distanceTree in the client data; the same for every ascendancy so far
CHOICE_RADIUS = 121  # distance of synthesised choice nodes from their parent, as in the 0.5 tree


def escape_ggg(text):
    text = re.sub(r"<[^>]+>{([^}]+)}", r"\1", text)
    text = re.sub(r"\[([^|\]]+)\]", r"\1", text)
    text = re.sub(r"\[[^|]+\|([^|]+)\]", r"\1", text)
    return text


_SANITISE = {
    "‐": "-", "‑": "-", "‒": "-", "–": "-", "—": "-", "―": "-", "−": "-",
    "ä": "a", "ö": "o", "í": "i", "ó": "o",
}


def sanitise(text):
    """Port of sanitiseText in Modules/Common.lua."""
    if not re.search(r"[^\x00-\x7f]|<", text):
        return text
    text = re.sub(r"<[^<>]*>", "", text)
    text = re.sub("• ?", "", text)
    out = []
    for ch in text:
        if ord(ch) < 128:
            out.append(ch)
        elif ch in _SANITISE:
            out.append(_SANITISE[ch])
        else:
            out.append("?" * len(ch.encode("utf-8")))
    return "".join(out)


def stat_lines(stats):
    lines = []
    for stat in stats or []:
        for line in sanitise(escape_ggg(stat)).split("\n"):
            lines.append(line)
    return lines


def dds(path):
    return re.sub(r"\.png$", ".dds", path) if path else path


def calc_orbit_angles(n):
    if n == 16:
        deg = [0, 30, 45, 60, 90, 120, 135, 150, 180, 210, 225, 240, 270, 300, 315, 330]
    elif n == 40:
        deg = [0, 10, 20, 30, 40, 45, 50, 60, 70, 80, 90, 100, 110, 120, 130, 135, 140, 150, 160, 170, 180,
               190, 200, 210, 220, 225, 230, 240, 250, 260, 270, 280, 290, 300, 310, 315, 320, 330, 340, 350]
    else:
        deg = [360 * i / n for i in range(n + 1)]
    return [math.radians(d) for d in deg]


def lua_number(v):
    if isinstance(v, bool):
        return "true" if v else "false"
    if isinstance(v, int):
        return str(v)
    if v == int(v) and abs(v) < 1e15:
        return str(int(v))
    return "%.14g" % v


def lua_quote(s):
    return '"' + s.replace("\n", "\\n").replace('"', '\\"') + '"'


def write_lua(out, t, indent):
    """Same layout as writeLuaTable in Modules/Common.lua. Lists are written with explicit [n]= keys."""
    out.append("{\n")
    if isinstance(t, list):
        items = [(i + 1, v) for i, v in enumerate(t)]
    else:
        items = sorted(t.items(), key=lambda kv: (0, kv[0], "") if isinstance(kv[0], int) else (1, 0, kv[0]))
    first = True
    for k, v in items:
        if v is None:
            continue
        if not first:
            out.append(",\n")
        first = False
        out.append("\t" * indent)
        if isinstance(k, str) and re.match(r"^[A-Za-z][A-Za-z0-9]*$", k) and k not in ("hexproof", "in"):
            out.append(k + "=")
        elif isinstance(k, int):
            out.append("[%d]=" % k)
        else:
            out.append("[" + lua_quote(k) + "]=")
        if isinstance(v, (dict, list)):
            write_lua(out, v, indent + 1)
        elif isinstance(v, str):
            out.append(lua_quote(v))
        else:
            out.append(lua_number(v))
    out.append("\n" + "\t" * (indent - 1) + "}")


def node_position(tree, node):
    group = tree["groups"][node["group"]]
    angle = tree["constants"]["orbitAnglesByOrbit"][node["orbit"]][node["orbitIndex"]]
    radius = ORBIT_RADII[node["orbit"]]
    return group["x"] + math.sin(angle) * radius, group["y"] - math.cos(angle) * radius


def load_baseline(path):
    base = json.loads((path / "tree.json").read_text(encoding="utf-8"))
    base["nodes"] = {int(k): v for k, v in base["nodes"].items()}
    # dkjson wrote the 1-based group array as a list (or as an object if it was sparse)
    if isinstance(base["groups"], list):
        base["groups"] = {i + 1: g for i, g in enumerate(base["groups"]) if g}
    else:
        base["groups"] = {int(k): g for k, g in base["groups"].items()}
    return base


def convert(data, assets_dir, base):
    notes = []
    raw = data["nodes"]
    base_nodes = base["nodes"]
    base_dds = {name for sheet in base["ddsCoords"].values() for name in sheet}

    tree = {
        "tree": "Default",
        "min_x": 0, "min_y": 0, "max_x": 0, "max_y": 0,
        "classes": [], "groups": {}, "nodes": {},
        "assets": base["assets"],
        "ddsCoords": base["ddsCoords"],
        "spriteCoords": {},
        "jewelSlots": list(data["jewelSlots"]),
        "constants": {
            "classes": base["constants"]["classes"],
            "characterAttributes": base["constants"]["characterAttributes"],
            "PSSCentreInnerRadius": 130,
            "skillsPerOrbit": [],
            "orbitAnglesByOrbit": [],
            "orbitRadii": ORBIT_RADII,
        },
        "nodeOverlay": base["nodeOverlay"],
        "connectionArt": base["connectionArt"],
    }

    # ---- sprites from the GGG web sheets, used only for names the baseline sheets lack
    used_sheets = set()

    def frames(name):
        sheet = json.loads((assets_dir / (name + ".json")).read_text(encoding="utf-8"))
        return sheet["meta"]["image"], sheet["frames"]

    def add_sprite(image, key, frame):
        f = frame["frame"]
        tree["spriteCoords"].setdefault(image, {})[key] = {"x": f["x"], "y": f["y"], "w": f["w"], "h": f["h"]}
        used_sheets.add(image)

    skills_image, skills_frames = frames("skills")
    skill_variants = {}
    for key, frame in skills_frames.items():
        kind, path = key.split(":", 1)
        best = skill_variants.get(path)
        if not best or frame["frame"]["w"] > best["frame"]["w"]:
            skill_variants[path] = frame
    missing_icons = set()

    def use_icon(icon, drawn=True):
        """Return the icon's asset name, registering a web sprite if the baseline has no art for it."""
        name = dds(icon)
        if drawn and icon and name not in base_dds:
            if icon in skill_variants:
                add_sprite(skills_image, name, skill_variants[icon])
            else:
                missing_icons.add(icon)
        return name

    mastery_image, mastery_frames = frames("mastery-effect-active")
    mastery_by_path = {k.split(":", 1)[1]: v for k, v in mastery_frames.items()}

    def use_effect(path):
        name = re.sub(r"\.png$", "", path)
        if name not in base_dds:
            if path in mastery_by_path:
                add_sprite(mastery_image, name, mastery_by_path[path])
            else:
                notes.append("no art for mastery effect " + path)
        return name

    frame_image, frame_frames = frames("frame")

    # ---- classes
    asc_name = {}       # internal id -> name
    asc_replacement = {}  # name -> name of the ascendancy that replaces it (Lich -> Abyssal Lich)
    classes_by_index = {}
    for index, cls in enumerate(data["classes"]):
        named = [a for a in cls["ascendancies"] if a.get("name")]
        if not named:
            continue
        class_def = {
            "name": cls["name"], "integerId": index,
            "base_str": cls["base_str"], "base_dex": cls["base_dex"], "base_int": cls["base_int"],
            "ascendancies": [],
            "background": {
                "active": {"width": 2000, "height": 2000}, "bg": {"width": 2000, "height": 2000},
                "image": "Classes" + cls["name"], "section": "AscendancyBackground",
                "x": 0, "y": 0, "width": 1500, "height": 1500,
            },
        }
        bg_image, bg_frames = frames("background-" + cls["name"].lower())
        if class_def["background"]["image"] not in base_dds:
            add_sprite(bg_image, class_def["background"]["image"], bg_frames["class%s:Class0" % cls["name"]])
        ids = {a["id"] for a in named}
        for pos, asc in enumerate(cls["ascendancies"]):
            if not asc.get("name"):
                continue
            asc_name[asc["id"]] = asc["name"]
            asc_def = {
                "id": asc["name"], "name": asc["name"], "internalId": asc["id"],
                "background": {"image": "Classes" + asc["name"], "section": "AscendancyBackground",
                               "x": 0, "y": 0, "width": 1500, "height": 1500},
            }
            if asc["id"][-1:] == "b" and asc["id"][:-1] in ids:
                original = next(a["name"] for a in named if a["id"] == asc["id"][:-1])
                asc_def["replace"] = original
                asc_replacement[original] = asc["name"]
            if asc_def["background"]["image"] not in base_dds:
                key = "class%s:Class%d" % (cls["name"], pos + 1)
                if key in bg_frames:
                    add_sprite(bg_image, asc_def["background"]["image"], bg_frames[key])
                else:
                    notes.append("no portrait for " + asc["name"])
            # node frames: the baseline has per-ascendancy art, new ascendancies get the generic web frames
            for size, web in (("Small", "Normal"), ("Large", "Notable")):
                for state, web_state in (("Allocated", "Allocated"), ("CanAllocate", "CanAllocate"), ("Normal", "Unallocated")):
                    name = "%sFrame%s%s" % (asc["name"], size, state)
                    if name not in base_dds:
                        add_sprite(frame_image, name, frame_frames["frame:AscendancyFrame%s%s" % (web, web_state)])
            class_def["ascendancies"].append(asc_def)
        classes_by_index[index] = class_def

    def asc_overlay(name, notable):
        size = "Large" if notable else "Small"
        return {"alloc": "%sFrame%s%s" % (name, size, "Allocated"),
                "path": "%sFrame%s%s" % (name, size, "CanAllocate"),
                "unalloc": "%sFrame%s%s" % (name, size, "Normal")}

    # exemplar overlays for frame art the JSON only flags (oracle nodes, anoint-only notables, sinister sockets)
    def exemplar(pred):
        for n in base_nodes.values():
            if n.get("nodeOverlay") and not n.get("ascendancyName") and pred(n):
                return n["nodeOverlay"]
        return None
    oracle_notable = exemplar(lambda n: n.get("unlockConstraint", {}).get("ascendancy") and n.get("isNotable"))
    oracle_small = exemplar(lambda n: n.get("unlockConstraint", {}).get("ascendancy") and not n.get("isNotable"))
    blighted_notable = exemplar(lambda n: n.get("isNotable") and not n.get("unlockConstraint"))
    sinister_socket = exemplar(lambda n: n.get("sinister") and "voicesjewel" in n["nodeOverlay"]["alloc"])

    # ---- groups
    def is_live(node_id):
        node = raw.get(str(node_id))
        if not node or not node.get("id") or not node.get("name"):
            return False
        return not node.get("ascendancyId") or node["ascendancyId"] in asc_name

    for gid, group in data["groups"].items():
        nodes = [int(n) for n in group["nodes"] if is_live(n)]
        if nodes:
            tree["groups"][int(gid)] = {"x": round(group["x"], 2), "y": round(group["y"], 2),
                                        "orbits": sorted(group["orbits"]), "nodes": nodes}

    # ---- edges: normalise both JSON layouts to {from: [(to, orbit or None, orbitX, orbitY)]}
    edges = {}
    if "edges" in data:
        for e in data["edges"]:
            edges.setdefault(str(e["from"]), {})[str(e["to"])] = e
    else:
        for nid, node in raw.items():
            for e in node.get("connections", []):
                edges.setdefault(nid, {})[str(e["to"])] = e

    def connection_orbit(node, other, edge):
        if not edge or edge.get("orbit") is None:
            return 0
        if "orbitX" not in edge:
            return STRAIGHT if edge["orbit"] == 0 else edge["orbit"] + 1
        v1x, v1y = node["x"] - edge["orbitX"], node["y"] - edge["orbitY"]
        v2x, v2y = other["x"] - edge["orbitX"], other["y"] - edge["orbitY"]
        return (edge["orbit"] + 1) * (-1 if v1x * v2y - v1y * v2x > 0 else 1)

    # ---- nodes
    asc_groups = {}
    orbit_max = {}
    group_mastery = {}
    for node in raw.values():
        if node.get("isMastery") and node.get("activeEffectImage"):
            group_mastery[node["group"]] = node["activeEffectImage"]
    variant_parents = []
    class_start_ids = []

    def override_option(override_id, extra=None):
        override = data["skillOverrides"].get(str(override_id))
        if not override:
            notes.append("skillOverrides entry %s not found" % override_id)
            return None
        option = {"id": int(override_id), "name": escape_ggg(override["name"]),
                  "icon": use_icon(override["icon"]), "stats": stat_lines(override.get("stats"))}
        option.update(extra or {})
        return option

    attribute_options = [override_option(i) for i in ATTRIBUTE_IDS]

    for key, node in raw.items():
        if key == "root" or not is_live(key):
            continue
        nid = int(key)
        old = base_nodes.get(nid, {})
        asc = asc_name.get(node.get("ascendancyId"))
        out = {
            "skill": nid, "group": node["group"], "orbit": node["orbit"], "orbitIndex": node["orbitIndex"],
            "stringId": node["id"], "name": escape_ggg(node["name"]),
            "icon": use_icon(node["icon"], drawn=not node.get("isMastery")),
            "stats": stat_lines(node.get("stats")), "connections": [],
        }
        if node.get("flavourText"):
            out["flavourText"] = "\\n".join(node["flavourText"])
        if node.get("isKeystone"):
            out["isKeystone"] = True
        elif node.get("isNotable"):
            out["isNotable"] = True
        elif node.get("isMastery"):
            out["isOnlyImage"] = True
        elif node.get("isJewelSocket") and not asc:
            out["isJewelSocket"] = True
        if node.get("isJewelSocket") and node.get("isBlighted") and not asc:
            out.update(aliasPassiveSocket=node["id"], sinister=True, noRadius=True)
            out["nodeOverlay"] = old.get("nodeOverlay") or sinister_socket
        elif node.get("isBlighted") and not asc and not node.get("isMastery"):
            out["nodeOverlay"] = old.get("nodeOverlay") or blighted_notable

        if asc:
            out["ascendancyName"] = asc
            if node.get("isAscendancyStart"):
                out["isAscendancyStart"] = True
                out["name"] = asc
            if node.get("isJewelSocket"):
                out["isNotable"] = True
                out["containJewelSocket"] = True
                out["nodeOverlay"] = old.get("nodeOverlay")
                if not out["nodeOverlay"]:
                    notes.append("ascendancy jewel socket %d (%s) has no frame art in the baseline" % (nid, asc))
                    out["nodeOverlay"] = asc_overlay(asc, True)
            elif not node.get("isMastery"):
                out["nodeOverlay"] = asc_overlay(asc, node.get("isNotable"))
            info = asc_groups.setdefault(asc, {"groups": set()})
            info["groups"].add(node["group"])
            if node.get("isAscendancyStart"):
                info["start"] = nid

        if node.get("unlockConstraint"):
            constraint = node["unlockConstraint"]
            out["unlockConstraint"] = {"ascendancy": asc_name.get(constraint.get("ascendancy")),
                                       "nodes": list(constraint["nodes"])}
            out["connectionArt"] = "CharacterPlanned"
            if not node.get("isMastery") and constraint.get("ascendancy"):
                out["nodeOverlay"] = old.get("nodeOverlay") or (oracle_notable if node.get("isNotable") else oracle_small)

        # mastery pattern: every mastery has one; notables light theirs up when allocated. The JSON only
        # gives it for the mastery itself, so notables keep the baseline's and new ones use their group's.
        if node.get("isMastery"):
            if node.get("activeEffectImage"):
                out["activeEffectImage"] = use_effect(node["activeEffectImage"])
        elif nid in base_nodes:
            if old.get("activeEffectImage"):
                out["activeEffectImage"] = old["activeEffectImage"]
        elif node.get("isNotable") and not asc and node["group"] in group_mastery:
            out["activeEffectImage"] = use_effect(group_mastery[node["group"]])

        if node.get("isGenericAttribute"):
            out["isAttribute"] = True
            out["options"] = [dict(o) for o in attribute_options]
        if node.get("grantedSkill") and not any(s.startswith("Grants Skill:") for s in out["stats"]):
            notes.append("node %d grants skill %s without a stat line" % (nid, node["grantedSkill"]))
        if node.get("recipe"):
            out["recipe"] = [re.sub(r"^[A-Za-z]*Liquid", "", r) for r in node["recipe"]]
        if node.get("classStartIndex"):
            out["classesStart"] = [data["classes"][i]["name"] for i in node["classStartIndex"]]
            class_start_ids.append(nid)
        if node.get("isMultipleChoice"):
            out["isMultipleChoice"] = True
        if node.get("isMultipleChoiceOption"):
            out["isMultipleChoiceOption"] = True
        if node.get("variantEffects"):
            variant_parents.append((nid, node))
        if node.get("isFree"):
            out["isFreeAllocate"] = True
        if old.get("applyToArmour"):
            out["applyToArmour"] = True

        for target in node["out"]:
            if not is_live(target):
                continue
            edge = edges.get(key, {}).get(str(target))
            out["connections"].append({"id": int(target), "orbit": connection_orbit(node, raw[str(target)], edge)})

        orbit_max[node["orbit"]] = max(orbit_max.get(node["orbit"], 1), node["orbitIndex"])
        tree["nodes"][nid] = out
        if not asc:
            g = data["groups"][str(node["group"])]
            tree["min_x"] = min(tree["min_x"], g["x"]); tree["max_x"] = max(tree["max_x"], g["x"])
            tree["min_y"] = min(tree["min_y"], g["y"]); tree["max_y"] = max(tree["max_y"], g["y"])

    # ---- class order: the root's children in order, each with its classes in order (as the dat export does)
    for start in raw["root"]["out"]:
        for index in raw[str(start)].get("classStartIndex", []):
            if index in classes_by_index:
                tree["classes"].append(classes_by_index[index])

    # ---- switchable nodes (class and ascendancy overrides, replaced ascendancies)
    for cls in data["classes"]:
        if cls["name"] not in [c["name"] for c in tree["classes"]]:
            continue
        for src, repl in (cls.get("overridePairs") or {}).items():
            target = tree["nodes"].get(int(src))
            option = override_option(repl)
            if target is None or option is None:
                notes.append("class override %s -> %s skipped" % (src, repl))
                continue
            target["isSwitchable"] = True
            target.setdefault("options", {})[cls["name"]] = option
    for original, replacement in asc_replacement.items():
        pairs = {}
        for cls in data["classes"]:
            for asc in cls["ascendancies"]:
                if asc.get("name") == replacement:
                    pairs = asc.get("overridePairs") or {}
        for nid, node in tree["nodes"].items():
            if node.get("ascendancyName") != original:
                continue
            old_option = (base_nodes.get(nid, {}).get("options") or {})
            old_option = old_option.get(replacement, {}) if isinstance(old_option, dict) else {}
            option = {"ascendancyName": replacement}
            if str(nid) in pairs:
                option = override_option(pairs[str(nid)], option) or option
            if node.get("containJewelSocket") and old_option.get("nodeOverlay"):
                option["nodeOverlay"] = old_option["nodeOverlay"]
            elif not node.get("isOnlyImage"):
                option["nodeOverlay"] = asc_overlay(replacement, False)
            node["isSwitchable"] = True
            node["options"] = {replacement: option}

    # ---- orbit constants
    for orbit in range(max(orbit_max) + 1):
        count = orbit_max.get(orbit, 1)
        tree["constants"]["skillsPerOrbit"].append(count if orbit == 0 else math.ceil(count / 12) * 12)
    tree["constants"]["orbitAnglesByOrbit"] = [calc_orbit_angles(n) for n in tree["constants"]["skillsPerOrbit"]]

    # ---- 1.0 "variant" notables: one node whose effect is picked from a list. PoB models these the way
    # the 0.5 tree did: the notable is a multiple choice node with one small option node per effect.
    next_group = max(tree["groups"]) + 1
    for nid, node in variant_parents:
        parent = tree["nodes"][nid]
        parent["isMultipleChoice"] = True
        px, py = node_position(tree, parent)
        effects = node["variantEffects"]
        for i, effect in enumerate(effects):
            eid = int(effect["effect"])
            override = data["skillOverrides"].get(str(eid), {})
            if eid in tree["nodes"]:
                notes.append("variant effect id %d of node %d collides with a tree node" % (eid, nid))
                continue
            angle = 2 * math.pi * (i + (0.5 if len(effects) % 2 == 0 else 0)) / len(effects)
            if len(effects) == 2:
                angle = math.radians(-37 if i == 0 else 37)
            tree["groups"][next_group] = {"x": round(px + math.sin(angle) * CHOICE_RADIUS, 2),
                                          "y": round(py - math.cos(angle) * CHOICE_RADIUS, 2),
                                          "orbits": [0], "nodes": [eid]}
            asc = parent.get("ascendancyName")
            tree["nodes"][eid] = {
                "skill": eid, "group": next_group, "orbit": 0, "orbitIndex": 0,
                "stringId": override.get("id") or "%s_Variant%d" % (node["id"], i + 1),
                "name": escape_ggg(override.get("name") or node["name"]),
                "icon": use_icon(override.get("icon") or node["icon"]),
                "stats": stat_lines(effect.get("stats") or override.get("stats")),
                "connections": [], "isMultipleChoiceOption": True,
                "ascendancyName": asc, "nodeOverlay": asc_overlay(asc, False) if asc else None,
            }
            if asc:
                asc_groups[asc]["groups"].add(next_group)
            parent["connections"].append({"id": eid, "orbit": 0})
            next_group += 1

    # ---- move each ascendancy out to its place around the tree (same maths as Scripts/passivetree.lua)
    radius_tree = (max(tree["max_x"] - tree["min_x"], tree["max_y"] - tree["min_y"]) + 700) / 2
    hard_coded = radius_tree + 2800
    angles = tree["constants"]["orbitAnglesByOrbit"]
    for start_id in class_start_ids:
        start = tree["nodes"][start_id]
        group = tree["groups"][start["group"]]
        angle_to_centre = math.atan2(group["y"], group["x"])
        classes = [c for c in tree["classes"] if c["name"] in start["classesStart"]]
        total = sum(len(c["ascendancies"]) for c in classes)
        start_angle = angle_to_centre - math.radians(ARC_ANGLE[total] / 2)
        step = math.radians(ARC_ANGLE[total] / (total - 1)) if total > 1 else 0
        j = 0
        for cls in classes:
            for asc in cls["ascendancies"]:
                info = asc_groups.get(asc["name"])
                if not info or "start" not in info:
                    if not asc.get("replace"):
                        notes.append("ascendancy %s has no start node" % asc["name"])
                    continue
                angle = start_angle + j * step
                cx, cy = hard_coded * math.cos(angle), hard_coded * math.sin(angle)
                asc["background"]["x"], asc["background"]["y"] = cx, cy
                asc_node = tree["nodes"][info["start"]]
                asc_group = tree["groups"][asc_node["group"]]
                inner = DISTANCE_TREE
                node_angle = angles[asc_node["orbit"]][asc_node["orbitIndex"]]
                new_x = cx + math.cos(angle_to_centre) * inner - math.sin(node_angle) * ORBIT_RADII[asc_node["orbit"]]
                new_y = cy + math.sin(angle_to_centre) * inner + math.cos(node_angle) * ORBIT_RADII[asc_node["orbit"]]
                off_x, off_y = new_x - asc_group["x"], new_y - asc_group["y"]
                for gid in sorted(info["groups"]):
                    g = tree["groups"][gid]
                    g["x"] += off_x
                    g["y"] += off_y
                    tree["min_x"] = min(tree["min_x"], g["x"] - hard_coded / 2)
                    tree["min_y"] = min(tree["min_y"], g["y"] - hard_coded / 2)
                    tree["max_x"] = max(tree["max_x"], g["x"] + hard_coded / 2)
                    tree["max_y"] = max(tree["max_y"], g["y"] + hard_coded / 2)
                j += 1
    by_name = {a["name"]: a for c in tree["classes"] for a in c["ascendancies"]}
    for original, replacement in asc_replacement.items():
        by_name[original]["replaceBy"] = replacement
        by_name[replacement]["background"]["x"] = by_name[original]["background"]["x"]
        by_name[replacement]["background"]["y"] = by_name[original]["background"]["y"]

    for icon in sorted(missing_icons):
        notes.append("no art for icon " + icon)
    return tree, notes, used_sheets


def strip_none(v):
    if isinstance(v, dict):
        return {k: strip_none(x) for k, x in v.items() if x is not None}
    if isinstance(v, list):
        return [strip_none(x) for x in v]
    return v


def compare(tree, base):
    """Report differences against a baseline tree (same game version expected)."""
    new_nodes, old_nodes = tree["nodes"], base["nodes"]
    print("nodes: %d converted, %d baseline, %d only converted, %d only baseline" % (
        len(new_nodes), len(old_nodes), len(set(new_nodes) - set(old_nodes)), len(set(old_nodes) - set(new_nodes))))
    counts, examples = {}, {}
    for nid in sorted(set(new_nodes) & set(old_nodes)):
        a, b = strip_none(new_nodes[nid]), old_nodes[nid]
        for field in sorted(set(a) | set(b)):
            va, vb = a.get(field), b.get(field)
            if field == "connections":
                va = sorted((c["id"], c["orbit"]) for c in va)
                vb = sorted((c["id"], c["orbit"]) for c in vb)
            if va != vb:
                counts[field] = counts.get(field, 0) + 1
                examples.setdefault(field, (nid, va, vb))
    for field, count in sorted(counts.items()):
        print("  %-22s %5d  e.g. node %s\n      converted: %s\n      baseline:  %s" % ((field, count) + tuple(
            str(x)[:300] for x in examples[field])))
    worst = 0
    for gid in set(tree["groups"]) & set(base["groups"]):
        a, b = tree["groups"][gid], base["groups"][gid]
        worst = max(worst, abs(a["x"] - b["x"]), abs(a["y"] - b["y"]))
        if sorted(a["nodes"]) != sorted(b["nodes"]):
            counts["group nodes"] = counts.get("group nodes", 0) + 1
    print("groups: %d converted, %d baseline, largest coordinate difference %.3f, node list differences %d" % (
        len(tree["groups"]), len(base["groups"]), worst, counts.get("group nodes", 0)))
    for key in ("min_x", "min_y", "max_x", "max_y"):
        print("  %s %.3f vs %.3f" % (key, tree[key], base[key]))
    print("constants equal:", json.dumps(tree["constants"], sort_keys=True) == json.dumps(base["constants"], sort_keys=True))
    print("jewelSlots equal:", tree["jewelSlots"] == base["jewelSlots"])
    a = [(c["name"], c["integerId"], [(x["name"], x.get("replace"), x.get("replaceBy"), round(x["background"]["x"], 3),
          round(x["background"]["y"], 3)) for x in c["ascendancies"]]) for c in tree["classes"]]
    b = [(c["name"], c["integerId"], [(x["name"], x.get("replace"), x.get("replaceBy"), round(x["background"]["x"], 3),
          round(x["background"]["y"], 3)) for x in c["ascendancies"]]) for c in base["classes"]]
    print("classes equal:", a == b)
    if a != b:
        print(a)
        print(b)


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    ggg, base_dir, out_dir = (Path(a) for a in args)
    data = json.loads((ggg / "data.json").read_text(encoding="utf-8"))
    base = load_baseline(base_dir)
    tree, notes, used_sheets = convert(data, ggg / "assets", base)
    for note in notes:
        print("NOTE:", note)
    if "--compare" in sys.argv:
        compare(tree, base)
        return

    out_dir.mkdir(parents=True, exist_ok=True)
    copied = 0
    for name in list(tree["ddsCoords"]) + [f[0] for f in tree["assets"].values()]:
        if not (out_dir / name).exists():
            shutil.copyfile(base_dir / name, out_dir / name)
            copied += 1
    for name in sorted(used_sheets):
        shutil.copyfile(ggg / "assets" / name, out_dir / name)

    tree = strip_none(tree)
    lua = ["return "]
    write_lua(lua, tree, 1)
    (out_dir / "tree.lua").write_text("".join(lua), encoding="utf-8", newline="\n")
    as_json = dict(tree)
    as_json["groups"] = {str(k): v for k, v in sorted(tree["groups"].items())}
    as_json["nodes"] = {str(k): v for k, v in sorted(tree["nodes"].items())}
    (out_dir / "tree.json").write_text(json.dumps(as_json, sort_keys=True), encoding="utf-8", newline="\n")
    print("wrote %s: %d nodes, %d groups, %d classes; copied %d baseline art files, web sheets: %s" % (
        out_dir, len(tree["nodes"]), len(tree["groups"]), len(tree["classes"]), copied, ", ".join(sorted(used_sheets))))


if __name__ == "__main__":
    main()
