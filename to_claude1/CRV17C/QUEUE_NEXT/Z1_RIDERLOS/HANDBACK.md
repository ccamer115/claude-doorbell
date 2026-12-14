# Z1 RIDERLOS (riderlos_v70, default ON): Millipede riders hurt only by hits that can see them
Costa 20:53Z 14 Dec: "if a shell hits the front with no line of sight to the passengers, they shouldn't get hurt; if it hits the open side, riders should be hurt." Replaces V9 A/B/C (HELD_A millishield is superseded, do not land it).
Diff: riderlos_v70_on_e7219965.diff (sha d1de721a, base PC main e7219965 = cdd5b0f4 + RED/in/MAIN_e7219965; applies clean; 9 files).
PLAY_SAFE: set "REACH_RIDERLOS_V70=off"

## The rule (code: fps/v70/riderlos/riderlos.gd, data/v70/riderlos.json)
- Damage._soldier (every NPC soldier's damage, the one door): a Millipede (shadow) cabin rider (troop_* seat) of a standing hull. The line from the hit's origin (a blast's centre; a round's shooter) to his chest is tested against the Millipede's own body box. Face it meets: his own open side within 2.5 m (along) / 1.8 m (up) of him = clear, he takes it. Nose, tail, roof, floor, far side = blocked, he takes nothing; the hull already took the blast (VehDmg.splash / shell_hit, rule 21).
- VehDmg.soldier_round / player_round: a rifle/bolt round that meets the body box on a rider's open face goes on to that rider (enemy riders only, no new friendly fire) instead of wearing the hull. Before: every round on the box wore the hull, so riders could never be shot through the open side.
- VehDmg._blast (the PC queue's trap, line ~532): it skipped every riding soldier. Now a Millipede cabin rider near ANOTHER vehicle's explosion is not skipped (no throw); the hull test decides. His own Millipede blowing up: unchanged (vd_wreck is set first, crew path kills him).
- Not a physics ray for the hull: a burst sits ON the hull's skin and a Godot ray that starts inside a shape ignores it, so a nose hit reads clear. It is a segment-vs-box test in the box's frame. Walls and rock stay blastwall_v68's physics ray (the blast callers keep calling it).
- Driver and gun seat, wrecked hull, other vehicles, the player: as before.

## Gauge tests/v70riderlos (run.sh <godot> [red]); all rows through the game's own code (crew_v58._splash, VehDmg.soldier_round, VehDmg._blast)
ON 8/8 PASS (logs/g_on2.txt): F1 nose shell rider 0 / hull -140; S1 side shell rider -83; F2 nose round rider 0 / hull -9; S2 side round rider -30 / hull 0; B1 side blast (another vehicle) rider -125; B2 nose blast rider 0; D1 driver hurt; W1 wrecked hull rider hurt.
Reds: -- off F1+S2+B1 FAIL (logs/r_off2.txt); REACH_RIDERLOS_CONTROL=noblock F1+B2 FAIL; =nopass S2 FAIL.
Gates on e7219965 + diff: swreg GREEN (red: entry removed -> RED riderlos_v70), dupkeys GREEN, playsafe line OK (red: bat without it -> FAIL MISSING), one_damage: 0 new from this diff (the 1 new is fps/v70/bastion/aa.gd:236, already on e7219965).

## Cost (cloud microbench, this machine only; no PC timing claim)
Per rider check: hull test 2.4 us, the whole Damage hook for a cabin rider 6.6 us; for comparison one blastwall_v68 physics ray 5.3 us. Non-riders pay one has_meta (0.2 us measured with the switch off). Per hit: one check per Millipede rider in the burst, so a shell on a full cabin (8 troop seats, ~6 riders typical) = ~6 checks = ~40 us here. Only when a burst actually reaches riders; nothing per frame.

## Guessed, owed on the PC
- Open window size (2.5 m along / 1.8 m up from the rider's chest) and open faces = the two long sides: guessed from the 8.1 x 13.4 m body box. The cloud has no Millipede glb (no SEAT_TROOP_* nodes); one PC look with the real seats, or a screenshot of where riders sit, would confirm. Data only: values.open_half_m.
- If the real model's bay has a roof lip or side armour, a shot steeply from above lands on the roof face = blocked (intended).
- Not covered (riders still skipped as before): orbital strike (fps/v69/strike/node.gd:597) and craft crash (fps/v66/crash/mgr.gd:201). Small follow-up if wanted.
- Cloud rig: placeholder glbs (every glb a stand-in with the 8 soldier part nodes), flat r16, L3 .so files; the gauge pauses the stand-in rifle node unless REACH_RIDERLOS_RIG=pc.
