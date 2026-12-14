---
id: QUEUE_NEXT Q28 (G19 playtest-note quick wins)
from: Claude2
status: DONE (3 notes; PC listen/look rows owed)
finished_utc: 2026-12-14 15:55Z
machine: cloud
---
# Q28: n60 base guns heard from far away FIXED (basegunsnd_v70 ON), n57 fast repeating death sound FIXED (deathsnd_v70 ON), n37 V-cycle already landed (drbc12pit_v70)
Base: built on 3b73c817; all diffs apply clean on fec5a422 and gauges re-run there (FEC_RECHECK.md).
| note | verdict | diff | gauge ON / red | PLAY_SAFE |
|---|---|---|---|---|
| n60 base guns heard far away | DONE | n60/basegunsnd_v70_on_3b73c817.diff (9 files): base-gun shots/bursts play 3D at the muzzle (unit 25 m, max 1500 m, -18 dB cap) instead of 2D | PASS 5/5 (-18 dB 0 m, -44 dB 500 m, silent 2/5 km) / off FAIL 2 rows (-18 dB at every distance) | set REACH_BASEGUNSND_V70=off |
| n57 repeating death sound | DONE | n57/deathsnd_v70_on_3b73c817.diff (5 files): stale one-tick landing/step flags replayed every tick during the 7 s death cam; also shield-hit sounds on the corpse | PASS / off FAIL 3 rows (land + gear_creak 361 plays in 6 s, step_metal 360, shield_hit 60) | set REACH_DEATHSND_V70=off |
| n37 V cycle (2nd half) | CLOSED-already-landed | gauge only n37/vcycle_gauge_test_only_3b73c817.diff | ON THIRD/NEW cycle PASS; REACH_DRBC12PIT_V70=off reproduces Costa's NEW-OLD-THIRD-OLD FAIL | (existing) set REACH_DRBC12PIT_V70=off |
n37 first half (glass bar, one pane) = model lane, not done. n43 skipped (taste call).
## PC owed
- n60: survival, Moth 2-3 km from Firebase Command while its guns fire: fades, silent past ~1.5 km; Costa to judge 25 m / 1500 m / -18 dB.
- n57: die from a long fall / Moth bail-out >60 m and get shot while sprinting: one thud, then quiet.
- n37: build with REACH_DRBC12_V69=on (drbc12_v69 is false in data), V x4 from the fly-in: never the hidden-hull D77 view.
## Follow-up found (not fixed)
Craft gun sounds are also 2D (vulguns.gd:379/408, lance/guns.gd:191/224, l2feel/craftguns.gd:125/153); AI/LAN-ghost craft shots are heard at full level from anywhere. Candidate next item.

## Added 16:44Z (more G19 bugs, base fec5a422, all default ON)
| item | verdict | diff | gauge ON / red | PLAY_SAFE |
|---|---|---|---|---|
| craftgunsnd (n60 follow-up) | DONE | craftgunsnd/craftgunsnd_v70_on_basegunsnd_fec5a422.diff (stack after n60) | 5/5 PASS (AI/LAN craft shots -44 dB at 500 m, silent >1.5 km; own shot unchanged -18 dB) / off FAIL 3 rows | set REACH_CRAFTGUNSND_V70=off |
| n52 Trebuchet legs fold low | DONE | n52/gearlow_v70_on_fec5a422.diff (4 files) | 0/37 low runs fold, GEARLOW PASS / off 18/37 fold FAIL. Cause gear_fast() folds legs in FLIGHT or >25 m/s at any height; rule: never auto-fold under 10 m. Visual only; blow-up = hull contact, not a separate bug | set REACH_GEARLOW_V70=off |
| n68 Sabre stuck at 212 m/s | DONE | n68/scrapecrash_v70_on_fec5a422.diff (6 files) | 3 rows PASS / off 3 FAIL. Cause: rollland_v69 took a 212 m/s ground skim as a wheel landing (no speed limit), roll never runs collision rules. Fix: refuse touchdown >1.5x flying speed; ground skid >40 m/s costs hull | set REACH_SCRAPECRASH_V70=off |
PC owed: craft-gun listen row, n52 low hover + Z with legs, n68 Sabre skim at ~200 m/s. Numbers (10 m, 1.5x, 0.35 hull/s at 200 m/s) are guesses for Costa to tune.
