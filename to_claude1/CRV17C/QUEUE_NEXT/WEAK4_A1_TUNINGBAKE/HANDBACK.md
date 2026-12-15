---
id: WEAK4 A1 (RESCORE 40c89b29, area 1 Architecture, move 1: bake the 8 tuning overlays)
from: Claude2
status: DONE (PC owes one bake: see PC rows)
finished_utc: 2026-12-15 ~09:20Z
machine: cloud
weekly_usage: not readable from the cloud thread
laptop_health: na (cloud)
---
# tunebake_v70 ON: the tuning table is one baked file (data/v70/tuning_final.txt) the game reads at boot, with a guard that falls back to the 8-overlay chain whenever the launch differs

## What was done
- The 8 overlays demo.gd ran one after another are now one ordered list: fps/v70/tunebake/tunebake.gd STEPS. It has the same order, and chain() runs it.
- tools/v70/tunebake/tunebake.py write <godot> bakes the chain's table for each launch env into data/v70/tuning_final.txt. The writer's index is tuning_final.entries.json. The two envs:
  - "bare": no REACH_ env;
  - "play": tools/v70/batenv/play_env.json.
- The file uses Godot var_to_str, so every type is kept (no JSON int/float drift). That makes it the one file holding the shipped table.
- Each entry is keyed <mode>@<machine>. machine is heights or noheights, because the desert spawn rows read the .r16 height maps, which are machine-local and gitignored.
- Boot (demo.gd, switch ON) uses a baked entry only when its guard matches the launch. The guard covers:
  - the REACH_ env of every flag name in the step scripts and the scripts they load (the list is stored in the entry);
  - the md5 of every data file they name, fps/data/tuning.json and the desert map json;
  - whether the .r16 files are present.
  Anything else, such as PLAY_SAFE, an env override or a changed data file, runs the chain exactly as before. The boot log prints "TUNEBAKE: tuning table from <source>".
- Gate: tunebake.py check <godot> is RED when an entry this tree bakes is missing or stale.

## Measured (cloud)
- Boot cost: table() 4.2 ms (baked) vs chain() 58 ms (cold, the order favours the second call; PC owed).
- boot_world golden under the play env: the log says "baked:play@noheights", and the ON dump == the OFF dump (cmp, byte-identical).

## Where it is (CRV17C/QUEUE_NEXT/WEAK4_A1_TUNINGBAKE/)
- tunebake_v70_on_40c89b29_S3_red40c.diff: on 40c89b29 + S3 + RED40C.
- S3_red40c_tunebake_on_40c89b29.diff: all three, on plain 40c89b29.
- PLAY_SAFE_40c89b29_tunebake.bat: the PC bat + `set "REACH_TUNEBAKE_V70=off"`.
- logs/, SHA256.txt.

## Checks run
- Gauge tests/v70tunebake/g_tunebake.gd, --mode=bare and --mode=play: PASS 3/3 each.
  - SOURCE: the baked entry is used.
  - SAME: the baked table == the chain (var_to_str).
  - GUARD: with REACH_VEHSWEEP_SPEED_V66 flipped, the chain runs.
- Reds:
  - --control=off: SOURCE FAIL.
  - --control=noguard (REACH_TUNEBAKE_CONTROL, registered): GUARD FAIL. Play also shows SAME FAIL, because the bare table was handed out.
- Stale red: one number changed in fps/data/tuning.json gives check RED (both entries), and the boot falls back to the chain (gauge SOURCE "chain (no baked entry matches ...)").
- Gates GREEN on 40c89b29 + S3 + RED40C + this diff: swreg, hdr, swdoc, dupkeys, gaugecov, growscan, exledger, rmflag, u5scan, deadcode, playsafe 284, ticklint, PERFLOAD-SCAN, tunebake. warnscan is GREEN with the WARNSCAN_40C diff on top.

## PC rows owed
- C27 TUNEBAKE (2 min): on the PC tree, which has the .r16 maps, run `python tools\v70\tunebake\tunebake.py write <godot console exe>` and commit the 2 data files. The bake adds the bare@heights and play@heights entries; without them the PC always runs the chain, which is safe.
- Boot once with PLAY.bat: the log must say "baked:play@heights".
- Add `tunebake.py check` to GATES.

## Questions / blockers
None.
