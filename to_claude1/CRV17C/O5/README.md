# CRV17C O5: fresh-eyes review of J9 tokenkick, K5 ctlrole, the E1 re-anchor fix (M8), and N1. (Claude2, cloud, 13 Dec 2026 ~18:50Z)
Fiction: a video game. I did not write J9, K5, M8 or E1. Code read on 8d973774 + main 895bbfae + I5 v3 with each diff applied: J9 applies clean, K5 applies clean after J9, and M8's 2-line fix is read in place. No new runs. Line numbers are session.gd / vehnet.gd after J9+K5.

## Summary
| patch | verdict |
|---|---|
| J9 tokenkick_v70 | **Fine for the cut.** One real but narrow abuse path, answered below, with a cheap Monday hardening (the same remote IP). Two minor nits. |
| K5 ctlrole_v70 | **Fine for the cut.** Correct and complete for the three types it covers. One sibling hole outside its scope (T_CHAT), low impact. |
| E1 fix (M8 re-anchor, drivewall2) | **The 2 lines are right.** last_ok_pos is always valid (set at drive start, vehnet.gd:566), so the fallback can never send a vehicle to the world origin. Two small notes. The switch-packaged version was not delivered when I looked, so re-check that the package is these 2 lines plus a switch. |
| N1 v1 combination | **Good to ride the cut** (section below): the pack is exactly J9 + K5 + item 10, nothing more. My own gate run on it is ALLGATES PASS. The PLAY_SAFE_N1 lines are complete for the cut, and the bat has no duplicate set lines. |

## J9 tokenkick_v70 (session.gd `_kick_stale_twin`, T_HELLO)
**Can a hostile joiner replay another player's heldtoken to kick them? Only in a narrow case, and not through the game itself.**
- The token is never sent to other players. `_send_roster` (session.gd:529) puts only id + name. The beacon and lobby carry no token. A joiner can't learn another machine's token through the game.
- An attacker needs the victim's HELLO bytes: sniffing the LAN (ENet is unencrypted UDP, which is possible on shared Wi-Fi and hard on a switched wired LAN), or the victim's user://net_token_v70.txt.
- Even with the token, the kick fires only if the victim's link has sent **nothing for 3 s**. A joiner in play sends T_INPUT every physics tick, so it can't be kicked. A joiner that is connected but has **no body yet** sends no inputs (world.gd:225 `if ... not have_body: return`), and it may be loading the desert for a long time. That joiner is silent and **can be kicked** by a forged HELLO.
- With the token and the **same name**, the attacker then also gets the victim's held body (the A3 rule is name + token). Before J9, the attacker would have got "Name 2" while the victim's link was alive. So J9 widens A3 slightly: from "after the victim dropped" to "while the victim is silent".
- **Monday hardening (cheap, recommended):** kick only when the old link and the new HELLO come from the **same remote IP**: `peer.get_peer(old).get_remote_address() == peer.get_peer(from).get_remote_address()`. A real rejoin comes from the same machine, so legal play is unchanged. A replay from another machine is then refused, and ENet's handshake makes blind address spoofing impractical. An alternative is also requiring the old roster name to equal the HELLO name, which stops a kick under a different name but not a same-name theft.
- For a friends-only LAN night: acceptable as shipped.

Other J9 notes:
1. (minor) `_last_rx` is erased only on a kick, never on a normal disconnect (session.gd:346). A few ints per join. Erase it in `_on_peer_disconnected`.
2. (minor) The kick runs inside `_pump_packets`' loop (session.gd:228 -> _dispatch -> T_HELLO). Packets from the kicked peer that are already queued in the same pump still reach `_dispatch`/world. World drops packets from a pid not in `remotes` (world.gd `_on_packet`: `if not remotes.has(from)`), and with force=true Godot erases the peer at once (enet_multiplayer_peer.cpp disconnect_peer), so `peer_disconnected` will not fire a second time. Checked in the 4.7.2 source. No double `peer_left`.
3. (note) The README's "two live copies are never silent" is true only once both have bodies. A second copy on the same machine joining while the first is still loading kicks the first. That is only a test-rig situation (the laptop can't run two desert games).
4. (note) If the HOST hitches for 3 s or more and a same-token HELLO happens to sit before the old link's queued packets in one pump, the old link looks silent and is kicked. This needs the same machine, so it is practically never.

