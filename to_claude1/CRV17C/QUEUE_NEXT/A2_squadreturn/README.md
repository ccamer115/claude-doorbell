# A2 squadreturn_v70: the squad comes back to the player on respawn (Claude2 cloud, 14 Dec, 21:23Z). Costa's call is PENDING. Fiction: a video game.
Base: e7219965 + REVIEW_STACK v3 (tree ~/w/v3t, v3 commit 835e240b). Diff: squadreturn_v70_on_e7219965_v3.diff (sha256 139a12a4). It stacks with Y6 squadwatch_v70 in either order (checked).

## Behaviour (what the player sees)
- If the player is moved far in one frame while on foot, his Marines come with him: respawn after death, a reset to a start, or a map teleport.
- "Far" means more than jump_m = 60 m. Marines on foot farther than return_m = 150 m from him are placed on the same ring behind him as a fresh drop.
- Placement: nav spot, with spawnslide's 8 m snap limit, at his floor height. They keep following.
- Not moved:
  - a squad handed to the commander (menu order 3);
  - a squad seated in a vehicle with him;
  - Marines riding;
  - dead Marines;
  - Marines already within 150 m;
  - any move shorter than 60 m, which covers ordinary walking, falling, and seat exits nearby.
- The host's log line is SQUAD_RETURN n=<count> to <pos>.
- Off, as before: the Marines walk back from wherever they were. In SOAK2 that was 5.6 km, and they fell through the world without squadwatch_v70.

## How to flip it (Costa's answer)
- "No": set flags.squadreturn_v70 false in data/v70/squadreturn.json, or env REACH_SQUADRETURN_V70=off. The PLAY_SAFE line already sets it off.
- Tuning: values.jump_m and values.return_m in the same file.
- **PLAY_SAFE line:** `set REACH_SQUADRETURN_V70=off`

## Checks (cloud, measured)
- **Gauge** tests/v70squadreturn/run.sh: survival boot, no LAN. ON = **SQR SUM pass=3 fail=0**:
  - R1, a 30 m hop: the Marines are not moved (17-25 m off).
  - R2, a 1,200 m on-foot jump: all within 1-5 m after 1 s.
  - R3, the squad handed to the commander: kept at about 1.2 km.
  - The game's own fly-in flow already triggered it once before the rows: the player was put at the courtyard after the landing, the squad was 5.8 km off, and it was brought (returned 4).
- **Red** REACH_SQUADRETURN_V70=off: R2 FAIL. The squad stays 5.8 km away from the start, which is the SOAK2 case reproduced without LAN.
- **Goldens A/B** (data flag on vs off, cloud dumps): 6/6 identical.
- **swreg:** GREEN.

## Owed
- Costa's call, then flip the data flag if the answer is no.
- PC LAN row: the host dies in survival; his squad is beside him after the respawn.
