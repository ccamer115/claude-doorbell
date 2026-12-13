# V2 (b): T_RESPAWN on demand (P5 row 11), switch respawnproof_v70, ON in data (Monday)

Delivered 13 Dec 2026 19:33Z (cloud). The diff sits on top of v3 + main 895bbfae and does not touch the cut stack. On the Monday tree with M4, use `git apply -3`, which applies clean (checked on the cut test tree with M4).

## Cause
respawnsync_v70 (B2) lets a joiner whose own game respawned it tell the host. The host moves its copy there and sets hp to full whenever the spot is near the base or the start. It never asks whether the joiner died, so a scripted joiner at full health got a free heal and a ride home. P5 measured 233 m on the cut, and 79 m on this tree.

## Fix
- **What the host notes:** the deaths B2 exists for leave marks the host sees on its own copy.
  - a hit: the hp record drops, or on_proxy_hit fires (this also covers the host-caused death, whose hp is reset at once)
  - a fall faster than `fall_mps` 12 m/s (a hard landing: the host ticks the same body on the same inputs)
  - time in a vehicle seat (a wreck while seated)
- **Acceptance:** world.gd notes these per joiner. `host_respawn` accepts a T_RESPAWN only if one mark is under `window_s` (12 s) old, and at most one per `cooldown_s` (5 s). Otherwise it is refused like a far spot, and the joiner is corrected back to its copy.
- **Off:** exactly B2.
- **Files:** data `data/v70/respawnproof.json` (`flags.respawnproof_v70` true); reader `fps/v70/respawnproof/respawnproof.gd`; hooks in `fps/v67/net/world.gd` (2 lines) and `fps/v70/respawnsync/respawnsync.gd` (6 lines). Env `REACH_RESPAWNPROOF_V70=on|off` wins.

## Gauges (cloud, real 2-process ENet pairs)
**P5 cheater:** `P5_ONLY=respawn_tp ... p5_pair.sh`

| row | ON | red `REACH_RESPAWNPROOF_V70=off` |
|---|---|---|
| respawn_tp (T_RESPAWN at full hp, no death) | **blocked: body moved 0 m**. Host log: "refused (no death seen: no hit, hard fall or seat in the last 12 s)" | **open: body moved 79 m** (gauge seen failing) |

With both V2 fixes on (final tree): blocked, 0 m.

**Legit respawns: B2's own pair (`tests/v70respawnsync/run_pair.sh`)**
- **HOSTKILL row (host-caused death): OK with the switch ON.** The respawn was accepted through the hit mark.
- **LOCAL row (the joiner's own "Hard landing"):**
  - The flat hangar has no drop, so I added a test stand-in: the host stamps the fall mark its copy would have made (`#fell` in ri_respawnsync.gd). With it, the host ACCEPTED the respawn (host log: "respawned by its own game ... 2.5 m").
  - **The row still prints FAIL on v3+main, in both arms (ON, and the respawnproof=off baseline).** Main 895bbfae moved the base respawn target to (0, 0.1, 4) next to the hangar start, so the row's "respawned > 8 m from the death" check can't pass. This is a gauge-geometry issue on this tree that already existed and is not caused by this switch (logs/b2_pair_*). It is worth a small B2 gauge fix (start the LOCAL row far from the base).

## PLAY_SAFE line
`set "REACH_RESPAWNPROOF_V70=off"`. It only matters while respawnsync is on.

## Known gap and rows owed
- **Gap:** a joiner-only death with no sign on the host's copy is refused and snaps back, as before B2. No such death is known today; it could be the joiner's own orbital strike or Titan Beetle splash, if the host does not hurt the copy for those.
- **PC/LAN row:** on a joiner, (1) jump off something high, (2) crash a vehicle, (3) call your own strike on yourself. Each must respawn with no snap-back (`RESPAWNSYNC host: ... respawned`, never "no death seen").
- **The window, fall speed and cooldown are guesses.**

## Files
- respawnproof_v70_on_v3_main895.diff (on its own)
- V2_a_plus_b_combined.diff
- logs/
- SHA256.txt
