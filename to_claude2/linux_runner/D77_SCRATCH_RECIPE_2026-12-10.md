---
name: D77 scratch recipe
description: Exact steps that built ~/lr/scratch/d77 (cloud runner, 10 Dec 2026) and the db31 / r4b_db31 rows
---
# D77 scratch recipe (Linux cloud runner, built 10 Dec ~00:00Z)
Fiction: a video game. Machine: 4 cores, 15 GB, Godot 4.7.2, `~/lr` from `linux-runner/runner/setup.sh` (V68 fold2 tree in `~/lr/tree/source`). Desert rows run windowed under Xvfb (`mode: xvfb` in the rows; runrows.py starts Xvfb :99 itself; if it dies, later rows die at 0 s: restart the runner).

## Sources
- `D=~/db/pages/pcbatch` = claude-doorbell branch `pages` (git clone --depth 1 -b pages https://github.com/ccamer115/claude-doorbell.git ~/db; later `git fetch --depth 5 origin pages; git checkout -f <sha>`).
- Edges packages are in `/mnt/project-files/edges/` (D77_PROBE_FIX*, LICH_PROBE_FIX*).

## Build (S=$HOME/lr/scratch/d77/source; `run(){ python3 -I "$@"; }`)
```
bash ~/lr/runner/mkscratch.sh d77            # copy of the V68 fold tree; assets + .godot/imported hard-linked (never patch those)
cp -r $D/shellopen/tree/. $S/                 ; run $D/shellopen/tools/hook_shellopen_v68.py $S --apply     # aboard.gd ramp line 164
cp -r $D/so_add1/tree/. $S/                   ; run $D/so_add1/bat/hook_shellopen_v68.py $S --apply         # nothing to do (present)
cp -r $D/so_add2/tree/. $S/                   ; run $D/so_add2/bat/hook_shellopen_v68.py $S --apply         # setup line 75 added
cp -r $D/so_add2b/tree/. $S/                  ; run $D/so_add2b/bat/hook_shottri_v68.py  $S --apply         # 19 of 19 hooks
cp -r $D/so_add3_db/tree/. $S/                ; run $D/so_add3_db/bat/hook_shottri_add3.py $S --apply       # ADD3 Drawbridge: 1 of 1 hook
                                                run $D/so_add3_db/bat/hook_shottri_v68.py $S --check        # 19 of 19, 0 BAD
cp -r $D/so_add3_bm/tree/. $S/                ; cp -r $D/so_add3_li/tree/. $S/                               # ADD3 Bombard, ADD3 Lich (no new hook)
for d in LICH_PROBE_FIX1 LICH_PROBE_FIX2 D77_PROBE_FIX3 D77_PROBE_FIX4 D77_PROBE_FIX5; do cp -r /mnt/project-files/edges/$d/tree/. $S/; done
# later, in this order: D77_PROBE_FIX6 (db31 run "FIX6"), then D77_PROBE_FIX7 (probe sha e0402b5e37ed11c6; the final db31)
cp -r /mnt/project-files/edges/D77_PROBE_FIX6/tree/. $S/ ; cp -r /mnt/project-files/edges/D77_PROBE_FIX7/tree/. $S/
(cd $S && ~/lr/bin/godot --headless --path . --import --quit)    # new assets/json; imported files land only in the scratch
```
The fold2 tree already holds the CLIPSTRIP hook (clips.gd sha 9b01607e) and edgecaps. For R4b rows add: `cp -r /tmp/r4b/tests /tmp/r4b/data $S/` (R4B_ON_CHECK.zip: probe_r4b_on.gd + D77_GROUP_NODES.txt). pelmerge_v68 is NOT set. Nothing else was applied to d77 (no CRUSHCOVER, E2HOLD, E2WEDGE: those are in `scratch/e2h`; fort chain is in `scratch/fort2`; gscrape/ri_flight in `scratch/ri`).

## Rows (JSON, runrows.py format; copies in `linux-runner/d77_rows/`)
- `db31` (FIX7 probe, switch on): `d77_rows/db31.json`. script res://tests/v68/shottri/probe_shottri_d77.gd, args ["mode=desert"], mode xvfb, limit 2400, pass_re `^D77SHOT[^\n]*(PASS|FAIL)`. Env = the TESTS menu row `v66_desert_play_medium` env (read from `$S/data/ui/tests_menu_v59.json`, key "env" of the row with id v66_desert_play_medium; about 130 REACH_*= vars, all listed in the JSON) + REACH_DESERTRIM_V67=on, REACH_CRAFTW1_V66=on, REACH_CRAFTW1_ROSTER_V66=on, REACH_CRAFTW1_WALK_V66=on, REACH_EDGECAPS_V68=on, REACH_SHOTTRI_PELICAN_V68=on. db32 = same with REACH_SHOTTRI_PELICAN_V68=off.
- `r4b_db31` (id r_db31 in `d77_rows/r4b_desert.json`): the same row + REACH_FFX02_DRAWBRIDGE_R4B_V66=on, REACH_FFX02_DRAWBRIDGE_MERGE_V66=on, REACH_FFX02_HULLPARTS_V66=on (no pelmerge). r_db32 = same with PELICAN off. Bare rows r_db11..r_db16 are in `r4b_bare.json` (headless, --fixed-fps 60).
- Run: `python3 ~/lr/runner/runrows.py <rows.json> --tree $HOME/lr/scratch/d77/source --out $HOME/lr/out/<name> --jobs 1` (absolute --tree path; the runner needs it). One desert row about 450-490 s, 6.5 GB.

## Results to compare (logs in `results-2026-12-09-desertprobes/`)
- db31 FIX7, R4b OFF: PASS (all poses ok; ZONES 474/480).
- r4b_db31, R4b ON: FAIL (8 rows: OUT and POSE in PARKED, M25, M50, M75; REST/FLIGHT ok; FRAMES ok 0.00002; MERGECENSUS model scene drawbridge_r4b_fps.tscn; SKIN lines "74 of 446 bones off rest" in every pose). Log: `r4b_db31.log`.
