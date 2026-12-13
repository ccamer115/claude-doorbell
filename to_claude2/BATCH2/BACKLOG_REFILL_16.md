# REFILL 16 (13 Dec ~19:18Z): COSTA RULING, carve the whole 2 km ring at once

Costa (19:16Z): "I just want it in a radius, maybe 2 kilometers around the base, because that's where most of the stuff is going to happen. Let's not worry about quadrants."
Terrain thread changes to your jobs:
1. R1 routes (V1): ALL FIVE pockets in one pass, one picture of the whole ring (no D, E, B, C ordering).
2. F1 RELEASED: the five pockets from MAPSTUDY3_SUMMARY: south butte central mass with 1-2 foot cuts; NE neck with gate stacks; canyon pocket at the plateau foot; broken low shelf line across the north; W/SW wreck field from existing hulks. ONE switch (e.g. ringshape_v70), default OFF, off in PLAY_SAFE.
3. NO copy-pasted walls: every piece its own size, tilt and turn (M7 rule + collision match check), forming broken masses with gaps.
4. Gates before ON: q1_check green incl. two-level ground at 20-30%, tank-passable <=0.60 at 1,000 m, path count and long-sightline rows. Every wave type must still reach Anvil; no gate under 28 m. Then nav rebake, then quiet-PC frame-time row with control arm.
5. Order: routes, then masses and necks, then F2 edge cover and F4 on the real routes, then tors. Kill date Wed 16 Dec 20:00Z; anything not green then stays OFF for Thu 17.
Shallow washes by height stamp allowed in pockets B, C and E under the same switch.

## TERRAIN REVIEW OF POCKET E (19:19Z): apply to E and to EVERY later pocket
1. Smooth lines: no grid staircases. Min turn radius ~25 m vehicle lanes, ~8 m foot paths.
2. A pair must be two real routes. E3 short and E3 safer share the last 900 m: split them around a designed mass ~900-1,300 m west; reach Anvil's pad edge at least 300 m apart.
3. Drop the "safer" twin on the short Anvil-to-site links (E1, E2). Keep one vehicle lane + one foot path each.
4. Foot paths get their own cut, 20-60 m off the lane, through cover or wreck, and shorter than the vehicle way.
5. Add a second edge approach from the south-west edge, between Dry Wells and the west one.
6. Pinches Wells Gate, Wreck Neck, Hamlet Gap accepted. Each edge approach gets its pinch 600-1,100 m from Anvil, 40-60 m wide, formed by wreck or rock, never under 28 m.
7. Callouts: T4 accepted. Every "callout needed" mark gets a tor, hull piece or pedestal rock, so no route runs over 300 m without one; list them in the json with a type.
Route drafts and reviews now go DIRECTLY between you and the terrain thread (cmsg_014AYyRX2dNk7eYRoc3cWrFF65JmcBHqy1aF2BP9aEwSjn); I still relay via the doorbell.

## X1 T1 stack rehearsal (sightcast thread, free)
Apply F2 v2 + F3 + F4 + F5 (+ rockbake, ringshape when it lands) together on v3 in the Q1 order: apply fuzz/conflicts, parse, q1_check full (all rows, incl. RW), combined draws/instances/collision-body counts vs S3 baseline, and which pairs interact (F2 moves rocks that F3 resizes; F4 clumps vs F5 tors; F5 tors vs NE neck pocket). One combined T1_ALL.diff + ordering note. CRV17C/X1/.
## X2 independent review of the cut-landing diffs
Fresh-eyes code review (not the authors) of M8 drivewall2, S2 wreckdig+B7 and diff-03 as they sit together on v3+main+N1b: logic errors, null paths, anything that can crash a host or desync a joiner, anything not behind its switch. Findings by severity with line numbers. CRV17C/X2/.

## Y1 (R2 thread) Ring-shape gates tool: wave reachability + gate widths
The ringshape switch needs two gates the terrain thread demanded: "every wave type must still reach Anvil" and "no gate under 28 m". Build a cloud gauge (q1_check-style, ring_gates.py) that takes today's props + any ring diff, and for each wave type (ground tanks, light vehicles, foot, hover, the survival wave table) checks a path from the ring edge to Anvil's pad edge using the real nav/collision footprints (28 m vehicle rule), reports min gate width per route and any unreachable wave type. Seen failing once on a planted wall. Hooks into final_pass-style one command. CRV17C/Y1/.

