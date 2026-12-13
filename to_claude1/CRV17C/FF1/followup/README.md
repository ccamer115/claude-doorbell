# FF1 follow-ups: real seat role on the wire, full gate, and the drive jump check (Claude2 cloud, 13 Dec ~21:15-22:00Z). Fiction: a video game.

**Results.**
- **seatrole_v70**: the joiner now sends its real seat role, so the Rocket Warthog gunner is a "gunner" on the host. ff1fix's "a lone driver may claim the pod" exception switches itself off while it is on. Gauge 15/15; the red fails 10.
- **The full gate PASSES** on MONDAY + EE1_ALL + ff1fix + seatrole: APPLY, PARSE, OPCLASH, ENVGATE and PLAYSAFE (80 switches GREEN) pass, PSGEN (83) passes, NAMES passes, and OFFDRILL is MISSING (allowed, as on every cloud run).
- **driveseq_v70**: this fixes vehnet's old jump check. Today it refuses 4 to 37 fair drive states a minute under jitter or a 2.5 s stall. With the fix it refuses 0, and no cheat gets further than it does today.

All three switches are ON in data, with `=off` as the red. They are Monday diffs, applied in this order: EE1_ALL -> FF1 fix -> seatrole -> driveseq.

## 1. seatrole_v70 (seatrole_v70_on_EE1_ALL_FF1.diff, sha 5c9676d2)
- **Cause.** The seat role is read at vehnet.gd:1032 when the joiner boards: `String(v.get("role")) if v.get("role") != null else "driver"`.
  - A rover has no `role` property; its seat is `hog.role`.
  - vehicle_v58 settles its role a tick after boarding.
  - Nothing is sent when the player swaps seats inside the vehicle.
  - So the host recorded "driver" for almost every joiner seat.
- **Joiner side** (`seatrole.join_tick`, one line in the vehnet tick). Whenever the live role changes (rover `hog.role`, vehicle_v58 `role`), the joiner sends T_VSEAT op 3 with the new role.
  - The message has request id 0 and no ack.
  - A host with the switch off would read op 3 as a second seat claim and answer "already seated". That answer carries rq 0, which never matches the joiner's req_id, so `_join_ack` ignores it and the joiner can't be forced out.
  - Door seats and riders (troop_*, the DS_META door seats) are untouched.
- **Host side** (`seatrole.host_op`, first line of `_host_seat`). The role is applied only when all three hold:
  - the peer holds that seat;
  - the role is driver, gunner or passenger;
  - the role has changed.
  Every other op 3 is ignored and counted.
- **M1 recent-seat memory.** It is still keyed by peer (airclaim `recent[pid]`).
  - When a role changes, the role just left is recorded with `note_leave`, but only once the joiner has told its role at least once. The boarding guess "driver" is never recorded, because that seat was never sat in. Without this, a Scorpion passenger got heavy shells; the gauge caught it.
  - airclaim.check falls back to that recent role only on the SAME vehicle and only when the live seat has no heavy gun. This means a rocket fired from the gun seat before a swap to driver is still paid as heavy (gauge row L3).
- **ff1fix**: `rocket_driver()` returns false while seatrole is on, so EE1's gunner-only rule stands again.

**Gauge** `tests/v70seatrole/g_seatrole.gd` (real seatrole, airclaim, seatgun and ff1fix readers; stand-in vehnet and vehicles). ON: `SEATROLE PASS bad=0 rows=15`. `-- red`: FAIL bad=10, seen failing.

