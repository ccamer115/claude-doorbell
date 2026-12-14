# Review-stack integration check: rsg2 (list /root/w/rs_grp_02, 20 test dirs)
Started 16:48Z, finished 17:09Z on 14 Dec 2026 (`date -u`). Cloud, Godot 4.7.2 headless.
Tree: my copy /root/w/rsg2 of /root/w/rs (fec5a422 + REVIEW_STACK diff, git HEAD 2128a144 "stack"), after rs.IMPORTED. One Godot at a time.
Logs (trimmed to result lines): integration/logs_rsg2/. The stack is one commit, so I bisected by reverse-applying the source diff of a candidate row in my copy.

**Counts (23 gauge rows over 20 dirs): OK 19 | BREAK-STACK 1 (fixed, integration_fix/rsg2_on_stack.diff) | NO-RED 3 | RED-DOESNT-BITE 0 | RIG-LIMIT 0.**
The gauges ran with the same command lines as their hand-backs. The red is the env switch =off unless the row says otherwise.

| test dir | gauge | switch/row | ON result | red result | own-base result | verdict | note |
|---|---|---|---|---|---|---|---|
| tests/v70r2k | run_radarseat.sh (ri_radarseat.gd) | R2K chain 9 radarseat (RS 20) + net_fix 01 RS2 row (RS 103) | RADARSEAT-GAUGE PASS (RS1, RS2 PASS, 0 script errors) | red 1 (`.seat` put back): FAIL, 1 SCRIPT ERROR on KPoss. Red 2 (filter ignores possession.seat): RS2 FAIL, kept [1, 2] | PASS / FAIL (1 script error) | OK | The reds are code edits, made in my copy and then reverted |
| tests/v70r2n | fold_probe.gd (REACH_MAPSPIRIT_V59=off) | R2N tier 1 (RS 118) | R2NFOLD r7, canon, mapa, sym all true: PASS | unfolded reader (mapa raw_on() back to flag()): mapa=false FAIL | PASS / FAIL (mapa=false) | OK | The red is a one-line re-unfold, because the whole tier-1 diff does not reverse-apply under tier 2 |
| tests/v70r2n | tier2_gauge.gd | R2N tier 2 all (RS 119) | R2NT2 PASS (48 pass, 0 fail) | --control=plant: DEAD-nav + RAWON FAIL; --control=plant2b: SWITCHREAD + LEGACY-ship_builder FAIL ("RED (expected)") | tier2b: 48/0 PASS; plant and plant2b 2 fails each | OK | 1680 game scripts scanned (1657 on its own base: the stack adds files) |
| tests/v70ridgeline | ridgeline.gd | ridgeline_v70 (RS 10, R9) | PASS 4/4 (crest 130 m, rank 8 m, depth 39 m, arc 133 deg) | FAIL 4 rows | same numbers | OK | |
| tests/v70scrapecrash | run_scrape.sh (probe_scrape.gd x3 rows) | scrapecrash_v70 (RS 114-117 merge, row 124) | 3/3 PASS: OK contact t=18, down t=21. FULL hull 800->79, down t=206. PULL hull 800->577, climbed 30.1 m | 3/3 FAIL: 360 / 360 / 101 roll ticks, hull unchanged | 3/3 PASS / 3/3 FAIL, same numbers | OK | height_2m.r16 already in the tree |
| tests/v70seatrole | g_seatrole.gd | seatrole_v70 (RS 4) + net_fix 02 (RS 104) | **FAIL bad=1 rows=15**: A1 "lone Warthog DRIVER claims the pod: paid as small" got heavy. With the fix: PASS bad=0 rows=15 | FAIL bad=10 (stack and fix alike) | PASS bad 0 / FAIL bad 10 | **BREAK-STACK** (culprit RS 109, row 117, d2f88d3f, J-97 gun-look binds FULL) | See "Break" below. Fixed in integration_fix/rsg2_on_stack.diff |
| tests/v70sootshare | g_sootlineage.gd | sootshare_v70 lineage (RS 99, row 103) | PASS: copies [66, 4, 4], look 0.0107 | FAIL: SL-SHARE [244, 244, 244] | [66, 4, 4] / [244 x3] | OK | |
| tests/v70sootshare | g_sootshare.gd (on fec5a422 already) | sootshare_v70 | PASS: MADE [244, 0, 244] = 488 | FAIL: MADE [244, 244, 244] = 732 | header: <= 488 / 732 | OK | |
| tests/v70stallpair | g_stallpair.gd (+ net_fix 04) | stallpair_v70 (RS 41) + RS 106 | PASS 8/8 (Treb 150/40, Ballista 180/40; inputs lift_g 2.00, vref 0.40 from data) | FAIL 6 rows (top 243, stalls 0/97.2, 50/50) | 9/9 PASS / 6 FAIL | OK | |
| tests/v70stallpair | run.sh flown rows (v69stallflight) | stallpair_v70 | Treb top 150, nostop 38 m/s, 487 m. Ballista top 179, nostop 37 m/s, 529 m. All PASS | off: Treb 243, 65 m/s, 981 m. Ballista 180, 47 m/s, 635 m | identical | OK | The flown rows are numbers, not a red: the red is the static gauge |
| tests/v70tacboard | ri_tacboard.gd | tacboard_v68 + tacpilot_v68 (RS 83) | PASS: ROLES 10 troop seats, FLOWN, KEEP | FAIL 3 (pilot first, refused, dropped) | same | OK | |
| tests/v70tacbox | ri_tacbox.gd | tacbox_v67 (RS 84) | PASS 5.0 -> 5.0 m | FAIL 5.0 -> 303.0 m | same | OK | |
| tests/v70tacflyer | tacflyer.gd | tacflyer_v70 (RS 10, R9) | PASS 6/6 | FAIL 5 rows (REAL passes either way) | same | OK | |
| tests/v70tackey | tackey.gd (--fixed-fps 60, real desert, M map) | tackey_v70 (RS 10, R9) | PASS 4/4 (panel draws 47) | FAIL 4 rows | PASS 4/4 (draws 110) / FAIL 4 | OK | The panel draw count is not a bar. It differs from its own base (load-dependent) |
| tests/v70tacmap | open_map.gd (helper) + shader_bench.gd | fogdark/heatmap/tackey (RS 10, R9) | open_map: used by tackey, PASS. shader_bench (xvfb + opengl3 llvmpipe, 1600x900, rings 16, n=60): fog +11.2 %, heat +9.2 %, both +3.4 % | none | rings 16: fog +9.6 %, heat +2.2 %, both +16 % (noise about 7 %) | NO-RED | A frame measurement, and the stack's frames run 2x slower on 3 shared runners. Only the PC GPU row means anything |
| tests/v70tickcost | run.gd + cc.gd (instrumented scratch copy /root/w/rsg2_tc, ON arm, 120 game s) | R2L tools (RS 33), test/tool only | Ran: 883 funcs instrumented. Top: hawkfloat support/active 600/s, perfload 350/s, hudcache 290/s, seatshadow 145/s | none | 664 funcs. Top: c2b 1420/s, mothfx 1094/s, chingun 423/s, hawkfix 411/s | NO-RED | Not a pass/fail tool. The scenario differs on the stack: "loaded true after 0 s" (base: false after 400 s), the desert sets up, and SURVCLEAR puts the 11 parked craft away. So the craft modules show 0 calls. Not bisected |
| tests/v70tokenbucket | g_tokenbucket.gd | net_fix 03 (RS 105) on R3_6 fold | PASS bad=0 (TB1-6, NS1-3) | refill "rate * 2": TB3 FAIL (got 5, want 3) | first run on the stack (net_fix item) | OK | The red is a code edit, made and reverted |
| tests/v70trebmissile | g_trebmissile.gd | trebmissile_v70 (RS 110) | PASS 8/8 (salvo 6 in 1 s, rise 56.7 m, 1.81 s, 12 blasts / 24 sounds) | FAIL 5 rows (SALVO, ARC, SLOW, PLUME, BLAST) | 8/8 / FAIL 5 | OK | film_trebmissile.gd is a review film, not run (PC film owed per its hand-back) |
| tests/v70typing | bench_load.gd | R3_5 bench (RS 12) | load()+call 2.28 us, const call 0.29 us, untyped 0.034 us, typed 0.036 us | none | 2.14-2.53 / 0.28-0.34 / 0.035-0.056 / 0.030-0.064 | NO-RED | A measurement only |
| tests/v70vsnapchunk | g_vsnapchunk.gd | vsnapchunk_v70 (RS 9) | PASS bad=0 (VC1 2 dg max 1195 B; VC2 300/300; VC3 1166 B identical; VC4 41) | FAIL bad=3 (1224 B, 255/300, 0) | same | OK | |
| tests/v70wavesane | wavesane.gd | R2M (RS 34), test only | 0 hard fails, 45 over-budget rows (gauge rows identical to its own base log) | --red=load: H1 FAIL x4 "RED load OK". --red=nocap: H2 FAIL x4 (117/136) "RED nocap OK" | 0/45; 4/74; 4/46 | OK | Red mode exits 0 when it fails as it must. The stack log adds SURVIVAL trace lines (a print only) |
| tests/v70wfnomerge | ri_wfnomerge.gd | walkerfeet_nomerge_v66 retire (RS 89) | PASS (CTRL, PLAY, DATA) | --red: PLAY FAIL | same | OK | |
| tests/v70widefront | widefront.gd | widefront_v70 (RS 10, R9) | PASS 4/4 (span 133.1 deg, gap 32.9 m) | FAIL 2 rows (SPREAD, GAP) | same | OK | |

