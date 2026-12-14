# RED R9 hand-back (Claude2 cloud, 14 Dec ~13:00Z): read step, plan and first diff for i115, i132, i135. Fiction: a video game. Nothing pushed.
Base: **PC main 3b73c817** (cloud cb14c736 + RED/in/MAIN_cb14c736_to_3b73c817.diff). Godot 4.7.2 linux headless.
The three diffs + R3's i140 apply together, clean, in any order, on 3b73c817 (checked in a fresh worktree). Each diff was checked with `grep '^diff --git'` and holds only the files listed below.
Item text: RED_ITEMS_2026-12-14.md + TRACKER_ROWS_i132_i135.md (Drive-home talk 10 Dec, R-T29).
Each first diff ships ON with a REACH_<NAME>_V70=off PLAY_SAFE line, as the RED rules say. If Claude1 would rather land the i132 and i135 first diffs OFF until Costa has played them (the RED_ITEMS "first built-OFF version" line), set the data flag to false. Nothing else changes.

## Hand-back lines
- **i115 tank first-person gunner view: DONE for the Rhino. The Badger is BLOCKED-needs PC/laptop: one still check with its R10 model.**
  Read: tankcam_v67 gives the Bull's views (third person straight over the turret on the gun's aim line; V = the gunner's eye on the barrel) only to
  vehicles with a row: Bull (scorpion), Bison (grizzly, bisoncam_v70), Tortoise (elephant, tortfix_v70). Every other tank's gun seat gets bfcam's generic
  sight at turret-local (0, 1.2, 0.4), inside any turret taller than ~1.3 m. That is the Bison n69 complaint again ("sees through the back of the gun").
  First diff `i115_tankfp_v70_on_main_3b73c817.diff` (sha256 1c893169..., 4 files: data/v70/tankfp.json, fps/v70/tankfp/tankfp.gd,
  fps/v67/tankcam/tankcam.gd +6 lines, tests/v70tankfp/run.sh). Switch **tankfp_v70 ON**. A listed tank with no row gets one, built from its own drawn turret:
  up_m = turret top + the Bull's 1.28 m. The barrel eye moves out and up the barrel to the first spot inside no drawn mesh box, and is measured again when the
  gun's elevation changes by 2 deg. Camera only.
  Gauge = the Bull/Bison tankcam gauge on the real Rhino model (tests/v70bisoncam/probe_bisoncam.gd, TANKCAM_VEH=rhino; tests/v70tankfp/run.sh):
  **13/13 PASS** (CENTRE 0.000 m, INSIDE none, BARREL 0.52 m off the bore, HIT3 0.16 deg, HIT1 0.22 deg). Red REACH_TANKFP_V70=off: **CENTRE, INSIDE, FRAME,
  BARREL, TOGGLE FAIL** (camera 2.95 m off the aim line, eye inside the TURRET). Regression: Bison gauge still PASS with tankfp on (logs/i115_regress_grizzly.txt).
  The Bull gauge times out in the cloud with tankfp on AND off (no Bull art in the cloud), so it says nothing about tankfp. The Bull has its own row, so tankfp is never asked for it.
  Not served (in ids_pending): **Badger (cobra)**. On the R5 Cobra model the cloud has, the siege-deploy boxes cover every barrel spot: CENTRE/BARREL PASS, INSIDE FAIL.
  The game draws the Badger R10 model, which isn't in the cloud. Owed: one laptop/PC still check with the R10 model, then move cobra into ids.
  Left out: Wolverine and AA Wraith (their "barrel" is the AA turret, 43 deg off the bore) and the Wraith (a mortar: the barrel view is 10 deg off its lob).
  Frame cost: the row is built once per vehicle, and the eye is re-measured only when the gun's elevation crosses a 2 deg step. No frame row owed.
  Separate finding (not i115): with the Cobra R5 the shell lands 1.1-1.2 deg off the crosshair (HIT3/HIT1). The Rhino's lands within 0.22 deg.

