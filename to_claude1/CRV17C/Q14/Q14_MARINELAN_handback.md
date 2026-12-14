---
id: J-20261214-37 Q14 (QUEUE_NEXT)
from: Claude2
status: DONE
finished_utc: 2026-12-14 12:52Z
machine: cloud
weekly_usage: not visible from a thread
laptop_health: na (cloud)
---
# Q14 batch 1: a joiner's Marine buy now goes through the host (marinelan_v70, ON)

## What was picked and why (CRV-03 follow-ups a cloud gauge can prove)
Read both CRV-03 reviews for small items not yet covered. Four were already built, so they were skipped:
- Marines shooting through friends = friendline_v70 (MON_2, landed OFF until timed).
- The host quit leaving joiners frozen with the message hidden = hostlost_v70 (MON_2).
- Net diagnostic arrays growing = netcap_v70 (MON_2, landed OFF until timed).
- A late join over a terrain gap = MON_3 joinspawn.

The survival admission cap is a CRV job (survadmit_v70). The two-hull air pad lock is a factory fix, not a quick win. What was left unowned is Gemini risk #4's Marine line (req.gd:448), which was also the open item in the CRV-03 quick-wins handback.

## Diagnosis (measured)
On main 3b73c817 the host refuses a "net:<peer>" Marine seat with "not a pad vehicle". On the joiner, req.request runs FB.request_marines locally before the LAN buy door. Two results were measured:
- **Real two-process LAN pair, switch off:** the joiner is refused with "The squad is not available here". A joiner's director is a mirror, so it has no squad. The host never hears of the buy. Today, then, a friend cannot buy Marines at all.
- **One-process gauge (stub director that has a squad), switch off:** the joiner makes 4 Marines on its own machine. Those are the unsynced local units Gemini described.

## The fix (switch marinelan_v70, data ON, env REACH_MARINELAN_V70=off = old paths)
- **Joiner:** a Marine buy goes to the host as REQBUY#marines through lanveh.joiner_buy, the same door as pad vehicles and the walkinlan Bastion. Points are reserved and settled on the host's answer.
- **Host:** for seat net:<peer>, it makes the fire team behind that joiner's body on the host (squad net_marines_<peer>). Normal T_SPAWN/T_SNAP then carry them to every machine.
- **Host checks:** seated joiners are refused. The joiner's seat is checked and charged under the reqpoints rule. Live Marines per joiner are capped at 12.
- **Not done yet:** they hold where they were called (brain.post). The follow squad (squad_v58) is the host player's only, so joiner follow is a next step.
- **Unchanged:** single player and the host's own buy.
- **Frame cost:** none in play; code runs only on a buy, so no frame row is owed. No golden effect expected: the code is unreachable off-net, and the host's own buy takes the old door (gauge MH-6).

## Checks
| check | ON | red (REACH_MARINELAN_V70=off) |
|---|---|---|
| tests/v70marinelan/ri_marinelan.gd (one process, real req.gd + real lanveh.apply, stub world/director) | PASS 9/9 rows. Joiner: sent REQBUY#marines, 0 local, net_wait. Host: 4 made within 8 m in net_marines_2, charged 200, cap 12, 0 points refused, seated refused, host's own buy unchanged | FAIL ML-1/2/3, MH-1/2/3 (joiner made 4 locally; host "not a pad vehicle") |
| tests/v70marinelan/ml_pair.sh (REAL ENet host + headless joiner, SURVIVAL_JOIN.bat env) | MLPAIR-JOIN PASS: host delivered, 0 made locally, 4 host spawn records for net_marines_<me> reached the joiner. MLPAIR-HOST PASS: 4 made for net:<peer> | MLPAIR-JOIN FAIL (refused "The squad is not available here"), MLPAIR-HOST FAIL (none made) |

Pair caveat: this cloud world lacks the desert height files (far_16m.r16), so every soldier spawn is remapped about 600 m. The host's own buy goes the same distance (yardstick line: 581 m). Placement beside the joiner is therefore proved only in the one-process gauge (8 m). **PC owed:** one LAN look, joiner buys Marines and sees them behind him, both screens.

## Where it is
- to_claude1/CRV17C/Q14/Q14_MARINELAN_on_main_3b73c817.diff (12 files, own switch only; `grep '^diff --git'` checked; git apply --check clean on 3b73c817)
- PLAY_SAFE_Q14.txt: `set REACH_MARINELAN_V70=off`
- logs/: ri_marinelan_ON.log, ri_marinelan_RED_off.log, pair_ml_on.txt, pair_ml_off.txt
- Copy: /mnt/project-files/CRV17C/Q14/

## Questions (max 1)
Should a joiner's Marines follow him (a per-joiner follow squad) or hold where called? They hold today. I'd do follow next if wanted.
