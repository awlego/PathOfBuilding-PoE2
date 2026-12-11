"""Carry builds made on the predicted 1.0 tree over to the real 1.0 tree.

    python -I migrate_predicted_builds.py PREDICTED_tree.json REAL_tree.json OLD_0_5_tree.json IN_DIR OUT_DIR

PREDICTED: the 1.0-predictions branch's tree, e.g.
    git show 1.0-predictions:src/TreeData/1_0/tree.json > predicted_tree.json
REAL: the exported TreeData/1_0/tree.json.  OLD: TreeData/0_5/tree.json.
IN_DIR: a Builds folder (searched recursively). Writes rewritten copies under OUT_DIR (same
relative paths, never in place) and OUT_DIR/migration_report.md.

Only <Spec treeVersion="1_0"> specs are touched; 0_x specs are left for PoB's own tree conversion.
Node ids are mapped in Spec@nodes, AttributeOverride@{str,dex,int}Nodes, Socket/SocketIdURL@nodeId
and masteryEffects:
- an id that exists in the real tree is kept (the predictor reused 0.5 ids for kept nodes);
- an id the predictor invented (a predicted new node) goes to the nearest unused real node that is
  new in 1.0, same kind first, within RADIUS, preferring a name match;
- predicted ascendancy nodes map by name within the same ascendancy, then by nearest
  position relative to the ascendancy start;
- anything else is dropped and listed in the report.
The class and ascendancy are re-pointed by NAME (the predicted internal ids, e.g. Shadow1 =
Infiltrator, may differ from the real ones). PoB will drop allocations that are no longer
connected when the build loads, so open each migrated build and re-path where the report says so.
"""
import json, math, re, sys
from pathlib import Path

RADIUS = 250


def load(p):
    t = json.load(open(p, encoding="utf-8"))
    c = t["constants"]
    radii, angles, groups = c["orbitRadii"], c["orbitAnglesByOrbit"], t["groups"]
    nodes = {}
    for k, n in t["nodes"].items():
        if not isinstance(n, dict) or k == "root" or n.get("group") is None:
            continue
        g = groups[n["group"] - 1] if isinstance(groups, list) else groups.get(str(n["group"]))
        if not g:
            continue
        o, oi = n.get("orbit", 0), n.get("orbitIndex", 0)
        try:
            a = angles[o][oi]
        except (IndexError, KeyError):
            a = 0
        kind = ("keystone" if n.get("isKeystone") else "socket" if n.get("isJewelSocket") else
                "notable" if n.get("isNotable") else "attribute" if n.get("isAttribute") else "small")
        nodes[int(k)] = dict(n, id=int(k), kind=kind, x=g["x"] + math.sin(a) * radii[o], y=g["y"] - math.cos(a) * radii[o])
    return t, nodes


def asc_index(tree):
    """internalId -> (className, ascName); and (className, ascName) -> (classIndex, internalId)."""
    by_internal, by_name = {}, {}
    for ci, cl in enumerate(tree["classes"]):
        for a in cl.get("ascendancies", []):
            by_internal[a.get("internalId") or a.get("id")] = (cl["name"], a["name"])
            by_name[(cl["name"], a["name"])] = (ci, a.get("internalId") or a.get("id"))
    return by_internal, by_name


class Mapper:
    def __init__(self, P, R, O):
        self.P, self.R, self.O = P, R, O
        self.real_new = [r for nid, r in R.items() if nid not in O and not r.get("ascendancyName")]
        self.asc_start = {}
        for tree in (P, R):
            for n in tree.values():
                if n.get("isAscendancyStart"):
                    self.asc_start[(id(tree), n["ascendancyName"])] = n

    def map(self, nid, used):
        if nid in self.R:
            return nid, "kept"
        p = self.P.get(nid)
        if p is None:
            return None, "unknown id"
        if p.get("ascendancyName"):
            asc = p["ascendancyName"]
            cands = [r for r in self.R.values() if r.get("ascendancyName") == asc and r["id"] not in used]
            # a name match only counts when the name is unique in that ascendancy in both trees
            same = [r for r in self.R.values() if r.get("ascendancyName") == asc and r.get("name") == p.get("name")]
            psame = [q for q in self.P.values() if q.get("ascendancyName") == asc and q.get("name") == p.get("name")]
            if len(same) == 1 and len(psame) == 1 and same[0]["id"] not in used:
                return same[0]["id"], "asc by name"
            ps, rs = self.asc_start.get((id(self.P), asc)), self.asc_start.get((id(self.R), asc))
            if ps and rs and cands:
                px, py = p["x"] - ps["x"], p["y"] - ps["y"]
                best = min(cands, key=lambda r: math.hypot(r["x"] - rs["x"] - px, r["y"] - rs["y"] - py) + (0 if r["kind"] == p["kind"] else RADIUS))
                if math.hypot(best["x"] - rs["x"] - px, best["y"] - rs["y"] - py) < RADIUS:
                    return best["id"], "asc by position"
            return None, f"ascendancy node not found ({asc})"
        best, cost = None, None
        for r in self.real_new:
            if r["id"] in used:
                continue
            d = math.hypot(r["x"] - p["x"], r["y"] - p["y"])
            if d >= RADIUS:
                continue
            c = d + (0 if r["kind"] == p["kind"] else RADIUS) - (100 if r.get("name") and r.get("name") == p.get("name") else 0)
            if cost is None or c < cost:
                best, cost = r, c
        if best:
            return best["id"], "new node by position"
        return None, "no real node nearby"


