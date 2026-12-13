import json
ROCK="res://assets/candidates/astra/dfb01_r1/"
PEL="res://assets/official/UNSC/environment/dfb01-pelican-crash-site/v1/glb/"
WALL="res://assets/official/UNSC/fortifications/dfb01-wall-kit/v1/models/"
rocks={"boulder_cleat":[2.5,1.4,2.0],"boulder_sail":[4.0,3.0,2.5],"boulder_table":[5.5,2.3,4.0],"outcrop_keel":[10.0,3.8,5.0],"outcrop_saddle":[15.0,5.5,8.0],"outcrop_stair":[20.0,7.0,9.0],"cliff_brow":[25.0,11.91,13.27],"cliff_flute":[30.0,11.5,14.22],"cliff_ramp":[35.0,11.84,14.01]}
def rk(n): return {"id":"dfb_rock_%s_R1"%n,"path":ROCK+"dfb_rock_%s_R1.glb"%n,"dims_xyz_m":rocks[n],"dims_source":"MEASURED: dfb_rock_R1_manifest.json"}
player={"stand_clear_m":2.0,"crouch_clear_m":1.3,"crouch_capsule_m":1.15,"radius_m":0.35,"max_lip_m":0.25,"walk_slope_max_deg":30,
 "_note":"crouch 1.15 m / radius 0.35 (Costa's #95 rule note). Stand 2.0 m = ~1.85 m capsule + margin (GUESS). No step-up in the controller: lips over ~0.3 m stop a player (pelsite #95 run), so every entry lip <= 0.25 m. Slope 30 deg kept under Godot's default floor_max_angle 45 so AI nav and players agree (GUESS)."}
P=[]
P.append({"id":"walkunder_hull","name":"Lean-to wreck (walk-under hull)","ref":"Kashyyyk video 2:02-2:06 (crashed walker on its side, ~2 m clear, 10-15 m): shape idea only, original arrangement",
 "pockets":["E wreck field","B neck"],"count":"1 per pocket, in the exposed middle of an open band",
 "assets":[{"id":"Seraph (player name Dragonfly)","path":"res://assets/official/Covenant/craft/wave1_fable_2026-11-26/seraph/Seraph.glb","dims_xyz_m":[15.1,7.48,31.0],"dims_source":"MEASURED: data/v66/craftw1/craft.json (15.099 x 7.476 x 31.0)","role":"the hull"},
   dict(rk("outcrop_keel"),role="prop under the raised wing edge (no floating hull)"),dict(rk("boulder_table"),role="pin rock at the low side (look)"),
   {"id":"dfb scatter ribs / panel","path":ROCK+"(dfb_scatter_R1 ribs, panel)","role":"6-10 debris bits round it, 0.2-0.8 m"}],
 "transform":{"roll_deg":15,"roll_range_deg":[12,18],"pitch_deg":[0,6],"yaw":"long axis across the main fire direction","bed_m":0.2,"prop":"outcrop_keel x1.0 under the high wing edge, outside the walk strip"},
 "measured":{"source":"seraph-collision.json (5 convex parts, the game's own Seraph collision proxy), underside scan 0.5 m grid, this job (dd1/clear.py, prof.py)",
   "roll_0":"no stand-under, 52 m2 crouch-only under the wings (max 1.7 m)","roll_15":"stand-under (>=2.0 m) 71 m2, longest stand strip 19-24 m along the hull, 2.0-3.8 m clear across ~4 m of width; crouch-only 62 m2; high wing edge ~3.6-3.8 m up",
   "roll_25":"stand-under 146 m2 but only 7 m2 touches the ground: reads as floating, rejected"},
 "rules":["stand strip >= 2.0 m clear and >= 2.5 m wide; 12-24 m long (shorten with pitch, nose dug in)","both strip ends open: no rock or debris within 3 m of an exit","low wing edge buried 0.2 m: no lip a player catches on","hull centre >= 14 m + 8 m half-width = 22 m from any vehicle lane centreline (28 m lane rule untouched)","one landmark smoke or scorch decal optional; no runtime physics (staged, Rule 4)"],
 "collision":{"vehicle_28m":"PASS by placement rule (kept 22 m+ off lane centrelines)","walk_under":"MEASURED on proxies: 2.0-3.8 m (roll 15)","no_invisible_walls":"FAIL with the 5 convex parts as they are: a convex part fills the wing gaps. Use the art's own LOD1 trimesh (backface on) as pelsite_wreck95_v66 did for the Pelican. Gate: no shape > 0.1 m outside the drawn skin, crouch line + stand line under the raised wing both pass (crawl-line probe like g95.gd)."},
 "cost":{"draws":"2-4 (craft material count not readable in the cloud; GUESS) + 0-1 rock (MultiMesh)","bodies":"1 static (trimesh LOD1) + 1-2 rock bodies","tris":"craft LOD1/LOD2 at range"},
 "art":"DATA ONLY (official approved Seraph + Astra rocks). PC job: bake LOD1 trimesh collision + a wreck scorch tint. No Astra.",
 "alternates":["Hawk (Ballista) 16.4 x 9.9 x 4.2 m (craft.json) for a 10-12 m strip: clearance NOT measured (no collision proxy in the cloud)","Longsword (Bombard) flat on its belly: 1,104 m2 stand-under its wings, 45 m runs, max 5.5 m (MEASURED proxies): a big wing roof, landmark scale, too large for a neck","Pelican BELLYSKID (#95 crouch-into, existing site) stays the crouch-in piece"]})
