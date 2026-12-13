# CRV17C Q1: proposals with numbers for the 2 km ring (for the PC terrain-plan thread to adopt)

Claude2 cloud, 13 Dec 2026 ~19:10Z. **This is not a competing plan.** The PC-side terrain-plan thread owns the 2 km ring plan. Each item below is a proposal it can take, change or drop. Each one has a number target, a cloud gauge and a kill date. Nothing here touches the cut stack, the Rim v4 height map or any switch.

Inputs: P2 ring audit (/mnt/project-files/CRV17C/P2/, metrics part1/part2, Rim v4 heights, ridgefix props.json with 33,478 props). Style rules: MAPSTUDY-2/3 (/mnt/project-files/terrain-feel/). As in MAPSTUDY-3, the height map and the landmarks stay as they are, so all route shaping comes from **props** (cliff pieces, outcrops, rocks). Nav props already block tanks.

## Gauge (one command, cloud, no game run)
1. Make a candidate props.json, then re-run P2's `scripts/ring.py` and `scripts/ring2.py` on it (edit the tree/height paths at the top). That writes part1 and part2 jsons.
2. Run `python -I q1_check.py <part1.json> <part2.json>`. It prints one PASS/FAIL line per target and a `Q1 RESULT` line per fix. It exits 0 only when everything passes.
3. **Red control (seen failing):** today's P2 data gives `Q1 RESULT ALL FAIL` (F1 1/6, F2 0/2, F3 0/4, F4 0/3, F5 0/2, F6 2/3). See red_today.txt.

The gauge measures layout only. Every adopted item still owes a PC perf/draw row (draw ceiling 2,000 for the whole scene, same perf_game walk as the reference pck).

## Kill dates
These are set against the V70 lock (Thu 17 Dec), the LAN test (19-20 Dec) and the freeze (24 Dec). If an item has not passed its gauge by its date, drop it for the demo rather than half-land it.

| Fix | Kill date | Needs |
|---|---|---|
| F2 clear strips | Mon 14 Dec 23:00Z | data only (+ optional splat bake on the PC) |
| F1 route belts | Tue 15 Dec 20:00Z | data only (existing cliff pieces/outcrops) |
| F3 rock variety (data part) | Tue 15 Dec 20:00Z | data only |
| F4 cover clumps | Tue 15 Dec 20:00Z | data only |
| F5 landmark tors | Wed 16 Dec 20:00Z | data (reuse); a new giant needs **Astra art** |
| F6 long sightlines | Wed 16 Dec 20:00Z | mostly falls out of F1/F5 |
| F3 new meshes (15-20) | after the demo, unless Astra delivers by Fri 18 Dec | **Astra art** |

## Proposals, in P2's miss order

### F1 Route shaping (today: the ring is 99 % open to tanks)
- **Today:** 1,000 m arc 99.4 % tank-passable; 1,400 m arc 98.6 %; 15 distinct tank paths from 16 bearings; only 1 quadrant has a long but safe path; narrowest path p10 16 m.
- **Proposal:**
  - Inner belt at r 800-1,100 m, built from existing cliff pieces (ramp 35 m, brow 25 m, flute 30 m) and outcrops (saddle 15 m, stair 20 m), plus nav-blocking props. It covers about 50-60 % of each quadrant's arc.
  - **2 vehicle gates per quadrant, 40-110 m wide**, plus 3-8 m foot slots between pieces.
  - Outer staggered belt at r 1,400-1,600 m covering about 40 %, with its gaps offset from the inner gates so that straight runs fail.
  - One outcrop massif per quadrant at r 500-700 m, 150-250 m long and 7-12 m tall, with one climbable face (cliff ramp).
  - Use the S butte and the SE plateau as finished belt sections instead of adding props there.
- **Targets (gauge):**
  - 1,000 m arc passable ≤ 0.60
  - 1,400 m arc ≤ 0.70
  - 6-12 gates ≥ 28 m on the 1,000 m arc
  - ≤ 8 distinct tank paths
  - ≥ 3 quadrants with a path 1.3x straight or longer
  - narrowest path p10 ≥ 28 m (so no gate is narrower than a tank lane)
- **Art:** none. **Cost guess (not measured):** about 120-200 large pieces. The PC must check draws, because cliff pieces are the heavy meshes.

