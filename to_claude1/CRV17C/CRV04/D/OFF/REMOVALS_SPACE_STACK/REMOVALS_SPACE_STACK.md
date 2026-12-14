# REMOVALS_SPACE_STACK: six space-layer removals, ALL LAND (2026-12-14T18:05Z, date -u)
Ruling: Costa 17:50Z via Claude1 (QUEUE_NEXT/in/COSTA_SPACE_REMOVALS_GO.md): "as long as they're in older builds for us to look back at, I'm good with that. Eventually we'll go back to the space game." This releases the 16:50Z HOLD and reverses the 17:41Z keep of in_system_jumps.
**Where the removed code still lives:** PC main **fec5a422** (14 Dec 13:43Z) and every earlier build/tag, and the REVIEW_STACK tree before these six (combined diff sha 50280536). Suggested PC tag before stacking: `space-before-removals-2026-12-14` on the review-stack commit (PC side; not pushed from the cloud).
Not in this stack: trip_pace_v51 and faction_balance_x20 (wait until after the demo, revisit Mon 28 Dec).

## Order (apply after REVIEW_STACK; also checked after T1 01-03 + hogsalvo 04/05: all apply clean)
| # | diff | sha256 | files | what is removed | why |
|---|---|---|---|---|---|
| 01 | 01_flak_v43_REMOVE_LAND.diff | a29a86ec | 11, +2/-622 | FlakData lever (combat/flak loader, data/combat/flak_v43.json, tools/mini_m3_flak_*), battle_sim's two flak branches -> PD full damage (= OFF) | Costa A2 S-2026-10-11e "Flak is off and set aside" |
| 02 | 02_attack_land_v54_REMOVE_LAND.diff | 8dcd50fb | 7, +10/-40 | travel_v54 ATTACK_LAND flag + attack_land_on(); landing_reg_s() returns t_reg (= OFF) | stopgap made unneeded by shield_two_rate_v55 (Costa G10 30 Oct); PLAY_FLAGS already forced it false |
| 03 | 03_fire_lanes_v55_REMOVE_LAND.diff | a6de197e | 26, +12/-1119 | V55 arc guard (ai/fire_lanes_v55/, data json, tests/v55 test_firelane/test_nosuppress/print cost, verify block, OLDMODEL row); fire_lines_v551 OFF path = wish unchanged | Costa 31 Oct: replaced by the fire-line rule fire_lines_v551 |
| 04 | 04_flux_charge_REMOVE_LAND.diff | 3eb7432f | 10, +31/-67 | V35 soft-flux charge + flux refusal/overload silence (gun_mount, mount, nukes_v52, combat loader, model.json keys); test_noflux STATIC now allows no charge at all | V36.1 T06/D1: no flux in code; loader defaulted a MISSING key to TRUE (trap removed with the reader) |
| 05 | 05_orbital_slots_REMOVE_LAND.diff | e7f6e674 | 6, +7/-31 | V37 orbital slots/builder put-back (already a const false in code): actions.gd refuses orbital_* by name; economy orbital_retired true | V38.2: orbital slots retired; the data flag was already dead |
| 06 | 06_in_system_jumps_REMOVE_LAND.diff | 69c45bc3 | 8, +58/-584 | the V36 in_system_jumps put-back flag + the system map's jump preview (armed J, JumpDrive.plan footprint, click to confirm, armed overlay); J names the refusal; battle_sim refuses unless the micro-jump takes it (unchanged behaviour) | T06/D60 in-system jumps shelved; Costa OK 17:50Z to remove with the preview |
All are LAND. No PLAY_SAFE lines (each removes an OFF arm; nothing to switch back). swreg entries removed with each.

## The two jump tests (06)
- tests/operational/test_jump.gd: RETIRED to its shelved check, with the reason in its header: its V24 JumpDrive rule arms (clock, fleet, refusals, contact, determinism) only ran with the removed flag forced ON; the order now reaches only the micro-jump, which has its own rules and gauges. Kept: "the order is refused while in-system jumps are shelved" PASS; new control --self-test=open (micro-jump forced on) FAILs as it must. ci/verify.sh: the four old controls (contact/cooldown/formation/anywhere) replaced by `jump_selftest open`. Before the removal it was 4 FAIL / 13 in the cloud anyway (contact).
- tests/client/test_system_map.gd: PASS 53/53 under xvfb (base 54/54). The two preview arms ("the map previews a legal jump", "confirming the preview commits") are RETIRED with the preview; one new arm orders the destination through the sim the way the game takes it (the micro-jump) so s4 "the jump destination is drawn" and the jumpdest pick still PASS.

## Checks (cloud)
- Gauges: test_antifighter PASS (01); test_linesuppress 4/4, test_fireline2 identical to base (03); test_noflux 5/5 + red (04); test_orbital_def / test_planet_panel identical to base (05); test_jump / test_system_map above (06). Parse checks bad=0. Logs in each OFF/<row>/.
- Goldens: space battle hashes (tools/headless_battle.gd) base vs after: see HASHES below. FPS goldens (damage_table, hit_table, soldier_trace, flight_tape, boot_world, wave_schedule) cannot move: no file under fps/ or the desert data is touched by these six diffs.
- OLDMODEL: its V35/V36/V37/V54/V55 put-back replays lose these keys; the V35 HASH rows already FAIL in the cloud on base.

## HASHES (tools/headless_battle.gd -- --only=<fixture> --no-board, same cloud machine, review stack vs stack + 01-06)
| fixture | before | after |
|---|---|---|
| main | fee40aa11575cc5e | fee40aa11575cc5e |
| duel | ba0fea53a969de67 | ba0fea53a969de67 |
| screen | 54891dbd495068f4 | 54891dbd495068f4 |
| siege | 26a71919ac0bb714 | 26a71919ac0bb714 |
| tyrant | cac96c14ce671cca | cac96c14ce671cca |
| venator | f773769281205e39 | f773769281205e39 |
All six identical. traffic / fleets / live are recorded by their own tools, not headless_battle (not rerun here). Cloud hashes differ from the PC's golden.txt on both sides (cloud vs PC; compare before/after only).
