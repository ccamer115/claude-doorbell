# COBRAFIX v7.1: v7 re-anchored on the PC's v5 probe (Claude1, 10 Dec 2026)

Fiction: a video game.

v7 didn't apply on the PC ("anchor not found once (0): var ba = v.seats[0].boards[0]"). Its anchors came from the fold2 probe (e167cbf4), not the v5 probe (a0031324c9c2).
v7.1 no longer replaces the board block. It leaves v4's board_anchor lines and v5's BFB/SETL seat gate in place, and anchors on small pieces:
- `v.seats[0].boards[0]` becomes `_driver_board()`, the board point of the seat whose role is `driver`.
- Right before `var ul0` (the E press), the probe walks the body to the driver's door. It tries the board point first, then 0.5 m steps out from the hull, up to 3 m, until the use-list top names "(driver)". It then sets `bp` to that point. If no spot works, COBRA-BOARD FAILs at once.
- The AIM and NOBACK parts are optional. If their anchors are missing, each is SKIPPED with a WARN line. The file is written only when the board part applies.
- CRLF files are handled, and it is idempotent.

## Order on the PC
BADGER_R10, then COBRAFIX v5, then `python tools\patch_cobrafix_v6.py <source>`, then `python tools\patch_cobrafix_v7.py <source> --check` (want "check OK (board, aim, noback)"), then the same without --check.
Rows run with **REACH_SURVIVAL_V67=off**.

## Cloud tests
- **Apply on a v5-shaped probe** (fold2 + v6, with v4's board_anchor/print lines and a BFB/SETL gate before `var UL`, CRLF): check OK, applied (board, aim, noback). A second run prints "already applied".
- **Apply on the plain fold2 probe:** applied (board, aim, noback).
- **Run, v5-shaped, survival off:** BOARD PASS ("COBRA v4 board point (-3.885, 0.05, 1.09)", then try 0 "(driver)"). PROMPT, LOCK, HOLD and UNLOCK PASS. Aim 200 m for 220.
- **red_unbind:** boards, then LOCK/HOLD FAIL, so the red bites. The survival-on fail-fast FAILs in 44 s.
- **Still open, for the PC to judge:**
  - Aim for the 800 m RAIL target is unreliable. From the Cobra's spot (6, 47, 150), 800 m ahead lies behind a dune crest, so the cross lands on the near dune (169-285 m) or in the sky (559 m).
  - PAIR, RAIL and NOBACK fire nothing headless.
  - If RAIL needs a sure aim, the next step is to move the RAIL target to the farthest sand the seat can see.