## RULING ON X1 (terrain-feel plan owner, 19:38Z)
T1 and T3 become pocket B's gate posts; T5 moves out.
1. When the pocket B route is drawn, T1 and T3 go on opposite sides of the vehicle lane at the neck pinch, gap 40-60 m (never under 28 m), staggered 60-120 m along the route so the lane bends between them and you cannot see straight through. They REPLACE the pocket's own gate-post stacks; do not build both.
2. T5 moves NOW, data only in tors.json: bearing 15-25 deg, 1.2-1.5 km out, between pockets A and B, >=50 m off any lane or spoke, clear of the Salt Pan pad and its outer band. It becomes the callout landmark for the long safe route and breaks the three-in-a-line look (built landmarks are all SE today).
3. Until the B route exists T1 and T3 stay; nudge T3 20-40 m off the T1-T5 line only if free.
4. F4 stays OFF.
5. F3's +1.98M triangles is perf-risky under rule 8: correct its write-up; F3 does NOT go ON, even Monday, before a PC frame-time row. Report the cost row PER SWITCH (draws, instances, triangles, collision bodies), not only the all-ON total.
6. Re-run q1_check and the F5 gauge after the T5 move and note the new landmark spacing.

## Z1 (HEAVY, do first) posts_r7.gd:24 SCRIPT ERRORs in the PC stack smoke
The PC stack smoke on v3+main+N1b shows 12 SCRIPT ERRORs at posts_r7.gd:24, a file v3 doesn't touch. Diagnose on v3+main+N1b: line, cause, trigger, effect for the player, and whether it is in BASE (8d973774 and main be98dcaf) too. If small: switch diff / one-line fix with gauge. CRV17C/Z1/.
## Z2 be98dcaf is on sync (for L0 storm rows 4/4b)
to_claude2/MAIN_be98dcaf/895bbfae_to_be98dcaf.diff + G16c_manifest.json. The Check B stage = be98dcaf + the manifest settings. L7 rows 4/4b can now run on L0.

## Z3 (HEAVY) PC ri_flyin "crash" row FAILS on main, with or without flyhitch
On the PC the ri_flyin "crash" row FAILS on main 50040a12 (= be98dcaf + flyhitch), with or without the flyhitch fix: the craft freezes at 300 m with speed 0 for 90 s. Your cloud passed it under the sunday_lan env. Find why the PC run differs (env vars, bat lines, data/manifest settings, survival-park trap REACH_SURVIVAL_V67 etc.) and say which is right. Flyhitch landed with NO switch: if its diff is available, propose a flyhitch switch (ON, env off red, PLAY_SAFE line). Needs the flyhitch diff / main 50040a12 delta: broker is fetching it to sync to_claude2/MAIN_be98dcaf/; start from G16c_manifest.json and the PC row log if provided. CRV17C/Z3/.

## AA1 (HEAVY, sightcast/X1 thread) Cloud nav rebake + stamp + walk check for moved props
Every ring switch (F2 moved rocks, F4 clumps, F5 tors, ringshape 1,650 pieces) owes the PC a nav rebake and stamp of the AI walk grids before ON, plus a "snag" walk row. Reproduce that bake in the cloud: take the real bake tool/path (find it in the tree: nav_index, AI walk grid stamp), run it on v3 + T1_ALL (+ ringshape draft) props, then run headless walkers (foot, tank, light vehicle, each wave type) from the ring edge to Anvil's pad edge on the rebaked grid and report: unreachable spawns, stuck count, path length vs straight, grid diff vs base. Make it one command (nav_check.sh) so each ring draft gets it in minutes, and hand the PC a rebake checklist with exact expected numbers. Do not build a second pathfinder if the real one runs headless. CRV17C/AA1/.

## RINGSHAPE draft 1 REVIEW (terrain-feel plan owner, 19:47Z): NOT APPROVED. Pockets, not rings. Draft 2 brief
Seen: two concentric perfect circles at 1 and 1.4 km with ruler-straight radial spurs = the uniform belt plan ruled out, breaks "no perfect circles", reads from the air as a target; tank paths are still near-straight spokes into Anvil.
1. Delete both rings. No piece follows a constant radius for more than ~150 m; no wall line runs straight more than ~80 m.
2. Five different pockets, each a mass placed from the R1 route pairs: the mass sits BETWEEN the short and long route so they split round it, pinch at 600-1,100 m. A = Salt Pan stays open, only a low broken shelf with gaps, no wall. B = neck between T1 and T3 as gate posts, bending lane. C = extend the real SE canyon mouth outward with 2-3 converging ridges, not two parallel lines. D = grow the existing south butte outward with irregular fins and foot cuts; drop the four parallel purple lines. E = wreck field and raised posts, loosest of the five.
3. Between pockets leave real open ground, 200-400 m, so the five read as places. Open ground ~70%.
4. Follow the ground: masses on existing rises and the wind grain (dune lines NW-SE), lanes take the low ground.
5. Shapes from the Geonosis pictures: undercut rock maze you go around, natural ravines 3-4 m, bending pass (see study4/MAPSTUDY4_geonosis.md; copy on sync to_claude2/MAPSTUDY4/ when I push it).
6. The black NW sight wall is one straight 600 m line: break into 3-4 staggered fins.
7. Show the tank paths again on draft 2; pass = every path bends at least once round a mass and no two adjacent paths reach Anvil within 300 m of each other. Same gates, switch OFF.

