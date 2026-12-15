# P1: CRV-05 re-score of v7d (40c89b29 + REVIEW_STACK_v7d 76c7ad88), cloud, 15 Dec ~08:35Z

**87 / 190 = 45.8 / 100.** 40c89b29 scored 86 with the same panel; v7b scored 93 with a different panel.
Method: a DELTA re-score. Each of the 19 findings the 40c89b29 panel made (RESCORE_40c89b29.md and its area files) was re-checked against v7d with path:line at HEAD, and a score moved only for a material change. This measures what v7d did and keeps panel variance out.
The per-area tables are v7d_A_areas_1-10.md and v7d_C_areas_9-19.md in this folder.

## What moved: one point
- **12 Save safety, 6 to 7 (savehard):**
  - leftover .tmp is now recovered;
  - settings values are typed and clamped;
  - navbake and ship_pilot write tmp + rename;
  - write errors are logged.

  Still open: no fsync, a corrupt file with no .tmp is overwritten, and navbake.gd:121 throws on a mistyped field.

## Why nothing else moved
1. **The panel's named defects are mostly not in v7d.** O1 (N8 bodyguard, N9 dropcmp, N11 datalits), J5 (swreg expiry gate) and J7 (demo export preset, demopack) are NOT in v7d. The panel still finds:
   - the unguarded r.body at world.gd:1613/1641/1691 (that is N8);
   - 758 expired switches passing GREEN (J5);
   - the export filter and the V58 description (J7).
2. **v7d adds and folds nothing.** Switches went from 1,059 to 1,086 and copied readers from 135 to 159, against areas 1, 2 and 16. No fold batch landed; B01-B06 wait for Costa.
3. **The real gains are below +1 on this bar.** They include:
   - aihot, fxbuf and netinterest (27-32% fewer snapshot bytes);
   - playerid, pumpbudget and claimtime;
   - blastlos (line of sight on vehicle, blast and air hits);
   - loglevel, crash try-lock and rings;
   - the J4 strict tier, respath and verstamp.

   They are all cloud-measured only, with no PC or 200-soldier row.

## New problems v7d brings in (for v7e)
1. **beaconbind / lanbind:** beacons from 169.254.x.x and IPv6 LAN are now dropped (beacon.gd:116), so on a PC-to-PC cable with no DHCP the joiner can't even see the host. This widens the old lanbind refusal. HIGH for a LAN demo night.
2. **Two host-bye paths overlap:** hostbye (boot.gd:99) and autorejoin's bye (session.gd:180). A quit can stall about 0.7 s.
3. **The tier still counts a crashing red as "biting"** (ci/v70_tier.py:174), and rows that can't run here are skipped while the tier still reports GREEN (:183-187). 9 new python gates are not wired into ci/verify.sh.
4. **Hot-path regressions in new switches:**
   - simdrift, ghoststep, ghostshake, growcap2 and survcapdata read the env on every call (simdrift every physics tick);
   - growcap.gd:88-89/102 does a raw load() per prune;
   - aihot allocates a key Array per call;
   - netinterest keeps its state in node meta.
5. **pumpbudget's 4 ms wall-clock budget** (session.gd:244) makes it timing-dependent when joiner inputs are handled. Acceptable because the host is authoritative.
6. **The export description still says "V58"**, even though verstamp set the version to 70.

## Cheapest points from here (in order)
1. Land O1 (QUEUE_NEXT/O1, needs a rebase onto v7d) for area 9 +1. Land J5's expiry gate and J7's demo preset for areas 16 and 17 +1 each.
2. Wire the 9 new gates into verify.sh and make a crash red a FAIL, for area 15 +1.
3. Vehicle-hit seat/weapon check (vehnet.gd:1549-1575), heavy-gun splash line of sight, and host-side T_CHAT role check, for area 18 +1.
4. Shader cache on, and the PC 200-soldier C20 row, for area 6 +1.
5. Fold batch B01 (K5, ready) and the first off-demo batches, for areas 1, 2 and 16. Needs Costa's OK.
6. Fix the beacon/lanbind link-local refusal before any cable LAN test.
