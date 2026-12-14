# D1 (refill 14): every PC/laptop row in C1_REDTABLE is one command. 14 Dec 22:40Z (date -u), cloud, base e7219965 + REVIEW_STACK v3

Diff (tests and tools only, no game file, no switch, no PLAY_SAFE line): `D1_c1rows_on_e7219965_v3.diff`. It adds 4 files:
- `tools/v70/c1rows/c1rows.py`: the runner.
- `tests/v70netquit/` (3 files): the N1 x-netquit gauge from C1, carried here so one apply is enough.

It applies clean on e7219965 + v3.

## How the PC runs it (Tue 15 Dec)
```
python -I tools\v70\c1rows\c1rows.py list                 (every row, who runs it, what is still by hand)
python -I tools\v70\c1rows\c1rows.py A2 B14 N1            (any rows)
python -I tools\v70\c1rows\c1rows.py all --who=PC         (every PC row; --who=LAP on the laptop)
```
- Each step prints `C1STEP <row> <arm> PASS|FAIL rc=.. (..)` and writes its log to `logs\c1rows\`.
- Each row ends with `C1ROW <row> PASS|FAIL|READOUT (n/m steps) | by hand: ...`.
- The run ends with `C1ROWS RESULT PASS|FAIL`; the exit code is 0 only with no FAIL.
- Red arms are steps that must fail. They PASS when the gauge bites; a red that times out or never starts counts as FAIL.
- Godot comes from `--godot=` or env GODOT, else `Godot_v4.7.2-stable_win64_console.exe` in the tree, `bin\` or one folder up. Bash steps use Git Bash.
- The A2 bat comes from `--bat=PLAY_SAFE_e7219965_full.bat` (default: the first PLAY_SAFE*.bat in the tree root).
- `--dry` prints every command without running it (DRY_all.txt).
- Each step drops leaked `REACH_*_CONTROL` env and sets only its own env (X7 rule).

## Rows (steps run / still by hand)
| row | who | steps | still by hand |
|---|---|---|---|
| A1 golden | PC | run_golden check | boot_world re-records named in the stack |
| A2 gates | PC | swreg, dupkeys (+selftests), playsafe (--dataonly hitfill_v70), warnscan gate, sound --tree + --selftest, testskip | - |
| A3 DLL + sight gate | PC | native_stamp check, poseguard, sightcast, sightgate run.sh | copy CRV17B/DLL into bin\ first |
| B1 AAR close | PC | g_aarexit + red off, probe_aaridge AAR-CLOSE + red trapped | send back the fates lines |
| B2 Bastion | PC | g_bastion drive/nav/aa + red N2_BUYPOSE | - |
| B3 respawnauth | PC | run_pair.sh, red off, control RIG=old | - |
| B5 Seraph (i71) | PC | probe_seraph landing_solution ok + red BFLAND off | one hand landing, one dune slope |
| B6 Pelican (i93/i94) | PC | glb sha 7fdb73af, PEL93 + red PELSITEPAINT off | apply93 --dry (needs pkg path) |
| B7 Moth | PC | gauge_moth 60/30 Hz + reds LIGHTCAP / ZKEEPSINK off | - |
| B8 stallpair | PC | ri_stallflight sf_fly / sf_engine / sf_handover (windowed) | Ballista Shift 235, Treb HEAVY PUSH, flight_tape re-record |
| B9 gear | PC | gear_core on + red nozone (W6 geardmg ON diff applied first) | gear_pair host + joiner |
| B14 storm queue (i140) | PC | stormq + red off | survival to 20:00 stand-down line |
| B18 sound playlog | PC | g_playlog 600 s windowed | - |
| C1 AIBUDGET | PC (quiet) | run.sh 100+200 x3, then arms SQUAD/AIGREN/AIFIREMOVE/NEARMISS+FRIENDREACT off, BOUND on, HITLOD on | hitfill is data-only (flip data on a scratch copy); 0.5 ms compare from the tables |
| C2 survadmit | PC | gauge --force-on + red --control=off | host frame row to 15:30 |
| C5 DRAWMERGE_4 | PC | perf_game on/off x4 switches (READOUT) | decide ON or remove 16 Dec |
| C6 DESTICK30 | PC | perf_game ABAB (READOUT) | GAIT holds |
| C16 timing | PC | i132 rows.sh, tacmap shader_bench (READOUT) | snapchunk, joiner-hit, bastion frame (Q27) |
| E6 tacmapreal | PC | ri_tacmapreal windowed | - |
| L1 n18 | LAP | n18_switch + red, stormwarm probe ABAB n18 on/off, judged on frames over 50 ms | land W6 n18 diff on PASS |
| L2 poolwarm | LAP | g_poolwarm + red off | Vulkan compile count (CRV17B/10 step 2) |
| L3 packsign | PC | ri_packsign pinok / forged / sidecar | only after the first cut that ships the pin |
| N1 x-netquit | PC | nq.sh 3 quits | red patch on a scratch copy |
| N2 i107 | PC | probe_cg + red pilotgun | - |
| N3 Badger R10 | PC | R10 glb sha f7110220, probe_cobra seat + red unbind, R5 put-back arm | copy the 5 glbs first; lock clip look; i115 cobra ids on a scratch copy |
| N4 i109 feel | PC | - | hover/spool feel (optional) |
| N5 rim tunnels | CLAUDE1 | - | a verdict word |
| D1-D7 LAN | PAIR | - | PC host + laptop joiner, people playing (B21 netpair is the scripted part) |

## Still needs Costa (row `COSTA` in the runner; nothing to run)
E1 Crossbow swap look; E2 Drawbridge R4b look; E3 Trebuchet FX look; E4 Elephantdrop wall line; E8 listen rows (6 sound picks); drbc12 host-check; the removal list (attack_land, fire_lanes, flak, flux_charge, orbital_slots); hitlod A/B/C once C1 has numbers; tracker A (a-astraq, a-drb01, n-hitbox, w-pborder, pc-hf01b, x-tan, c1-sq2/sq3, x3-*, b-spirecheck); a-f2 / a-ff / a-dmg (re-date or cut).

## Checked in the cloud (Linux Godot 4.7.2, logs/)
| row | result |
|---|---|
| selftest | PASS: a planted always-fail gauge reads FAIL, and a red arm that does not bite reads FAIL |
| A2 on a clean e7219965+v3 checkout | PASS 9/9 (= GATES_v3). The same run on my art-rig tree read RED: 52 old files from the art zip (hourtwo, shadowgun, splashup ...). So the A2 row catches tree pollution |
| B14 | PASS 2/2 (red bites) |
| C2 | PASS 2/2 |
| L1 | PASS 6/6: n18 on 0 frames over 50 ms vs off 3 (llvmpipe, so a readout only; the laptop GPU row decides) |
| L2 | PASS 2/2 |
| N1 | PASS: 3/3 clean quits (red 2/2 crash, from C1) |
| B1 | aarexit 2/2; probe_aaridge FAILs in the cloud (0 Millipedes drove: no vehicle art, a known cloud artifact), red trapped FAIL as it should. PC row |
| the rest | `--dry` only (DRY_all.txt): they need real art, vehicles, a GPU, DLLs or timing |
