# PoE2 1.0 launch day runbook

Trigger: "IT'S LAUNCH DAY". Start from `awlego-dev`; the `1.0-predictions` branch is left behind
(only its builds come along, step 5). Priorities:

1. **An accurate, usable passive tree** in a working PoB (steps 0-4). Nothing else blocks on 1.0 data until this is done.
2. **Bring the builds over** (step 5).
3. **Then, asynchronously:** new supports, skills, items, uniques and mechanics (step 6), each as its own piece of work.

Rehearsed 2026-12-08 against the 0.5 client: the unattended export reproduced `TreeData/0_5`
byte for byte, and re-exporting skills reproduced `Data/Skills` exactly (after 617e1a2b0).

## 0. Preconditions

- **The client is patched.** In Steam, check that the update is downloaded; `Bundles2/_.index.bin` gets a new date.
  Check for 1.0 content from `src/Export/ggpk`:
  `bun_extract_file.exe list-files "D:\SteamLibrary\steamapps\common\Path of Exile 2" | findstr /i knight`.
  No login is needed: the bundles are only Oodle-compressed, not encrypted.
- **Tools** (all untracked, so a fresh worktree needs copies):
  - `src/Export/ggpk/{bun_extract_file.exe,libbun.dll,libooz.dll}` (zao/ooz v0.2.4, from `gh release download v0.2.4 -R zao/ooz`)
  - `src/Export/AutoExport.lua` (master copy: `~/.claude/pob-headless/AutoExport.lua`)
  - the main checkout's `src/Export/ggpk/` also holds the extracted 0.5 data, about 400 MB; that copy is not needed.

## 1. Branch

```
git -c core.longpaths=true worktree add .claude/worktrees/1.0 -b 1.0 awlego-dev
cp src/Export/ggpk/*.exe src/Export/ggpk/*.dll .claude/worktrees/1.0/src/Export/ggpk/
cp ~/.claude/pob-headless/AutoExport.lua .claude/worktrees/1.0/src/Export/
```

Worktrees check out CRLF files; keep `\r\n` in byte-level edits. Everything below runs in the worktree.

## 2. Register the tree version

`src/GameVersions.lua`: append `"1_0"` to `treeVersionList`, add
`["1_0"] = { display = "1_0", num = 1.0 }` to `treeVersions`, and set `liveTreeVersion = "1_0"`
(`latestTreeVersion` follows the list). `liveTreeVersion` drives import, Undying Hate and jewel slots.

## 3. Export the tree

From `src/Export` (opens a "Dat View" window that closes itself; under a minute):

```
POB_EXPORT_EXTRACT=1 POB_EXPORT_TREE_VERSION=1_0 POB_EXPORT_SCRIPTS="statdesc,passivetree" \
POB_EXPORT_LOG=<scratchpad>/export_tree.log \
  "../../runtime/Path{space}of{space}Building-PoE2.exe" "<absolute path>\src\Export\AutoExport.lua"
grep -E "^=== |AUTOEXPORT|ERROR|out: " <log>
```

`POB_EXPORT_EXTRACT=1` re-extracts every needed .datc64 (same as holding Ctrl in the GUI). Run it
whenever the client changes (hotfixes!). Output: `src/TreeData/1_0/` (tree.lua, tree.json, sprite sheets).

Expected failure modes, most likely first:

- **Table columns shifted** (`src/Export/spec.lua` out of date): an index error in a `dat(...)`
  read, or nonsense values. Dump the same table with pathofexile-dat, whose community schema is often
  updated within hours (`npx -y pathofexile-dat` with a config.json; example in poe2-timeless
  `data/export-config.json`), line the columns up and fix `spec.lua`. The tree needs `PassiveSkills`,
  `Stats`, `Ascendancy`, `Characters`, `PassiveSkillTrees`, `PassiveTreeExpansion*` and the
  alternate-passive tables.
- **`.psg` version**: `passivetree.lua` stops at `pgb_version ~= 3`. Compare the new file header
  with the version 3 parser (around line 150).
- **New ascendancies** (Knight, Infiltrator, Assassin, the reworked Infernalist): check the "Ascendancy group ...
  not found" lines and `ascedancyReplacements` (around line 504). In the 0.5 client
  `AscendancyShadow1Start` is named "Assassin", so do not assume the predictions' Shadow1 = Infiltrator.
- **Missing stat descriptions**: `TreeData/1_0/missingStats.txt` lists them.

## 3b. Before the client can be exported: tree from GGG's JSON

GGG publishes the tree at https://github.com/grindinggear/poe2-skilltree-export (tags per patch). When that is
out before the client data can be read, build `TreeData/1_0` from it:

```
git clone --depth 1 --branch 1.0.0 https://github.com/grindinggear/poe2-skilltree-export <scratchpad>/ggg
python -I src/Export/Launch/ggg_json_to_tree.py <scratchpad>/ggg src/TreeData/0_5 src/TreeData/1_0
```

Done 2026-12-10 for 1.0.0 (branch `1.0`). The converter takes nodes, groups, connections, classes and jewel slots from
the JSON and reuses the 0.5 art sheets; icons, mastery patterns and ascendancy portraits that 0.5 lacks come
from GGG's half-resolution web sheets (`*.webp`, `spriteCoords` in tree.lua). `--compare` with the JSON of the
baseline's own version checks the converter: the 0.5.5h JSON reproduces `TreeData/0_5` apart from six
connections to two unreleased nodes and four stat lines that changed between patches.

