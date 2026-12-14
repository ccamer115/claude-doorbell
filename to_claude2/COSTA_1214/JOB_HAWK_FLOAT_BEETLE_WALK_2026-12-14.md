# Two design jobs from Costa (14 Dec 12:29Z, on his phone) + his picks. Priority: right after the RED front items now running; before QUEUE_NEXT.

## Costa's words
"For the Hawkmouth, instead of wheels on the bottom, give it little, like, you know how the ghost hovers in Halo? It's a very weak hover ... not the hover mode I'm talking about. I'm talking about making it so that if it's not being forced really hard into the ground, it just automatically hovers a little bit, and it slowly pulses up and down to kind of show that it's hovering, and there's like little blue hovering lights or something."
"For the Titan Beetle, you say it runs into rocks. ... the whole point of a walker is that it walks over rocks. It should be able to articulate and walk over anything."

## JOB 1 hawkfloat_v70: Hawkmouth idle float (drop the wheels)
- Remove the wheels on the Hawkmouth (model + any wheel physics/suspension/gear-down logic; keep it safe: nothing immune to damage, no flight assists).
- Weak ground-effect float: if not pressed hard into the ground, it settles to a small ride height just off the ground (Halo Ghost feel), slow gentle up/down pulse (tunable period/amplitude), small BLUE hover lights underneath that brighten with the pulse. Hard landings / being forced into the ground still collide, scrape and crash by the existing rules.
- Separate from hover mode and from stall/flight rules; does not change flight handling.
- Diagnose first: how wheels are wired today (gear, landing, rolltakeoff_v69?) and what breaks if removed. Gauges: ride height settles, pulse period/amplitude, hard-ground-press still collides, takeoff and landing still work, light on/off; red control. Films before/after (idle, slow taxi, landing).

## JOB 2 beetlewalk_v70: Titan Beetle walks over rocks
- Diagnose first: why it "runs into rocks" (collision shapes? nav routing around? body physics blocking? foot placement?) with numbers: which obstacle classes (ring rocks, boulders, clumps, walls) block it.
- Build: articulated legs step ONTO and OVER obstacles (foot placement raycasts, leg lift/step arc, body height follows the highest supporting feet, slope/step limits tunable), instead of being blocked or routed around. Nothing is immune to damage; no invisible walls.
- Must not break the R1v3 ring Beetle rows (12/16 from 4 sides, 0 new-piece crossings): report them with the switch ON, and note that walkable rocks change what "crossing" means (propose the updated condition).
- Gauges: step-over heights by class, no clipping through rock meshes, nav row, frame cost; red control. Before/after films with the Beetle crossing a rock clump.

## Costa's picks to apply
- moth_blue: Moth flame = BLUE (the ON blue Covenant card).
- j30_on: BOTH J-30 fixes ON (hawkfix + mothfx).
- hawk_scope: ALL (the full Hawkmouth scope list).
- bisoncam: KEEP the current bison cam (J-28 result stands).
- fans note (CORRECTED 12:30Z): about the DRAWBRIDGE fans (Astra's DRB-01 round, sent back to Astra). NOT yours, NOT the Trebuchet. Ignore for this job.
- Already answered: ftk01s2 accept, tfl02s1 accept, astra_tech ok, drbfans_r1 back_notes, hitbox close.

## Delivery
Both behind switches (REACH_HAWKFLOAT_V70, REACH_BEETLEWALK_V70) with =off red control + PLAY_SAFE lines. Coordinator asked for default OFF; say in the hand-back which gauges are green and recommend flipping ON in data (project rule 8). Diffs scoped to their own files only (headers checked). Hand-back line + STATUS.md line each, real live COUNT.

## ADDENDUM 12:32Z (from the decisions-page thread; refines the above, supersedes where it differs)
1. Craft name is HAWKMOTH. hawkfloat: default ON in data IF gauges are green (project rule 8), with before/after timing (laptop counts), PLAY_SAFE off line. Costa's 13 Dec ruling stands: only specific VTOL craft get the craft "hover mode"; this float is separate.
2. hawkfix scope (hawk_scope = all): keep hawkfix_v70 for ALL fixed-wing craft, not Hawkmoth only. J-30: hawkfix_v70 and mothfx_v70 both ON in the next build. Moth flame BLUE kept as built.
3. bisoncam: keep as built (driver gets the sight, same as the Bull).
4. Titan Beetle vs the 33 boulders: neither re-aim nor clearing. Walker rig steps over/onto small boulders: feet adapt to terrain and rocks; the rig no longer refuses poses that meet small rocks (diagnose first: rig.gd pose refusal; see lane-fps notes). Keep the walker NO-FOOT-SLIDE rule. Behind a switch, proof films for Costa.
5. Sound picks are still open (Costa answers at his computer); do not act on sounds.

## ADDENDUM 2, 12:33Z (coordinator): Beetle passability no longer drives rock placement
Because the Beetle now walks over rocks (Costa's ruling), Beetle passability must NOT drive rock placement any more, and wide heavy gates are no longer required. With beetlewalk ON, re-check the R1v3 Beetle rows (12/16 from 4 sides, 0 new-piece crossings, gate widths 80.7/79.9 m, bodies) and report which of them become moot, which stay (e.g. hop/vehicle rows for tanks, AA1), and a proposed updated condition set for REFILL 30 / the ring. Do not remove any existing rule yet; propose only.
