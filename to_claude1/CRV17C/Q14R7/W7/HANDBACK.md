# W7 error sweep 3 on cdd5b0f4: v70 warnings 39 -> 0 (V8 diff re-verified), whole-tree parse errors 182 -> 173 (9 fixed), 0 new switches (Claude2 cloud, 14 Dec ~20:25Z)
Base: PC pin cdd5b0f4 rebuilt in the cloud from the diff chain (8d973774 zip + 895bbfae + be98dcaf + cb14c736 + 3b73c817 + fec5a422 + MAIN_fec5a422_to_cdd5b0f4, all applied clean). Godot 4.7.2 headless.
All numbers below are MEASURED in the cloud (counts from `godot --check-only`), not guessed. No timing claims.

## 1. v70 script warnings (the gate) - same result as V8, re-run on a fresh tree
| | before (plain cdd5b0f4) | after (+ V8 warnsweep3 6f86bef3) |
|---|---|---|
| warnscan v70 warnings | **39** in 24 files, gate RED (8 new vs baseline: rockfar.gd x2, ri_ftkbody x3, ri_ftkkit, ri_respawnauth, ri_rockpal) | **0**, gate GREEN |
| warnscan selftest (red) | - | PASS (planted unused variable seen) |
V8's diff (CRV17C/Q14R6/V8/warnsweep3_on_cdd5b0f4.diff) is the fix for the 8 known new warnings; W7 adds nothing on top of it for v70 files.

## 2. Whole tree (all 4,369 .gd, every warning kind raised; tool logs/alltree.py wraps warnscan.scan)
| | before | after V8 + W7 parsefix |
|---|---|---|
| warnings (all files, not gated) | 2,847 | 2,808 (-39, the v70 ones) |
| real parse errors | **182** | **173** |
Of the 173 left: 92 = wfx01/*/textures.gd preloading PNGs that are gitignored art (cloud-only, fine on the PC); 77 = assets/astra/FX-11/.../reference/ copies of Astra source (reference, never loaded); 4 = two dead files, below. **0 parse errors in fps/, sim/ or data-driven game code.**
Default boot (`godot --headless --quit-after 600`) and client/main.tscn: 0 SCRIPT ERROR lines before and after.

## 3. The 9 fixes (W7_parsefix_on_cdd5b0f4.diff, 5 files, applies on plain cdd5b0f4 with or without V8)
- client/hud/hud.gd:1074, :1107 (galaxy HUD): `const STATUS_URGENT` / `URGENT_KIND_COLOR` held `Style.ALERT_INK`, a `static var` since V47 L7, so the const could not parse under --check-only (in a real run the error did not show: order-dependent). Now `static var ... : Dictionary` (same values, same uses). Present since before 8d973774.
- tests/v66desert/rim_drives.gd:369-370: `var x :=` on a Variant -> `var x: float =`.
- tools/v59/check2_NPCDOORS/rays.gd:194, 211: `:=` on Variant -> typed `PhysicsDirectSpaceState3D` / `Dictionary`.
- tools/v56_reports_stills.gd:37: `Rep.force_on()` no longer exists (reports loader on() follows UiAV56, forced on the line above) -> line removed.
- tools/v59/l3/proof_app.gd:37, 67: `LSM.on()` no longer exists (fold) -> `LSM.flag("squadmind_v59")`.
Red: each of the 5 files printed its Parse Error on plain cdd5b0f4 (logs/alltree_before_parse_errors.tsv) and none after.
No switch: these are parse/typing fixes with no OFF arm that can run (the OFF arm is a file that does not load). No PLAY_SAFE line. Goldens not re-run: no fps/ or sim/ game file touched (V8's goldens 6/6 identical stand).

## 4. Left for an owner (not changed here)
- tests/v68/crushcover/lab_crushcover.gd preloads fps/v68/shellopen/shellopen.gd, which never landed on main: land shellopen or drop the lab (crushcover's other tests are fine).
- tools/v66fw/diag_strip.gd preloads res://logs/cf3/samp.gd (logs/ is gitignored, PC-local): fine on the PC that made it, broken anywhere else.
- **76 tracked backup files** (*.bak, *.orig; e.g. fps/actors/dropship/controller.gd.boost_v69.bak, data/v69/stallflight.json.boost_v69.bak): list in logs/tracked_bak_orig_76.txt. A reviewer will flag these; suggest one `git rm` commit on the PC (not done here: deleting is a PC/owner call).
- 2,808 warnings in older files (integer_division 739, shadowed_variable 610, unused_variable 566, ...): not gated, by kind in logs/alltree_after_warnings_by_kind.tsv.

## Files
W7_parsefix_on_cdd5b0f4.diff (W7 only) and W7_V8_plus_parsefix_on_cdd5b0f4.diff (V8 + W7 in one), shas in SHA256.txt; logs/.
