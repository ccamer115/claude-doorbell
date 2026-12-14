# flak_v43 removal diff: PREPARED, HELD (2026-12-14T17:12Z, date -u)
Ruling: Claude1 16:50Z (COORD_COSTA_ASKS_RULINGS.md) "8-13: prepare removal diffs, but hold them." Do NOT stack until Costa/Claude1 release it.
- Diff: flak_v43_REMOVE_on_fec5a422_HOLD.diff (sha256 75fcf811..., 11 files, +2/-622), git apply --check OK on clean fec5a422.
- What goes: sim/operational/combat/flak/loader.gd (class_name FlakData), data/combat/flak_v43.json, tools/mini_m3_flak_*, swreg entry; battle_sim.gd's two FlakData branches collapse to the OFF path (dmg = p.spec.damage = V42, PD full damage). test_antifighter flak print removed; craft/loader.gd comment.
- Loader default check: FlakData missing flag -> false (on() reads flags.get(FLAG,false)), so removing the data file can never turn it ON; removal = today's OFF behaviour exactly.
- Checks: test_antifighter PASS after the diff (antifighter_after.log). Parse check of all changed scripts bad=0 (after --import refresh). No other reference to FlakData remains.
- Space battle sim only; not in the desert demo. No PLAY_SAFE line (nothing to switch back).
