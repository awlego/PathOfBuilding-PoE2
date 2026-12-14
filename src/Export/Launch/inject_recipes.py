# Copy anoint recipes (client data) onto a tree.lua that lacks them (GGG's JSON export has no recipes).
# usage: inject_recipes.py <tree with recipes> <tree to patch>
import re, sys
def nodes(lines):
    """yield (id, start, end) for each node in the top-level nodes table"""
    i = next(k for k, l in enumerate(lines) if l.rstrip('\r\n') == '\tnodes={')
    k = i + 1
    while not lines[k].startswith('\t}'):
        m = re.match(r'\t\t\[(\d+)\]=\{', lines[k])
        if m:
            e = k + 1
            while not lines[e].startswith('\t\t}'): e += 1
            yield int(m.group(1)), k, e
            k = e
        k += 1
src = open(sys.argv[1], encoding='utf-8', newline='').readlines()
dst = open(sys.argv[2], encoding='utf-8', newline='').readlines()
recipes = {}
for nid, s, e in nodes(src):
    name = next((l.strip() for l in src[s:e] if l.startswith('\t\t\tname=')), None)
    for k in range(s, e):
        if src[k].startswith('\t\t\trecipe={'):
            j = k
            while not src[j].startswith('\t\t\t}'): j += 1
            recipes[nid] = (name, [l.rstrip('\r\n') for l in src[k:j + 1]])
nl = '\r\n' if dst[0].endswith('\r\n') else '\n'
out, pos, done, renamed, has = [], 0, 0, [], 0
for nid, s, e in list(nodes(dst)):
    if nid not in recipes: continue
    body = dst[s:e]
    if any(l.startswith('\t\t\trecipe={') for l in body): has += 1; continue
    name = next((l.strip() for l in body if l.startswith('\t\t\tname=')), None)
    if name != recipes[nid][0]: renamed.append((nid, recipes[nid][0], name)); continue
    # keys are sorted: recipe goes before the first key that sorts after it
    at = next(k for k in range(s + 1, e + 1) if dst[k].startswith('\t\t}') or (re.match(r'\t\t\t[A-Za-z]', dst[k]) and dst[k].strip() > 'recipe'))
    out += dst[pos:at] + [l + nl for l in recipes[nid][1]]
    pos = at; done += 1
out += dst[pos:]
open(sys.argv[2], 'w', encoding='utf-8', newline='').write(''.join(out))
print('recipes in source', len(recipes), 'injected', done, 'already had', has, 'skipped (name differs)', renamed)
