# V70 static warnings (warnscan.py)

v70 files: 97 warnings in 58 files; older files they load: 98 in 35 files; real parse errors: 0

## v70 files

| kind | count |
|---|---|
| integer_division | 30 |
| unused_variable | 26 |
| unused_parameter | 11 |
| incompatible_ternary | 8 |
| other | 6 |
| shadowed_variable | 5 |
| redundant_await | 5 |
| shadowed_global_identifier | 4 |
| standalone_ternary | 2 |

| file | line | kind | message |
|---|---|---|---|
| fps/v70/bastion/aa.gd | 26 | shadowed_variable | The local function parameter "game" is shadowing an already-declared variable at line 18 in the base class "res://fps/v67/survival/baseguns.gd". |
| fps/v70/bastion/helm.gd | 50 | shadowed_variable | The local function parameter "game" is shadowing an already-declared variable at line 33 in the current class. |
| fps/v70/bastion/helm.gd | 200 | shadowed_variable | The local variable "tr" is shadowing an already-declared method in the base class "Object". |
| fps/v70/bisoncam/bisoncam.gd | 54 | incompatible_ternary | Values of the ternary operator are not mutually compatible. |
| fps/v70/hawkfix/hawkfix.gd | 49 | unused_parameter | The parameter "row" is never used in the function "air_start()". If this is intended, prefix it with an underscore: "_row". |
| fps/v70/nospirit/presentation_standin.gd | 18 | shadowed_global_identifier | The variable "sign" has the same name as a built-in function. |
| fps/v70/rockrange/rockrange.gd | 40 | incompatible_ternary | Values of the ternary operator are not mutually compatible. |
| fps/v70/stormwarm/stormwarm.gd | 248 | integer_division | Integer division. Decimal part will be discarded. |
| fps/v70/veltrace/veltrace.gd | 24 | other | The class variable "_tick_id" is declared but never used in the class. |
| tests/v70aatgt/ri_aatgt.gd | 21 | other | The class variable "_air" is declared but never used in the class. |
| tests/v70aifiremove/aifiremove.gd | 84 | unused_variable | The local variable "on_rows" is declared but never used in the block. If this is intended, prefix it with an underscore: "_on_rows". |
| tests/v70approvedsnd/g_playlog.gd | 186 | integer_division | Integer division. Decimal part will be discarded. |
| tests/v70bastion/f_bastion.gd | 42 | integer_division | Integer division. Decimal part will be discarded. |
| tests/v70bastion/g_bastion.gd | 194 | unused_variable | The local variable "guns_before" is declared but never used in the block. If this is intended, prefix it with an underscore: "_guns_before". |
| tests/v70bastion/g_bastion.gd | 389 | integer_division | Integer division. Decimal part will be discarded. |
| tests/v70bastion/g_bastion.gd | 420 | integer_division | Integer division. Decimal part will be discarded. |
| tests/v70board/ri_famboard.gd | 133 | integer_division | Integer division. Decimal part will be discarded. |
| tests/v70capsplace/ri_capsplace.gd | 27 | shadowed_global_identifier | The variable "exp" has the same name as a built-in function. |
| tests/v70deadstop/deadstop.gd | 21 | unused_parameter | The parameter "ft" is never used in the function "_turret()". If this is intended, prefix it with an underscore: "_ft". |
| tests/v70drivewall/drivewall2.gd | 61 | unused_variable | The local variable "anchor" is declared but never used in the block. If this is intended, prefix it with an underscore: "_anchor". |
| tests/v70ee1/ee1_gauge.gd | 101 | other | The variable "t" is declared below in the parent block. |
| tests/v70ee1/ee1_gauge.gd | 102 | other | The variable "t" is declared below in the parent block. |
| tests/v70engoffsand/ri_engoffsand.gd | 126 | unused_variable | The local variable "settle" is declared but never used in the block. If this is intended, prefix it with an underscore: "_settle". |
| tests/v70engoffsand/ri_engoffsand.gd | 209 | unused_variable | The local variable "n0" is declared but never used in the block. If this is intended, prefix it with an underscore: "_n0". |
| tests/v70ff1/ff1_gauge.gd | 263 | unused_variable | The local variable "P" is declared but never used in the block. If this is intended, prefix it with an underscore: "_P". |
| tests/v70ff3m/g_ff3m.gd | 172 | shadowed_variable | The local function parameter "seq" is shadowing an already-declared variable at line 188 in the current class. |
| tests/v70fps3drec/ri_fps3drec.gd | 75 | shadowed_variable | The local variable "tr" is shadowing an already-declared method in the base class "Object". |
| tests/v70g19fix/diag_wreck.gd | 293 | integer_division | Integer division. Decimal part will be discarded. |
| tests/v70g19fix/test_g19fix.gd | 258 | unused_variable | The local variable "want" is declared but never used in the block. If this is intended, prefix it with an underscore: "_want". |
| tests/v70g19fix/test_g19fix.gd | 495 | unused_variable | The local variable "climb_row" is declared but never used in the block. If this is intended, prefix it with an underscore: "_climb_row". |
| tests/v70gauge5/ri_flyhitch.gd | 17 | incompatible_ternary | Values of the ternary operator are not mutually compatible. |
| tests/v70gg1/gg1_ground.gd | 95 | redundant_await | "await" keyword is unnecessary because the expression isn't a coroutine nor a signal. |
| tests/v70gg1/gg1_ground.gd | 259 | unused_parameter | The parameter "verts" is never used in the function "_seams()". If this is intended, prefix it with an underscore: "_verts". |
| tests/v70gg1/gg1_hull.gd | 51 | incompatible_ternary | Values of the ternary operator are not mutually compatible. |
| tests/v70gg1/gg1_hull.gd | 139 | unused_variable | The local variable "under" is declared but never used in the block. If this is intended, prefix it with an underscore: "_under". |
| tests/v70gg1/gg1_hull.gd | 165 | integer_division | Integer division. Decimal part will be discarded. |
| tests/v70gg1/gg1_hull.gd | 197 | integer_division | Integer division. Decimal part will be discarded. |
| tests/v70hostbench/hb.gd | 64 | integer_division | Integer division. Decimal part will be discarded. |
| tests/v70hostbench/hb.gd | 76 | standalone_ternary | Standalone ternary operator (the return value is being discarded). |
| tests/v70hudcache/stub_canvas.gd | 4 | other | The class variable "_t" is declared but never used in the class. |
| tests/v70loadgate/loadgate.gd | 80 | integer_division | Integer division. Decimal part will be discarded. |
| tests/v70loadgate/loadgate.gd | 81 | integer_division | Integer division. Decimal part will be discarded. |
| tests/v70loadgate/loadgate.gd | 85 | integer_division | Integer division. Decimal part will be discarded. |
| tests/v70loadgate/loadgate.gd | 86 | integer_division | Integer division. Decimal part will be discarded. |
| tests/v70loadgate/loadgate.gd | 89 | integer_division | Integer division. Decimal part will be discarded. |
| tests/v70loadgate/loadgate.gd | 90 | integer_division | Integer division. Decimal part will be discarded. |
| tests/v70loadgate2/loadgate2.gd | 88 | integer_division | Integer division. Decimal part will be discarded. |
| tests/v70loadgate2/loadgate2.gd | 89 | integer_division | Integer division. Decimal part will be discarded. |
| tests/v70loadgate2/loadgate2.gd | 92 | integer_division | Integer division. Decimal part will be discarded. |
| tests/v70loadgate2/loadgate2.gd | 93 | integer_division | Integer division. Decimal part will be discarded. |
| tests/v70longray/ri_longray.gd | 77 | incompatible_ternary | Values of the ternary operator are not mutually compatible. |
| tests/v70lowfly/probe_trblow.gd | 102 | integer_division | Integer division. Decimal part will be discarded. |
| tests/v70marinelan/stub_dir.gd | 8 | unused_parameter | The parameter "as_leader" is never used in the function "spawn()". If this is intended, prefix it with an underscore: "_as_leader". |
| tests/v70marinelan/stub_dir.gd | 8 | unused_parameter | The parameter "yaw" is never used in the function "spawn()". If this is intended, prefix it with an underscore: "_yaw". |
| tests/v70mon5/rampwall_gauge.gd | 22 | integer_division | Integer division. Decimal part will be discarded. |
| tests/v70mothfx/probe_mothfx.gd | 60 | unused_parameter | The parameter "fx" is never used in the function "_drive()". If this is intended, prefix it with an underscore: "_fx". |
| tests/v70navcheck/nav_walk.gd | 88 | incompatible_ternary | Values of the ternary operator are not mutually compatible. |
| tests/v70navcheck/nav_walk.gd | 132 | incompatible_ternary | Values of the ternary operator are not mutually compatible. |
| tests/v70navcheck/nav_walk.gd | 136 | integer_division | Integer division. Decimal part will be discarded. |
| tests/v70netcap/g_netcap.gd | 50 | unused_variable | The local variable "r" is declared but never used in the block. If this is intended, prefix it with an underscore: "_r". |
| tests/v70netpair/c2_pair.gd | 153 | unused_parameter | The parameter "s" is never used in the function "_join()". If this is intended, prefix it with an underscore: "_s". |
| tests/v70nospirit/ri_nospirit.gd | 78 | unused_variable | The local variable "opened" is declared but never used in the block. If this is intended, prefix it with an underscore: "_opened". |
| tests/v70oldsave/load_old.gd | 38 | shadowed_global_identifier | The variable "exp" has the same name as a built-in function. |
| tests/v70oldsave/load_old.gd | 50 | integer_division | Integer division. Decimal part will be discarded. |
| tests/v70padspawn/probe_padspawn.gd | 111 | unused_variable | The local variable "P" is declared but never used in the block. If this is intended, prefix it with an underscore: "_P". |
| tests/v70padspawn/probe_padspawn.gd | 117 | incompatible_ternary | Values of the ternary operator are not mutually compatible. |
| tests/v70padspawn/probe_padspawn.gd | 169 | standalone_ternary | Standalone ternary operator (the return value is being discarded). |
| tests/v70rejoin/j9_pair.gd | 76 | unused_variable | The local variable "last_rem" is declared but never used in the block. If this is intended, prefix it with an underscore: "_last_rem". |
| tests/v70rejoin/j9_pair.gd | 131 | unused_parameter | The parameter "s" is never used in the function "_join()". If this is intended, prefix it with an underscore: "_s". |
| tests/v70respawnsync/ri_respawnsync.gd | 138 | unused_variable | The local variable "p0" is declared but never used in the block. If this is intended, prefix it with an underscore: "_p0". |
| tests/v70ringcover/ri_ringcover.gd | 93 | unused_variable | The local variable "dmap" is declared but never used in the block. If this is intended, prefix it with an underscore: "_dmap". |
| tests/v70ringcover/ri_ringcover.gd | 94 | unused_variable | The local variable "cp" is declared but never used in the block. If this is intended, prefix it with an underscore: "_cp". |
| tests/v70rockcell/pop_gauge.gd | 131 | unused_variable | The local variable "hist" is declared but never used in the block. If this is intended, prefix it with an underscore: "_hist". |
| tests/v70saveblobsha/saveblobsha.gd | 49 | integer_division | Integer division. Decimal part will be discarded. |
| tests/v70saveblobsha/saveblobsha.gd | 62 | integer_division | Integer division. Decimal part will be discarded. |
| tests/v70savesafe/g_savesafe.gd | 121 | integer_division | Integer division. Decimal part will be discarded. |
| tests/v70savesafe/g_savesafe.gd | 167 | integer_division | Integer division. Decimal part will be discarded. |
| tests/v70settingsmerge/ri_settingsmerge.gd | 15 | shadowed_global_identifier | The variable "seed" has the same name as a built-in function. |
| tests/v70shellair/shellair.gd | 77 | unused_variable | The local variable "hp" is declared but never used in the block. If this is intended, prefix it with an underscore: "_hp". |
| tests/v70shellair/shellair.gd | 82 | unused_variable | The local variable "a" is declared but never used in the block. If this is intended, prefix it with an underscore: "_a". |
| tests/v70shellair/shellair.gd | 84 | unused_variable | The local variable "b" is declared but never used in the block. If this is intended, prefix it with an underscore: "_b". |
| tests/v70sightcast/sightcast_gauge.gd | 105 | unused_variable | The local variable "c0" is declared but never used in the block. If this is intended, prefix it with an underscore: "_c0". |
| tests/v70snapchunk/g_snapchunk.gd | 89 | unused_variable | The local variable "seen_at" is declared but never used in the block. If this is intended, prefix it with an underscore: "_seen_at". |
| tests/v70snapchunk/g_snapchunk.gd | 196 | integer_division | Integer division. Decimal part will be discarded. |
| tests/v70snapchunk/g_snapchunk.gd | 209 | redundant_await | "await" keyword is unnecessary because the expression isn't a coroutine nor a signal. |
| tests/v70snapchunk/g_snapchunk.gd | 210 | redundant_await | "await" keyword is unnecessary because the expression isn't a coroutine nor a signal. |
| tests/v70snapchunk/g_snapchunk.gd | 213 | redundant_await | "await" keyword is unnecessary because the expression isn't a coroutine nor a signal. |
| tests/v70splashhit/g_splashhit.gd | 71 | redundant_await | "await" keyword is unnecessary because the expression isn't a coroutine nor a signal. |
| tests/v70stormq/stormq.gd | 24 | integer_division | Integer division. Decimal part will be discarded. |
| tests/v70survremote/ri_survremote.gd | 52 | unused_variable | The local variable "F" is declared but never used in the block. If this is intended, prefix it with an underscore: "_F". |
| tests/v70swgap/onegee.gd | 49 | other | The variable "t" is declared below in the parent block. |
| tests/v70swgap/onegee.gd | 62 | unused_variable | The local variable "y0" is declared but never used in the block. If this is intended, prefix it with an underscore: "_y0". |
| tests/v70tortfix/probe_tortfix.gd | 102 | unused_variable | The local variable "aim" is declared but never used in the block. If this is intended, prefix it with an underscore: "_aim". |
| tests/v70tortfix/probe_tortfix.gd | 141 | unused_variable | The local variable "meshes" is declared but never used in the block. If this is intended, prefix it with an underscore: "_meshes". |
| tests/v70walkinlan/stub_world.gd | 5 | unused_parameter | The parameter "at" is never used in the function "send_order()". If this is intended, prefix it with an underscore: "_at". |
| tests/v70walkinlan/stub_world.gd | 5 | unused_parameter | The parameter "n" is never used in the function "send_order()". If this is intended, prefix it with an underscore: "_n". |
| tests/v70walkinlan/stub_world.gd | 5 | unused_parameter | The parameter "sid" is never used in the function "send_order()". If this is intended, prefix it with an underscore: "_sid". |

