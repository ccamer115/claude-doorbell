# X5 low-end joiner (8 GB / 4 cores, 6 players, 20 min): the joiner itself holds up; first real break was host-side "too old" hit refusals, fixed (holdclaim_v70 ON)

Status: DONE. Base: v7d on PC main 40c89b29 (+U7+U5), cloud tree /home/user/w/v7d. 10:08Z 15 Dec. Cloud, headless.

## What was run (measured)
Harness tests/v70soak6/s6.sh (P6) with host + J1-J4 + J5 (leaves and rejoins) = 6 players, survival fight, shipped LAN bat env.
J1 = the low-end joiner: cgroup v1 memory limit 8 GiB; CPU see below. Every joiner prints PSJ lines (20 s windows + every frame over 100 ms).

| run | set-up | J1 (low-end) | other joiners | host |
|---|---|---|---|---|
| 1 (20 min) | J1 in an 8 GiB memory group + own CPU group, all 6 on 4 shared cores | RSS peak 768 MB (group max 737 MB), 0 OOM, 0 limit hits; 90 fps avg, 0.2% frames > 50 ms | 26-31 fps (starved) | starved (62% frames > 50 ms) |
| 2 (20 min) | J1 pinned ALONE to 1 core (strict: a real 4-core box gives it 4), host alone on 1 core, J2-J5 share 2 | RSS 767 MB, 0 OOM; 99 fps avg, 0.04% frames > 50 ms, 3 frames > 100 ms (2 at join load, one 101 ms) | 9-12 fps (starved) | 30 fps, 12% > 50 ms |

So on the joiner side: memory is about a tenth of the 8 GB budget, flat over 20 min (537 -> 559 MB static, nodes 19.9k -> 21.1k, no growth trend), and one cloud core keeps it near 100 fps headless.
Only cost seen at join: one ~0.75-0.8 s process frame right after the world load (t ~16 s, before the player is placed): hidden behind the load, not fixed.
NOT measured (PC/laptop row): drawing. Headless joiners don't render; a low-end GPU / render thread is the real unknown.

## The first thing that broke: joiner hits refused "too old" with 6 players
Every 6-player soak (P6 trial, runs 1-2) refused most joiner rifle claims: run 2 host hits_in applied 197, "too old" 1,899. Never seen in 2-3 player soaks.
Diagnosed with a temporary host print (run_dbg/too_old_ages.txt, 29 refusals): claim ages 3.4-10.5 s, older than the host's whole record (64 snapshots, ~3.2 s), the SAME soldier again and again with the age growing in real time.
Cause: a joiner's proxy only gets a new motion sample when the soldier's record CHANGES (world._client_apply skips unchanged records). netclock_v70 makes the claim name that sample's host time = when the soldier last moved. Shoot a soldier who has stood still for over ~3 s and the claim points outside the host window -> fallback -> refused "too old". Guess (not measured) why 6 players shows it most: more fights at once, more soldiers holding still in cover.

## Fix: holdclaim_v70 (default ON; PLAY_SAFE set "REACH_HOLDCLAIM_V70=off")
The joiner keeps, per soldier, the host ms of the newest snapshot that carried him (changed or not). A claim on a proxy that is held still names min(that ms, the drawn-moment estimate), never earlier than the netclock moment. The host's record at that moment has him exactly where the joiner draws him, so the normal check runs. A moving soldier is unchanged (gauge HC-MOVE). Entry dropped on despawn. Cost: one dict store per soldier per snapshot on the joiner.
Files: fps/v70/holdclaim/holdclaim.gd, data/v70/holdclaim.json, 4 hook lines in fps/v67/net/world.gd, swreg entry, tier row.

## Checks
- Gauge tests/v70holdclaim/g_holdclaim.gd (real _client_apply / hit_seen_ms / _host_pos_at / motion): ON 4/4 PASS. Red REACH_HOLDCLAIM_V70=off: HC-HOLD + HC-HOST FAIL (claim 5.0 s back, host record null). run.sh = both.
- Real 6-player soak, 6 min, same pinning: before (run_dbg) applied 49 / too old 29; with fix (run_hc) applied 56 / too old 0. No new refusal reasons.
- g_netclock 5/5 PASS still. swreg GREEN, playsafe_gate GREEN (311 switches) with /tmp bat = v7d bat + the line, tier holdclaim_v70 OK (on 0 / red 1), warnscan GREEN (0 new), batlint GREEN.
- Diffs apply clean on v7d (5bd5ba5b) and on v7d+U7+U5.

## Files here
- X5_holdclaim_on_v7d.diff (code + gauge + swreg/tier + netclock header line)
- X5_tests_on_v7d_holdclaim.diff (soak6 = P6 harness on v7d, + S6_LOWEND/S6_PIN, PSJ joiner monitor in ps_soak.gd, 3 header test lines). If the stack already took P6, take only the s6.sh/ps_soak hunks.
- X5_all_on_v7d.diff = both. PLAY_SAFE_add_X5.txt (CRLF; goes after the NETCLOCK line).
- run1_shared/, run_pin/, run_dbg/, run_hc/: filtered logs (SCRIPT ERROR = cloud missing-art noise, removed), rss.txt samplers.

## PC rows owed
1. Low-end look: a 4-core / 8 GB / weak-GPU laptop joins a 6-player PC host for 20 min; read the joiner's fps and hitches (drawing is the untested part).
2. Hits on soldiers standing still: on a LAN pair, shoot a stationary enemy from the joiner; host log hits_in should show no "too old". Red: REACH_HOLDCLAIM_V70=off on the joiner shows "too old" after ~3 s of the target not moving.
