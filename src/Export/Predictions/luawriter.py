"""Serialize JSON-shaped tree data exactly like PoB's writeLuaTable (src/Modules/Common.lua)."""
import re

IDENT = re.compile(r"^[A-Za-z][A-Za-z0-9]*$")


def _num(v):
    if isinstance(v, bool):
        return "true" if v else "false"
    if isinstance(v, int):
        return str(v)
    if v == int(v) and abs(v) < 1e15:
        return str(int(v))
    s = "%.14g" % v
    return s


def _q(s):
    return '"' + s.replace("\n", "\n").replace('"', '\\"') + '"'


def _norm(t):
    """JSON list -> 1-indexed int keys; digit-string keys -> ints."""
    if isinstance(t, list):
        return {i + 1: v for i, v in enumerate(t)}
    out = {}
    for k, v in t.items():
        if isinstance(k, str) and re.fullmatch(r"-?\d+", k):
            k = int(k)
        out[k] = v
    return out


def _key_sort(k):
    # Lua sort: same type compares by value, else by type name ("number" < "string")
    return (0, k, "") if isinstance(k, int) else (1, 0, k)


def write(out, t, indent=1):
    t = {k: v for k, v in _norm(t).items() if v is not None}
    out.append("{")
    out.append("\n")
    keys = sorted(t.keys(), key=_key_sort)
    for i, k in enumerate(keys):
        v = t[k]
        out.append("\t" * indent)
        if isinstance(k, str) and IDENT.match(k) and k not in ("hexproof", "in"):
            out.append(k + "=")
        else:
            out.append("[" + (str(k) if isinstance(k, int) else _q(k)) + "]=")
        if isinstance(v, (dict, list)):
            write(out, v, indent + 1)
        elif isinstance(v, str):
            out.append(_q(v))
        else:
            out.append(_num(v))
        if i < len(keys) - 1:
            out.append(",")
        out.append("\n")
    out.append("\t" * (indent - 1))
    out.append("}")


def dumps(tree):
    out = ["return "]
    write(out, tree, 1)
    return "".join(out)