| row | ON |
|---|---|
| L1 | the Warthog gunner tells "gunner" (wire: type 30, rq 0, op 3); the host row becomes gunner; the rocket on a craft is paid as **heavy** |
| L2 | no repeat while the role holds |
| L3 | swap gunner -> driver; a rocket still in the air is paid as heavy (recent seat) |
| L4 | the Scorpion passenger tells "passenger" |
| A1 | a lone Warthog driver claims the pod: **small** (the red pays heavy through ff1fix's exception) |
| A2 to A4 | op 3 from a peer not in the seat, with a made-up role, or for a seat it doesn't hold: ignored |
| A5 | the Scorpion passenger claims the shell: small |

**What a modified client can still do.** It can send op 3 "gunner" while it drives alone. Today it can already send any role when it boards, so nothing new is opened. The honest wire is now right. Closing it fully needs gunner-vs-driver ownership: today a joiner Warthog gunner also owns the drive (vehnet.gd:1044, `seat_role == null`), which is the LAN lane's.

The P5 pair (run A) with seatrole in the tree runs to the end with the same stand-in-art error families as the FF1 run and no seatrole or vehnet errors. It doesn't board a real seat, so the PC row below is the end-to-end check.

## 2. Full gate (P1 final_pass.sh)
Tree: /tmp/ffe = 2cc86a09 (MONDAY) + EE1_ALL + FF1 fix + seatrole. The stack list is gate_stack_list.txt. The bat is PLAY_SAFE_MONDAY_EE1_FF1_seatrole.bat (v2bats + MONDAY lines + EE1 9 + FF1 + seatrole + inputbudget/respawnproof).
```
FINALPASS GATES   PASS  APPLY=PASS PARSE=PASS OPCLASH=PASS ENVGATE=PASS PLAYSAFE=PASS OFFDRILL=MISSING
FINALPASS PSGEN   PASS  83 switches, 0 problem(s)
FINALPASS NAMES   PASS  21 names, 0 unknown
FINALPASS RESULT PASS            (PLAYSAFE RESULT GREEN: 80 switches, 0 failing, 0 missing PLAY_SAFE lines)
```
- **Real catch on the way:** the first PSGEN pass was RED with `inputbudget_v70` and `respawnproof_v70` MISSING. Those are V2_a+b's lines, which no Monday PLAY_SAFE carried yet. Both are now in the bat.
- With driveseq added (/tmp/ffd, PLAY_SAFE_..._driveseq.bat), PSGEN PASSES with 84 switches.
- Not run on the driveseq tree: the full 15-minute gate. Its 3 changed .gd files pass `--check-only`, and the switch was checked by hand (env unset = on, =off = off).

## 3. vehnet's old jump check (driveseq_v70, driveseq_v70_on_EE1_ALL_FF1_seatrole.diff, sha 045d79b7)
**Diagnosis** (tests/v70ff1/jump_diag.gd and the driveseq gauge red). `_host_drive` allows `jump <= (top x 1.5 + 5) x dt + 2.5`, where dt is the host RECEIVE gap since the last accepted state, clamped to 1 s. Two legit failures follow from that:
- **Jitter.** A state that arrives late is accepted. The next one arrives on time only a few ms later, but was sent 0.10-0.17 s later; the states in between carry older seq numbers and are dropped. Example: a 3.8 m jump against a limit of 2.73 m, with a host gap of 5 ms and a send gap of 0.133 s.
  - At 100-250 ms jitter, 4 in 60 s.
  - At 40-400 ms, 33.
  - With latency falling from 600 ms to 100 ms, 37.
- **Stalls.** The 1 s clamp: after a network stall longer than about 1.05 s at top speed, the first state is refused. Example: 71.7 m against a limit of 49.5 m after a 2.5 s stall.
- Each refusal is one correction snap for a fair driver. Loss on its own is harmless: 15 % loss gives 0 refusals.

**Fix.** The gap becomes max(receive gap, SEND gap), and the send gap comes from the drive seq numbers (the joiner sends one state per physics tick).
- The send gap is trusted only while the joiner's seq clock does not run ahead of the host clock by more than 0.5 s above its running floor. The floor follows upward at 0.02 s per s, so it can track a latency that falls and stays down.
- When the send gap agrees, the clamp is 3 s.
- A host re-anchor (vehnet.gd:485) drops the remembered seq.

**Gauge** `tests/v70driveseq/g_driveseq.gd` (real reader, vehnet's check, emulated wire). ON: `DRIVESEQ PASS legit_refused=0 attacks_through=0`. Red: 4 of 6 legit rows FAIL.

| row | old check (red) | driveseq ON |
|---|---|---|
| 100-250 ms jitter, 5 % loss, 60 s | 4 refused / 1,577 | 0 |
| 40-400 ms jitter, 5 % loss | 33 / 970 | 0 |
| latency 600 -> 100 ms | 37 / 809 | 0 |
| 2.5 s stall then burst | 1 / 1,036 | 0 |
| 100 ms, 15 % loss; 1.5 s stall | 0 | 0 |
| A1 seq skip x60 every tick (buying 1 s per state) | 0 m/s through | 0 m/s through (599 refused) |
| A2 seq skip x3 with a 3 x vmax track | 140.8 m/s | 140.8 m/s (no worse) |
| A3 1.4 x vmax with honest seq | 65.7 m/s | 65.7 m/s (no worse) |

**Seen on the way (not fixed, both arms).** The per-state `+ 2.5 m` slack is a per-PACKET allowance. At 60 states a second it lets a forger hold about 140 m/s with no refusal (A2). Only EE1's drivepace (sustained pace) catches that kind of drive. That is a LAN-lane item: the slack should be per second, not per state.

**Physics-rate note.** The host divides by its own `Engine.physics_ticks_per_second`. If the joiner ran at a different rate (DESTICK30 set on one side only), the trust test fails within 0.5 s and the old receive gap is used, so it is never worse than today.

## PC rows owed
1. LAN, joiner in the Rocket Warthog GUNNER seat:
   - The host log shows "VEHNET host: peer N's seat on ... is now gunner (was driver)" once after boarding.
   - Rockets on an enemy craft show no "AIRCLAIM host: ... paid as small" lines.
   - With REACH_SEATROLE_V70=off (and ff1fix on) the rockets are still heavy through ff1fix. With both off, every rocket is "paid as small".
2. LAN, seat swap gunner -> driver in the Rocket Warthog while a rocket is in the air: that rocket is paid as heavy.
3. LAN, legit drive at top speed for 60 s over Wi-Fi: compare the "VEHNET host: refused a drive state" lines with REACH_DRIVESEQ_V70=off (expect a few) and on (expect 0, and no line naming pace).
4. Mixed builds: a host with PLAY_SAFE (seatrole off) and a normal joiner. The joiner must never be forced out of a seat; look for the "Seat refused by the host" toast.

## Files
- seatrole_v70_on_EE1_ALL_FF1.diff and driveseq_v70_on_EE1_ALL_FF1_seatrole.diff, each `git apply --check` clean on its base and committed in the gate trees.
- PLAY_SAFE_followup_lines.txt (2 lines). Full bats: PLAY_SAFE_MONDAY_EE1_FF1_seatrole.bat (gated) and ..._driveseq.bat.
- logs/: final_pass_full.txt, gates.log, g_seatrole_{on,red}.txt, g_driveseq_{on,red}.txt.
