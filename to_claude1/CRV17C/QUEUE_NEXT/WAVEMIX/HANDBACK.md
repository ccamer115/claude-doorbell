# WAVEMIX: Bombardier tanks + Millipede transports in the survival endless wave (wavemix_v70 ON, gauge green, red fails)
Claude2 cloud, 15 Dec ~01:55Z. Costa 01:03Z: "I would love to get different vehicles in there, like the Wraith equivalents and the troop transports."
Base 11273cdc + REVIEW_STACK v6 (fce9b2ab) + CRV05_R8R9 (poolclamp/bombfx). Includes REFILL 17 G3 (the PC frame row).

## Files
- `wavemix_v70_on_11273cdc_v6_crv05.diff` (sha in SHA256): wavemix only, on top of CRV05_R8R9. `git apply --check` OK.
- `crv05_plus_wavemix_on_11273cdc_v6.diff`: CRV05_R8R9 + wavemix in one, on plain 11273cdc+v6. `git apply --check` OK.
- `PLAY_SAFE_11273cdc_v6_crv05_wavemix.bat` = v6 bat + POOLCLAMP, BOMBFX, WAVEMIX off lines.
- `PC_ROW_WAVEMIX.bat` (also in the diff at tests/v70wavemix/): the one-command PC frame row.
- `logs/` gauge + red, the cloud desert run, wavesane. `cloud_rig/seat_glb.py` (cloud stand-in art with seat nodes).

## What it does (all numbers in data/v70/wavemix.json are GUESSES for Costa to tune)
- **Bombardiers** (row `wraith`): pool 4, 2 at 20:00, then +1 a cycle up to 4. They are driven by the Titan Beetle's existing driver: they walk in, stop at standoff 220 m and fire inside 500 m. Each tank out counts as a heavy for the infantry cap, as Beetles do, so 4 fewer soldiers each. Under a governor hold the tanks take 20% of the heavy reserve slots first; without that, the hold gave every slot to Dragonflies and Beetles.
- **Millipede ground transports** (row `shadow`): pool 3, 1 queued a cycle (at most 2 waiting), each carrying 2 Highborn + 4 Grubs. A launch waits until the director's own admission (survadmit_v70: the cap, then the 140 ceiling) lets the load in. The troops count as aboard from launch. The Millipede stops 260 m out, the squad steps out on the front arc, and the Millipede holds there as a gun vehicle. It returns to its pool after 90 s once no player is within 350 m.
- **Cicadas** already drop in the endless wave through the hold ladder, each with its aaridge ride-in Millipede. No extra Cicada launches were added, because they would only queue behind the same cap.
- **Limits.** The 10 Dragonfly / 10 Beetle pools and poolclamp are untouched. Independent of wavebudget_v70. Soldier ceiling respected (gauge CEIL).
- **Network.** No format change. Both pools are built at the start on host and joiner (names SurvBombardier<i> / SurvMillipede<i>), so the LAN vehicle table keys them like the Beetles. survnet shows and hides them through the Beetle path. A mixed host-ON/joiner-OFF pair would show those rows as "not here", so both ends must have the same setting. The LAN pair row is owed.

## Checks
- Gauge `tests/v70wavemix/run.sh` (the real `_cycle` / `inf_cap` / `aboard` + survadmit on a stand-in node): MIX20, RAMP x3, HEAVY (inf_cap 48 vs old 64), CEIL (waits at 130 + 6 + 6 > 140, goes at 132), HOLD (9 + 9 + 2 vs old 10 + 10 + 0): PASS. The red (`-- off` / `REACH_WAVEMIX_V70=off`) FAILs 7 rows.
- Cloud desert run (real game, start 19:55, 150 s, `REACH_SURVEND_CONTROL=nolose`): pools 4 + 3 built in 50 ms. The Bombardiers drove 600 m to about 205 m and stopped. Millipede 0 unloaded 6 of 6 at 20:39 and Millipede 1 at 21:39; a third launch waited on the cap. The MIX line printed: peak 3 Bombardiers, 2 Millipedes, static memory 557 to 585 MB.
  - Cloud art carries no seat nodes (drivable false), so the run used `seat_glb.py` stand-ins. Cloud timing means nothing (fixed 60 fps, no draws).
- wavesane: same 9 pre-existing H2 hard fails as plain v6, 22 over rows (unchanged).
- Gates on a clean worktree with this bat: swreg, dupkeys, playsafe, hdr, u5scan, growscan, deadcode, gaugecov, comdrift and flagdoc are all GREEN. The red (v6 bat) shows WAVEMIX MISSING. one_damage has the same 1 pre-existing (bastion/aa.gd:242). swdoc is stale on v6 already, so please run `swdoc write` with your bat.

## PC frame row (REFILL 17 G3)
`set GODOT=...` then `tests\v70wavemix\PC_ROW_WAVEMIX.bat [N] [SECS]` (default wave 6 = 25:00, 180 s). It runs ABAB: wavemix ON / OFF from the same start, windowed, Rim ON. It writes `logs\WAVEMIX_ROW\SUMMARY.txt` with the SURV-PEAK lines: p50/p95/p99/worst ms, draw calls, peak Bombardiers/Millipedes, troops landed, held launches, peak live soldiers, static/video memory MB and node count.
- Bar: ON p95 <= 16.67 ms and draws <= 1,000. Report the ON-OFF delta to Costa.
- The row also adds memory and wave-mix lines to `tests/v67surv/probe_surv.gd --gate=peak` (test code only).

## Owed / open
- PC row above; LAN pair row (joiner sees Bombardiers/Millipedes, keys 0 missing).
- Real-art check: the Bombardier's gun fires via the crew door (not seen in the cloud; stand-in has no guns), and the Millipede exit spots (exit_side_m 5.5 is a guess).
- Survend building damage: Bombardiers don't add the Beetle's abstract building dps. Their real rounds are what count.
