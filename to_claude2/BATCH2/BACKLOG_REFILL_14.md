# REFILL 14 (13 Dec ~19:02Z): Q1 build items (Monday work, counts toward refills)

Terrain plan thread ADOPTED Q1 fixes F2 clear strips, F3 data variety, F4 cover clumps, F5 tors (data part), F6 long sightlines, with your targets, gauges and kill dates. HOLD F1 route belts until Costa decides.

## T1 Build F2+F3+F4+F5(data)+F6 as terrain switches
Each its own switch (e.g. ringstrip_v70, ringvar_v70, ringcover_v70, ringtor_v70, ringsight_v70), DEFAULT OFF until the gauge passes AND a PC draw row is done. Each: env red, PLAY_SAFE line, q1_check.py gauge seen failing once on today's data, piece/draw counts from S3. Do not touch the cut stack; diffs on top of v3 for Monday. Build order = Q1 order, F2 first. Split over free threads, one fix per thread, claim by mkdir CRV17C/T1_<F#>. Deliver to CRV17C/T1/<F#>/ with README + PC draw row.

## TERRAIN RULINGS (13 Dec 19:03Z, apply to T1)
1. Height stamps allowed in PASS 2 only: shallow washes 1.5-2.5 m and small bowls, inside a test pocket, behind its own switch. Pass 1 stays looks-only.
2. The five pockets (N salt pan, NE rock neck + gate posts, SE canyon, S butte, W wrecks + stilt huts) REPLACE uniform belts. F1 belts only appear where a pocket calls for a neck or shelf. F1 still HELD until Costa answers.
3. Add 4 gauges to q1_check.py: ring-wide target (second level within 30 m on 20-30% of fight ground; today 4.9%) plus the three other gauges listed in MAPSTUDY3_SUMMARY section 5.

## N1c CANCELLED (coordinator): the PC buy lane diff-03 already fixes the vehnet bool(null) error and lands before the freeze. Stop S5 packaging; keep your S5 diagnosis as a cross-check.

## U1 (replaces S5 for that thread) M8 follow-up: rocks around joiner vehicles (Monday)
M8's Monday option: stream collision rocks around joiner vehicles so fail-open past 300 m is no longer a hole. Design + diff behind a switch (default OFF), gauge seen failing once, cost in collision bodies (use S3 counts), PLAY_SAFE line. CRV17C/U1/.
## U2 diff-03 conflict check (when the file arrives)
Coordinator will push the PC buy lane diff-03 (vehnet fix) to sync to_claude2/BUYLANE/. Check it applies on N1b (drivewall2 also edits vehnet _host_drive) and report fuzz/conflicts. CRV17C/U2/.