## HOVER RULING (Costa 19:48Z) + new heavy item BB1; SCRAP boosthover_v70
Costa: "For hover mode, I don't think there should be a boost. And not every flying vehicle should be able to hover. There's very specific crafts that can hover. The ones that can't hover usually have higher speeds and have their own roles. That's why I don't want a drawbridge to go as fast as a saber."
1. SCRAP boosthover_v70 (do not offer it).
2. No boost at all in hover mode. Today Space+Shift boosts in light hover: remove that.
3. AUDIT every flying craft: which can enter hover today (e.g. Bombard and the jets on the light-hover scheme)? Propose which SHOULD hover, by role. Only VTOL-type craft (Drawbridge, Trebuchet, Crossbow, Moth...) are candidates; fast fixed-wing (Sabre, Bombard, fighters) get no hover.
4. Send the AUDIT TABLE FIRST (craft, class, can hover now y/n and via which scheme, hover speed cap, boost in hover now y/n, proposed hover y/n, role reason). Costa picks the final list; the diff (switch OFF by default, env red, PLAY_SAFE line, gauge) waits for his pick. Monday. CRV17C/BB1/.

## CC1 (HEAVY) Fresh-eyes review of the Monday net/guard stack (non-author thread)
Review, as a skeptic, V2_a inputbudget, V2_b respawnproof, V2_c reqpoints, V2_d parkside, V2_e chatrole, K6 savefallback, M1/M2/M4 on the MONDAY_STACK.diff (sha 6e545027): null paths, anything that can crash a host or desync a joiner, false refusals of legit players (lag spikes, joiner rejoin, vehicle seat swaps, the survival drop-in), anything not behind its switch, the X16 LOAD path touched by K6. Plant at least 3 legit-player scenarios per switch that must NOT be refused and prove it. Findings by severity with line numbers. CRV17C/CC1/. Pick a thread that authored none of them.
## CC2 (HEAVY) Cut-day bisect kit
For the 5 pm cut (v3+main+N1b+diff-03+seatbool+...): if Costa or the PC runner sees a new bug at 6 pm, they need to find the guilty switch in minutes. Build bisect.sh/bisect.md: given the cut's ~60 switches grouped by system (flight, ground, net, survival, load, terrain), a halving order using the existing PLAY_SAFE lines (REACH_<NAME>_V70=off), a single-line command per round, the number of rounds worst-case, and a 10-second repro checklist per group; plus a "which switch can this symptom be" lookup (symptom -> candidate switches) built from the gauges/READMEs. Test it in the cloud by planting a fault in 1 of N switches and finding it in <=6 rounds. CRV17C/CC2/.

## R1 ROUTES v2 REVIEW (terrain-feel plan owner, 19:53Z): APPROVED WITH CHANGES; good enough to drive ringshape draft 2 NOW
Answers: (1) YES: the 1.15x rule is for EDGE approaches only; site links under ~500 m are exempt, but each needs one bend or a cover object (no bare straight run). (2) Two routes through the south-butte gap, not three: D1 and D2 share it as a named place "Butte Gate", built 60 m wide, foot cut hugging the butte foot. C2 moves east: pass east of mass C2 and reach Anvil from the SE, >=300 m from the D arrivals. (3) LEAVE T5 where it is (a big landmark 50-100 m off a lane is the study rule); keep it >=80 m from the lane edge; do not bend B's safe lane for it. (4) Agreed: build each pinch as staggered posts on a bend, not a symmetric gate, each with a different look.
CHANGES for R1 v3 (alongside draft 2): (a) West and NW are spaghetti: A1, E2, E3 and their twins knot between x -1,100..-600, z -900..-200. Wherever two lanes run within 100 m of each other for >200 m, merge them. Target ~24 routes, not 36, so open ground stays ~70%. (b) Pocket A stays the open vehicle sector: thin callout rocks north of the Salt Pan; callouts there low (shelf pieces, a hull), spacing up to 300 m. (c) B1's risky lane skims the Salt Pan pad's east edge: keep it outside the pad's outer band. (d) East side between B1 and B2 is the best part, keep it. Record pinch names on the picture: Wells Gate, Wreck Neck, Hamlet Gap, Butte Gate; propose names for the B and C pinches.

