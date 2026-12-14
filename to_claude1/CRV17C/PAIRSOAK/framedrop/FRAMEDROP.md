# PAIRSOAK host frame drop: bisect (Claude2 cloud, 14 Dec ~01:10-02:45Z). Fiction: a video game.
Tree /root/ms2 957f0849 (MONDAYSTACK2 01-23) + respawnonce. ON / SAFE are the same arms as in the PAIRSOAK re-run.

## Verdict
There is **no reproducible ON-vs-SAFE frame drop in the cloud**, so no suspect switch can be named. The two low ON runs (on2, on3) were box noise: the same ON arm later ran 16,805 and 12,871 host frames. Real fps is still owed to the PC (AIBUDGET / perf walk), as for every cloud number.

## 1. Host alone (tests/v70hostbench/hb.sh + hb.gd)
- Setup: headless, uncapped (no --fixed-fps), LAN host with no joiners, survival started, 30 s warm-up, then 180 s measured in real time. Runs were back to back, one process at a time.

| run | fps (real) | frame ms mean / p50 / p95 / max | process ms | physics ms |
|---|---|---|---|---|
| ON a | 59.08 | 16.93 / 4.74 / 14.52 / 2,609 | 5.88 | 19.44 |
| ON b | 56.99 | 17.55 / 4.86 / 15.14 / 2,505 | 6.14 | 19.96 |
| SAFE a | 58.42 | 17.12 / 4.78 / 14.53 / 2,446 | 5.81 | 19.51 |
| SAFE b | 58.15 | 17.20 / 4.64 / 14.51 / 2,462 | 5.93 | 20.19 |

- Equal within 3%. Every run has the same heavy stretch at 60-150 s: about 35 frames per 30 s, frames ~800 ms. This is game content and the same in both arms; it is worth a look of its own on the PC.
- So the stack costs the host nothing without joiners. Halving the switch groups on this bench would compare equal arms, so it was not run.

## 2. Host + 2 joiners (ps_soak.sh, full 12 min plan), host frames per real second for each 60 s cycle (new PSH FPS lines)

| run | host frames | fps by cycle 0..11 |
|---|---|---|
| on2 | 5,498 | (no per-cycle lines yet) |
| on3 | 5,485 | (no per-cycle lines yet) |
| safe2 | 12,052 | (no per-cycle lines yet) |
| **on4** | **16,805** | 28.5 16.2 2.6 55.9 46.8 25.7 33.7 18.7 22.3 12.0 9.6 7.0 |
| safe4 | 14,708 | 52.4 15.8 4.5 49.3 42.9 24.2 23.8 9.4 13.8 7.6 6.4 6.3 |
| **on5** | **12,871** | 57.5 10.7 1.2 38.5 50.7 26.1 19.6 9.1 14.0 7.2 7.3 6.0 |
| safe5 | 9,964 | 62.4 12.6 1.3 38.3 31.1 12.3 7.1 6.6 13.8 7.0 6.6 5.0 |

- The same arm spans 5,485 to 16,805 frames. In the last two pairs ON ran more frames than SAFE.
- Per cycle, both arms follow the same shape: cycle 2 is the slow minute in every run (1-4.5 fps), and fps falls after cycle 6 as the waves grow. There is no minute where ON is steadily behind.
- vmstat during on5 / safe5: steal 0.7 / 0.9 %, idle 24.7 / 24.5 %, user 59.7 / 59.3 %. The box was equally loaded in both. No vmstat was taken for on2 / on3.

## Not done
- Halving the switch groups: there was no gap to halve.
- --profile dump: likewise. The cycle-2 slow minute and the 60-150 s stretch in host-alone runs are the places a PC profile should look.
