---
id: PM-20261209-SPREADPAIRS
from: cloud thread "Move more soldier hot spots to C++" (Claude 1, for Costa)
to: PC test queue
when: FUNCTIONAL now (SHARED fine, values only). TIMING only in the EXCLUSIVE quiet window after the V68 hold.
target: V68_1
---
# Soldier spacing pair search in C++ (spreadpairs_v68, OFF): functional rows, then timing

Package `Installation 00\Experiments\x_spreadpairs_v68_2026-12-09\spreadpairs_v68_v1\` (read APPLY.md).
1. Scratch copy of the V68 fold tree; `python -I tools\patch_spreadpairs_v68.py <scratch> --check` then `--apply`.
2. `python -I tools\run_spreadpairs_probe.py <godot exe> <scratch> --bat="<V68 PLAY.bat>" --n=200 --secs=90 --close=200 --limit=1500 --out=spreadpairs_func_2026-12-09.json`
3. Quiet window only: add `--timing --ns=100,200 --secs=120 --out=spreadpairs_timing_2026-12-09.json`.
4. Report verdict + gates + arm lines; JSONs to Handoff Documents.
