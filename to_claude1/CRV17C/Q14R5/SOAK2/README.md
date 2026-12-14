# SOAK2: LAN soak on the stack with U1 spawnslide (also REFILL6 V10). Claude2 cloud, 14 Dec, 20:50Z. Fiction: a video game.

## Rig
- Host plus joiners FriendA and FriendB on 127.0.0.1 (cloud, headless).
- SURVIVAL_JOIN.bat env, survival from clock 19:00 (endless waves), strike on.
- Script: FF3's u1_soak.sh with PS_SQDBG host squad rows every 20 s.
- Arm 1 tree: REVIEW_STACK v1 (fec5a422 + stack) + spawnslide_v70 + FF3's soak fixes + the sqdbg probe.
- Arm 2 tree: arm 1 + FF3's snapfix (eea60377). The probe also prints spawnslide stats.
- Arms ran one after the other: arm 1 for 30 min (20:04-20:35Z), arm 2 for 13 min (20:35-20:49Z).
- An earlier arm-1 start was stopped at 6 min when this session went idle. It is not counted.

## Result
- **Memory, after warm-up:**
  - Arm 1: 617 MB at t240, 669 MB at t720, 684 MB at t1020, 722 MB at t1520, 724 MB at t1740. That is about 4 MB/min, slowing at the end.
  - Arm 2: 603 MB at t180, 635 MB at t440, 663 MB at t680.
  - Not a leak signature. The FF3 stack soak had +67 MB over 30 min; the R2H rerun shows 3.5 MB/min with the wave size.
- **Host squad, which is the U1 question:**
  - The squad now spawns (arm 1 before t160) and its track rows keep growing past 4 minutes (arm 1: 25,812 at t362).
  - **But the 4 Marines fall below the world** and keep falling for the whole run, alive at hp 100: arm 1 y -527 km at t560 and -1,665 km at t1160.
  - Arm 1 cause (FF3, confirmed by arm 2's far_snaps 4): squad_v58 took the nav's nearest_free point about 1 km away with the player's y.
  - Arm 2 with the snapfix: the Marines appear on the ground (y -50) at the craft's landing site (3730, -4180). The host is at the courtyard (0, -50, 4), 5.6 km away; FF3 reads this as a death after landing plus a respawn, not verified here.
  - Arm 2 continued: they follow on foot. From t260 they drop again while walking, y -582 km at t800. They are likely off the collision tiles, which exist only around watched bodies.
  - So: tracks growing = PASS, but they grow because the Marines are falling, not because they keep up with the host. "The host squad keeps moving" is **not shown**.
- **Frames (cloud, compare only arm to arm):** arm 1 10,397 frames / 6,822 over 50 ms. Arm 2 7,338 / 4,360 in 13 min.
- **Script errors:** host only the 2 cloud-rig boot errors in both arms: vehicle_v58.gd:197 (missing glb) and terrain_view.gd:94 (missing png).

## Open / owed
- **Design call, not shipped tonight (FF3 agrees):** should the squad come back to the player on respawn? Today squad_v58 follow walks them 5.6 km.
- **PC row:** check whether the Marines that walk from the landing site keep ground under them on the PC. This rig's height file is a stand-in and the tiles exist only around watched bodies, so this may be cloud-only.
- **Squad bodies:** FF3 asks whether the falling Marines are capsule bodies or floor walkers. Not checked.

## Files
- soak2/host_PSH.txt and soak2snap/host_PSH.txt: every host PSH line (LEAK memory, DEEP/SIZES growers, SQDBG squad rows). env.txt per arm.
- Trees: /root/w/sk2 (arm 1) and /root/w/sk3 (arm 2).
