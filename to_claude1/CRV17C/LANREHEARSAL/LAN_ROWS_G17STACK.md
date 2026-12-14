# LAN rows for tonight's dry run (updated 22:50Z with the cloud rehearsal numbers, CRV17C/LANREHEARSAL/) (G17 + v3 + N1b + Z1 + diff-03 + seatbool + stalltp)
PC = host, laptop = joiner. Fastest checks first. Each row: **Do / See / Pass-Fail / Write down / Switch, off line, red**.
Off lines come from PLAY_SAFE_G17STACK.bat. If a row fails, rerun it ONCE with only that off line set on BOTH machines. If it still fails with the switch off, the cause is older code, not tonight's stack. Fiction: a video game.

**Not in tonight's build (Monday):** 6f damage call, killfeednet, killcredit_v70, O2 soldier-hit rows, seatrole. So the joiner rows below say what tonight's code does, and a "wrong" answer there is EXPECTED, not a new bug.

---
### 1. n16: host name tag on the joiner (10 s)
- **Rehearsal (cloud, 22:30Z):** PASS on every joiner, ON and PLAY_SAFE. Expect the tag.
- **Do:** join from the laptop, then look at the host's soldier.
- **See:** the host's name over their head on the laptop.
- **Pass:** the tag shows and follows the host. **Fail:** no tag, or the tag stuck in one place.
- **Write:** PASS/FAIL, plus a screenshot if it fails.
- **Switch:** none (main code, client_world.gd name Label3D). Red: none; just log it.

