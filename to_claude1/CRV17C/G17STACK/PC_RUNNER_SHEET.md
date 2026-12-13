# G17STACK: landing v3 + N1b + Z1 + diff-03 + seatbool + Z3 stalltp on G17 (PC runner sheet)
Claude2, cloud, 13 Dec 2026 ~21:48Z. Fiction: a video game. Everything below was measured in the cloud tree /tmp/g17. Boot_world numbers come from the 6f thread, not this sheet.

## 0. Base
G17 = be98dcaf + CRV17B/G17/g17_full.diff (00fba508).
- Cloud rebuild: 8d973774-equivalent + 8d973774_to_895bbfae.diff + 895bbfae_to_be98dcaf.diff (98926e63) + g17_full.diff.
- All of these applied clean.
- All 72 files map to the 5 features in git_log_895bbfae_to_ea3ac37b.txt:
  - flyhitch: fps/v69/flyin/flyin.gd and tests/v70flyhitch/ri_flyhitch.gd
  - wreckdig, gfxlevel/res1440, drbc12 and chingun: the rest
- No stray files.

## 1. Apply order
Apply in this order on G17 with `patch -p1 -F0` or `git apply`. Every step applies clean, with no fuzz.

| # | item | file (CRV17C/...) | sha8 | result on G17 |
|---|---|---|---|---|
| 1 | I5 v3 **resolved** | G17STACK/v3_on_G17_resolved.diff | 0923695b | clean, line offsets only |
| 2 | N1b | N1/N1b_cut_addons_drivewall2_on_v3_main895bbfae.diff | 96c6a9f2 | clean, 0 offsets |
| 3 | Z1 | Z1/z1_posthull_fix_on_v3_main_N1b.diff | 6d0249f5 | clean, 0 offsets |
| 4 | diff-03 | U2/in/diff03_bool_on_8d973774.diff | e32b3444 | clean, 6 offsets |
| 5 | seatbool add-on | X2/seatbool/seatbool_v70_addon_on_diff03.diff | 4a46f4e2 | clean, 0 offsets |
| 6 | Z3 stalltp | Z3/stalltp_v70_on_50040a12.diff | 86959ff3 | clean, 1 offset |

- **Do NOT apply the raw I5 v3 (61f92b37) on G17.** It stops at two places:
  - "Reversed (or previously applied)" on flyin.gd, and "file exists" on ri_flyhitch.gd.
  - A failed hunk in fps/v66/crash/mgr.gd.
- **Resolution** (this is what the resolved diff contains, 0923695b):
  - (a) **Flyhitch half of v3 dropped.** v3's flyin.gd and ri_flyhitch.gd sections are the FLYIN_HITCH item. Applying them to 8d973774 gives files byte-identical to G17's. So flyhitch has already landed, the same code.
  - (b) **mgr.gd hunk 1 resolved.** v3 adds `const ReapCapV70 := preload("res://fps/v70/reapcap/reapcap.gd")` after the HullDmg const. G17 (wreckdig) adds `const WD := preload(...)` at the same place. Keep both lines, ReapCapV70 first, then WD. mgr.gd hunks 2-4 apply as they are.
- Files that both v3 and G17 touch (all merged by patch, no hand edits apart from (b)):
  - client/hud/esc_menu.gd
  - fps/v59/escmenu/body_settings.gd
  - fps/v66/desert/desert_game_node.gd
  - fps/v66/ffx02/bind.gd
  - fps/v66/crash/mgr.gd
- One-shot alternative: G17STACK/full_stack_on_G17.diff (2320eee8, 306 files) = steps 1-6 together.
- **Z3's flyhitch half** (Z3/flyhitch_v70_on_50040a12.diff, 082290e7) neither conflicts nor has already landed.
  - It is the missing on/off switch for flyhitch: data/v70/flyhitch.json ON, fps/v70/flyhitch reader, and the flyin.gd gate.
  - It applies clean as step 7 on top of the full stack (measured).
  - It is optional tonight. Without it, flyhitch still has no switch of its own. PLAY_SAFE covers it anyway through REACH_FLYIN_V69=off.

## 2. Gates (cloud, full stack, P1 final_pass.sh with --base 08fc4c20 --stack stack_list.txt)
| gate | verdict | note |
|---|---|---|
| APPLY | PASS | all clean; the result equals the tree |
| PARSE | PASS | 0 bad of 243 changed .gd files (--check-only) |
| OPCLASH | PASS | 34 wire ids, 12 survival ops, 10 net files |
| ENVGATE | PASS* | run by hand (envgate.py is not in the tree; taken from I3). 1 FAIL = REACH_BUYNEW_V70, the known false alarm (see below) |
| PLAYSAFE | PASS | GREEN: 63 switches, 0 failing, 0 missing PLAY_SAFE lines (one-switch Godot probes) |
| PSGEN (make_playsafe) | PASS* | 64 switches; 1 flag, REACH_BUYNEW_V70 STRAY |
| NAMES (check_names) | PASS* | 10 names; 1 unknown: REACH_FLYIN_V69 |

\* Both flags are known tool false alarms that were also present on G17 alone:
- BUYNEW_V70 is read through the composed name `"REACH_" + name` in fps/v58/loader.gd, for req.json's buynew_v70 flag.
- FLYIN_V69 is the flyin_v69 flag in data/v69/flyin.json (default ON), read through the composed name in fps/v69/flyin/loader.gd:26.
- The tools only scan data/v70.

Logs: G17STACK/logs/p1_full/, logs/envgate.log, logs/psgen_names_stack/.

