# KILLFEEDNET (killfeednet_v70) on L8 v2 Monday, 13 Dec 2026 (cloud)

Diff: KILLFEEDNET_on_L8v2_MONDAY.diff, sha256 73fa175c14a0a6801f2afc49ab81f3b2c204ea98fa08e71ce3e86d8ddcc8bfbd.
Base: L8 v2 Monday (L8v2_6f_on_MONDAY_M1fix_V2.diff, eba9eaf0) applied. Also applies clean on the L8 v2 cut tree (5801b865), `git apply --check`.

## What it does
- The host's kill feed line for every kill (its own, a joiner's, the AI's) goes to every joiner on survnet op 21 (OP_KILLFEED, reliable).
- A joiner's kill (6f credits it to -2000 - net id, which the feed showed as "?") reads with the joiner's roster name on the host and on every joiner. The killer sees "YOU".
- Hit markers are untouched: killcredit player_gun() still needs shooter -1000, so only the shooter draws them.
- Files: data/v70/killfeednet.json (ON), fps/v70/killfeednet/killfeednet.gd (new), feel_director.gd on_death (3 lines), survnet.gd _on_packet (op 21 branch, client only).

## Switch
ON in data. Env REACH_KILLFEEDNET_V70=on|off wins. PLAY_SAFE: `set "REACH_KILLFEEDNET_V70=off"`.
Note: the REFILL 19 spec file says "default OFF"; the relay said "ON in data". Built ON in data as relayed; flip the json if the spec wins.

## Gauge (seen failing): tests/v70killfeednet/kf_pair.sh <label> <port> [KEY=VAL]
Host + joiners FriendA, FriendB over real ENet (127.0.0.1), real survnet, real feel HUD. The host spawns 3 Amalgam grunts and kills them through soldier.take_damage, credited to joiner A, joiner B and itself.
- ON: host HUD rows FriendA, FriendB, YOU -> PASS; each joiner: own kill "YOU", other joiner named, host "Host" -> PASS (both). player_gun(joiner) false, player_gun(-1000) true.
- Red REACH_KILLFEEDNET_V70=off: host rows "?" -> FAIL; joiners get 0 lines -> FAIL (both).
Logs: logs/on_*.txt, logs/red_*.txt (KF lines only).

## Other checks
opclash PASS (surv ops 15, op 21 = OP_KILLFEED), R_ONE_DAMAGE PASS (0 new), parse clean. SCRIPT ERROR count 182 in every process, ON and red alike (missing cloud assets), none from killfeednet.
Not checked: a real game on the PC/laptop; the HUD draw itself (rows checked in feed_rows).