def main():
    pred_p, real_p, old_p, in_dir, out_dir = sys.argv[1:6]
    predT, P = load(pred_p)
    realT, R = load(real_p)
    _, O = load(old_p)
    p_int, _ = asc_index(predT)
    _, r_name = asc_index(realT)
    real_class_by_name = {cl["name"]: (ci, cl) for ci, cl in enumerate(realT["classes"])}
    pred_classes = predT["classes"]
    M = Mapper(P, R, O)
    in_dir, out_dir = Path(in_dir), Path(out_dir)
    report = ["# Predicted-tree build migration", ""]
    for f in sorted(in_dir.rglob("*.xml")):
        text = f.read_text(encoding="utf-8", errors="replace")
        if 'treeVersion="1_0"' not in text:
            continue
        lines, notes, file_map = [], [], {}

        def fix_spec(spec):
            used, idmap, stats = set(), {}, {}

            def m(nid):
                if nid not in idmap:
                    new, how = M.map(nid, used)
                    idmap[nid] = new
                    stats[how] = stats.get(how, 0) + 1
                    if new is not None:
                        used.add(new)
                    else:
                        nm = (P.get(nid) or {}).get("name", "?")
                        notes.append(f"  - dropped {nm} ({nid}): {how}")
                return idmap[nid]

            def ids_attr(mo):
                vals = [v for v in mo.group(2).split(",") if v.strip()]
                out = [str(m(int(v))) for v in vals if m(int(v)) is not None]
                return f'{mo.group(1)}="{",".join(out)}"'
            spec = re.sub(r'\b(nodes|strNodes|dexNodes|intNodes)="([0-9,]*)"', ids_attr, spec)

            def node_attr(mo):
                new = m(int(mo.group(1)))
                return f'nodeId="{new if new is not None else mo.group(1)}"'
            spec = re.sub(r'nodeId="(\d+)"', node_attr, spec)

            def mastery(mo):
                pairs = re.findall(r"\{(\d+),(\d+)\}", mo.group(1))
                kept = [f"{{{m(int(a))},{b}}}" for a, b in pairs if m(int(a)) is not None]
                return f'masteryEffects="{",".join(kept)}"'
            spec = re.sub(r'masteryEffects="([^"]*)"', mastery, spec)

            # class / ascendancy by name
            head = re.match(r"<Spec [^>]*>", spec).group(0)
            new_head = head
            cid = re.search(r'classId="(\d+)"', head)
            aint = re.search(r'ascendancyInternalId="([^"]*)"', head)
            cls_name = None
            if cid and int(cid.group(1)) < len(pred_classes):
                cls_name = pred_classes[int(cid.group(1))]["name"]
            if aint and aint.group(1) in p_int:
                cname, aname = p_int[aint.group(1)]
                if (cname, aname) in r_name:
                    ci, rint = r_name[(cname, aname)]
                    new_head = new_head.replace(aint.group(0), f'ascendancyInternalId="{rint}"')
                    new_head = re.sub(r'ascendClassId="\d+"', f'ascendClassId="{[a["name"] for a in realT["classes"][ci]["ascendancies"]].index(aname) + 1}"', new_head)
                    if aint.group(1) != rint:
                        notes.append(f"  - ascendancy {aname}: internal id {aint.group(1)} -> {rint}")
                else:
                    notes.append(f"  - ascendancy {aname} ({cname}) not in the real tree: check it by hand")
            if cls_name and cls_name in real_class_by_name:
                ci, cl = real_class_by_name[cls_name]
                new_head = re.sub(r'classId="\d+"', f'classId="{ci}"', new_head)
                new_head = re.sub(r'classInternalId="[^"]*"', f'classInternalId="{cl.get("integerId", ci)}"', new_head)
            spec = spec.replace(head, new_head, 1)
            lines.append(", ".join(f"{k} {v}" for k, v in sorted(stats.items())))
            for k, v in idmap.items():
                file_map.setdefault(k, v)
            return spec

        new_text = re.sub(r'<Spec [^>]*treeVersion="1_0"[^>]*>.*?</Spec>|<Spec [^>]*treeVersion="1_0"[^>]*/>',
                          lambda mo: fix_spec(mo.group(0)), text, flags=re.S)
        # jewel trade-URL records live outside <Spec>, keyed by socket node id
        def socket_url(mo):
            old = int(mo.group(2))
            new = file_map.get(old, old) or old
            return mo.group(0).replace(f'name="Jewel {old}"', f'name="Jewel {new}"').replace(f'nodeId="{old}"', f'nodeId="{new}"')
        new_text = re.sub(r'<SocketIdURL [^>]*?(name="Jewel \d+" )?[^>]*?nodeId="(\d+)"[^>]*>', socket_url, new_text)
        dst = out_dir / f.relative_to(in_dir)
        dst.parent.mkdir(parents=True, exist_ok=True)
        dst.write_text(new_text, encoding="utf-8")
        report.append(f"## {f.relative_to(in_dir)}")
        report += [f"- spec {i + 1}: {s}" for i, s in enumerate(lines)] + notes + [""]
    (out_dir / "migration_report.md").write_text("\n".join(report) + "\n", encoding="utf-8")
    print("\n".join(report))


if __name__ == "__main__":
    main()