## older files loaded by v70 files (not gated)

| kind | count |
|---|---|
| shadowed_variable | 38 |
| integer_division | 17 |
| unused_parameter | 14 |
| incompatible_ternary | 9 |
| unused_variable | 9 |
| shadowed_global_identifier | 8 |
| other | 3 |

| file | line | kind | message |
|---|---|---|---|
| client/hud/style.gd | 658 | shadowed_variable | The local variable "tr" is shadowing an already-declared method in the base class "Object". |
| client/hud/style.gd | 678 | shadowed_variable | The local function parameter "text" is shadowing an already-declared function at line 827 in the current class. |
| fps/actors/rover/controller.gd | 206 | incompatible_ternary | Values of the ternary operator are not mutually compatible. |
| fps/merge021/motion.gd | 404 | unused_variable | The local variable "yaw" is declared but never used in the block. If this is intended, prefix it with an underscore: "_yaw". |
| fps/merge021/motion.gd | 620 | unused_variable | The local variable "raw" is declared but never used in the block. If this is intended, prefix it with an underscore: "_raw". |
| fps/merge021/motion.gd | 1193 | unused_variable | The local variable "ndeep" is declared but never used in the block. If this is intended, prefix it with an underscore: "_ndeep". |
| fps/merge021/motion.gd | 1455 | unused_variable | The local variable "run_lean" is declared but never used in the block. If this is intended, prefix it with an underscore: "_run_lean". |
| fps/systems/audio.gd | 147 | incompatible_ternary | Values of the ternary operator are not mutually compatible. |
| fps/systems/audio.gd | 210 | incompatible_ternary | Values of the ternary operator are not mutually compatible. |
| fps/systems/audio.gd | 246 | other | The variable "speed" is declared below in the parent block. |
| fps/ui/hud_theme_v58.gd | 229 | shadowed_variable | The local variable "tr" is shadowing an already-declared method in the base class "Object". |
| fps/v58/b8rest_v58.gd | 47 | shadowed_variable | The local function parameter "name" is shadowing an already-declared property in the base class "Node". |
| fps/v58/vehdmg_v58.gd | 19 | shadowed_global_identifier | The constant "SeatDoor" has the same name as a global class defined in "seat_door.gd". |
| fps/v58/vehdmg_v58.gd | 97 | shadowed_variable | The local function parameter "game" is shadowing an already-declared variable at line 291 in the current class. |
| fps/v58/vehdmg_v58.gd | 112 | shadowed_variable | The local function parameter "game" is shadowing an already-declared variable at line 291 in the current class. |
| fps/v58/vehdmg_v58.gd | 118 | shadowed_variable | The local function parameter "game" is shadowing an already-declared variable at line 291 in the current class. |
| fps/v58/vehdmg_v58.gd | 143 | shadowed_variable | The local function parameter "game" is shadowing an already-declared variable at line 291 in the current class. |
| fps/v58/vehdmg_v58.gd | 148 | shadowed_variable | The local function parameter "game" is shadowing an already-declared variable at line 291 in the current class. |
| fps/v58/vehdmg_v58.gd | 182 | shadowed_variable | The local function parameter "game" is shadowing an already-declared variable at line 291 in the current class. |
| fps/v58/vehdmg_v58.gd | 209 | shadowed_variable | The local function parameter "game" is shadowing an already-declared variable at line 291 in the current class. |
| fps/v58/vehdmg_v58.gd | 240 | shadowed_variable | The local function parameter "game" is shadowing an already-declared variable at line 291 in the current class. |
| fps/v58/vehdmg_v58.gd | 279 | shadowed_variable | The local variable "game" is shadowing an already-declared variable at line 291 in the current class. |
| fps/v58/vehdmg_v58.gd | 409 | shadowed_variable | The local function parameter "game" is shadowing an already-declared variable at line 291 in the current class. |
| fps/v58/vehdmg_v58.gd | 489 | shadowed_variable | The local function parameter "game" is shadowing an already-declared variable at line 291 in the current class. |
| fps/v58/vehdmg_v58.gd | 489 | unused_parameter | The parameter "v" is never used in the function "_visual()". If this is intended, prefix it with an underscore: "_v". |
| fps/v58/vehdmg_v58.gd | 512 | shadowed_variable | The local function parameter "game" is shadowing an already-declared variable at line 291 in the current class. |
| fps/v58/vehdmg_v58.gd | 573 | shadowed_variable | The local function parameter "game" is shadowing an already-declared variable at line 291 in the current class. |
| fps/v58/vehdmg_v58.gd | 576 | incompatible_ternary | Values of the ternary operator are not mutually compatible. |
| fps/v58/vehdmg_v58.gd | 645 | shadowed_variable | The local function parameter "game" is shadowing an already-declared variable at line 291 in the current class. |
| fps/v58/vehdmg_v58.gd | 645 | unused_parameter | The parameter "game" is never used in the function "repair()". If this is intended, prefix it with an underscore: "_game". |
| fps/v58/vehdmg_v58.gd | 686 | shadowed_variable | The local function parameter "game" is shadowing an already-declared variable at line 291 in the current class. |
| fps/v58/vehicle_v58.gd | 148 | shadowed_variable | The local function parameter "stop" is shadowing an already-declared function at line 114 in the base class "res://fps/actors/rover/controller.gd". |
| fps/v58/vehicle_v58.gd | 1402 | shadowed_variable | The local "for" iterator variable "kind" is shadowing an already-declared variable at line 18 in the base class "res://fps/actors/rover/controller.gd". |
| fps/v58/vehicle_v58.gd | 1505 | shadowed_variable | The local variable "rows" is shadowing an already-declared function at line 127 in the current class. |
| fps/v58/vehicle_v58.gd | 1507 | shadowed_variable | The local variable "row" is shadowing an already-declared variable at line 59 in the current class. |
| fps/v58/vehicle_v58.gd | 1518 | integer_division | Integer division. Decimal part will be discarded. |
| fps/v58/vehicle_v58.gd | 1540 | shadowed_variable | The local "for" iterator variable "row" is shadowing an already-declared variable at line 59 in the current class. |
| fps/v58/vehicle_v58.gd | 1553 | shadowed_variable | The local variable "hits" is shadowing an already-declared variable at line 74 in the current class. |
| fps/v59/onebuilder/onebuilder.gd | 810 | shadowed_global_identifier | The variable "len" has the same name as a built-in function. |
| fps/v59/onesave/payload.gd | 18 | shadowed_global_identifier | The constant "SeatDoor" has the same name as a global class defined in "seat_door.gd". |
| fps/v59/seatdoor/use_list.gd | 213 | unused_variable | The local variable "seat_s" is declared but never used in the block. If this is intended, prefix it with an underscore: "_seat_s". |
| fps/v59/seatdoor/use_list.gd | 277 | unused_variable | The local variable "hog_s" is declared but never used in the block. If this is intended, prefix it with an underscore: "_hog_s". |
| fps/v60/mapfix_b/hullcut.gd | 152 | integer_division | Integer division. Decimal part will be discarded. |
| fps/v61/r7/exterior_r7.gd | 18 | unused_parameter | The parameter "game" is never used in the function "spirit_node()". If this is intended, prefix it with an underscore: "_game". |
| fps/v66/crash/airdmg.gd | 166 | unused_variable | The local variable "FoeFire" is declared but never used in the block. If this is intended, prefix it with an underscore: "_FoeFire". |
| fps/v66/desert/storm/storm_view.gd | 136 | incompatible_ternary | Values of the ternary operator are not mutually compatible. |
| fps/v66/desert/storm/storm_view.gd | 421 | shadowed_variable | The local variable "basis" is shadowing an already-declared property in the base class "Node3D". |
| fps/v66/desert/tacmap3d.gd | 769 | integer_division | Integer division. Decimal part will be discarded. |
| fps/v66/desert/tacmap3d.gd | 887 | integer_division | Integer division. Decimal part will be discarded. |
| fps/v66/desert/tacmap3d.gd | 1044 | integer_division | Integer division. Decimal part will be discarded. |
| fps/v66/desert/tacmap3d.gd | 1186 | integer_division | Integer division. Decimal part will be discarded. |
| fps/v66/desert/terrain_collide.gd | 60 | shadowed_variable | The local variable "tr" is shadowing an already-declared method in the base class "Object". |
| fps/v66/floorwalk/floorwalk.gd | 420 | unused_variable | The local variable "sh" is declared but never used in the block. If this is intended, prefix it with an underscore: "_sh". |
| fps/v66/floorwalk/floorwalk.gd | 900 | integer_division | Integer division. Decimal part will be discarded. |
| fps/v66/floorwalk/floorwalk.gd | 1031 | unused_parameter | The parameter "s" is never used in the function "draw_local()". If this is intended, prefix it with an underscore: "_s". |
| fps/v66/vulghost/vulguns.gd | 227 | unused_parameter | The parameter "craft" is never used in the function "_slew()". If this is intended, prefix it with an underscore: "_craft". |
| fps/v66/vulghost/vulguns.gd | 516 | shadowed_variable | The local variable "tr" is shadowing an already-declared method in the base class "Object". |
| fps/v67/dropin/basedrop.gd | 149 | shadowed_global_identifier | The variable "cos" has the same name as a built-in function. |
| fps/v67/flightctl/flightctl.gd | 306 | unused_parameter | The parameter "craft" is never used in the function "_racks()". If this is intended, prefix it with an underscore: "_craft". |
| fps/v67/navbake/navbake.gd | 59 | integer_division | Integer division. Decimal part will be discarded. |
| fps/v67/navbake/navbake.gd | 61 | integer_division | Integer division. Decimal part will be discarded. |
| fps/v67/navbake/navbake.gd | 75 | unused_parameter | The parameter "d" is never used in the function "save()". If this is intended, prefix it with an underscore: "_d". |
| fps/v67/navbake/navbake.gd | 166 | shadowed_variable | The local variable "tr" is shadowing an already-declared method in the base class "Object". |
| fps/v67/net/codec.gd | 46 | shadowed_variable | The local function parameter "pos" is shadowing an already-declared function at line 63 in the current class. |
| fps/v67/net/codec.gd | 46 | shadowed_variable | The local function parameter "vel" is shadowing an already-declared function at line 67 in the current class. |
| fps/v67/net/world.gd | 161 | other | The class variable "_jump_latch" is declared but never used in the class. |
| fps/v67/net/world.gd | 333 | unused_parameter | The parameter "body" is never used in the function "_spawn_player()". If this is intended, prefix it with an underscore: "_body". |
| fps/v67/s4g/s4g.gd | 134 | incompatible_ternary | Values of the ternary operator are not mutually compatible. |
| fps/v67/s4g/s4g.gd | 260 | shadowed_variable | The local function parameter "rows" is shadowing an already-declared function at line 97 in the current class. |
| fps/v67/s4g/s4g.gd | 275 | shadowed_variable | The local variable "tr" is shadowing an already-declared method in the base class "Object". |
| fps/v67/vehnet/vehnet.gd | 753 | integer_division | Integer division. Decimal part will be discarded. |
| fps/v67/vehnet/vehnet.gd | 863 | integer_division | Integer division. Decimal part will be discarded. |
| fps/v68/freefall/freefall.gd | 180 | incompatible_ternary | Values of the ternary operator are not mutually compatible. |
| fps/v68/freefall/freefall.gd | 232 | shadowed_variable | The local function parameter "aoa_deg" is shadowing an already-declared function at line 244 in the current class. |
| fps/v68/freefall/freefall.gd | 349 | shadowed_variable | The local variable "cl" is shadowing an already-declared function at line 232 in the current class. |
| fps/v68/mammoth/mammoth_floor.gd | 320 | integer_division | Integer division. Decimal part will be discarded. |
| fps/v68/mammoth/mammoth_floor.gd | 541 | integer_division | Integer division. Decimal part will be discarded. |
| fps/v68/mammoth/mammoth_floor.gd | 798 | incompatible_ternary | Values of the ternary operator are not mutually compatible. |
| fps/v68/mammoth/mammoth_floor.gd | 809 | incompatible_ternary | Values of the ternary operator are not mutually compatible. |
| fps/v68/mammoth/mammoth_floor.gd | 1133 | shadowed_global_identifier | The variable "len" has the same name as a built-in function. |
| fps/v68/mammoth/mammoth_floor.gd | 1183 | shadowed_global_identifier | The function parameter "len" has the same name as a built-in function. |
| fps/v68/mammoth/mammoth_floor.gd | 1243 | integer_division | Integer division. Decimal part will be discarded. |
| fps/v68/mammoth/mammoth_floor.gd | 1303 | integer_division | Integer division. Decimal part will be discarded. |
| fps/v68/survnet/survnet.gd | 138 | shadowed_variable | The local function parameter "name" is shadowing an already-declared property in the base class "Node". |
| fps/v68/survnet/survnet.gd | 406 | unused_parameter | The parameter "i" is never used in the function "apply_flags()". If this is intended, prefix it with an underscore: "_i". |
| fps/v68/survnet/survnet.gd | 406 | unused_parameter | The parameter "vn" is never used in the function "apply_flags()". If this is intended, prefix it with an underscore: "_vn". |
| fps/v68/survnet/survnet.gd | 514 | unused_parameter | The parameter "bg" is never used in the function "on_fire()". If this is intended, prefix it with an underscore: "_bg". |
| fps/v68/survnet/survnet.gd | 594 | shadowed_variable | The local function parameter "game" is shadowing an already-declared variable at line 62 in the current class. |
| fps/v68/survnet/survnet.gd | 594 | unused_parameter | The parameter "game" is never used in the function "claim_air()". If this is intended, prefix it with an underscore: "_game". |
| fps/v68/survnet/survnet.gd | 760 | shadowed_variable | The local function parameter "_vn" is shadowing an already-declared function at line 184 in the current class. |
| fps/v69/boost/boost.gd | 172 | unused_parameter | The parameter "dt" is never used in the function "flight()". If this is intended, prefix it with an underscore: "_dt". |
| fps/v69/rolltakeoff/rolltakeoff.gd | 263 | unused_parameter | The parameter "braking" is never used in the function "_air()". If this is intended, prefix it with an underscore: "_braking". |
| fps/world/ship_builder.gd | 161 | shadowed_global_identifier | The variable "sign" has the same name as a built-in function. |
| sim/save/save_file.gd | 144 | integer_division | Integer division. Decimal part will be discarded. |
| sim/save/save_file.gd | 147 | other | The variable "f" is declared below in the parent block. |
| sim/v66/desert/terrain.gd | 145 | unused_variable | The local variable "prev" is declared but never used in the block. If this is intended, prefix it with an underscore: "_prev". |
| sim/v66/desert/terrain.gd | 184 | integer_division | Integer division. Decimal part will be discarded. |
| tests/v69stallflight/stallflight.gd | 56 | shadowed_global_identifier | The variable "ease" has the same name as a built-in function. |