### 2. n14: joiner enters a vehicle, does it vanish? (1 min)
- **Rehearsal:** vehicle hidden in ~3% of the joiner's seated samples and ~8-13% of the host's, the SAME with PLAY_SAFE (not tonight's stack; it looks tied to the bought pad vehicle). **Eye check.**
- **Do:** laptop walks to a parked Warthog and presses E. Watch both screens.
- **See:** the Warthog stays visible on both screens, with the joiner in it.
- **Pass:** visible on both for 30 s of driving. **Fail:** it vanishes on either screen.
- **Write:** which screen, how long it took to vanish, and the vehicle.
- **Switch:** diff-03 boarding is behind **seatbool_v70**. Off line: `set "REACH_SEATBOOL_V70=off"` (the pre-diff-03 boarding rule). The vanish checks themselves are in main code (vehnet.gd).

### 3. n15: joiner seats, pad buy, door gun (3 min)
- **Rehearsal:** Scorpion seat OK on the 1st try. Pad buy: the host delivers, but the joiner's boarding is refused "too far" (cloud ground is flat at -50 and the pad spawns 50 m over it, so this is likely a cloud artifact). The Rocket Warthog boarding was refused in the cloud. **Eye check** both; the same with PLAY_SAFE.
- **Do (laptop):**
  - (a) take the Bull tread pad seat and a bench rider seat;
  - (b) buy a pad vehicle at the terminal and drive it;
  - (c) sit in the Crossbow door gun and fire.
- **See:** every seat is taken (no "refused" or "already seated"), the bought vehicle appears on both screens and drives, and the door gun fires on both screens.
- **Pass:** a, b and c all work. **Fail:** any refusal, or the vehicle only appears on one screen.
- **Write:** the exact refusal text, the item bought, and the points before and after.
- **Switch:** **seatrace_v70** (CRV17C E4) and seatbool_v70. Off lines: `set "REACH_SEATRACE_V70=off"`, `set "REACH_SEATBOOL_V70=off"`. Door gun lines: `REACH_DOORGUN_V66`, `REACH_BFDOORSEAT_V66` (older; off only to compare).

### 4. n21: joiner fps near the Warthog (1 min)
- **Rehearsal:** NOT SCRIPTABLE (cloud fps means nothing). **Eye check.**
- **Do:** laptop stands next to a Warthog, then gets in, for 30 s each. Read the fps counter.
- **See:** a steady frame rate (today's fix was measured at 134 fps).
- **Pass:** it never drops under ~30 fps for more than a second. **Fail:** it collapses to single digits.
- **Write:** the min and typical fps, on foot vs seated.
- **Switch:** none (main lan_15f). If it fails, note whether the storm is on screen (n18 overlaps).

### 5. n17: Firebase auto turrets on the joiner (2-3 min, needs an air wave)
- **Rehearsal:** NOT SCRIPTABLE (no turret art in the cloud). **Eye check.**
- **Do:** both machines stay near the Firebase until Amalgam craft come in.
- **See:** the turrets turn and fire, and their AA missiles curve onto targets, on the LAPTOP too.
- **Pass:** the laptop shows turret fire and missile hits matching the PC. **Fail:** the turrets sit still, or missiles fly straight past on the laptop only.
- **Write:** turret count on each screen (old note: joiner 0+2 vs host 3+2) and a missile miss count.
- **Switch:** **aatgt_v70**. Off line: `set "REACH_AATGT_V70=off"` (the missile turn goes back to the old rule).

### 6. n20: joiner respawn (2 min)
- **Rehearsal:** PASS. After an own-strike death: respawn in ~36 s, **0.00 m** drift, and the first rifle hits 3/3. The red (respawnsync off) shows a 2.5 m snap. Expect no snap.
- **Do:** let the laptop player die (an enemy, or fall), then respawn and shoot a grunt right away.
- **See:** the respawn spot matches on both screens with no snap back, and the first rifle hits count.
- **Pass:** no snap back, and hits land within 5 s of the respawn. **Fail:** a snap to the death spot, or hits ignored after the respawn.
- **Write:** snap distance (if any) and hits landed vs fired in the first 10 s.
- **Switch:** **respawnsync_v70**. Off line: `set "REACH_RESPAWNSYNC_V70=off"`. Red: with it off, the old snap should come back.

### 7. Joiner rifle kill (1 min)
- **Rehearsal:** PASS, typically 2-3 kills out of 3 per try (both arms).
- **Do:** laptop kills 3 grunts with the rifle at 20-60 m.
- **See:** the grunts die on both screens.
- **Pass:** 3 of 3 die. **Fail:** they take hits on the laptop but never die on the PC.
- **Write:** kills seen on each screen.
- **Switch:** farhitnow_v70 only matters past ~far range. Off line: `set "REACH_FARHITNOW_V70=off"`.

### 8. Kill feed and points (watch during row 7)
- **Rehearsal:** exactly as written. PC feed "YOU" for the laptop's kills; the laptop feed empty; the joiner points don't move.
- **Tonight's code (expected):**
  - The PC feed shows **"YOU"** for the laptop's kills, because the host credits every joiner hit to its own player (-1000).
  - The laptop feed shows **nothing** for its own kills.
  - The points go to the **host's** seat.
- **Pass tonight:** exactly that, and no crash. **Fail:** a joiner kill makes no feed line on the PC, or a script error.
- **Monday:** 6f + killfeednet + killcredit_v70 (laptop name on both feeds, points to the joiner).
- **Write:** the PC feed text for a laptop kill, and the PC/laptop points before and after 3 kills.

### 9. Joiner grenade, tank shell, craft gun on soldiers (3 min): expect UNDER-COUNT tonight
- **Rehearsal:** grenade 0-1 kills of 2, tank shell 1 of 2 (host: "not from the body"/"target not there"); craft gun claims 20/20 accepted. As predicted (Monday gap).
- **Do:** laptop kills grunts with (a) a frag grenade, (b) a Scorpion shell, and (c) the gun of a craft it flies.
- **Tonight's code (expected):**
  - The laptop's claim carries its **rifle's last shot** as the origin and end (the claim fix, 6f-7 RG5-1/2, is Monday).
  - So the host refuses many of these ("not from the body" / "target not there" / "range"). Grunts may flinch or die on the laptop and then come back alive.
  - Hits on **craft** (the Scorpion shell or the craft gun on a Banshee/Cicada) go by the craft claim (OP_AIRHIT), which works today but is capped by class.
- **Pass tonight:** the rifle works (row 7), and these are counted as "under-count, expected". **Fail:** a crash or script error, or a craft hit ignored entirely.
- **Write:** kills per weapon, as seen on the laptop vs the PC.
- **Monday:** 6f-7 + the O2 rows fix the burst and shell origin.

### 10. Seat swap (1 min)
- **Rehearsal:** not proven in the cloud (Warthog boarding refused there; it worked on the Monday tree). **Eye check.**
- **Do:** laptop takes the Warthog gunner seat, swaps to driver, then swaps back.
- **See:** the gun and the drive work for the right seat on both screens.
- **Pass:** no refusal, and the turret fires from the gunner seat. **Fail:** stuck, or kicked out.
- **Write:** which swap failed.
- **Note:** tonight the host records the joiner's seat as "driver" (seatrole is Monday), so the host's seat rules may treat the gunner as the driver.
- **Switch:** seatbool_v70 (boarding). Off line: `set "REACH_SEATBOOL_V70=off"`.

### 11. Rejoin (2 min)
- **Rehearsal:** PASS (leave, rejoin 25 s later, plays and chats).
- **Do:** close the game on the laptop (or pull the network) and rejoin with the same name.
- **See:** the joiner comes back as the same player (name, team), and the old body doesn't hang around.
- **Pass:** a clean rejoin within 30 s, with no duplicate body. **Fail:** refused, a ghost body, or the host kicks the wrong peer.
- **Write:** the time to rejoin and what the PC roster shows.
- **Switch:** **tokenkick_v70**, **ctlrole_v70** (N1b), heldtoken_v70. Off lines: `set "REACH_TOKENKICK_V70=off"`, `set "REACH_CTLROLE_V70=off"`, `set "REACH_HELDTOKEN_V70=off"`.

### 12. n18: storm stutter on the laptop (5 min, last; solo is fine)
- **Rehearsal:** laptop only. **Eye check.**
- **Do:** on the laptop, play into the sandstorm (survival ~11:30 on the game clock, or the storm row). Do it twice, A then B: as built, then with REACH_N18_V70=on.
- **See:** no hitch when the storm starts.
- **Pass:** no frame over ~100 ms at storm start. **Fail:** a visible stall.
- **Write:** the worst frame (ms) for each run.
- **Switch:** **stormwarm_v70** (ON). Off line: `set "REACH_STORMWARM_V70=off"`. n18_v70 (04F) is default OFF; turn it on with `set "REACH_N18_V70=on"` for the B run.