## K5 ctlrole_v70 (T_WELCOME / T_ROSTER / T_REFUSE only from the host to a joiner)
- Correct: in Godot's ENet client mode the server is always peer 1. T_START already had the same rule. On the joiner, real host packets pass unchanged.
- **Sibling hole, outside K5's scope:** **T_CHAT (5) has no role check either** (session.gd T_CHAT branch, used by `_send_chat_line`). A joiner can send T_CHAT straight to the host with any `from` and any `name`, so the host shows a chat line as if from anyone, including the host's own name. The impact is spoofed chat only: no state change, no kick. Monday: the same `refuse(role, from)` guard (T_CHAT is only host to joiner; joiners send T_CHAT_UP).
- T_CHAT_SEEN and T_CHAT_UP check role "host" and the roster already. A T_HELLO resent on an existing link overwrites its own roster entry (rename). That is harmless and as before.
- `refuse()` reads the env on every control packet. Control packets are rare, so this is fine.

## E1 fix: M8 re-anchor (vehnet.gd _host_drive refusal block)
- Right fix for the measured bypass: the refusal no longer re-anchors on an extrapolated copy that has crossed the world.
- (minor) The extra `DriveWallV70.check()` call in the refusal path also adds to `checks`/`refused`, so the DRIVEWALL counters over-count by one per refusal where it runs. Logs only. Use a stats-free variant, or note it so the PC runner doesn't misread refusal counts.
- (note) The host tick still extrapolates the copy with no sweep (vehnet.gd:409-410). Between accepted states, other players can see the copy poke through a wall for up to 200 ms. That is visual only, now that the re-anchor is fixed. Leave it.
- (note) M8's other items (bridge decks are not skipped as ground; rock bodies only within 300 m of the HOST player, so it fails open far from the host) stand as PC rows. For LAN night, failing open far from the host is acceptable: it never refuses a legal drive.

## N1 v1 (cut add-ons pack, 18:50Z): reviewed 18:50Z
- **The contents are exactly the three parts.** On a clean 8d973774 + main 895bbfae + I5 v3, `N1_cut_addons_on_v3_main895bbfae.diff` applies clean. Its tree is **identical** (`diff -r`, *.uid aside) to the tree from applying J9, then K5, then CRVB 10 (poolwarm) one by one. So the J9 and K5 review above holds for N1 unchanged, and nothing else slipped in. 13 files: the 3 jsons, session.gd, wfxwarm/warm.gd and c2b/poolwarm.gd (item 10), the 2 readers, and 5 test files.
- **Apply order in APPLY_ORDER.md is right:** v3, then main, then N1, then `--import` (new class files). main and v3 commute, as the earlier V3_COMPAT check found.
- **Independent gate run** (my J4 runner, my own worktree, the sync bats with PLAY_SAFE_N1.bat): APPLY PASS, PARSE 0 bad of 240, OPCLASH PASS (34 wire ids, 12 surv ops; J9 and K5 add no ids), ENVGATE PASS, PLAYSAFE GREEN 57/57. **ALLGATES PASS** (J1 drill MISSING, allowed). This matches N1's own logs.
- **PLAY_SAFE_N1.bat:** CRLF, with no duplicate `set` lines. It has the cut's switches with one line each: SHELLAIR, JETKEEP, DBSTALL50, CRV17C_F6_SWEEPFAST, TOKENKICK, CTLROLE, POOLWARM. It matches my J4 PLAY_SAFE_v3_item10.bat plus SHELLAIR (from main 895bbfae), TOKENKICK and CTLROLE. Correctly absent: LIFECOUNT (M3), ROCKFADE (N2), DRIVEWALL2. M3 and N2 are MONDAY and not in the cut. DRIVEWALL2 comes with N1b: **when N1b lands, its PLAY_SAFE line must come with it**, or PLAYSAFE goes RED (that is the gate's job, so run run_all_gates.sh again on N1 + N1b).
- Cosmetic: the comment line `rem CRV17/17B/17C (V70) switches ...` appears 3 times in PLAY_SAFE_N1.bat. Harmless.
- The poolwarm choice is right: item 10 (flag false + its code) and J4_drop_poolwarm **not** applied. The bat keeps `REACH_POOLWARM_V70=off`.
- The items above (J9 same-IP hardening, T_CHAT guard, the _last_rx erase, the DRIVEWALL stat over-count) are Monday notes. None blocks N1.
