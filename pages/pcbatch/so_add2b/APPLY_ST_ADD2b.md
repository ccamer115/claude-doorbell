# APPLY SHELLOPEN_V68 ADD2b = SHOTTRI_V68 (PC V68 fold tree, on top of SHELLOPEN_V68 + ADD1 + ADD2)
Claude2, 9 Dec 2026. Fiction: a video game. Claude1 07:17Z (ADD2b: a SHOT-only body per walk-in craft from the drawn hull, both faces, both ramp
poses; convex parts kept for movement) and 07:38Z GO (ONE source of truth: VehFix.shot_exclusions() next to shot_mask(), hooked into EVERY shot
query that ORs 128; the airdmg zone_of hook; 88 / 31 shapes + 1 shot body is fine). Pair rule: SHELLOPEN_V68's, ADD1's and ADD2's zips stay as they
are. This addendum replaces 3 of ADD2's files, adds 6, and adds 19 hook points in 14 files. New switch shottri_v68 (data "on": false; env
REACH_SHOTTRI_V68=on|off wins). With it off nothing is built and every shot query gets back the exclude list it passed in (shots as ADD2).

## Needs first
- SHELLOPEN_V68 + ADD1 + ADD2 applied (so00b 4 SAME, so01b hook present: aboard.gd's 2 shellopen lines).
- VehFix shot hulls on (shot_hulls_v58: VehFix.shot_mask() returns 128). The shot body sits on layer 128 only.
- The E2 collision file 69eb44ca (the drawn hull was cut from the same E2 model; any other file = the shot body is refused, REFUSE line).
- OneDrive layout: this folder is deliverables\SHELLOPEN_V68\ADD2b\. The hook tool needs nothing from the other folders; it writes its own
  put-back file (bat\hook_shottri_v68.put_back.json) the first time it adds a hook.

## 1. The files (copy tree\ over the tree; st00 then says 9 SAME)
| tree path | was (ADD2) | now | what |
|---|---|---|---|
| fps/v68/shottri/shottri.gd | - | 14f88f91 (CRLF) | new: the shot-only body (physics-server static body, layer 128, mask 0, attached to the craft so hit.collider = the craft; shot shapes from index 1024; back faces on); exclusions(); zone_of / zone_name / piece_local for index >= 1024; lab reds |
| fps/v68/shottri/shottri_node.gd | - | 6af3ea80 (CRLF) | new: a child Node3D that moves the shot body with the craft (same physics tick) and frees it with the craft |
| fps/v68/shellopen/shellopen.gd | 59201677 | 6414fc05 (CRLF) | + ensure() and ramp() also drive the shot body (built at set-up, ramp pose swapped with the shell at the clip midpoint); with shottri on the shell takes the data file's "shottri" set (below) |
| data/v68/shottri/shottri_v68.json | - | 88a0d249 | new: the switch ("on": false) |
| data/v68/shottri/vulture_e2_shot_v68.json | - | a71a9a24 | new: the E2's drawn hull, 28 triangle shapes (one per original part; ramp_up / ramp_down swap) 18,489 triangles a pose + 132 convex hulls (gear bits, fan rotor discs), zones and part centres |
| data/v68/shellopen/vulture_e2_open_v68.json | de6749b3 | 7b09103c | + "shottri" key: what ADD2b turns off in ADD2's shell (below); ADD2's pieces unchanged |
| tests/v68/shellopen/probe_shellopen_68.gd | 5b3ffe28 | 0228eaba (CRLF) | + SHOTTRI, ZONES, MOVING, OWNGUN, SHOTPATHS rows; every region gated at 0 air / 0 through with the shot body; tri=0 = ADD2's gates |
| tests/v68/shellopen/so_shottri_68.json | - | 300ee17f | new: region lines past the ramp-top ghost quads (not gated), part planes and zones for ZONES |
| tests/v68/shellopen/perf_shottri_68.gd | - | b13c085d (CRLF) | new: the perf row (3 parked E2s) |

## 2. What ADD2b turns off in ADD2's shell (only while shottri_v68 is on; the shell then only serves walking, driving and cameras)
- the 133 side-pod pieces (parts 22/23 whole again, as before ADD1), the 8 ramp-up notch pieces (parts 7/8 whole under the shut ramp),
  part 7's 190 pieces back to SHELLOPEN's 29, ADD1's 21 lowered-ramp-plate shapes (the shot body has the plate).
- Shapes a craft: convex 88 ramp down / 31 ramp up (ADD2: 401 / 168; today 31) + 1 shot body (160 shapes, plus 1,024 disabled placeholder slots
  of one shared 1 cm sphere so the shot shapes start at 1024 and airdmg / loader can tell them from the craft's own parts).

## 3. The 19 hook points (bat\st01_hook_apply_add2b.bat; hook_shottri_v68.py --check / --apply / --remove)
| file | hook |
|---|---|
| fps/v58/vehfix_v58.gd | + static func shot_exclusions(ex) next to shot_mask() (cached script, 8 lines) |
| fps/merge02/director.gd | hitscan + bolts: exclude list wrapped |
| fps/merge021/host_shots.gd, fps/weapons/rifle.gd (aim, hit), fps/v58/arms_v58.gd (hit, wall, down), hog_v58.gd, vehicle_v58.gd, crew_v58.gd, fps/v66/hudc/hudc.gd (aim_ray, only when the mask has 128) | exclude list wrapped |
| fps/systems/combat.gd (bolts), fps/v66/l2feel/craftguns.gd, fps/v67/survival/baseguns.gd | did not OR 128: now OR shot_mask() and wrap the list |
| fps/v66/crash/airdmg.gd zone_of + piece_local, fps/v66/craftw1/loader.gd zone_of | one line each: shape index >= 1024 = the shot body (its part's zone / centre) |
ALL OR NOTHING: any BAD anchor = no file written. Keeps each file's line endings and every other byte. Safe to run twice.

## 4. Rows (bat\st99_run_add2b.bat; one Godot at a time; logs\ and batch_summary.txt as before)
st00 preflight + hook check, st01 hooks, st11 bare on (GATE), st12 yaw 45 (GATE), reds st13 off, st14 noback, st15 noexclude, st16 zoneshift,
st17 ADD2's rows with ADD2b in the tree (GATE), st18 one hook out (RED, puts it back), st19 all hooks out (put-back + RED, puts them back),
st21 desert on (GATE), st22 desert off (RED), st31 perf (8 runs), 34w E2 walk (desert, shottri on). Expected lines: ROWS_ST_ADD2b.md.

## Put-back
`python -I bat\hook_shottri_v68.py "%TREE%" --remove` (19 points out; each file's sha compared with its sha before the first hook), copy ADD2's
3 files back, delete the 6 new files. Or switch off: REACH_SHOTTRI_V68=off (nothing built; shot_exclusions returns the list it was given).