What the JSON cannot give, so the real export (step 3) still has to replace this tree:

- full-resolution art for the new icons, per-ascendancy node frames for the new ascendancies (generic frames are used);
- mastery art on new notables (taken from the group's mastery), `applyToArmour`, ascendancy jewel socket frames
  (all carried over from 0.5 by node id);
- unarmed base damage for Duelist and Shadow (`data.unarmedWeaponData`, assumed values);
- 1.0 "variant" notables (`variantEffects`, e.g. Bannerlord, Implanted Gems) have no option nodes in the JSON.
  The converter creates one small option node per effect around the notable, as the 0.5 tree had them. The
  option ids are the effect ids, which match the 0.5 option nodes.

## 4. Make it usable, then commit

- Start PoB from the worktree (GUI test recipe in memory `project_claude_harness`: launch
  `runtime/Path{space}of{space}Building-PoE2.exe` from the worktree, never touching the user's
  running PoB). Check every class and ascendancy (pick each, path from the start, ascend points),
  jewel sockets and radii, keystone and notable text, attribute node choices, weapon-set passives, and
  tree search.
- **Unparsed node text** shows red in tooltips. Regenerate the ModCache
  (`REGENERATE_MOD_CACHE=1 python -I ~/.claude/pob-headless/pobhost.py`; POB_REPO = the worktree) and
  list the tree lines that failed to parse. Fix the important ones in `Modules/ModParser.lua`; the rest
  goes on the async list.
- Specs: `POB_REPO=<worktree> python -I ~/.claude/pob-headless/pobhost.py specs ../spec/System/*.lua`. Tests pinned to
  0.5 node ids should call `ConvertToVersion(liveTreeVersion...)` or pin `"0_5"`.
- Commit: tree data, GameVersions, parser fixes, ModCache. **Milestone: a working PoB with the real tree.**

## 5. Bring the builds over

- **0.x builds** (`src/Builds`, mostly `0_5`): PoB converts a spec when you switch its tree version.
  Kept nodes keep their ids, so most allocations survive; moved or removed nodes drop out. Converting each
  on open is fine; a headless batch (`build.treeTab:ConvertToVersion("1_0", ...)` + save) is optional.
- **Predicted-tree builds** (`.claude/worktrees/1.0-predictions/src/Builds`, `treeVersion="1_0"`):

  ```
  git show 1.0-predictions:src/TreeData/1_0/tree.json > <scratchpad>/predicted_tree.json
  python -I src/Export/Launch/migrate_predicted_builds.py <scratchpad>/predicted_tree.json \
      src/TreeData/1_0/tree.json src/TreeData/0_5/tree.json \
      ../.claude/worktrees/1.0-predictions/src/Builds "src/Builds/From 1.0 predictions"
  ```

  It rewrites node ids. Kept ids pass through. Predicted new nodes go to the nearest real new node
  (same kind first, within 250 units). Ascendancy nodes map by unique name, then by position relative
  to the ascendancy start. The class and ascendancy are re-pointed by name. `migration_report.md`
  lists every dropped node. Open each build, re-path where needed, then save. Items and gems that came from
  preview data (trap and dagger bases, preview skills, `1.0 (Preview)` uniques) need the real data from step 6. Tested
  2026-12-08 against a renumbered copy of the predicted tree: 1531/1531 references mapped correctly.

## 6. Async: everything else

Each of these is its own piece of work once step 4 has landed. Run statdesc first (other exports read it):

```
POB_EXPORT_SCRIPTS="statdesc,skills,skillGemList" ...     # gems + supports
POB_EXPORT_SCRIPTS="bases,mods,essence,soulcores" ...      # items and crafting
POB_EXPORT_SCRIPTS="minions,spectreList,bossData,worldAreas,miscdata,costs,pantheons,legionPassives,uModsToText,flavourText,modScalability" ...
```

- After every `skills` run, check for calc wiring the export dropped:
  `python -I src/Export/Launch/statmap_diff.py <copy of Data/Skills from before> src/Data/Skills --templates src/Export/Skills`.
  Port wanted LOST entries into `src/Export/Skills/*.txt` (a `statMap = { ... }` block before `#mods`);
  a renamed stat needs its new id. Never put statMaps only in the generated `Data/Skills` files.
- Uniques are hand-maintained (not exported); add the 1.0 ones from the patch notes or trade data.
- New mechanics need calc support, one mechanic at a time, each with a spec.

## Pitfalls seen in the rehearsal

- Claude Code shells set `NoDefaultCurrentDirectoryInExePath=1`, so `cd ggpk && bun_extract_file.exe`
  fails as "not recognized" in a plain cmd. The AutoExport run inside the real runtime was not affected. The headless
  `~/.claude/pob-headless/exporthost.py` puts ggpk on PATH, but it cannot run `passivetree`, because the
  sprite sheets need the runtime's native Texture API.
- `__mainObject__` exists only in the headless shim; in the real runtime use the `launch` global.
- `passivetree_ggg.lua` still hard-codes `"0_5"`. It is not needed for the tree.
