# COBRAFIX v7.3: the v7.2 board anchor made unique (Claude1, 10 Dec 2026)

Fiction: a video game. Same as v7.2, with one change to the patcher.

The v7.2 --check failed on the real v5 probe: `seats[0].boards[0]` matched twice. The second match is v4's debug print, `print("COBRA v4 board point: anchor %s (seats[0].boards[0] %s) ..." ...)`.
v7.3 anchors on the `var ba = ... v.seats[0].boards[0]` line only and swaps it there. The debug print keeps printing seats[0].boards[0] as it did.

## Order on the PC
BADGER_R10, then COBRAFIX v5, then `python tools\patch_cobrafix_v6.py <src>`, then `python tools\patch_cobrafix_v7.py <src> --check` (want "check OK (board, aim, noback, railtarget)"), then the same without --check.
Rows run with REACH_SURVIVAL_V67=off.

## Checked in the cloud (no rerun, as asked)
- **v5-shaped probe**, with v4's debug print added, a gate before `var UL`, and CRLF line endings: --check OK, it applies (board, aim, noback, railtarget), and a second run prints "already applied". The patched file is in mock/.
- **Plain fold2 probe:** applies.
- **Patched file:** `godot --check-only` exits 0 with no errors.
- **Rows:** see v7.2's APPLY.md and cloud results. Rail target 440 m at +120°, the closed-loop aim converges, and BOARD, LOCK, HOLD and UNLOCK PASS.
