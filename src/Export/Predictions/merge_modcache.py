"""Merge a regenerated Data/ModCache.lua into the committed one.

Regenerating the mod cache (REGENERATE_MOD_CACHE=1) only keeps the lines parsed in that run, i.e. the latest tree.
The predicted tree is the latest tree, so a plain regeneration would drop lines that only the live tree uses.
This keeps the committed file as it is, replaces the entries whose value changed and inserts the new ones in
sorted position (the "end)();(function()" chunk breaks and every line's own line ending stay where they are).

Run from src/ after regenerating:  python -I Export/Predictions/merge_modcache.py COMMITTED.lua [REGENERATED.lua]
  COMMITTED.lua    copy of the cache taken before regenerating (cp Data/ModCache.lua COMMITTED.lua)
  REGENERATED.lua  defaults to Data/ModCache.lua, which is also where the result is written
"""
import re
import sys

ENTRY = re.compile(r'^c\["((?:[^"\\]|\\.)*)"\]=')
EOL = "\r\n"


def read_lines(path):
    """Lines with their own line endings kept (the committed file mixes CRLF and LF)."""
    with open(path, encoding="utf-8", newline="") as f:
        return f.read().splitlines(keepends=True)


def key_of(line):
    m = ENTRY.match(line)
    return m.group(1) if m else None


def main():
    committed = read_lines(sys.argv[1])
    regen_path = sys.argv[2] if len(sys.argv) > 2 else "Data/ModCache.lua"
    regen = {key_of(line): line.rstrip(EOL) for line in read_lines(regen_path) if key_of(line) is not None}
    have = {key_of(line) for line in committed if key_of(line) is not None}
    changed = []
    out = []
    # Lua's pairsSortByKey sorts with <, which compares strings bytewise
    added = sorted((k for k in regen if k not in have), key=lambda k: k.encode("utf-8"))
    pending = list(added)
    for line in committed:
        k = key_of(line)
        body = line.rstrip(EOL)
        if k is not None:
            while pending and pending[0].encode("utf-8") < k.encode("utf-8"):
                out.append(regen[pending.pop(0)] + "\n")
            if k in regen and regen[k] != body:
                changed.append(k)
                line = regen[k] + line[len(body):]
        elif line.startswith("end)();") and not line.startswith("end)();(function()"):
            # the closing line: anything still pending sorts after the last entry
            while pending:
                out.append(regen[pending.pop(0)] + "\n")
        out.append(line)
    with open("Data/ModCache.lua", "w", encoding="utf-8", newline="") as f:
        f.write("".join(out))
    print("%d committed entries, %d regenerated: %d added, %d changed" % (len(have), len(regen), len(added), len(changed)))
    for k in added[:60]:
        print("  + " + k)
    for k in changed[:60]:
        print("  ~ " + k)


if __name__ == "__main__":
    main()
