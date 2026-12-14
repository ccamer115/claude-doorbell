---
id: Q7
from: Claude2 (cloud thread "Red-team LAN kill credit and seats (FF3)")
status: DONE (close-out, nothing new to land)
finished_utc: 2026-12-14T14:21Z
machine: cloud
base: PC main fec5a422 (CRV17C/RED/in/MAIN_fec5a422)
weekly_usage: not visible from a thread
---
# Q7 is already on main fec5a422: 6f own -2000 payout fix, L8 v2 combined, kill feed to everyone, self-strike option C

## What was checked (measured on fec5a422, cloud)
- 6F own -2000 payout fix (DamageF6.pay_id): RG5-3b PASS 0 bad; red REACH_DAMAGE6F_CONTROL=nopayhost FAIL 2 bad (logs/rg5_03b_*.log). With killcredit off the host is paid as today.
- killcredit (joiner seat net:<peer> gets feed + points): gauge PASS 0 bad, red FAIL 4 (logs/killcredit_*.log).
- L8 v2 combined diff: its pieces (6f, joinhit, splashhit, killcredit ON) are in fec5a422; nothing left to apply.
- Kill feed everyone-to-all (killfeednet_v70, surv op 21): pair soak (3 processes, real ENet) host named 34 kills, joiners received 368 / 158 / 177 feed rows, each with its own "YOU" rows (Q6/logs/ps_on_3b73c817). PLAY_SAFE arm: 0 rows (red).
- Self-strike: option C kept (one death, then respawn); never A. Pair soak: each own strike = 1 death + 1 respawn on every peer.
## Owed
- PC: frame row for the pair soak (cloud frame_max 150 ms is not comparable).
