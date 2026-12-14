# D5 (refill 14): PLAY_SAFE drift audit on v4 (14 Dec ~22:45Z, cloud, tree = e7219965 + REVIEW_STACK v3v4 diff)

Bat audited: CRV17C/REVIEW_STACK/v4/PLAY_SAFE_e7219965_full.bat (485 set lines). C6 (Millipede thread) and C7 (this thread) cleanups are
already in v4. v4's readers gate showed GREEN, but it read names inside comments ("env REACH_X=on|off" in a folded switch's header) as readers.

## Drift found on v4
| kind | count | what |
|---|---|---|
| ON v70 switch with no PLAY_SAFE off line | 0 | playsafe_gate GREEN 214 switches (hitfill_v70 data-only by R-T30-28, --dataonly as in GATES) |
| line names a switch no game code reads | 21 | 18 "=on" no-ops for folded switches (Claude1 c1 lane: cpfollow crashsite deathcam edgereset elephantsolid farground healthpop mapteleport parksettle radarriders ramkill sabreentry spartanjump twinsalvo wheelcamber wraithfx wraithshot (all on() = true), pelsite_walk56 (FOLD1), crushcover_v68 (on() = true)); 2 "=off" that claim to revert but can't: HOVERWEIGHT_V69=off (Step 6d fold, on() = true) and SPREADPAIRS_V68=off (on() = C++ kernel present; env never read) |
| line for a test-harness flag | 2 | COYOTEBOARD_V70, CRV16_DESERTROUTE: data/v70 flags only tests read, by design; playsafe_gate needs their line. Kept, listed in batenv TESTONLY with the reason |
| duplicate set lines | 0 | |
| reverse arm (=on in PLAY_SAFE) | 1 | BUYOLD_V70=on: the documented old buy cards (req.json _buy_v70_doc). Correct as is |
| launcher list (play_env.json / SURVIVAL_JOIN.bat) dead names | 20 | the same names minus spreadpairs |

## Fix
- PLAY_SAFE_e7219965_full_v4_d5.bat = the v4 bat without the 21 dead lines (PLAY_SAFE_v4_dead_lines_removed.txt). Nothing in the game read them.
- D5_batdead2_on_v4.diff (3 files, applies on e7219965 + v3v4): batenv `readers` now reads code only (comments stripped, .gd/.py `#`, C++ `//`; strings kept), and has the TESTONLY list; 20 names out of play_env.json; SURVIVAL_JOIN.bat rewritten from the list (exactly 20 lines gone). The PC host bat: `batenv.py write host`.
- After: readers GREEN 0 dead (readers_after_GREEN.txt); before RED 21 (readers_v4_bat_before_RED.txt); selftest has a planted comment-only name that must go red; batenv check join GREEN; playsafe_gate static GREEN 214/0.
- Runtime (each line really turns its switch OFF, one Godot boot per switch, with the d5 bat): GREEN 214 switches, 0 failing (playsafe_runtime_after.txt).

## For later (not changed here)
- 2 off lines that can't bite were removed, so PLAY_SAFE now runs hoverweight and spreadpairs ON, same as before (they always ran). If PLAY_SAFE must drop them, that's an un-fold, a Claude1/Costa call.
- Old tests still set 7 of these envs as reds that can't bite (ramkill 5 files, cpfollow 3, crushcover 2, deathcam 2, edgereset, hoverweight, pelsite_walk56): D6 test-honesty item.
- Env-only switches with no swreg entry (netring_v70 and ~20 v66 ones) keep their PLAY_SAFE line and a reader; registry gap, not PLAY_SAFE drift.
