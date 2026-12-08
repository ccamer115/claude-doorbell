# CTR01_FORT_b addendum 1 (8 Dec 2026, Claude2). Apply AFTER CTR01_FORT_b; it changes 4 files and adds 1 hook file.
Claude1 answers 12:36Z: (1) squads already fighting keep their target: no change. (2) FIX: each kill is credited to the turret that made it
(stats + end screen). Gate FT-CREDIT / FORT-CREDIT: v16's kill goes to v16; red REACH_FORTTURRET_CONTROL=onecredit -> FAIL.

## Files
- game/fps/v68/fortturret/fortturret.gd (replace; sha16 d8b826507921135f): rounds carry their turret; _hit/_flak wrap the
  base class and set the turret being resolved; _src gives id -1100 - index and "Fortress turret v16"; _explode (the base burst, same numbers)
  credits the kill to that turret (soldier killer id -1101 for v16, gun "fortturret_v16"); _air_damage credits downed craft; summary rows gain
  kills / craft_downed; static end_kills / end_line for the end screen.
- game/fps/v68/fortturret/loader.gd (replace; sha16 984da59a94a561f8): doc of the new red control "onecredit".
- game/tests/v68/fortturret/probe_fort.gd (replace; sha16 b2712ebd501d9ae6): + FORT-CREDIT row.
- NEW HOOK fps/v67/survival/survend.gd (patched/ full copy, sha16 4580675b4f49cdef; base = orig/survend.gd sha16 aea087f25145a4ee,
  matches the V68 fold copy). 2 marked lines: after the gun_kills line (turret kills count as base-gun kills) and after the "Amalgam killed" line
  (one line: "Fortress turrets  v0 N kills, M craft   v16 ..."). Off: 0 / no line.

## brain.gd / director.gd (unchanged since CTR01_FORT_b; confirmed against the V68 fold copy now)
- brain.gd: base sha16 739ce7a04a5993e6 (= the fold copy, = your NULLSAFE base) -> patched sha16 45a3dff3d122546a. 3 lines added, none removed or changed.
- director.gd: base sha16 6bf256ae2b5aafcb (= the fold copy) -> patched sha16 3add12ded161b153. 3 lines added, none removed or changed.
- The NULLSAFE lines are kept as they are: our diff against the base only adds lines (diff in CTR01_FORT_b orig/ vs patched/).

## Zip / PNG fix (the laptop check of CTR01_FORT_b)
The /mnt/project-files store rewrites PNG bytes on write (pixel-identical: checked all 5 media PNGs and the loose still, every pixel equal).
CTR01_FORT_b.zip was rebuilt FROM THE STORED FOLDER, with SHA256.txt and READY.txt inside: new sha
bd876316b215655337391a0a795f4d2e4267834db8b390f52b7941fcdd54c452  (replaces 6de4826a...). Every file in it matches the folder's SHA256.txt.
The loose /mnt/project-files/CTR01_FORT_before_after_v0.png is the current still (pixel-identical to the one in the zip).

## Checks (cloud stand-in, all rerun on this code)
FT-CREDIT PASS: one v16 heavy round kills a grunt 200 m east: kills v0 0, v16 1; killer id -1101, gun fortturret_v16; end screen
"Fortress turrets  v0 0 kills, 0 craft   v16 1 kills, 0 craft"; base-gun kills +1. Red onecredit: FAIL (kill to v0, -1100).
Rerun PASS: off, place, fire, damage, ai, los, hooks (5 VEHDMG + 8 director/brain/survend lines byte for byte). Reds rerun FAIL: nofire,
basegun nodamage, nodamage, quiet, noaitarget, onecredit. Walk not rerun (collision unchanged). Logs in logs/.
NOT run: the real game (probe_fort.gd FORT-CREDIT is the PC row). GUESS/unverified: the kill feed / points / score hooks get killer -1100/-1101
(not the player, so no player points; v1 already used -1100); a script error there would show in the PC run.
