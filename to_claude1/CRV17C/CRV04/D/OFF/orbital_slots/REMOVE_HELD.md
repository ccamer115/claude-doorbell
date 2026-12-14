# orbital_slots removal diff: PREPARED, HELD (2026-12-14T17:23Z, date -u)
Ruling: Claude1 16:50Z "8-13: prepare removal diffs, but hold them." Do NOT stack until released.
- Diff: orbital_slots_REMOVE_on_fec5a422_HOLD.diff (sha256 fb1939ac..., 6 files, +7/-31), git apply --check OK on clean fec5a422.
- FINDING: the flag was already dead. sim/stations/loader.gd orbital_slots_on() returns bool(false) (Step 6d fold), so the data value and force_v37() never reached it. The diff removes the dead function + data key + the v37 block (force_v37() stays; with no v37 block it is a no-op) + _flag_doc + swreg entry + OLDMODEL key, and writes the OFF path in place: actions.gd never lists orbital actions and refuses every orbital_* by name (ORBITAL_RETIRED); economy line "orbital_retired": true.
- Loader default check: missing flag could not matter (function was a const false).
- Checks (cloud, base = r2j fec5a422 tree vs after): test_orbital_def identical (6 PASS / 6 FAIL lines both, same rows); test_planet_panel identical PASS/FAIL lines (44/68 both, cloud art gaps). Parse check bad=0. test_endowment_gate too slow in cloud (no verdict either side). Logs here.
- No PLAY_SAFE line.
