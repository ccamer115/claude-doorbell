# B10 (refill 12): next open Gemini red = headclaim_v70 (14 Dec, cloud, on e7219965)

## What was open
Checked the CRV-03 Gemini list (CRV03_Gemini_SCORES.json: top 10 + 19 areas) against e7219965. Almost everything is closed already
(seat cap, friendline, settingsmerge, hostlost, netcap id wrap, respawnauth NaN yaw / alive heal, joinhit craft guns, reqpoints, killcredit,
lanbind, packsign, growcap/sharecap, recutc, bakclean, flyinflags). One net-cheat item in area 18 was still open:
"T_HIT trusts client headshots". world.gd _host_hit paid the part the joiner named, so a forged client could tag every body shot "head" (x3.0).

## Fix (ON)
headclaim_v70: the host keeps "head" only when the claimed hit point is at head height on its own copy: the victim's eye height now
(crouch included, soldier.head_pos()) above where the host recorded the victim at the claim's time (_host_pos_at), less head_drop_m 0.3.
A lower point is paid as "torso". Other parts pass as sent (they pay less). One call in world.gd _host_hit.
- data/v70/headclaim.json (flag ON, head_drop_m 0.3), fps/v70/headclaim/headclaim.gd, swreg entry.
- PLAY_SAFE: set "REACH_HEADCLAIM_V70=off" (PLAY_SAFE_line_headclaim.txt; goes after the netred2 lines).

## Checks
- Gauge tests/v70headclaim/run.sh through the REAL world.gd _host_hit (stand-in soldiers): 8/8 ON (standing, crouched, 5 m ledge,
  arm/torso pass-through, wiring). Red REACH_HEADCLAIM_V70=off FAILS HC2 (chest shot tagged head paid head) and HC4b. Log headclaim_gauge_e7219965.txt.
- No change: g_joinhit PASS, g_killcredit PASS, ee1_gauge PASS 52 rows. g_ff3m has the same 5 FAIL rows with and without this diff
  (cloud rig, rejoin/points rows; not this change).
- playsafe_gate static: only hitfill_v70 (known, no env reader) once the line is in. swreg: no headclaim findings (the tree's RED is the old
  hourtwo/shadowgun/splashup rig leftovers).
- Measured in the cloud with stand-ins. Guess: legit head hits sit at eye height -0.15 m or higher on real art, so 0.3 m leaves room. PC row:
  a LAN pair with a joiner rifle on the head of a crouching Elite should still read head (NETHIT log / kill feed).

## Diff
B10_headclaim_on_e7219965.diff: 6 files, +191, applies clean on e7219965 (git apply --check).
