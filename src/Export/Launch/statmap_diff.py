"""List calc wiring that a data re-export dropped from the generated skill files.

    python -I statmap_diff.py OLD_SKILLS_DIR NEW_SKILLS_DIR [--templates EXPORT_SKILLS_DIR]

OLD = copy of src/Data/Skills taken BEFORE running the skills export, NEW = src/Data/Skills after.
Compares every statMap entry (stat id -> mapping body) per skill and stat set and prints the ones
that vanished or changed, plus skills that vanished. Hand edits that lived only in the generated
.lua files are exactly what disappears; port the ones still wanted into src/Export/Skills/*.txt
(as a statMap = { ... } block before #mods), then re-run the export.
With --templates it also says whether each lost stat id appears in any template.
act_preview.lua (hand-written, only on the predictions branch) is skipped.
"""
import re, sys
from pathlib import Path

SKILL_RE = re.compile(r'^skills\["([^"]+)"\]\s*=\s*\{', re.M)
ENTRY_RE = re.compile(r'\["([^"]+)"\]\s*=\s*\{')


def block(text, start):
    """text[start] is '{'; return the index just past its matching '}'."""
    depth, i, n = 0, start, len(text)
    while i < n:
        c = text[i]
        if c == '"':
            i = text.index('"', i + 1)
            while text[i - 1] == "\\":
                i = text.index('"', i + 1)
        elif c == "-" and text.startswith("--", i):
            i = text.find("\n", i)
            if i < 0:
                return n
        elif c == "{":
            depth += 1
        elif c == "}":
            depth -= 1
            if depth == 0:
                return i + 1
        i += 1
    return n


def norm(s):
    s = re.sub(r"--[^\n]*", "", s)
    return re.sub(r"\s+", " ", s).strip()


def statmaps(folder):
    out = {}
    for f in sorted(Path(folder).glob("*.lua")):
        if f.name == "act_preview.lua":
            continue
        text = f.read_text(encoding="utf-8", errors="replace")
        starts = [(m.group(1), m.start()) for m in SKILL_RE.finditer(text)]
        for i, (skill, s0) in enumerate(starts):
            s1 = starts[i + 1][1] if i + 1 < len(starts) else len(text)
            seg = text[s0:s1]
            sm = {}
            for k, m in enumerate(re.finditer(r"\bstatMap\s*=\s*\{", seg)):
                b0 = m.end() - 1
                body = seg[b0:block(seg, b0)]
                j = 1
                while True:
                    e = ENTRY_RE.search(body, j)
                    if not e:
                        break
                    e_end = block(body, e.end() - 1)
                    sm[(k, e.group(1))] = norm(body[e.end() - 1:e_end])
                    j = e_end
            out[skill] = (f.name, sm)
    return out


def main():
    args = sys.argv[1:]
    tdir = None
    if "--templates" in args:
        i = args.index("--templates"); tdir = args[i + 1]; del args[i:i + 2]
    old, new = statmaps(args[0]), statmaps(args[1])
    tmpl = "\n".join(p.read_text(encoding="utf-8", errors="replace") for p in Path(tdir).glob("*.txt")) if tdir else None
    lost = changed = 0
    gone = sorted(s for s in old if s not in new)
    for skill, (fname, sm) in sorted(old.items()):
        if skill not in new:
            continue
        nsm = new[skill][1]
        for (k, stat), body in sorted(sm.items()):
            if (k, stat) not in nsm:
                lost += 1
                where = ""
                if tmpl is not None:
                    where = " [stat id IS in a template]" if f'"{stat}"' in tmpl else " [not in any template]"
                print(f"LOST    {fname}:{skill} set{k + 1} {stat} = {body}{where}")
            elif nsm[(k, stat)] != body:
                changed += 1
                print(f"CHANGED {fname}:{skill} set{k + 1} {stat}\n   old {body}\n   new {nsm[(k, stat)]}")
    for s in gone:
        if old[s][1]:
            print(f"SKILL GONE (had {len(old[s][1])} statMap entries): {old[s][0]}:{s}")
    print(f"\n{lost} lost, {changed} changed statMap entries; {len(gone)} skills no longer generated.")


if __name__ == "__main__":
    main()
