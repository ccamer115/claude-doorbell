# Refill 25 O3 (N21-N28): 5 new switches ON, 2 gates, 2 lists for Costa, 1 PC row

Fiction: a video game. Built in the cloud on the M7 chain + N12 (tag n12). All work is local; nothing was pushed.

## Apply
- `O3_N21-N28_on_N12.diff` (sha 15f414ea, 41 files) applies on top of the N12 diff (QUEUE_NEXT/N12_CLAIMTIME), which applies on M7.
- PLAY_SAFE: `PLAY_SAFE_11273cdc_v7_o3.bat` (sha b1bb11a6) adds 5 lines after NETINTEREST: CLAIMTIME (N12), HELLOBUILD, GROWCAP2, SIMDRIFT, SKINSTAMP.

## Items
**N23 hellobuild_v70 (ON)**
- HELLO now carries the build id (client/merge02/net/version_v58.gd local_id). The host refuses a different or missing id with the version message, and linkrefuse closes the link.
- The joiner always writes the token field (empty when heldtoken is off) and then the id, so an old host still reads HELLO the same.
- Gauge tests/v70hellobuild: real ENet on 127.0.0.1 plus a real session.gd joiner, 5/5. The red (off) FAILS HB1 and HB2: another build, or none, is welcomed.
- Six older gauges send hand-made old-layout HELLOs: k5_fuzz, ri_tokenkick, ri_heldtoken, g_netauth2, g_netred2, g_linkrefuse.
  - Each now pins REACH_HELLOBUILD_V70=off.
  - linkrefuse LR5 now wants 7 hooks.
  - All re-run green except k5_fuzz, which is a heavy pair and only got the env pin.
- **PC/laptop caution (guess):** the PC host and the laptop joiner must have the same data/v58/split.json build_stamp. make_friend_build.py writes a new stamp per export. If a mixed pair is wanted, set REACH_HELLOBUILD_V70=off on the host.

**N21 wavesane7 (tests only)**
- New H9 SEATS row: 1-7 players with 12 Marines each, standard and hard, PC and laptop profile. Peak live + aboard never passes survadmit's ceiling (140 / 100).
  - Measured on: worst 140/140 and 100/100.
  - The red `--red=seats7` (survceil off) FAILS only the 6-7 seat rows, up to 164. The old 1-4 matrix could not see this.
- New `--strict` flag: an OVER row fails the run, except rows Costa already ruled on ("Costa Q3 OK").
  - Today strict is RED with 19 open OVER rows: ships never launched by 30:00 in NOKILL arms, and Dragonfly pool shortfall (hard/legend wave 9-10). Log: logs/wavesane_full_strict.log.
- **Found:** the full sweep was already RED on M7. H2 judged the old alive + aboard rule, while survadmit_v70 (ON since Z3) lets ships go on the ground count.
  - H2 now judges the shipped rule: every live soldier + aboard <= ceiling. It prints the ground peak, e.g. hard: 104 on the ground vs cap 80 while troops land.
  - The full sweep is GREEN again, and the nocap red still fails.
- The gauge now exits 1 on any failure, red runs included. Before, a red that failed exited 0.

**N22 deadscope (gate)**
- `deadcode.py orphans` lists whole .gd files nothing loads, on every lane (each fps/*, client, sim), plus orphan .uid files.
  - It counts res:// paths, root-relative paths, same-folder preloads, class_name uses and uid:// references (assets/maps scenes included).
  - It takes about 10 s and FAILS only on fps/v66-v70.
- DEADSCOPE_LISTS.md has 7 scripts and 26 orphan .uid files, one reason each. N2 had guessed 61 .uid files; 26 is the measured number for fps/client/sim/tests.
- stallwatch.gd is in KEEP_FILES with "listed for Costa".
- Gauge tests/v70deadscope plants unreferenced scripts in fps/v58 and fps/v70: both are caught. The red is the old scan, which misses the v58 plant.

**N24 tunedup (gate)**
- tools/v70/tunedup/tunedup.py with data/v70/tunedup.json, covering 3 quantities: top speed, boost speed and hull HP.
- TUNEDUP_LIST.md has 18 conflicts for Costa, e.g. Sabre top speed 110 (flight) vs 500 (crash.json); hull HP crash.json vs airbal (airbal wins by design).
- Each conflict is pinned to its exact numbers, so a moved number fails again.
- The red `--plant` adds a 999 m/s Sabre source and FAILS. tools/v70/tunedup/run.sh is GREEN.

**N25 growcap2_v70 (ON)**
- growcap's log cut is done in place (no second array).
- Dead-key passes are paced by physics ticks, not the wall clock.
- strike/node.gd events and flyin.gd log_lines are capped at their newest 2,000 rows.
- Gauge 5/5. The red FAILS C1, P1, E1 and F1. In P1 the pass ticks moved with wall stalls: [1,20,36,...] vs [1,17,32,...]; on, both runs were [1,16,31,...].
- One timing sample: 26,000 appends took 19.2 ms on vs 24.4 ms off (noisy).

**N28 simdrift_v70 (ON, measurement only)**
- The heartbeat's fps3d[...] and the crash JSON fps3d block carry drift / drops / worst: the sim time the step caps dropped.
- Gauge: a 200 ms frame capped at 1 step shows drift = 208 ms with a worst drop of 184 ms. The red (off) FAILS SD1, SD3 and SD4 (the fields are absent).

**N26 skinstamp_v70 (ON)**
- The desert's skin ground shader (groundskin ON) lacked groundstamp's uniforms. On the skin path a laid patch would not cut the base ground, and the patch mesh re-sampled heights.
- Ported: 4 uniforms, the vertex branch (the vertex stage is byte-identical to terrain.gdshader again) and the discard.
- This is latent today: no game code calls Terrain.stamp.
- Gauge (xvfb + opengl3, real compile) 3/3. The red FAILS SK3. The pre-N26 shader FAILS SK1 and SK2 (logs/skinstamp_pre_n26.log).
- PC screenshot row owed.

**N27 shader cache: PC row, not flipped.** See N27_SHADERCACHE/PC_ROW_N27.md.
- The setting is read before scripts run, so there can be no env off line.
- Cloud check: with override.cfg the GLES3 cache writes files (4); off it writes 0.

## Gates (cloud, on o3)
All green:
- Quick gates: hdr, swreg, swdoc, readers, gaugecov, u5scan, growscan, deadcode.
- covmap: 260 switches, 227 files.
- playsafe_gate: 253, 0 missing.
- netpair run_all.

## PC owed
- M-N27 shader cache row.
- N26 skinstamp screenshot.
- hellobuild PC host + laptop joiner smoke with the same build.

## For Costa (lists, rule 14)
- DEADSCOPE_LISTS.md: which unused scripts and .uid files go.
- TUNEDUP_LIST.md: the one source per craft speed and HP.
- wavesane strict: whether the 19 open OVER rows are fine.