## Break: seatrole A1 (BREAK-STACK, culprit RS 109 = row 117 d2f88d3f, J-97 binds FULL)
- **Symptom.** fps/v70/airclaim/airclaim.gd heavy_gun() counts a bound salvo as the PILOT's gun (`SG.fires(role, "pilot")`; comment "none bound today"). Row 117 binds warthog_rocket to salvo_6_heavy with salvofire_v70 ON. On the stack, a lone Rocket Warthog DRIVER's forged "heavy" claim is now paid as heavy (salvo damage 160). That reopens the EE1/seatrole hole that row A1 guards.
- **Bisect.** In my copy I reverse-applied CRV04/D/OFF/tracers_v66/binds/gunlook_binds_FULL_on_top_of_LOOKONLY.diff, then ran g_seatrole: PASS bad=0. I restored the tree afterwards.
- **Fix** (2 lines, separate diff, `grep '^diff --git'` = 1 file): /mnt/project-files/CRV17C/REVIEW_STACK/integration_fix/rsg2_on_stack.diff (sha256 a88dee84...).
  - For a rover (a vehicle with `hog`), the salvo branch uses the rocket-seat rule, the same as the rocket row above it: `SG.fires(role, "rocket") or ff1fix.rocket_driver(v, role)`.
  - Every other vehicle (wolverine) keeps the pilot rule.
- **Re-run with the fix.**
  - g_seatrole: ON PASS bad=0 rows=15; red still FAIL bad=10.
  - ri_airclaim: PASS. ff1_gauge fix arm: legit_cut=0 rows=65. g_binds: RESULT PASS. These three are the same with and without the fix.
- **Assumption for the reviewer.** In game, the Rocket Warthog's salvo is fired from the gunner seat, the same seat as its rocket row. If Costa's FULL bind means the driver fires it, the A1 row itself needs re-aiming instead. Also check the wolverine: the fix leaves it on the pilot rule.

## Other notes
- The tickcost profile difference above is not a gauge failure. Whoever re-runs R2L on the cut should know that the stack's desert now loads in the cloud and clears the parked craft.
- No RIG-LIMIT: every gauge in this list ran in the cloud.
