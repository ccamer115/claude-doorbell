# V70 SHIP CHECKLIST: one file for every night's work (Claude2 B9, 14 Dec 2026). Fiction: a video game.
Start here. Other docs: `docs/v70_architecture.md` (how the game is built, gate table), `docs/v70_switches.md` (every switch), `docs/v70_exemptions.md` (every written exemption).

## 1. Standing rules
- **NO-OFF (Costa 14 Dec 14:07Z):** "we have to stop throwing stuff in as switched off". Nothing ships OFF. A switch that must stay OFF needs, in its HANDBACK.md, a written reason AND the date it goes ON (or the PC row that decides it). Otherwise it is not accepted. Turn an OFF switch ON, or remove its dead arm.
- **Frame cost (Costa 14 Dec 02:08Z):** anything that could cost frame rate needs a before/after frame number. If the cloud can't give one, write "PC row owed" with the command.
- **Own files only.** A diff touches its own feature files plus the one-line hooks it needs. Check the scope with `grep '^diff --git' <diff>` before handing it back.
- **No push to GitHub** without Costa's word. Folders and diffs go to `/mnt/project-files/CRV17C/...`; the doorbell thread syncs.
- **Rule 6:** every new check is seen failing once (its red).

## 2. One diff = one complete item (all of these in the SAME diff)
1. **Data ON:** `data/v70/<name>.json` with `"flags": {"<name>_v70": true}` and a `_comment` saying what it does, the env (`REACH_<NAME>_V70=on|off` wins), the gauge, the red and the PLAY_SAFE line.
2. **Reader:** `fps/v70/<name>/<name>.gd`, with env > data, cached once, and `off` = the old behaviour exactly.
3. **Gauge:** `tests/v70<name>/` names the switch `<name>_v70` in its header (covmap reads names). Exit codes: **PASS 0, FAIL 1, SKIP/inconclusive 3**, watchdog 2. A runner `.sh` uses `set -o pipefail` and ends on `exit $bad` (never on echo/grep). A SKIP is either written in `data/v70/gauge_skips.json` (key `test|check|item`, why/who/date) or exits 3.
4. **Red:** env `REACH_<NAME>_V70=off` (or `-- off`) and/or `REACH_<NAME>_CONTROL=<arm>` (planted defect, gauge only). It must FAIL **on the row it claims**, with exit 1. A timeout or crash is not a red. Log the red run in the item folder.
5. **PLAY_SAFE line:** `set REACH_<NAME>_V70=off` in the hand-back (the stack owner adds it to `PLAY_SAFE_<base>_full.bat`).
6. **Register:** `data/v70/swreg.json` gets an entry for the switch AND each `*_CONTROL` arm: `owner`, `born` 70, `default` true, `expires` 73, `files`, and a `note` naming the **gauge path and the red arm** (e.g. "gauge tests/v70x (red: -- off, REACH_X_CONTROL=y)"). Add switch entries next to the other switches and control arms next to the other `REACH_*_CONTROL` entries. `test_lever` is only for a switch whose OFF is the play value (X5).
7. **Removals:** a removed flag gets a row in `data/v70/removed_flags.json`. The V58 loaders read a MISSING flag as ON.
8. **JSON edits:** parse and dump (or insert text whole). Never delete lines from a JSON list (that broke play_env.json pairs).
9. **Header:** `fps/v70/*.gd` header block from `tools/v70/hdr/v70hdr.py write . --playsafe <bat>`.

## 3. Gates (run all before a hand-back; exact commands, tree = `.`)
| gate | command | GREEN line |
|---|---|---|
| import / parse | `godot --headless --path . --import` then grep `Parse Error|Compile Error` | 0 |
| switch register | `python3 -I tools/v70/swreg/swreg.py check .` | SWREG RESULT GREEN |
| PLAY_SAFE | `python3 -I tools/v70/cut/playsafe_gate.py . <PLAY_SAFE.bat>` | 0 missing |
| duplicate keys | `python3 -I tools/v70/dupkeys/dupkeys.py check .` | DUPKEYS RESULT GREEN |
| flag vs comment | `python3 -I tools/v70/flagdoc/flagdoc.py .` (a tree path; a wrong path exits 2) | -> GREEN |
| removed flags | `python3 -I tools/v70/rmflag/rmflag_gate.py .` | RMFLAG RESULT PASS |
| exemptions | `python3 -I tools/v70/exledger/exledger.py check .` | EXLEDGER GREEN |
| bat drift | `python3 -I tools/v70/batenv/batenv.py check host|join <launcher bat>` (not the PLAY_SAFE bat) | GREEN |
| coverage map | `python3 -I tools/v70/covmap/covmap.py check .` | COVMAP GREEN |
| warnings | `python3 -I tools/v70/warnscan/warnscan.py gate <godot> . -j 4` | 0 new |
| growth | `python3 -I tools/v70/growscan/growscan.py check --root .` | GROWSCAN RESULT GREEN |
| long fn / magic numbers | `python3 -I tools/v70/u5scan/u5scan.py check .` | U5SCAN GREEN |
| dead code | `python3 -I tools/v70/deadcode/deadcode.py` | DEADCODE PASS |
| headers / switch doc | `v70hdr.py check . --playsafe <bat>`, `swdoc.py check . --playsafe <bat>` (without the bat both read stale) | GREEN |
| test honesty | `python3 -I tests/v70testskip/lint_skip.py tests` (needs the dir; none = exit 2) | TESTSKIP PASS |
| approved sounds | `python3 -I tools/rules/v70_sound_approved.py` | PASS |
| goldens | `python tests/golden/run_golden.py check` (cloud = A/B on one rig only) | 6/6 SAME or a named mover |

## 4. Hand-back folder (`CRV17C/<queue>/<id>/`)
`<item>_on_<base sha8>.diff` (base named), `HANDBACK.md` (result first; measured vs guessed; ON PASS + each red FAIL with its row; PLAY_SAFE line; PC rows owed with command and expected), `STATUS.md` stamped with `date -u`, `SHA256`. Rebase onto a new PC head as soon as it lands (`git apply --3way`). Keep the head's copy where it already holds the same fix.

## 5. Cloud rig (stand-ins; never commit them, all gitignored)
Placeholder `fps/assets/models/rifle.glb` and soldier glbs (`assets/candidates/astra/d06_t3/*.glb`, nodes Hips/Torso/Head/ArmL/ArmR/LegL/LegR/Hand), the real Rim `data/v67/desertrim/height_2m.r16`, the FTK stand-in kit (`QUEUE_NEXT/X2_ROCKVAR/mkftk_standin_kit.gd`), then `--import`. Renders: `xvfb-run -a -s "-screen 0 1600x900x24" godot --rendering-driver opengl3`. Rows that need real art, timing or walk grids are "PC owed".