P.append({"id":"arch_hut","name":"Arched-plinth hut (walk-through base, deck above)","ref":"Kashyyyk video 1:10-1:34 (huts on arched bases you walk through) + 0:46 (roof deck over the beach): idea only; original UNSC field-outpost design",
 "pockets":["E hamlet (Hamlet Gap)","D butte foot"],"count":"hamlet of 4-7, 15-30 m apart",
 "assets":[{"id":"NONE exists","note":"Searched: Anvil buildings (10), wall kit R4/R4d, Anvil kit (walkway, firing step, nest), CC0 city kits, Pelican site. Collision scan of the towers/reactor/depot: 0 m2 stand-under at 2.2 m. No arch or stilt piece in the game."},
   {"id":"greybox stand-in","path":"code path of cover_plan hulks (BoxMesh + BoxShape in desert_game_node.gd)","role":"route/pinch testing only: 4 legs 0.8 m + slab, same clearances"}],
 "spec_for_astra":{"plinth_m":[9,2.6,9],"arches":"2-4, clear 2.3-2.5 m high x 2.0-2.5 m wide, walk-through on both axes","deck_m":2.6,"parapet_m":1.0,"room_m":[5.5,2.8,5.5],"roof_top_m":[6.5,7.0],"access":"walk ramp 1.5 m wide <= 30 deg (5 m run) on one side, no stair lips","style":"UNSC boxy hard edges, sand-scoured panels; one material; LOD0-2; own collision with arch openings OPEN; walk-only ramp layer 512","budget":"<= 3,000 tris LOD0, 1 material, <= 20 collision boxes"},
 "rules":["hamlet street gaps: vehicles 28-40 m through the hamlet's main gap (Hamlet Gap pinch), 4-8 m foot slots between huts","arches line up with a foot path so the walk-through is a route, not a dead end","one deck per hamlet faces back over open ground (the 0:46 lookout)"],
 "collision":{"vehicle_28m":"PASS by layout rule","walk_under":"2.3-2.5 m arches (spec)","no_invisible_walls":"spec: art's own collision, openings open, no convex fill"},
 "cost":{"draws":"1-3 per hut (1 material + LOD); hamlet of 6 merged per material -> 1-3","bodies":"1 per hut (<= 20 boxes) + 1 walk ramp"},
 "art":"NEEDS NEW ART (Astra brief above). Greybox stand-in is data only."})
P.append({"id":"terrace_wall","name":"Terrace wall with 3 m stair gaps","ref":"Kashyyyk video 0:50 (2.5-3 m stone terrace wall + 3 m stair)",
 "pockets":["D butte foot","E near Wells Gate","C canyon mouth"],"count":"1-2 runs per pocket",
 "assets":[{"id":"unsc_titanium_R4","path":WALL+"unsc_titanium_R4.glb","dims_xyz_m":[16.2,2.25,0.49],"dims_source":"MEASURED: collision boxes in data/v66/desert/anvil_collision_art.json (20 boxes)","role":"UNSC version (near outposts / hamlet)"},
   {"id":"unsc_socket_titanium_R4 / unsc_joint_R4","path":WALL,"role":"bends on the kit's hex rule (18 m edges, 120 deg turns)"},
   dict(rk("outcrop_stair"),role="ROCK version: scale 0.4 = 8.0 x 2.8 x 3.6 m 'rock terrace' blocks, chained along the step"),
   dict(rk("outcrop_keel"),role="rock version filler, scale 0.7 = 2.7 m")],
 "transform":{"unsc":"height_scale 1.15-1.3 (field already read by anvil_layout.gd) -> 2.6-2.9 m; run tips scale X 0.4 about x=+-7.5 (kit placement rule)","rock":"outcrop_stair x0.4 (2.8 m), yaw along the contour, tilt <= 5 deg"},
 "measured":{"natural_steps":"Rim v4 heights (57fd7601), ring r 350-2,000 m: only ONE natural 2.3-3.3 m step with flat ground above and below that runs >= 30 m: pocket D at (-169, 1161), 42 m (dd1/terrace.py). Ring slope 13-22 deg = 5.2% of the ring."},
 "rules":["wall runs 50-110 m (3-6 pieces)","one 3 m foot gap every 30-50 m, with a walk ramp <= 30 deg (2.8 m rise -> >= 4.9 m run)","one vehicle opening >= 28 m at least every 200 m along the wall (Kashyyyk: a gap within ~200 m of any point)","ground above the wall flat for >= 10 m (the terrace)"],
 "ground":"Natural step at (-169,1161) only. Elsewhere a pre-made ground patch (groundstamp_v66 Terrain.stamp, the Pelican-scar mechanism): +2.5-3 m berm over 10-12 m behind the wall, ramps shaped in the patch. Needs the height-map ruling (MAPSTUDY3) + PC nav rebake.",
 "collision":{"vehicle_28m":"PASS: vehicle openings >= 28 m by rule; 3 m foot gaps block vehicles on purpose","walk_under":"n/a","no_invisible_walls":"wall kit uses its own collision (J-34R, no merged boxes); ramps walk-only layer 512 like pelsite ramp95"},
 "cost":{"draws":"UNSC: 1 per piece before merge (1 material), merge per run -> 1; rock: 0-1 (MultiMesh)","bodies":"1 per piece (20 boxes) / 1 per rock"},
 "art":"DATA ONLY (wall kit R4 approved; Astra rocks). Ground patch = data, needs ruling."})
