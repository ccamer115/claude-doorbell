# RIDGEFIX_V68 v1.4 (10 Dec 2026, Costa 12:17Z "lengthen the 900 m strip") - later sections win over APPLY.md and the v1.3 addendum
Same switch REACH_RIDGEFIX_V68=on, same apply (`python -I apply_ridgefix_v68.py "<source>"`, ~6 min) + Godot IMPORT PASS (4 pngs). Replaces v1.3's data folder.
Change: the fighter strip moves to naturally flat open ground SW of Anvil and is 1,100 m x 60 m (gravel, rocks cleared 20 m out):
  end A (-1368.6, 2013.4) at 27.5 m  ->  end B (-691.4, 1146.6) at 14.1 m; centre (-1030, 1580), heading 38 deg (A->B), graded to the
  ground's own 0.7 deg fall (1.2 %), at most 0.83 m of cut/fill. 3 deg approach clears the ground by 3.2 m (A) / 4.4 m (B). 1.9 km from Anvil.
  The v1.3 900 m strip by Anvil is gone (it was cut 34 m into a slope; stretched to 1,100 m its approach would be blocked by 20.8 m).
  RF_RUNWAY_SITE=both keeps both, =anvil the old one (apply env) if Costa picks that on his card.
Gate rows: apply prints RFROAD-ALL and RFSTRIP-ALL: PASS (new). Then test_dterr_rf, test_desnav_rim, drive_up_rf (--fixed-fps 60 -- --secs=900).
Cloud (results/v14_gates): DTERR PASS, DESNAV 0/76 PASS, RFROAD PASS, RFSTRIP PASS (surface 0.02 m off its line, 0 rocks, clear 3.2 m);
red: the in-place 1,100 m version fails RFSTRIP (approach blocked by 20.8 m) (results/v14_gates/RFSTRIP_red_anvil1100.txt). Roads unchanged from v1.3.

## v1.4.1 (12:45Z): splat import flag
The splat0/splat1 .import stubs now set process/fix_alpha_border=false. splat0 keeps strata in alpha, and with the flag on, Godot's import
rewrote RGB wherever alpha was 0, wiping the packed gravel on about 60% of the P2 road and 25% of P1 (found by the tactical-map thread, in game).
If v1.3/v1.4 was already applied on the PC: set the flag to false in data/v68/ridgefix/splat0_4m.png.import and splat1_4m.png.import, then re-import.
The V67 data/v67/desertrim splat stubs carry the same flag: their existing Rim roads may have the same loss (not changed here).

## v1.4.2 (13:00Z): V66/V67 splat stubs too (switchless data fix)
apply now also flips process/fix_alpha_border to false in data/v67/desertrim/ and data/v66/desert/ splat0_4m.png.import + splat1_4m.png.import
(in place, uids kept). No switch: it only stops the import from wiping gravel; the pngs are unchanged. Needs the import pass.
Proof (results/v142_splatchk/SPLATCHK.txt): the existing Rim roads lost 413 of 1123 gravel points in the import before (ramp_P2 121/197),
0 after; ridgefix roads 627/1537 before, 0 after. PC gate after the import pass:
  godot --headless --script res://tests/v68ridgefix/splat_check.gd -- --dir=res://data/v67/desertrim/   -> SPLATCHK: PASS
  godot --headless --script res://tests/v68ridgefix/splat_check.gd -- --dir=res://data/v68/ridgefix/    -> SPLATCHK: PASS
Red: run the same before the import pass (or with the flag back to true): SPLATCHK: FAIL.
