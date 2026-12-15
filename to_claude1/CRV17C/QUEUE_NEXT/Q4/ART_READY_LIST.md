# Q4: real-art readiness list for the PC (v7c = 11273cdc + v6v7c)
Claude2 cloud, 15 Dec 07:21Z. Fiction: a video game. Goal: every place the demo build draws a stand-in, with the file slot, so an art drop is a copy (plus at most one data value), not a code change.
Check on the PC: `python -I tests/v70artready/artready.py` from the tree root (diff q4_artready_tests_only_on_v7c.diff, sha 582cb43f). One line per slot, exit 0 = no slot MISSING.
Cloud run: artready_cloud_v7c.txt (20 OK, 23 EMPTY-STANDIN, 1 MISSING = Bastion R6, gitignored art the cloud doesn't have). Red/green seen: with a file at the R6 path exit 0, without it exit 1.

## A. Empty slot, stand-in drawn today: drop = copy the file + set one data value
| What | Stand-in today | Slot (data) | Code ready? |
|---|---|---|---|
| Orbital designator (in the hands while raised) | v2 boxy merged mesh, 6 draws (I6) | data/v70/orbitalopen.json values.designator_scene (res:// path) + designator_scale + designator_rot_deg. Optional child node Lens / Muzzle / Emitter = beam origin, else front centre | Yes (I6 bind: collision stripped, shadows off). strike_v69 is ON in data and the single-player play bats set no strike line; only the LAN launcher list sets it off (see the correction below) |
| Vehicle collision packages, 22 vehicles (aa_wraith chopper cobra ghost_r3 grizzly gungoose_r5 locust mongoose_r5 prowler revenant rhino scarab scorpion shadow siltback spectre warthog_gauss/lrv/rocket/troop wolverine wraith_r5) | fill_derived: boxes from the model's own part AABBs | data/v65/vehicles/<id>.json collider.path = the VDMG-01 _COLLISION.glb, collider.source = "package" | Yes (the _note in each file says so). Two keys per vehicle |

## B. Slot filled, the art lives outside git (PC copy item, no code or data change)
| What | Slot | Note |
|---|---|---|
| Bastion R6 hull + 66 track wheels | data/v70/bastionr6.json values.r6_glb = res://assets/v70/bastion_r6/Bastion_LOD0.glb (gitignored, sha ba10d715) | **Do not touch r6_model_offset / yaw / scale (Astra's).** Missing file = the greybox hull |
| UNSC soldiers (marine, odst) | data/v58/astra2.json values.soldiers (n06_r4_a7 *_i5 / *_i8) | earlier maps (astrafps a7_models, paths astra_models, v572 models) lose to astra2 |
| Amalgam soldiers (grunt, jackal, elite) | data/v58/soldiers.json values.cov_models (candidates/astra/d06_t3) | |
| Soldier guns (ar br shotgun plasma_rifle plasma_pistol carbine) | assets/candidates/astra/<D06-T1>/gun_<name>.glb found by fps/merge02/ph_loader.gd ASTRA_GUNS | missing file = the old ph_gun box |
| Moth (flyable banshee) | data/v69/mothp3.json overlay glb res://assets/v69/mothp3/Moth_P3_game_LOD0.glb | |
| Gash bridges 1 and 2 (LOD0-2) | data/v67/desertrim/cover_plan.json layers.bridge[].model (candidates/claude2/j38_bridges) | missing = 12 deck boxes per bridge |

## C. Stand-ins with NO slot (art would need a small code change; none is in the demo path)
| What | Where | Why it can wait |
|---|---|---|
| Orbital Uplink dish (1,500 cr buy) | fps/v69/strike/uplink_factory.gd build_dish(): MAD-tan primitives | orbitalopen_v70 removed the Uplink requirement, so the dish is optional. If wanted: an I6-style uplink_scene value (~20 lines) |
| Strike salvo missile bodies | fps/v69/strike/node.gd: cylinder per missile | effect, not a model |
| desert_nospirit stand-ins | fps/v70/nospirit (ship systems stand-ins) | on purpose (-110 MB, ~-3 ms): the ship is not drawn in the desert |

## D. Stale or pending (for Claude1)
- data/v68/engsock_models.json craft.banshee glb "" still says PENDING-MODEL (7 Dec text), but mothp3_v69 now binds Moth_P3. The engine-socket glow markers are not pinned to the Moth model. Either pin Moth_P3 there or retire the row.
- units_skin_v66 (J-122 merged soldier skin) is OFF in data/v66/skinfold.json, expired at V69 in swreg: the skinned units are not in the demo.
- Sound, not model: craftgunsnd_v70 craft-gun fire sounds are a stand-in marked NEEDS_COSTA.

## E. Cloud-only stand-ins (never ship; the PC tree has the real files)
Placeholder box glb for every .glb.import without its glb, soldier placeholders, rover / dropship / gun_ar_frontier_G5 stand-ins, flat or stand-in .r16 heights, missing nav bins. Run artready on the PC: any MISSING line there is a real gap.

## Correction (07:35Z, after R1)
The 07:20Z version said "every shipped bat sets strike off". That was wrong for the play bats: strike_v69 defaults ON (data, 14 Dec 14:39Z flip 983c021a), the single-player play bats set no REACH_STRIKE line, and PLAY_SAFE's off line is where it belongs.
What is true (v7c tree, checked 07:33Z): the LAN launchers still set it off. tools/buildloop/bats_lan/SURVIVAL_JOIN.bat line 215 `set "REACH_STRIKE_V69=off"`, and tools/v70/batenv/play_env.json `env` (the one list batenv.py writes BOTH the LAN host and join bats from) has ["REACH_STRIKE_V69","off"]. The line was already in SURVIVAL_JOIN.bat at 8d973774 (13 Dec), when data still had strike_v69 false; the 14 Dec data flip did not touch the bat list. So a LAN game started from bats written from this list has no designator and no strike. Whether the PC's current LAN host/join bats carry that line is a PC check.