P.append({"id":"tilted_plates","name":"Climbable tilted crash plates","ref":"Geonosis video 3:28-3:48 (trooper climbs a sloped hull plate, fights crouched behind its top edge, 1-2 m up)",
 "pockets":["E wreck field","C canyon wreck yard"],"count":"clusters of 2-4 plates round a wreck",
 "assets":[{"id":"PELSITE_DEBRIS_WING_L","path":PEL+"PELSITE_DEBRIS_WING_L_LOD0.glb (+LOD1/LOD2, _COLLISION)","role":"main plate","dims_source":"art not in the cloud: size to read on the PC"},
   {"id":"PELSITE_DEBRIS_BOOM_L","path":PEL+"PELSITE_DEBRIS_BOOM_L_LOD0.glb","role":"second plate / beam"},
   {"id":"PELSITE_DEBRIS_POD_L","path":PEL+"PELSITE_DEBRIS_POD_L_LOD0.glb","role":"cover lump at the plate foot"},
   dict(rk("boulder_table"),role="prop under the high edge (2.3 m) so the plate rests, not floats"),dict(rk("boulder_sail"),role="alt prop, 3.0 m")],
 "transform":{"tilt_deg":[15,28],"high_edge_m":[1.2,2.0],"low_edge":"buried 0.2 m","yaw":"top edge faces the enemy side"},
 "rules":["walk slope <= 30 deg on the plate","top edge 1.2-2.0 m: stand on the plate, crouch behind its top lip (lip >= 0.9 m above the standing spot behind it)","lip at the foot <= 0.25 m (no step-up)","cluster >= 14 m + half-size off vehicle lane centrelines"],
 "collision":{"vehicle_28m":"PASS by placement","walk_under":"none intended (plates sit on rocks; gap under < 1.0 m is filled by the prop rock so nobody wedges)","no_invisible_walls":"use the pieces' LOD0/LOD1 trimesh (pelsite_wreck95_v66 already does this for wing_l, boom_l, pod_l); NOT the box collision (J-06 boxes stood off up to 3.3 m)"},
 "cost":{"draws":"1 per piece (1 material, LOD0-2) -> 2-4 per cluster","bodies":"1 trimesh per piece + 1 rock"},
 "art":"DATA ONLY (approved Pelican crash-site pieces + Astra rocks). PC: read wing_l size; reuse the #95 trimesh switch."})
P.append({"id":"ravine_trench","name":"Ravine used as a trench","ref":"Geonosis video 9:20-9:22 (2-3 m ravine), 8:48-8:52 (1-2 m cracks); Kashyyyk none",
 "pockets":["C canyon","D butte approach"],"count":"1-2 per pocket",
 "assets":[{"id":"ground patch","path":"groundstamp_v66 Terrain.stamp (pre-made patch, the Pelican-scar mechanism: fps/v66/desert/terrain.gd stamp())","role":"the cut"},
   dict(rk("cliff_brow"),role="lip facing at scale 0.3 (3.6 m): 'projecting brow, lower undercut' reads as not climbable"),dict(rk("cliff_flute"),role="lip facing at scale 0.3 (3.5 m)"),dict(rk("boulder_cleat"),role="floor rubble")],
 "shape":{"depth_m":[3,4],"floor_m":[4,6],"top_m":[10,14],"side_deg":[45,55],"length_m":[60,150],"bends":"2-3, so sight inside is 20-40 m","exits":"walk ramps <= 30 deg every 40-60 m, both sides staggered"},
 "measured":{"today":"P2 (CRV17C/P2): the ring is 96% under 15 deg; no natural ravine. A 3.5 m cut needs a patch."},
 "rules":["vehicle lanes cross only on >= 28 m earth bridges (un-cut patch gaps) or not at all","no ravine on a vehicle lane line (R1 routes)","ends open to a foot path; never a dead end"],
 "collision":{"vehicle_28m":"PASS by rule (bridges >= 28 m)","walk_under":"n/a","no_invisible_walls":"ground is the height tiles (terrain_collide builds from Terrain, stamps included: CHECK on PC); lip rocks rockfit scaled with their draw"},
 "cost":{"draws":"0 for the ground; lip rocks 0-2 MultiMesh","bodies":"no new bodies for ground; 1 per lip rock (~20-40 per 100 m)"},
 "art":"DATA ONLY, but NEEDS the height-map ruling (MAPSTUDY3: washes/bowls) + PC nav rebake."})
