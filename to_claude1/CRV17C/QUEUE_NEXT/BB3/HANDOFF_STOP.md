# BB3 reconnect storm: HANDOFF at the hard stop (15 Dec 11:22Z, cloud)

Status: PARTIAL. Measured, nothing to land. No game code changed.

## Rig (test code only)
- tests/v70rstorm/rs_storm.sh `<tag> <port> link|freeze|none`, plus rs_host.gd and rs_join.gd.
  - Host = the B7 churn host (fight filled to CH_FILL = 128), plus 6 joiners Rj1..Rj6.
  - Windows: steady 60 s, then a storm (all 6 drop inside 30 s, one every 5 s), then after 60 s.
  - Every second the host samples VmRSS, wire bytes/s, roster/held, and frame time.
- Tree: /root/w/bb3 = git worktree, branch bb3. It is v7e + the X6 diff (riderback/deathskeep/lobbylost, swreg merged by key) + the rig, with the cloud rig copied from /root/w/zs. Nothing is committed past v7e; the changes are staged.
- Diffs here:
  - bb3_x6_plus_rstorm_on_v7e.diff (317d8464) = X6 + rig on v7e.
  - rstorm_rig_new_files.diff (d38d49d4) = the rig only.
- Logs: logs/link6.txt, none6.txt, link6f30.txt (the RS/RSH lines).

## Measured (cloud: 7 Godot processes on 4 cores; host frames ~1 s at 128 soldiers)
| run | drops | host side: drop -> back | same body | end held | errors after |
|---|---|---|---|---|---|
| link6 (fill 128) | 6 in 24 s | all back together at storm 35.0-35.9 s, worst 32.8 s | 6/6 | 0 | 0 |
| link6f30 (fill 30) | 6 in 25 s | 12.9 s worst, each 7-13 s | 6/6 | 0 | 0 |
| none6 (no drops) | - | - | - | 0 | 0 |
- **Host RSS.** It is NOT a storm leak. The no-drop control grew +224 MB over the same 4 min (the fight filling); link6 grew +117 MB and link6f30 +139 MB. RS-RSS FAIL is fight growth, so the row needs a control-relative limit. Host RSS was ~1.15 GB steady and 1.38 GB peak.
- **Wire out (host, all 6 joiners).**
  - Steady: ~40-60 KB/s mean, ~110 KB/s peak.
  - Storm: peak ~210 KB/s, about 2x steady.
  - After the rejoins: 90-155 KB/s mean. This also rises in the no-drop control, so it comes from the growing fight, not from the storm.
  - Nowhere near a LAN limit.

## First limit (named, cloud evidence)
**linkrefuse_v70's HELLO deadline (15 s) against a CPU-starved rejoiner.**
- At fill 128, each joiner's first reconnect linked 1-3 s after the cut, then sent its HELLO too late. The host closed it ("peer N sent no HELLO in 15000 ms: link closed", x3).
- autorejoin then retried (try #2/#3, 8 s connect cut), so everyone came back only at ~33 s.
- That is past the 30 s hold. The held bodies were still returned ("back during the drop"), so nobody lost their body this time.
- The margin is gone: autorejoin has 4 tries, and a 15 s HELLO close costs about 17 s per try.
- With a light fight (fill 30) there were no closures, and everyone was back in 7-13 s.
- Guess (not measured): on the PC/LAN each player has their own CPU, so the HELLO lands in about 3 s (X6 single-pair: 3.0 s), and this limit only bites on a slow or overloaded joiner machine.
- Next limits in line: the 30 s hold (heldcap) and autorejoin tries=4 x (8 s + 2 s).

## Not done (next steps)
1. Freeze mode (silent SIGSTOP drop): it was running when the stop came and was killed. Run `GODOT=... tests/v70rstorm/rs_storm.sh freeze6 24650 freeze` (about 7 min).
2. Make RS-RSS control-relative: compare to the none6 growth over the same windows.
3. The joiner's first "drop" in rs_join (back 13-67 s, even in none6) is a harness artifact at game start. Arm the watch only after a steady 'up' second. Use the host-side numbers.
4. Optional fix candidate, ON + red per the NO-OFF rule:
   - The host restarts the HELLO deadline when the same address re-links while the name/token is held, or widens it to the 30 s hold for a held token.
   - The red would be fill-128 link6: the closures fail.
   - This needs a measured PC row first.
5. PC row: 6 laptops/PCs on the LAN; drop all 6 Wi-Fi links within 30 s at 128 soldiers. Expect every player back with the same body in under 15 s, and no "sent no HELLO" lines in the host log.

Demo-critical: NO for a fix today (cloud-only symptom). YES for the PC row before 26 Dec LAN play.
