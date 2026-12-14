# REMOVALS_SPACE_STACK rebased on PC main cdd5b0f4 (PC red item 1, 14 Dec 2026)

Base: cdd5b0f4 = fec5a422 + MAIN_fec5a422_to_cdd5b0f4.diff (801163e7). Apply in order 01 -> 06 with `git apply --binary`. Each applies clean on the one before it (checked on a clean cdd5b0f4 archive). What and why: ../REMOVALS_SPACE_STACK.md (unchanged; Costa OK 17:50Z; the code stays in fec5a422 and every earlier build, and cdd5b0f4 is tagged pre-space-removal on the PC).

| # | diff | sha256 prefix |
|---|---|---|
| 01 | 01_flak_v43_REMOVE_LAND_on_cdd5b0f4.diff | see SHA256.txt |
| 02 | 02_attack_land_v54_REMOVE_LAND_on_cdd5b0f4.diff | |
| 03 | 03_fire_lanes_v55_REMOVE_LAND_on_cdd5b0f4.diff | |
| 04 | 04_flux_charge_REMOVE_LAND_on_cdd5b0f4.diff | |
| 05 | 05_orbital_slots_REMOVE_LAND_on_cdd5b0f4.diff | |
| 06 | 06_in_system_jumps_REMOVE_LAND_on_cdd5b0f4.diff | |

## What changed against the review-stack versions
- 02 attack_land_v54: cdd5b0f4 already removed attack_jump_v53/v54 (FOLD e225efee, 0eef002a), so I merged by hand: travel_v54.json, the travel_v54 loader PLAY_FLAGS, test_old_model's V54 put-back row, and the swreg entry. test_sw2d_fold drops its attack_land check, and its count goes 122 -> 121 (comment updated).
- 05 orbital_slots: swreg hand merge (cdd5b0f4 had already dropped oobmissile_v66 next to it).
- 01 flak_v43, a fix the stack version missed: test_old_model's PUTBACK row `flak_v43` still pointed at the deleted sim/operational/combat/flak/loader.gd. That row is removed now.

## Checks (cloud, cdd5b0f4 tree + 01-06)
- Parse check: bad=0 after --import. swreg.py check: GREEN.
- test_sw2d_fold: checked=121 failed=0. test_jump: 1/1 PASS (the shelved check). test_system_map: 53/53 PASS. test_noflux: 5/5. test_linesuppress: 4/4. test_antifighter: 5/5.
- test_orbital_def (FAILED 5/11) and test_planet_panel (66/110 FAILED, hangs) give **identical rows on cdd5b0f4 base**. These cloud-only failures were already there and are not caused by the removals (same as on the stack).
- Space hashes (tools/headless_battle.gd -- --only=<fx> --no-board), after 01-06 on cdd5b0f4, compared with the stack before/after values (all six identical):

| fixture | stack before = after | cdd5b0f4 + 01-06 |
|---|---|---|
| main | fee40aa11575cc5e | fee40aa11575cc5e |
| duel | ba0fea53a969de67 | ba0fea53a969de67 |
| screen | 54891dbd495068f4 | 54891dbd495068f4 |
| siege | 26a71919ac0bb714 | 26a71919ac0bb714 |
| tyrant | cac96c14ce671cca | cac96c14ce671cca |
| venator | f773769281205e39 | f773769281205e39 |

- Red: test_jump `--self-test=open` (a shelved jump order taken anyway) must FAIL: see logs/.
