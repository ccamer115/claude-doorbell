# PAIRSOAK respawnfix: respawnonce_v70 (Claude2 cloud, 14 Dec ~00:30Z). Fiction: a video game. MONDAY item, not for the cut.

## Cause (measured)
The bug is not in respawnhold_v70. It is in `respawnsync.host_respawn` together with lifecount_v70 (M3):
- When a joiner's T_RESPAWN reaches the host, the host adds 1 to that joiner's `deaths` counter if the copy's hp is under 99.9 (the line has been there since base 632d22b4).
- With lifecount on, the joiner reads every counter change as "the host says you died". It had already died in its own game and has just respawned, so it dies again about 0.1 s later. Then the next respawn is sent.
- PAIRSOAK two-salvo case: salvo 1 kills the copy. The host counts that kill and moves the copy to the courtyard at hp 100. Salvo 2 keeps landing on the courtyard and wounds the copy. When T_RESPAWN arrives about 7 s later, hp < 99.9, so a second count goes out and the joiner gets a second death.
- The same line hits a joiner's OWN death (a fall, its own strike) whenever its copy is wounded.
- `deaths` feeds only the lifecount bits (grep: world.gd 518/667 and respawnsync 175), so not counting it changes nothing else.
- Why the PAIRSOAK bisect showed "respawnhold off = single": timing. In that run the copy was back at full hp when T_RESPAWN came in. With salvo 2 forced, hold off still gives 2 deaths (table below).

## Fix
`respawnonce_v70`, ON in data/v70/respawnsync.json. With it on and lifecount on, host_respawn does not count; it adds 1 to stats.once_skipped instead.
- Lifecount off: no change, because the counter is not sent.
- Off = exactly the code before.
- PLAY_SAFE: `set REACH_RESPAWNONCE_V70=off`.
- Host-side only. The joiner needs nothing.

Diff: `respawnonce_v70_on_MONDAYSTACK2.diff` on MONDAYSTACK2 24eb0663 (patches 01-23), sha256 starts def24615. 4 files, +169/-4:
- respawnsync.gd
- respawnsync.json
- tests/v70respawnonce/ro_pair.gd and ro_pair.sh

`git apply --check` is clean on that tree (/root/ms2 at 957f0849 = cut base + 01-23).

## Gauge: tests/v70respawnonce/ro_pair.sh <tag> <port> [ENV=val ...]
Host + one joiner on 127.0.0.1 (real ENet, survival env).
- The host kills the joiner's copy with `on_proxy_hit(nid, 200)` (salvo 1).
- Then it hits the copy for 4 hp every 0.5 s for 6 s (salvo 2, 48 hp in all, never a kill, over before the respawn).
- The joiner counts its deaths for 25 s.
- Verdict line: `RO <tag> deaths <n>`.

| arm | env | deaths |
|---|---|---|
| fix (data) | none | **1** |
| red | REACH_RESPAWNONCE_V70=off | **2** (2nd 65 ms after the respawn: lives 1 -> 2 at hp 100) |
| red repeat | same | 2 |
| fix, hold off | REACH_RESPAWNHOLD_V70=off | 1 |
| red, hold off | REACH_RESPAWNONCE_V70=off REACH_RESPAWNHOLD_V70=off | 2 (so respawnhold is not the cause) |

- First draft: salvo 2 ran for 9 s, past the first respawn. The red gave 3 deaths, a chain: each T_RESPAWN found the copy wounded again. The fix gave 1.
- A lifecount-off arm can't run this gauge: without the counter, the joiner never sees a kill from full hp inside one snapshot (the M3 bug). It waited forever and was stopped.
- Logs: logs/<arm>/. The LCDBG lines come from a scratch print in world._own_hp that was used for these runs and is NOT in the diff. 179 SCRIPT ERROR lines were removed per process, the same count in every arm (cloud stand-in load noise; counts in removed.txt).

## Owed / not done
- A PAIRSOAK re-run on the fixed tree (two real strikes) was not done. This gauge is the exact case, made deterministic.
- PC/LAN rows: none run here.
