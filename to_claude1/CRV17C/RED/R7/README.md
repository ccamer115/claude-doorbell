# R7 c2-n18 + c2-reh on PC main 3b73c817 (cloud, 13:23Z 14 Dec). Fiction: a video game.

## Hand-back lines
- **R7 c2-reh n15 pad buy (0,0,0): CLOSED (cloud stand-in artifact, no code change).** On 3b73c817 a joiner's Scorpion buy lands on pad D-L2 on both machines (0.0 m apart) and the joiner is seated as driver. The 13 Dec (0,0,0) = the cloud tree had no Scorpion model, so its setup errored before placing it; removing the model again reproduces (0,0,0) (red bites). padbuy/README.md.
- **R7 c2-reh LAN rows (3b73c817, real ENet host + joiner A + joiner B leave/rejoin): DONE in the cloud, 2 eye checks owed.** Table below.
- **R7 c2-n18 storm ABAB: BLOCKED-needs laptop** (laptop is held by the "Run laptop jobs J-32 to J-36" thread; one Godot at a time). Handed to that lane via the coordinator ~13:05Z with the 13 Dec L7-4/4b recipe; results to R7/n18/. 13 Dec be98 result: 0 frames over 100 ms in all 12 runs.

## LAN rows on 3b73c817 (cloud, stand-in art, flat ground at y -50)
| row | result | verdict |
|---|---|---|
| n15 pad buy | Scorpion at the pad on host and joiner, joiner seated (pb.sh) | PASS (red: model missing -> (0,0,0)) |
| n14 vehicle vanish | a BOUGHT vehicle is drawn on host and joiner while the joiner drives it (pb.sh PB-N14 PASS both). The lr harness's 100% "hidden" samples are its own artifact: it parks the base-game survival vehicles, which survival keeps parked HIDDEN (all 36 V58/craft rows hidden before any buy) | cloud: no vanish on the buy path. **Eye check owed** (Costa, G20) |
| n15 seat swap (Rocket Warthog) | boarded 1st try, gunner/driver swap x4 with no refusal (13 Dec: "too far" 3/3) | PASS |
| joiner grenade | kills 4/4 (A), 2/2 + 2/2 (B) | PASS (6f on main) |
| joiner tank shell | 0/2: the only targets in reach stood behind the firebase walls (refused "through the world", by design) | NOT PROVEN in cloud. **Eye check owed** |
| joiner rifle | with line-of-sight targets only: every claim applied (host hits_in applied 6, 0 refused); kills 1/1 A, 3/3 B | PASS |
| points to the joiner (killcredit ON in 3b73c817 data) | host book FriendA 100700 / FriendB 100200 (start 100000); joiner A's own book +700 (earn_rx 7) | PASS (Costa 11:49Z) |
| kill feed on the joiner | joiner feed 0 rows; host feed shows "?" for joiner kills | **NOT ON MAIN:** killfeednet_v70 is not in 3b73c817 (J-41 FF3 lane ported it; KILLCREDIT_ON lane on MONDAYSTACK2). Not this item's code |
| rejoin, own-strike death, respawn | B left and rejoined; strike killed B; respawn snap max 4 cm | PASS |

Harness finding: the first 3b73c817 run showed 857 joiner hit claims refused "through the world". Measured collider: AnvilLayoutV66/B_firebase_command/AnvilBody (the joiner stands in the firebase, the harness's targets stood outside). The host's line-of-sight check is right; lr.gd now picks only targets with a clear line (target_behind_wall counted), after which 0 claims were refused.

## Files
- padbuy/ (gauge + README + logs), lanrows/lanreh_harness_on_main_3b73c817.diff (test-only: tests/v70lanreh, LOS target filter added), lanrows/logs/.
- No game file changed, so no switch and no PLAY_SAFE line.
