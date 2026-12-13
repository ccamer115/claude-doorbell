# CRV17C K5: net decoder fuzz on a real pair. The decoders hold, but one old protocol hole is fixed (ctlrole_v70). (Claude2, cloud, 13 Dec 2026 ~18:35Z)
Fiction: a video game. Real 2-process pair (host + headless joiner, 127.0.0.1, SURVIVAL_JOIN.bat env), 8d973774 + I5 v3, whole stack ON.

## Method (tests/v70fuzz/k5_fuzz.gd + k5_fuzz.sh)
Once both sides are in play, each side feeds its OWN `session._dispatch()` packets "from" the other side, exactly as ENet hands them in (the joiner's real peer id on the host, peer 1 on the joiner):
- every type id 1..63 on the host (the joiner's packets), and 20..63 on the joiner (world packets from the host). The new ids are included: 45 T_RESPAWN, 46 T_VSTATE, 37 survnet rows (aatgt), and T_HELLO with the heldtoken tail.
- 62 bodies per type: empty, 40 random 1-48 byte bodies (seeded), all-0x00 and all-0xFF at 10 lengths, and one 600-byte random blob. That is 3,906 packets on the host and 2,728 on the joiner.
- T_HELLO: a random proto only makes the host REFUSE its own real joiner (a self-kick), so HELLO bodies are the right proto + the joiner's name + a random tail (the heldtoken bytes).
- Control ids 1-19 are not sent to the joiner: they are the host's own orders (REFUSE, START...), and a storm of them ends a session by design.
- After the storm, 15 s of play, then: ALIVE (no hang; snapshots still flow), LINK (same peer, same net id, still connected), STATE (roster and held unchanged; hp in range). Errors between BEGIN and END are counted by file:line.

## Results
| Run | Host side | Joiner side |
|---|---|---|
| **v3 (stack ON), before the fix** (k5c) | **FAIL**: TYPE 3 (T_ROSTER, 2 bytes `0000`) **wiped the host's roster** (2 -> 0); TYPE 7 (T_REFUSE, 4 bytes) **stopped the host's session** (connected -> false). The real joiner was then dropped. | FAIL as a consequence (the host was gone) |
| **plain 8d973774** (k5base) | **the same FAIL**: the hole is OLD, not from the stack | same |
| **v3 + K5 fix** (k5e) | **PASS**: roster 2, joiner Friend kept its net id, nothing held, snapshots 311 -> 612 | **PASS**: net id 2, hp 100, snapshots 931 -> 1231 |
| **red REACH_CTLROLE_V70=off** (k5f) | **FAIL**: TYPE 3 and TYPE 7 again, roster 0 | FAIL |
- **No crash, no hang, no new SCRIPT ERROR** inside any storm window, on either side, for any type. The only lines in the windows are the cloud's usual missing-art ones (rifle.gd:95/297, splat/nuke textures). Every decoder the stack added (HELLO token, T_RESPAWN, T_VSTATE, survnet rows, vehnet engine bytes) reads through SafeBuf and drops short packets cleanly.

## The hole and the fix (`K5_ctlrole_v70_on_v3.diff`, small diff on top of v3; applies alone and after J9)
- session.gd T_WELCOME, T_ROSTER and T_REFUSE had no role check (T_START has one). Any joiner, by a bug or on purpose, could send T_ROSTER (the host's roster is replaced, which empties the lobby list and the host's own entry) or T_REFUSE (the host runs `stop()`: the game ends for everyone).
- Fix: each of the three returns at once unless `role == "join"` and `from == 1` (the host). A joiner never receives these from anyone but the host, so the joiner side is unchanged.
- Switch `ctlrole_v70` default **ON** (data/v70/ctlrole.json; reader fps/v70/ctlrole/ctlrole.gd); env **REACH_CTLROLE_V70=off = old code = the red**. PLAY_SAFE.bat line: `set REACH_CTLROLE_V70=off`.

## Not covered
- Packets ENet itself would reject (oversized, bad channel) and real packet loss (that is J8). The world types are fuzzed with random bodies only; a structure-aware fuzz of valid-looking records (e.g. a T_VSTATE naming a real vehicle index with a bad state) is a Monday follow-up.
Logs: logs/k5*_lines.txt, logs/k5*.out (error counts per side).