- **i132 wall of fire, wide front: first diff DONE (the wide front). The rest is planned below. BLOCKED-needs PC/laptop for the in-game look (cloud troops have no art).**
  Read: ship_pilot.gd _step_out gives every landed survival squad the firebase centre as its goal. _plan_leg lands a wave on the Spire side within
  +-150 m of one line. So the Amalgam walk in as one column on one bearing.
  First diff `i132_widefront_v70_on_main_3b73c817.diff` (sha256 2e4c5039..., 5 files: data/v70/widefront.json, fps/v70/widefront/widefront.gd,
  fps/v67/survival/ship_pilot.gd 2 goal lines + const, fps/v67/survival/surv.gd 1 reset line, tests/v70widefront/widefront.gd). Switch **widefront_v70 ON**.
  Each squad gets its own spot on an arc 110 m from the firebase centre, spread over 120 deg around the bearing it landed on (alternating left/right),
  at least 25 m from any other squad's spot. The AI fights from there. One log line per squad. Gauge: SPREAD 133 deg over 6 squads, GAP 33.8 m, SAME, REAL PASS.
  Red off: SPREAD and GAP FAIL (all goals on the centre). logs/i132_*.txt. Frame cost: one call per squad when it lands, nothing per frame.
  Owed (laptop/PC): one survival run to wave 3 with real troops. Check that the squads fan out and don't stall at the spot, and check the frame row at the 80-troop cap
  (the goal change can move fights, so take one AIBUDGET-style before/after row).
  Note: aifiremove_v70 (fire while moving) is OFF on 3b73c817. A firing line that advances needs it ON (owed its frame row from J-23).
  Plan for the rest of the row ("tracers fill the air, staggered line over a ridge, fire swings toward whoever hurts them most, near miss, morale break,
  friendlies reacting"; reference: a large-scale sci-fi shooter's wide-front battles):
  1. **ridgeline**: score the arc spots by aaridge_v68's ridge reader (behind a crest, toward the base) and stagger the squad's members 6-10 m
     along the line facing in (formation offsets in squad_v58 move orders). Cheap, no per-frame cost.
  2. **hurtswing**: target.gd already scores power x danger x hit chance. Add "damage taken from this target in the last 5 s" to danger, so fire swings to
     whoever is hurting the squad. Gauge: two shooters, one hurting, the squad's targets swing within 2 s. Red: weight 0.
  3. **nearmiss**: a round passing within 1.5 m of a soldier who isn't hit flinches him (an existing crouch/cover call) and adds suppression. Hook in the shot
     ray path, rate-capped per soldier. AIBUDGET row owed.
  4. **morale break**: a squad that loses half its members in 10 s, or its leader, falls back to the last cover for 6-10 s (bound_v63 FALLBACK exists), then
     re-forms. Gauge with a forced loss.
  5. **friendlies react**: Marines within 30 m of a friendly death or a near miss turn to the threat and fire (alarm.gd already shares sight; add the reaction).
  6. Tracers: the existing tracer FX stay (the standing rule: they must read from every angle). Only the count of guns firing goes up. Draw calls are checked at the cap (<= 1,000).
  Order: 1 then 2 (both cheap, visible), then 4, 5, 3. Each gets its own switch, gauge and red.

- **i135 tactical map read-then-build: read DONE. First build item DONE (fading flyer paths). The rest is planned below.**
  Read (the map you open with M is tacmap3d.gd with its 2D overlay; O swaps to the old 2D map): **already there**: fading last-seen guesses
  (tacmap3d_contacts.gd last_seen, a 60 s fade, LAST SEEN labels kept apart by labelfix_v68) and layer toggles (header chips, keys 1-7, 7 = sensor range).
  **Missing**: light fog darkening, a heat map of seen movement, flyer paths, and a small key panel (the toggles sit in the header, not a key panel).
  First diff `i135_tacflyer_v70_on_main_3b73c817.diff` (sha256 815a007a..., 4 files: data/v70/tacflyer.json, fps/v70/tacflyer/tacflyer.gd,
  fps/v66/desert/tacmap3d.gd +3 hook blocks, tests/v70tacflyer/tacflyer.gd). Switch **tacflyer_v70 ON**. While an enemy aircraft is shown, its sighting is one
  straight line (first seen -> now) with an arrow head. Once it's lost the line fades over 45 s. Close lines (ends within 180 m, heading within 25 deg) merge into
  the newer one, and only the newest 6 are drawn. Gauge 6/6 PASS (LINE, FADE 1.0 / 0.5 / gone, MERGE, NEWEST 6 of 10, RESIGHT 2 lines, REAL hooks).
  Red off: 5 FAIL. Regression: the in-game map gauge (tests/v68labelfix/ri_labelfix.gd, real desert, M through the real input) still PASS, 0 script errors from tacmap3d/tacflyer.
  Frame cost: bookkeeping at the map's existing 2 Hz contacts step on a few aircraft, plus up to 18 lines drawn while the map is open. No frame row owed.
  Owed: a windowed look on the PC (no art or real flights in the cloud: does the survival Cicada/Dragonfly sit in game.vehicles as an aircraft?
  If not, the lines never appear: read `TacFlyerV70` lines on the map with Dragonflies up).
  Plan for the rest:
  1. **fogdark**: outside every friendly sensor ring, the terrain dims by ~12% (one shader uniform array of sensor circles in tacmap3d_terrain.gdshader;
     style A only, or both). Gauge: pixel brightness in vs out on a fixed layout. Red off.
  2. **heat map**: a 64x64 grid over the 12 km map. Each 2 Hz contacts step adds +1 under every enemy unit the map shows (seen only, never true positions),
     and it decays with a 3 min half-life. Drawn as one ImageTexture overlay on layer key 8. Gauge: seen-only (a hidden unit adds nothing), decay, toggle. Red off.
  3. **key panel**: a small panel (bottom-left) listing the layers with their key and an on/off swatch, replacing nothing (the header chips stay). Gauge: click and key both toggle.
  Order: 3 (cheap), 1, 2. Each gets its own switch, gauge and red.

## Round 2 (14 Dec afternoon): the rest of i135, stacked diffs (apply in order on 3b73c817 + i135)
- **i135b key panel = DONE.** `i135b_tackey_v70_on_i135.diff` (5 files). Panel bottom-left lists the 10 layers with key + swatch; click or key toggles; K hides it.
  With squad orders on, the new layers are Alt+8/9/0 (plain digits stay squad groups). Gauge tests/v70tackey/tackey.gd (in-game map): PANEL, CLICK, KEYALT, HIDE PASS; red REACH_TACKEY_V70=off fails 4.
- **i135c light fog = DONE.** `i135c_fogdark_v70_on_i135b.diff` (7 files, sha 84e8b397). Ground outside every friendly sensor ring is 14% darker, soft 80 m edge;
  rings closer than 120 m fold into the biggest. Gauge tests/v70fogdark/fogdark.gd: RINGS, LIGHT, FOLD, TOGGLE PASS; red REACH_FOGDARK_V70=off fails 3.
  Frame row (tests/v70tacmap/shader_bench.gd, llvmpipe, only while the map is open): 48 rings cost +44%, so the cap is now 16 rings (+10%); 9 rings (what the game had) +1%, inside noise. PC GPU row owed.
- **i135d heat map = DONE.** `i135d_heatmap_v70_on_i135c.diff` (5 files, sha 5abb34e1). 64x64 grid; +1 when an enemy the map SHOWS has moved 4 m since it was last seen
  (unseen units and moves made out of sight never count); halves every 3 min; ground tinted toward the enemy colour, up to 45%. Layer 9 / Alt+9.
  Gauge tests/v70heatmap/heatmap.gd: SEEN, DECAY, UPLOAD, TOGGLE PASS; red REACH_HEATMAP_V70=off fails 4. Cost: note() max 214 us per 2 Hz step; shader +2..7% on llvmpipe (noise ~7%). Stills in stills/.
- Looks owed on the PC: values D-FD-1 (dim 0.14) and D-HM-1 (full at 40 moves, tint 0.45) are guesses for Costa's eye.

## Round 2b (14 Dec, done by 13:15Z per date -u): the rest of i132, stacked diffs (apply after i135d, in order b..g; R9_ALL_on_main_3b73c817_plus_i140.diff = everything in R9 at once, sha d69889b8, on 3b73c817 + i140)
- **i132b fire swings to whoever hurts the squad = DONE.** `i132b_hurtswing_v70_on_i135d.diff` (sha c9c1095a). target.gd already scored "who hurt ME"; now each hit is also booked on the squad,
  every member adds it to his danger score (share 1.0, fades over 5 s) and near squadmates re-score within 0.4 s. Gauge tests/v70hurtswing: SWING (unhurt Marines turn to the shooter, 1.60x vs 1.25 margin),
  NUDGE, DECAY, MOST PASS; red fails 3. share 0.6 left the swing exactly on the switch margin, so 1.0 (guess D-HS-1).
- **i132c staggered line over a ridge = DONE.** `i132c_ridgeline_v70_on_i132b.diff` (sha 1ca8e62b). Inside widefront.goal: along each squad's bearing the spot moves to the best crest within +-40 m of the
  110 m arc; odd squads stand 8 m behind it (second rank); no crest = +-4 m alternating. Gauge tests/v70ridgeline on a stamped 3 m berm: CREST, RANK, FLAT, DEPTH PASS; red fails 4. widefront gauge still PASS (SAME row widened).
- **i132d morale breaks = DONE.** `i132d_moralebreak_v70_on_i132c.diff` (sha 4cb6ae88). An Amalgam squad losing half of what it had 10 s ago (2+ deaths) or its leader falls back for 6-10 s
  (the brains' own fallback, fresh order), then rallies to its old state. Marines excluded (the old "Marines never flee" line). Gauge tests/v70moralebreak: QUICK, SLOW, LEADER, RALLY, MARINES, REAL PASS; red fails 3.
- **i132e friendlies react = DONE.** `i132e_friendreact_v70_on_i132d.diff` (sha 1455a1ca). When a Marine falls (or a round just misses one), squadmates within 30 m learn where the shooter is
  and re-score now, so they turn and fire. Gauge tests/v70friendreact: DEATH, FAR, RESCORE, NEAR, AMALGAM, REAL PASS; red fails 3.
- **i132f near misses = DONE.** `i132f_nearmiss_v70_on_i132e.diff` (sha baed5a38). The director names each pass's shooter; a soldier a round passes within 1.5 m of now flinches (0.22 s, once a second at most)
  and learns where the shooter is (suppression was already there). Gauge tests/v70nearmiss (real brain.on_near_miss): SUPP, FLINCH, CAP, LEARN, REAL PASS; red fails 3.
- **Frame row (i132g, tests only, sha 757d4138):** the desert skirmish rows (tests/v70i132bench/rows.sh, ALL_OFF vs ALL_ON ABAB, 100 soldiers) can't run in this cloud tree (no nav bakes, no C++ brains):
  laptop/PC row owed (PC-I132-1). Cloud stand-in tests/v70i132bench/hookcost.gd times the real hooks: score 5.8 -> 6.9 us, hit 1.8 -> 12.5, near miss 0.6 -> 15.0, death 5 -> 25; at a 100-soldier
  fight's rates (guess: 1,500 scores, 60 hits, 200 near misses, 2 deaths per second) ON - OFF = **+0.085 ms per frame** (bar 0.5). No new rays, no per-tick loops.
- Not seen in a real fight in the cloud (no soldier art, troops never step out): a laptop/PC survival look at the wall of fire is owed with all of i132 ON vs PLAY_SAFE.

## PLAY_SAFE lines (new in R9)
set "REACH_TANKFP_V70=off"
set "REACH_WIDEFRONT_V70=off"
set "REACH_TACFLYER_V70=off"
set "REACH_TACKEY_V70=off"
set "REACH_FOGDARK_V70=off"
set "REACH_HEATMAP_V70=off"
set "REACH_HURTSWING_V70=off"
set "REACH_RIDGELINE_V70=off"
set "REACH_MORALEBREAK_V70=off"
set "REACH_FRIENDREACT_V70=off"
set "REACH_NEARMISS_V70=off"

## Cloud rig used (not part of any diff)
Real models unpacked into the tree but not in any diff: D77 Pelican (ADD3_IN_DRAWBRIDGE.zip), Cobra/Rhino/Wolverine/Grizzly R5 (J-20261128-98_models_UNSC.zip), Wraith R5c
(J-20261128-98_models_Covenant_and_list.zip). far_16m.r16 copied in, and a stand-in height_2m.r16.
