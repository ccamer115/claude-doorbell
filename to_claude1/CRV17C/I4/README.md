# CRV17C I4: network opcode and id clash gate (the OP_UPLINK lesson), in precut.py

**Result:** there is a new cut gate, `tools/v70/cut/opclash.py`, and precut.py now runs it. The current stack has **no clash**. I checked 8d973774 + ALL_CRV17_CRV17B + CRV17C B2: 34 wire ids and 12 survnet ops, all unique, and every module's router passes its own ids. Both T_RESPAWN 45 (B2) and T_VSTATE 46 (CRV17B 7) are present and distinct. stack_table.txt has the full table.
- The "SURV ops 12-14" in the brief: only op 12 (OP_REQSPAWN, lanveh) exists in this stack. Ops 13-14 are not in any CRV17/17B/17C patch I can see. If they come with another branch (6f or the PC), the gate checks them at the cut.

## What the gate checks (`python3 tools/v70/cut/opclash.py --root <cut tree> [--table]`, exit 0 = PASS)
It reads every shipped .gd that does networking under fps/, sim/ and client/. It skips tests/ and tools/, and mammoth_floor's T_GROUND tile kinds are not net ids.
- **DUP:** one number has two names in one space. The spaces are wire types (the first byte, all modules) and survnet ops (the second byte under T_SURV 37, including modules that build survnet packets with `_buf(OP_..)`, such as lanveh). The same name with the same number in two files is an alias, which is OK.
- **REUSE:** one name has two numbers.
- **LITERAL:** a bare number in an `_on_packet` dispatch (`t == 45`, `op == 12`) that belongs to another module that has its own `_on_packet` is a FAIL. Routing for a module without a router (world routes respawnsync's 45) is listed as a note.
- **ROUTE:** each module's `_on_packet` entry guard (the first `if ...: return`) must let through every T_ it defines. This catches a new vehnet id that the `t < T_VMAP or t > T_VVIEW` range drops (CRV17B 7 widened it for 46; the gate checks that every time).
- **Switch:** on by default. `REACH_OPCLASH_V70=off` skips it, and is the red control.
- **precut.py (CRV17B 17):** it runs opclash on the same tree after the import checks. A clash is a FAIL, and build_sha.txt is not written. **Apply this patch after CRV17B/17** (it edits tools/v70/cut/precut.py, which 17 adds).

## Gauge: tests/v70opclash/opclash_gauge.py (measured in the cloud)
It copies the tree's 9 real net scripts into temp trees and plants one clash in each tree:

| case | planted clash | ON |
|---|---|---|
| good | none | PASS |
| dupwire | T_UPLINK 37, which is T_SURV's number | DUP |
| dupop | OP_UPLINK 12, which is OP_REQSPAWN's number | DUP |
| reuse | T_FOO 50 and 51 | REUSE |
| route | vehnet T_VNEW 47, guard not widened | ROUTE |
| literal | another module answers `t == 40` (T_SNAP) | LITERAL |

- **ON: every case behaves as expected.** `OPCLASH-G PASS`.
- **Red (`REACH_OPCLASH_V70=off`): all 5 planted trees pass.** `OPCLASH-G FAIL`.
- CRV17B 17's own gauge g17_precut.py still passes with the hook in place.

## Files
I4_opclash_gate.patch (opclash.py, the precut.py hook and the gauge; APPLY CHECK OK on this tree = 8d973774 + CRV17 + CRV17B 3-6 + 17 + CRV17C), README.md, gauge_on_lines.txt, red_off_lines.txt, stack_table.txt, SHA256.txt.