## 3. PLAY_SAFE
- **G17's own PLAY_SAFE.bat is RED on the stack: 56 MISSING.** Use **G17STACK/PLAY_SAFE_G17STACK.bat** (b37598fe). It is G17's bat with 56 `set "REACH_<X>=off"` lines (and a rem) added before the launch block; nothing else changes.
- 54 of those lines are already in N1b's PLAY_SAFE_N1b.bat with the same values. The 2 new ones are:
  - `set "REACH_SEATBOOL_V70=off"`
  - `set "REACH_STALLTP_V70=off"`
- N1b's bat has 3 more lines: EARLYJOIN_V69, FORTWEAP_V69 and IDCLASH_V69. Nothing in this tree reads them, so they were left out on purpose (they would be STRAY).
- No value conflicts between the G17 bat and the N1b bat.

## 4. Switch defaults (data/v70, stacked tree)
- 59 flags default **ON**. This covers every new CRV17/CRV17B/CRV17C switch from v3, plus N1b's ctlrole, drivewall2 and tokenkick, seatbool_v70 and stalltp_v70, and G17's own switches.
- Default **OFF**:
  - n18_v70 (G17, unchanged)
  - poolwarm_v70 (N1b; needs no bat line)
- Unswitched code:
  - **Z1**, a null guard in posts_r7.gd:24. It fixes the SCRIPT ERROR that v3's crv13_hangarstrip causes; turning crv13 off is the other way to avoid it.
  - **diff-03**'s boarding hunks are all behind seatbool_v70. Off gives the pre-diff-03 boarding rule (X2 gauge: ON PASS, OFF PASS, base parity PASS, red FAIL 6/8).

## 5. Expected golden changes (re-record, with the reason)
| golden | change | cause | intended? | proof |
|---|---|---|---|---|
| boot_world classes.Node3D / nodes_total | +1 / +1 | stormwarm_v70 (v3, CRV17B #12): node added at storm_view.gd:113-115 | yes, v3 design | REACH_STORMWARM_V70=off removes exactly 1 Node3D and 1 node (GOLDEN_G17/node3d_static.md, RUN CONFIRM) |
| boot_world aircraft[0] = vehicles[1] (Drawbridge) | (-5463.091, 6872.810, 5458.091) -> (-5462.518, 6875.299, 5457.518) m | dbstall50_v70 (v3, Costa 17:34Z "50 m/s stall") | yes | REACH_DBSTALL50_V70=off puts it back (GOLDEN_G17) |
| hit_table, soldier_trace | moves | **farhitnow_v70** (v3) | **yes, confirmed by the PC** | =off proof run by the 6f thread |
| boot_world on the full stack (Z1, diff-03, seatbool, stalltp on top) | anything more | 6f thread is running it now | - | the 6f thread's report |

Cloud read of the 4 later items:
- Z1 only acts where the hidden hangar's mesh is null.
- diff-03/seatbool only act on boarding paths.
- stalltp only acts when a flying craft moves further than max(30 m, 4 x speed x dt) in one tick.
- None of them runs during the boot_world census, so no further boot_world move is expected from them. This is a guess until the 6f thread's run confirms it.

## 6. Risk per item and what can be dropped tonight
Each drop set was measured: it applies clean on G17 at -F0. A drop set's parse check was NOT re-run (only the full stack was parsed).

| item | risk | can drop alone? | depends on / needed by |
|---|---|---|---|
| v3 (276 files, ~50 switches) | highest: the bulk of the change; every switch has its own off line | only together with N1b and Z1 | N1b was built on v3; Z1 fixes a v3 error. Dropping v3 + N1b + Z1 leaves diff-03 + seatbool + stalltp, which applies clean |
| N1b (17 files: ctlrole, drivewall2, tokenkick) | low-medium | yes (v3 + Z1 + diff-03 + seatbool + stalltp is clean) | needs v3 |
| Z1 (3 files, null guard) | very low | possible, but **keep it if v3 lands**: without it, posts_r7.gd:24 SCRIPT ERRORs every r7 floor test (or set REACH_CRV13_HANGARSTRIP off) | needs v3 to matter |
| diff-03 (7 files, boarding) | medium: changes offline boarding (X2 M-1) | yes, **only with seatbool**: drop both, or keep both | seatbool needs diff-03 (seatbool alone FAILS to apply) |
| seatbool (9 files) | low: only adds the switch over diff-03 | no: never land diff-03 without it (diff-03 would be unswitched) | needs diff-03 |
| Z3 stalltp (4 files) | low: only ignores teleports; no flight assist (FLIGHT RULE kept) | yes | none |
| Z3 flyhitch switch (optional step 7) | very low | yes (it is not in the main stack) | needs G17's flyhitch |

**Smallest safe set if time is short:** stalltp alone, or diff-03 + seatbool + stalltp. Both are clean on G17. Everything else goes in as the full block v3 + N1b + Z1.

## 7. What the PC runs
1. Check out G17 (ea3ac37b) and confirm the input sha8s in the table above.
2. Apply steps 1-6 (or full_stack_on_G17.diff). Optionally apply step 7. Commit.
3. Copy PLAY_SAFE_G17STACK.bat in as PLAY_SAFE.bat.
4. Run `GODOT=<godot> bash CRV17C/P1/final_pass.sh --tree <tree> --bats <bats> --base <G17 commit> --stack <list>`.
   - Expect GATES PASS.
   - Expect PSGEN/NAMES to show only the BUYNEW_V70 / FLYIN_V69 false alarms.
5. Run goldens. Re-record only the rows in section 5, each after its =off proof.
