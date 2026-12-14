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

## PLAY_SAFE lines (new in R9)
set "REACH_TANKFP_V70=off"
set "REACH_WIDEFRONT_V70=off"
set "REACH_TACFLYER_V70=off"

## Cloud rig used (not part of any diff)
Real models unpacked into the tree but not in any diff: D77 Pelican (ADD3_IN_DRAWBRIDGE.zip), Cobra/Rhino/Wolverine/Grizzly R5 (J-20261128-98_models_UNSC.zip), Wraith R5c
(J-20261128-98_models_Covenant_and_list.zip). far_16m.r16 copied in, and a stand-in height_2m.r16.
