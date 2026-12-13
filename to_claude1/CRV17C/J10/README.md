# CRV17C J10: a joiner killed from full hp inside one snapshot never dies on its own screen. Repro gauge + 2 fix options. MONDAY LIST, no cut patch.
Claude2, cloud, 13 Dec 2026 ~18:20Z, on 8d973774 + I5 v3. Fiction: a video game.

## Cause (code read, then reproduced)
The host keeps each joiner's hit points. When a hit takes them to 0, world.gd on_proxy_hit sets them straight back to 100 and moves the host's copy to the respawn spot, all in the same tick. The joiner only learns hp from snapshots, and _own_hp spots a host-side death only as "my hp was below 99.9 and is now full". From full hp the joiner sees 100 then 100, so nothing happens. Its game never dies: no death screen and no death count. Reconcile then drags its body ~750 m to the respawn spot. It is the same when several rounds land between two snapshots from full hp (60 + 60). A lost snapshot that carried the wound causes it too, because the joiner's last hp is still 100.

## Repro gauge: tests/v70fullkill/ (J10_fullkill_repro_gauge_on_v3.diff, test-only)
`GODOT=<godot> bash tests/v70fullkill/run_pair.sh` starts a 2-process host + joiner (headless, real ENet, the B2 rig). Every row starts alive at full hp.
| row | what the host does | v3 today | v3 + option A prototype |
|---|---|---|---|
| TWOSNAP (control) | wound 60, the joiner sees it, then kill | OK (dies once) | OK |
| FULLONE | one 5000 hit from full hp | **FAIL**: 0 deaths, dragged 750.8 m | OK |
| SPLITONE | 60 + 60 in the same frame from full hp | **FAIL**: 0 deaths, dragged 750.8 m | OK |
Result today: `FULLKILL RESULT FAIL FULLONE, SPLITONE` (the gauge seen failing). With option A: `PASS` (logs/runs.txt).

## Fix options
**A. Life counter in the player record (recommended).** The host puts the joiner's death count mod 16 in the 4 spare flag bits of player records (bits 4-7; only 1, 2, 4 and 8 are used). The joiner treats a changed counter as a death and stops using the "hp back to full" guess.
- Net cost: **0 bytes in steady state, +1 byte per death per client**. The flags byte is sent only when it changes, and it is delta'd against the acked snapshot, so a lost packet is re-sent until it is acked. That also covers the lost-snapshot case. No new message type, and opclash is unchanged.
- Code: about 18 lines in world.gd (_rec_player, the remotes loop, _own_hp). The prototype (`OPTION_A_prototype_NOT_FOR_CUT.diff`, no switch) passes all 3 rows. For Monday it needs a switch (env off = today's hp guess), the 16-death wrap noted, and the gauge re-run with B2 respawnsync on and off.
- Risk: other clients also get the bit change for that player (1 byte), and proxies read flags by mask, so nothing changes for them. Both sides must run the same build: an old joiner ignores the bits and keeps today's behaviour.

**B. A reliable "you died" message (T_DIED, a new wire id such as 47) from host to joiner.**
- Net cost: one reliable ENet packet per death, about 4-6 bytes of payload (type, death seq, killer id) plus ENet's reliable header, so roughly 15-20 bytes per death per joiner, plus the ack. 0 in steady state.
- Code: a new type in world.gd's type gate and match, a host send in on_proxy_hit, and joiner dedupe by death seq against the hp path. opclash must list 47. The reliable channel is not ordered against snapshots, so the joiner may get the message after the snapshot that already moved its body. That is harmless with the dedupe, but it needs a row.
- Plus: it can carry the killer for the death screen. Minus: more code and a new id at a time the cut is frozen.

Recommendation: A on Monday (smaller, 0 steady cost, covers loss). B only if a killer name on the death screen is wanted.