P.append({"id":"undercut_maze","name":"Undercut rock maze","ref":"Geonosis 1:36-1:44 maze (three braided lanes) + earlier stills: rocks 2-6 m, lanes 5-20 m. Idea only.",
 "pockets":["C canyon (SE)","D butte"],"count":"1 maze 150-250 m across per pocket",
 "assets":[dict(rk("boulder_sail"),role="'leaning blade, sheltered face': tilt 15-25 deg over the lane = undercut, scale 1.3-1.8 (3.9-5.4 m)"),dict(rk("cliff_brow"),role="anchors at scale 0.35-0.5 (4.2-6.0 m): 'projecting brow, lower undercut'"),dict(rk("boulder_table"),role="slabs tilted 10-20 deg, scale 1.2-1.6"),dict(rk("outcrop_keel"),role="lane walls"),dict(rk("outcrop_stair"),role="the rim: its walkable top (COL box 5.9 m, walkable_top true) is the look-down level")],
 "transform":{"scale":[0.35,1.8],"tilt_deg":[10,25],"yaw":"any","mechanism":"per-instance scale/tilt as rockvary_v70 (M7, ON) / ringvar_v70 (F3) already do; collision scaled+tilted with the draw (ringvar_coll gauge: 0 bad rays)"},
 "layout":{"size_m":[150,250],"rock_gap_m":[4,15],"lane_m":[5,20],"sight_cut_m":[20,40],"braids":"3 lanes from one entry point splitting round clusters","rim":"one side 4-6 m up on outcrop_stair tops"},
 "rules":["foot-only: no vehicle lane enters; maze edge >= 14 m from any vehicle lane centreline, and 2 vehicle-wide (>= 28 m) bypasses round it","overhang faces lanes so nothing that looks climbable is unclimbable: sails/brows lean over (not climbable), stair tops are climbable and look it","no dead ends: every lane reaches 2 exits"],
 "collision":{"vehicle_28m":"PASS (vehicles kept out; bypasses >= 28 m)","walk_under":"undercuts 1.0-2.0 m deep at the base, not walk-through","no_invisible_walls":"rockfit scaled+tilted with the draw (F3 gauge), bodies only for drawn rocks (M7+N2 fix)"},
 "cost":{"draws":"0 new materials; +1 per new mesh-cell MultiMesh: a 200 m maze spans 1-4 cells x 5 meshes = <= 20, usually fewer (F3 measured 244 -> 280 MultiMeshes for the whole ring variety)","bodies":"150-300 (one per rock)"},
 "art":"DATA ONLY (Astra rocks + existing scale/tilt mechanism)."})
doc={"_comment":"DD1 ring pieces catalogue (Claude2 cloud, 13 Dec 2026). Pieces built from EXISTING game assets where they exist. Reference maps (Kashyyyk/Geonosis video studies) inform shapes and sizes only; every arrangement here is original. Nothing in the game reads this yet; it feeds ringshape draft 3 and R1 v3. MEASURED = from game data in the repo or a scan in this job; GUESS/spec otherwise. Fiction: a video game.",
 "player_and_vehicle_rules":dict(player,vehicle_lane_min_m=28,vehicle_lane_note="R1 router: lanes >= 28 m (radius 14 at a pinch)",foot_strip_min_m=3),
 "pieces":P,
 "summary":{"data_only":["walkunder_hull","terrace_wall","tilted_plates","undercut_maze"],"data_only_but_needs_height_ruling":["ravine_trench","terrace_wall (except the one natural step)"],"needs_new_art_astra":["arch_hut"],"pc_jobs":["LOD1 trimesh collision for the Seraph lean-to","read PELSITE wing_l/boom_l sizes","confirm terrain_collide includes stamps","nav rebake after any patch"]}}
json.dump(doc,open('/mnt/project-files/CRV17C/DD1/pieces.json','w'),indent=1)
print('ok',len(P))
