# CRV17C C2: every folded-ON switch has a gauge or a red control (part 1)

**Result:** I swept all 356 V6x/V70 switches that are ON in data/ or folded ON in code, on main 8d973774 + the CRV17 stack. 292 have their own test with a red control. 64 do not, and they are listed in `switch_gap_list.tsv`.
- Part 1 adds gauges for the 5 that no file under tests/ mentioned at all, all of them V68 fixes.
- Each gauge passes as main stands. Each fails on its red control, which I ran.
- There are no game code changes. The patch only adds tests/v70swgap/.

## How the list was made (measured)
- Switches: every `flags.<name>: true` in data/**/*.json named `_v6N` or `_v70`, plus flags folded ON in code: 356.
- Counted as covered: a file under tests/ that names the switch or its env var AND has a red mechanism (control, override, =off). I left out 33 bulk sweep files that name more than 8 switches each (clip_sweep, test_old_model, the hills scripts and others), because a sweep there is not that switch's own gauge.
- The 64 gaps by status:
  - 5 had no test at all and get a gauge here.
  - 13 have no test of any kind outside the bat and env lists. They are "NO TEST" in the .tsv.
  - 40 are run only inside bulk sweeps.
  - 6 have only old ci rows (V60-V65: fallfix, kpost, lightdoor, navguard, requisition, rmfix).

## Part 1 gauges (all headless; `godot --headless --path . --script res://tests/v70swgap/<name>.gd [-- --control=...]`)
| switch | gauge | green (as is) | red control | red result |
|---|---|---|---|---|
| shipcoll_v68 | shipcoll.gd | 6/6 stand-in hangar bodies follow the hidden ship down; 0 old spots collide | `--control=off` (env off) | 5 of 6 door leaves still collide where the hangar stood (the 10 Dec invisible walls): FAIL |
| jetstall_onegee_v68 | onegee.gd | stalled jet, nose 72 deg down: 9.80 m/s2 = 1.00 g; 40 m in 2.87 s (free fall 2.86) | `--control=off` (L.force off) | 18.66 m/s2 = 1.90 g; 40 m in 2.07 s: FAIL |
| hovertrim_v68 | hovertrim.gd | healthy Banshee-socket craft torque 3.600 -> 0; engine-out moment kept exactly; balanced craft unchanged | `--control=notrim` (REACH_HOVERTRIM_CONTROL) | torque stays 3.600: FAIL |
| labelfix_v68 | labelfix.gd | 5 crowded tactical-map cases: 0 overlaps; uncrowded labels at the old offsets | `--control=off` (env off = old fixed offsets) | 32 overlaps: FAIL |
| tankfollow_v68 | tankfollow.gd | P1 order popped at 8.1 m; P2 Scorpion pivots; orbit at 9 m skipped at 10.1 s | `--control=off` (env off) | none of the three: FAIL |

Exact output lines: gauge_on_lines.txt and red_off_lines.txt.

Notes:
- hovertrim_v68 and jetstall_onegee_v68 are folded in code (Step 6d), so their env var does nothing. The reds use the module's own control (notrim) and the loader's test-only `force()`.
- The shipcoll stand-in door leaves are AnimatableBody3D with physics process off. That is how they fail to follow their parent, which is the case the 10 Dec probes measured. The real hangar is not loaded.

## Part 2 (next, same folder)
Gauges for the 13 "NO TEST" switches (bfcamlag, cobraground, crashfx, crashsurv, crashwarm, desfps, dessplit2, desstorm_calm, insideboard, lsstrip, playerbody, tilefast, wrecknav), where they can be tested headless. Any that needs a window or GPU will be named, not faked.

## Files
- C2_swgap_gauges_part1.patch: adds tests/v70swgap/{shipcoll,onegee,hovertrim,labelfix,tankfollow}.gd. APPLY CHECK OK on base.
- switch_gap_list.tsv
- gauge_on_lines.txt, red_off_lines.txt, SHA256.txt