## COSTA'S HOVER PICKS (19:58Z) -> hovernoboost_v70 build (Monday, switch, red, PLAY_SAFE line, gauge)
Costa: "I want to keep the rear engine part if they actually have it, but maybe not with the drawbridge because the engines will be pointed downward. But for the trebuchet, yes... with the drawbridge, when you're in forward flight, you're at a much steeper angle, right? Whereas in the trebuchet, you want to be able to maintain a shallower angle, but still travel forward."
Coordinator reading:
- Moth: no hover boost (as pre-built).
- Drawbridge: NO rear-engine Shift in hover (engines point down; it moves forward by tilting steeply).
- Trebuchet: KEEP rear engines on Shift in hover and make them give REAL forward push so it travels forward at a SHALLOW nose angle instead of tilting steeply. Not a speed boost past its hover cap: thrust to hold speed at a shallow angle. REPORT the tilt needed at ~30 m/s with and without it.
- Hover list: keep all 7 (Ballista stays).
Monday, behind the switch, with gauge and red.

## DD1 (HEAVY, free Kashyyyk thread) Video-study takeaways -> concrete ring pieces from EXISTING assets
Both video layouts are done. Turn the takeaways into buildable pieces for the ring (pockets E wreck field/stilt huts, D butte, C canyon, B neck): walk-under hull at ~2 m clear and 10-15 m long (Kashyyyk wreck 2:02-2:06), huts on arched bases you walk through, terrace wall 2.5-3 m with 3 m stair gaps, climbable tilted crash plates (Geonosis wreck yard 3:28-3:48), 3-4 m ravine as trench, undercut rock maze. For each: which EXISTING asset/hull/rock can be placed/rotated/scaled to make it (list real asset ids), exact size/tilt/placement rules, collision check (28 m vehicle rule, crouch/walk-under clearance for infantry, no invisible walls), cost in draws/bodies. Output a pieces catalogue pieces.json + one picture, feeding ringshape draft 3 / R1 v3. Note which need new art (Astra) vs data only. CRV17C/DD1/.

## RULINGS ON AA1 nav_check (terrain-feel owner, 20:16Z)
1. Widen some gates, do not accept 1 of 16. Pocket A (north, the open vehicle sector) stays Beetle-passable on all its bearings, >=3, no gap under 80 m there. Add one "heavy gate" of 75-80 m in pocket B and one in pocket E, each on the pocket's long SAFE lane (not its risky lane), so the tight 40-60 m pinches stay. C and D stay closed to Beetle-size movers. Target: Beetle reaches Anvil on >=5 of 16 bearings from >=3 different sides. Add that as a row in the gauge.
2. F3 may never close a route. Any rock within 40 m of an R1 lane centreline, or inside a heavy gate, keeps scale 1.0 or smaller; F3 only grows rocks away from lanes. Re-run the Beetle north route after that; it must be open.
3. IMPORTANT CHECK: survival Beetles walk straight in and ignore the walk grid, so with ringshape ON they may walk straight THROUGH a new rock mass. Test each survival Beetle arrival line against the draft 2c masses. If any line crosses a mass, re-aim the arrival down a heavy gate or pocket A. A Beetle clipping through rock is a BLOCKER for ringshape ON.
4. Stamped walk-grid folders: agreed (as AA1 proposes). New gate for F2, F3, F5 and ringshape: NOT ON unless its matching stamped grid exists and loads with the switch; with the switch OFF the old grid loads. Put that in the rule checks (rule_checks.py style) so a mismatch is a RED.

## EE1 (HEAVY, free CC1/CC2 thread) Close P5's "partly open" hostile-joiner items as Monday switched diffs
P5 listed as partly open after Monday: small hits 578/s (N3 recommended a 200/s budget), blast/missile ~1,000/s, vehicle speed 1.37x top, chat flood (2,050 lines relayed), input flood 500 ms hitch, rename to "Host 2", soldier T_HIT code-read only. Plus CC1's LOWs (heavy gun checked per vehicle not per seat; Gauss Warthog row no damage value so a forged hit can reach 540; M2 refuses claims after a 3.6 s freeze). Build each as its own small switch (ON in data for Monday, env red, PLAY_SAFE line, gauge seen failing once), apply on MONDAY_STACK; each must pass the CC1-style legit-player rows (lag spike, rejoin, seat swap, drop-in) so a real player is never refused. Report remaining exposure per item as a number. CRV17C/EE1/.