### F2 Clear strip = path (today: rocks cluster ON the routes)
- **Today:** rocks within 10 m of a foot route are 2.77x their land share; within 25 m of a tank path 1.08x.
- **Proposal:**
  - Clear a 10-20 m strip along each planned foot route and each F1 gate line. Push the removed rocks to the strip edges (2-6 m off), so the edges give cover and the strip reads as a path.
  - Optional: a packed-sand splat on the strip (a PC bake; skip it if the bake slot is busy).
- **Targets:** foot-route affinity ratio ≤ 0.5; tank-path affinity ≤ 0.4.
- **Art:** none (the splat is a texture bake, not new art). This is the cheapest item, so it has the earliest date.

### F3 Rock variety (today: 9 sizes, one mesh is 47 %)
- **Today:** top mesh 46.8 %; 9 distinct sizes; 0 rocks in the 1.6-2.2 m stand class; one mesh's share varies by only 6 % across sectors.
- **Proposal (data part):**
  - Use all 9 existing meshes, none over 25 %.
  - Per-instance scale 0.6-1.6 and tilt ±12° (the M7 rule), so sizes stop repeating.
  - Add a 1.6-2.2 m "stand" class by scaling the sail/cleat/table meshes.
  - Make rock size grow with distance from the lanes.
  - Give each sector its own mix (for example the W is cleat-heavy, the E is table-heavy), so a player can tell where they are.
- **Targets:** top mesh ≤ 0.25; ≥ 200 distinct sizes; ≥ 400 rocks in 1.6-2.2 m; sector spread ≥ 0.15.
- **Art:** the data part needs none. A real 15-20 mesh set needs **Astra art** (post-demo unless it arrives by Fri 18). Note that scaling a mesh changes its collision too, so the PC needs a no-snag row on scaled sails.

### F4 Bare stretches (today: 24 % of cover hops are longer than a 6 s sprint)
- **Today:** 23.7 % of hops are over 54 m; worst hop 556 m; p90 124 m.
- **Proposal:** add crouch/stand clumps of 2-6 rocks every 25-45 m along the bare runs (Artifact Beta, Listening Post and Ashwell lines in P2), about 200-360 rocks. Set them off the F2 strip edges, not on the strip.
- **Targets:** hops over 54 m ≤ 0.10; max hop ≤ 120 m; p90 ≤ 60 m.
- **Art:** none. These are small rocks; they should be MultiMesh-friendly, but the PC must confirm the draw count.

### F5 Landmark spacing (today: W and N have nothing to steer by)
- **Today:** median spacing to the nearest landmark 408 m; p10 of spots see only 1 landmark within 1.5 km.
- **Proposal:**
  - Add 6-8 tors (20-30 m tall stacks of cliff pieces) in the W and N, at about 250-350 m spacing.
  - Optionally reuse a footprint hulk in the NW. **Flag:** it would look like a duplicate of the existing one.
  - A unique W giant (like the SE spire) needs **Astra art**.
- **Targets:** median nearest-neighbour spacing ≤ 300 m; p10 visible ≥ 3.
- **Art:** the tors need none; the giant needs Astra. The landmark list itself is not changed (MAPSTUDY rule); the tors are props.

### F6 Sightlines past 400 m (today: 24 % of rays run long)
- **Today:** 23.6 % of rays go past 400 m. The median (202 m) and open share (72.7 %) already pass and must stay in band.
- **Proposal:** mostly a side effect of F1 belts and F5 tors. If that is not enough, add 2-4 breaker clumps (outcrop keel 10 m) on the longest remaining E-W sand corridors.
- **Targets:** rays past 400 m ≤ 0.12; median 120-250 m; open share 0.60-0.75. The open-share upper bound guards against over-filling.
- **Art:** none.

## Order if the PC thread takes only some
F2 (cheapest; it fixes the affinity numbers at once), then F1 (the biggest feel change), then F4, F5, F3-data and F6. Re-run the gauge after each step, because F1/F5 move the F6 numbers and F2 moves F4.

## Files
- q1_check.py: the gauge
- red_today.txt: red on today's P2 data, ALL FAIL
- q1_ring_proposal.png: schematic top-down, north up. Belt angles are illustrative; the PC thread places the real arcs.
- SHA256.txt

Measured: every "today" number (P2 scripts on today's data). Guessed: piece counts and draw cost (not run; PC rows owed).
