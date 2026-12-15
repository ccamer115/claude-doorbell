# I7: squadreturn_v70 code delete, for Costa's OK (REFILL 19, 2026-12-15T04:16Z, cloud)
**Not applied to the stack. Lands only on Costa's OK (rule 14).** Costa said no to squadreturn; it has been OFF since PC main 11273cdc, marked "REMOVE by Mon 28 Dec". squadhold_v70 (Costa 23:20Z 14 Dec) replaces it.

Base: PC main 11273cdc + REVIEW_STACK v6v7 combined (35c1a255) = v7b stack HEAD, rebuilt in the cloud (fec5a422 + MAIN diffs cdd5b0f4, e7219965, 9eafa8af, 11273cdc + v6v7).
Diff: **I7_squadreturn_DELETE_on_11273cdc_v6v7b.diff** (sha256 dc654f31...): 10 files, +11 / -249. `git apply --check` is clean on v7b.
Bat: **PLAY_SAFE_11273cdc_v7_bat_patch.diff** (sha256 23c9930b...): drops `set "REACH_SQUADRETURN_V70=off"` (line 549) and changes the line 546 comment. The bat lives outside the tree, so it is a separate patch. The PC bat PLAY_SAFE_11273cdc_PC.bat has the same line: remove it there too.
Where the code still lives after this: PC main 11273cdc and every earlier build, plus the v7b stack before this diff.

## Per item
| # | file / function | lines | change | why it goes |
|---|---|---|---|---|
| 1 | fps/v70/squadreturn/squadreturn.gd (on, _doc, value, tick + stats) | 103 | delete | The whole switch module. Its tick() returns on its first line while OFF, so it is dead weight on every squad tick. |
| 2 | fps/v58/squad_v58.gd line 430, the `squadreturn.gd`.tick(self, dt) hook | 1 | delete the line | The only caller. The squadhold hook on the next line stays. |
| 3 | data/v70/squadreturn.json | 10 | delete | Its flag is false and nothing else reads it. |
| 4 | tests/v70squadreturn/ri_squadreturn.gd + run.sh | 102 + 14 | delete | The gauge of the removed switch. Its red would have nothing to switch. |
| 5 | data/v70/swreg.json, squadreturn_v70 entry | 11 | delete (parse + dump indent=1; round trip byte-identical first) | The register must not list a gone switch. |
| 6 | data/v70/removed_flags.json | +6 | add squadreturn_v70 {was: false} | The rmflag gate now fails if anyone brings the flag back. |
| 7 | data/v70/squadhold.json _comment | 1 | "(OFF; its code delete waits for Costa's OK)" becomes "(removed, I7)" | Keeps the doc true. |
| 8 | docs/v70_switches.md | +3 / -4 | swdoc write (counts 1027 -> 1026, the row, desert_v66 test count +58 -> +57) | swdoc check GREEN needs it. |
| 9 | docs/v70_coverage.md | -2 rows, 1 edited | hand edit of the squadreturn rows only | Its counts are already stale on v7b (231 vs 260 switches). A full covmap write would add ~100 unrelated rows, so the stack thread should run that at its next cut. |
On the PC also delete any untracked .uid files left in fps/v70/squadreturn/ and tests/v70squadreturn/ (the cloud import made one).

## Gates (base v7b vs v7b + this diff, same cloud tree and bat; logs/gates_base, logs/gates_delete)
All the same verdict, with counts one lower where the switch is counted:
- swreg GREEN / GREEN; dupkeys GREEN / GREEN; exledger GREEN 511 / 511; growscan GREEN / GREEN; u5scan GREEN / GREEN; deadcode PASS 0 unreferenced / PASS; perspath GREEN; opclash PASS.
- playsafe GREEN 253 / 252; batdead (batenv readers) GREEN / GREEN; flagdoc GREEN 253 / 252; gaugecov PASS 240 / 239; comdrift PASS 1026 / 1025.
- hdr GREEN 0 of 228 / 0 of 227; swdoc GREEN / GREEN (after item 8); covmap GREEN 260 / 259 switches, 0 red.
- rmflag PASS / PASS, and the red (--control=reader) FAILs on both.
(swdoc and hdr need --playsafe pointed at a bat named PLAY_SAFE_11273cdc_v7.bat.)

## Goldens
wave_schedule PASS on base and with the delete. boot_world, flight_tape, hit_table, damage_table and soldier_trace did **not run** in this cloud tree, on base or delete alike: the art stand-ins (Seraph, Scarab, Cicada, soldier glbs) and nav bins aren't here (logs/golden_*.txt). **Owed:** one golden run on the stack thread's rig (the GATES_v7b rig) or the PC.
Expected: identical. While OFF, item 1's tick() returns before touching anything (no nodes, no RNG, no state). The goldens strip REACH_* env, so they run it OFF.

Fiction: a video game.
