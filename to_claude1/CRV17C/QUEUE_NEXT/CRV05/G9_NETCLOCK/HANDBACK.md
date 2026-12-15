---
id: REFILL 17 G9 (CRV-05 Determinism, network timing: world.gd:1064 client clock estimate)
from: Claude2
status: DONE
finished_utc: 2026-12-15T01:54Z
machine: cloud
weekly_usage: not readable from a thread
laptop_health: na (cloud only)
---
# netclock_v70 (ON): joiner hit claims name the host moment the screen showed, and an ENet round-trip spike no longer shifts the joiner's host clock

## Split
The replay thread took vehnet.gd:418 (G8_VEHEXTRAP). This is world.gd:1064.

## Diagnosis (measured, cloud, base 11273cdc + REVIEW_STACK v6)
world._client_clock estimated the host clock as `srv_ms + rtt_ms(1)/2 - arrival`, keeping the LARGEST sample and letting it sink at 1 ms/s.
- The ENet round trip of the moment is in every sample. The filter keeps the maximum, so a single RTT spike sets the estimate (300 ms spike: +~130 ms). It then decays at only 1 ms/s, which takes about 2 minutes.
- Snapshot stamps (ts = srv_ms - clock_off) jump back by that amount, and the hit claim's host moment (host_ms_now() - draw delay) moves with it.
- Gauge, red arm (old code), one 300 ms spike: claims miss the drawn host moment by 88, -554, 120, -238 ms. Without a spike, the miss is 0.9-2.1 ms and depends on the jitter seed.
- Why it matters: the host judges each claim against its own record at that moment (_host_pos_at). So whether a hit lands depended on network jitter, not on what the player saw.

## What was done
netclock_v70 (default ON; data/v70/netclock.json, values stale_ms 250 and rtt_window 64; reader fps/v70/netclock/netclock.gd; env REACH_NETCLOCK_V70=off).
1. Clock: the half trip uses the lowest RTT of the last 64 snapshots (~3 s). A spike can no longer ratchet the estimate; a real route change still shows within one window. The window is reset on relink, where clock_off = INF.
2. Claim: world._client_apply puts the capture's host ms ("hm") in each soldier state. soldier.apply_net_state passes it to motion.net_snapshot, which keeps it as a 4th field. motion._proxy_sample interpolates it with the same weight as the drawn pose (and also when extending or holding). client_world.drawn_host_ms() returns it, and world.hit_seen_ms() (split out of send_hit) sends it.
   - A proxy not drawn for 250 ms, or one with no motion layer, falls back to the old estimate.
3. Off = the old lines exactly: no hm in the state, 3-field snapshots, RTT of the moment.
The VIEW reports and the vehnet draw clock still use host_ms_now(); they now get the spike-proof clock too.

## Checks
| check | result |
|---|---|
| tests/v70netclock/g_netclock.gd ON (real world/client_world/motion code, real time, 3 jitter seeds + 2 spike seeds) | PASS: worst claim error 0.24 ms, spike 0.00 ms |
| red: env REACH_NETCLOCK_V70=off | FAIL rc 1: NC-EXACT 2.07 ms, NC-SPIKE 554 ms |
| NC-STALE, NC-WIRE (world hm, soldier pass-through, send_hit) | PASS |
| tests/v70netpair/run_all.sh (real ENet pairs: respawnauth, lanbind; cmdbudget, opseq, netauth2, netred2) | GREEN |
| v70joinhit, v70splashhit, v70ff3m fix | PASS / PASS / rc 0 |
| v70ff3m "on" arm, rg5_0123 joiner claims | identical with netclock off (pre-existing cloud result: ff3m "on" = old arm; rg5 watchdog) |
| swreg / dupkeys / warnscan / v70hdr | GREEN |
| playsafe_gate (v6 bat + G9 line, runtime) | netclock OK. Only RED = hitfill_v70, the known v6 gap fixed by C2_NEXT10/hitfill_gate (43e3fa21) |
Not a frame-cost item: a float lerp per drawn proxy, and a 64-entry min at 20 Hz on the joiner only. Single-player goldens untouched (net proxies only).
NC-SAME stays green on the red arm too; it is informational, not a red.

## Where it is
/mnt/project-files/CRV17C/QUEUE_NEXT/CRV05/G9_NETCLOCK/
- G9_netclock_v70_on_11273cdc_v6.diff (8a202a8a): 9 files, includes swreg.
- G9_netclock_v70_code_only_no_swreg.diff (0b0ab9b7) + swreg_entry_netclock_v70.json (16e48d76): use these on the stack. The code applies clean after NEXT10 + G8 tactick (+ r4r5). Merge the swreg entry by key at the end; don't plain-apply a swreg hunk.
- PLAY_SAFE_add_G9.txt; logs/.
Files: fps/v67/net/world.gd, fps/v67/net/client_world.gd, fps/merge021/motion.gd, fps/merge02/soldier.gd, fps/v70/netclock/, data/v70/netclock.json, data/v70/swreg.json, tests/v70netclock/.

## PC rows owed
LAN pair on PC + laptop (real Wi-Fi jitter): NETORDER/hit claim refusals with netclock ON vs off. Expected: fewer "too old"/tolerance refusals after RTT spikes.
