# Y3 host budget at 6 players (refill 34): one fix ON (flipstride_v70), a per-system timing probe, PC row C31. The cloud cannot give the 140-soldier answer (15 Dec ~11:10Z, cloud)

## What the cloud could and could not measure
- The rig is v7e + viewgate/W9/killwarm/regnet, with stand-in art and real heights. tests/v70y3/y3_lan.sh runs a host (y3_host.gd) plus N real ENet joiners.
  The joiners use S7's tests/v70joinerlean/jl_probe.gd, so S7's tests-only diff fab20dc4 is needed.
- **5 joiners do not fit 4 cloud cores.** At 24 soldiers the host ran at 1.9 fps (p95 827 ms). That is starvation, not the game.
- **Soldier cost is not PC-like here.** The cloud has no reach_ai / reach_soldier .so, so the director runs the GDScript fallback:
  t_soldiers was 12.3 ms/tick at ~48 soldiers.
  The desert never filled past ~48-52 alive in 200 s (REACH_DESERT_SOLDIERS=140), and survival reached 24 in 7 min under starvation.
- What the cloud does show, as ms per physics tick from the new systick timing, outside the soldier brains:

| system | 1 joiner, 12 soldiers | 1 joiner, ~48 soldiers | 5 joiners, 24 soldiers (starved) |
|---|---|---|---|
| dir.core (soldiers; GDScript fallback here) | 2.76 | 12.74 | 22.93 |
| demo.flip (flipped-vehicle scan) | 1.14 | 0.67 | 2.00 |
| demo.fx | 0.29 | 0.45 | 2.21 |
| demo.vehicles | 2.03 | 0.32 | 0.94 |
| snapshot capture+encode+send (per snapshot, all joiners) | p50 0.45 | p50 0.96 | p50 1.10 / p95 5.41 |

## Top 3 host costs (ranked from these numbers; #1 needs the PC)
1. **The soldiers (dir.core, t_soldiers).** It is native on the PC, so only C31 can size it. AIBUDGET and S4 motionfuse (in the v7f queue, sim_step -18 %) are the levers.
2. **The flipped-vehicle scan, 0.7-2.0 ms a tick.** fps/v59/feelb1/flip.gd walked every vehicle, craft and station plus every soldier's crew job, 60 times a second.
   **FIXED: flipstride_v70 ON.** The scan now runs every 6th tick, with those ticks' time added up, so the 1.5 s ejection timer keeps the same clock.
   - The hold-E flip still runs every tick.
   - Gauge tests/v70flipstride: 600 ticks at 300 hosts take 106.8 ms ON vs 697.5 ms every-tick. 100 vs 600 scans, timer 1.500 s in both arms.
   - Red (-- off) FAILS 2 rows. PLAY_SAFE: set "REACH_FLIPSTRIDE_V70=off".
3. **Joiner traffic.** The per-snapshot send cost grows with joiners (p95 5.4 ms at 5, starved). U3 viewgate_v70 (already sent) removes the T_VIEW diagnostic: 68 ms of script a second at 6 joiners, ~1.1 ms a frame.
   demo.fx is next in line (0.3-2.2 ms). It is not cut here; C31 says whether it matters on the PC.

## Also in the diff
- A timing probe on SysTickV70: `timing` / `t_us` / `add_us`. With timing = true, every registered demo and director system adds its microseconds. Only the probe sets it.
  When false it is one bool check per system per tick. systick_ab fight still PASSes (ORDER/STATE/USED).
  growscan has a baseline row for t_us: one key per system name, and only while timing.
- tests/v70y3/y3_host.gd prints these lines: Y3 FRAME (p50/p95/p99/worst + perfmon p95/p99 + process/physics ms), SOLDIERS, NET, DIRPHASE, SYSTICK, SYS top 15.
## PC row C31: tests\v70y3\PC_ROW_Y3_HOST.bat (Y3_HOSTBAT = SAFE_HOST.bat)
- Part 1: the PC hosts 5 real joiners (laptop / friends on SAFE_JOIN). It fills to 130 soldiers and times 60 s.
- Part 2: host alone, ABAB x2, as shipped vs the 3 new switches off.
- Want: host p95 <= 16.7 ms and p99 <= 25 ms at 6 players. Otherwise the top 3 SYS lines say what to cut next.
## Files
- y3_flipstride_probe_on_v7e_stack.diff (5b3bee37). It goes on top of the W9 COMBINED diff and V6.
- **COMBINED_viewgate_w9_killwarm_regnet_y3_on_v7e.diff (393c31b9) = everything from this thread since v7e. Checked: it applies clean on v7e.**
- PLAY_SAFE_40c89b29_v7e_plus_viewgate_killwarm_flipstride.bat (b6ebe823), with 3 lines after FXBUF. cloud_logs/ has the Y3 lines.
- Gates GREEN: swreg, hdr, swdoc, dupkeys, gaugecov, growscan, exledger, u5scan, deadcode, ticklint, offaudit, swcopy, envgate (rebuilt), playsafe 319.
  warnscan has 1 warning, in S7's jl_probe.gd:164 (integer division). It is not in this diff; it will show when S7 lands.
