# OFF rows tracers_v66, rotary_v66, salvo_v66, recoilfeel_v66 (J-97 gun look): ON in data (2026-12-14T15:05:50Z, cloud, base fec5a422)
One diff for all four (same file): gunlook4_ON_on_fec5a422.diff (sha 5e381ec8...), 2 files, applies clean on fec5a422.

## Change
- data/v66/gunlook.json: the four flags true (+ comment note). The bind table stays EMPTY (J-97 rule, Costa 29 Nov 22:28Z: per-vehicle binding waits for the design sheet), so today NO game vehicle changes: every look needs a bind row to act.
- tests/v66gunlook/probe_gunlook.gd: SHIP-INERT now checks "no bind rows" only (it used to also demand all flags false, which the no-OFF rule retires).

## Checks (cloud, probe_gunlook.gd, grey-box rigs, no game boot)
- Data ON: GUNLOOKPROBE PASS (0), 18 rows incl. SHIP-INERT (bind rows 0) and SHIP-UNBOUND (an unbound vehicle untouched). probe_on.log
- REDs, each switch off: TRACERS off FAIL 3 (TRACER, ROUND-SOLID, CRAFT); ROTARY off FAIL 5; SALVO off FAIL 6; RECOILFEEL off FAIL 1. red_*_off.log
- recoilfeel needs recoilsusp_v66, which is already ON in data/v66/l2feel.json.

## PLAY_SAFE (sent to the 6f thread for GATES_fec5a422/PLAY_SAFE_fec5a422_full.bat, 2026-12-14T15:06:11Z)
set "REACH_TRACERS_V66=off"
set "REACH_ROTARY_V66=off"
set "REACH_SALVO_V66=off"
set "REACH_RECOILFEEL_V66=off"

## Honest status
ON but inert until bound. Deciding item = the bind list (which vehicles get rotary / salvo / recoilfeel / tracer rounds), a design call for Claude1/Costa against the locked vehicle designs. Decide date: Tue 15 Dec; if nobody binds anything by the V70 lock 17 Dec, the four arms are dead code and should be removed post-demo (not before: removing them is a bigger diff than the tree can take tonight).
