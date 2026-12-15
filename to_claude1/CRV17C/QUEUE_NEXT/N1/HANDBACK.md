# N1: the M1 manual's findings closed, on v7c (15 Dec, cloud)
Base: PC main 11273cdc + REVIEW_STACK_v6v7c_on_11273cdc.diff (a9510084) = v7c. Nothing deleted.
- N1_on_v7c.diff (sha256 c0c46555...): M1 (switch manual tool, re-based on v7c) + N1, 9 files. Use this one on v7c.
- N1_only_on_v7c_plus_M1.diff (e7fca5a0...): N1 alone, for a tree that already has M1.
- PLAY_SAFE_11273cdc_v7c_N1.bat (48dd39d6...) + PLAY_SAFE_v7c_N1_bat.patch: the v7c bat plus 2 lines (the bat lives outside the tree).

## What changed
1. **hovercamlock_v70**: PLAY_SAFE off line added, `set "REACH_HOVERCAMLOCK_V70=off"`, with a rem, after COCKPITAIM. The reader is fps/v67/flightctl/flightctl.gd flag(): env off wins, and it is not in FOLDED. Off gives V67S4b mouse-Y hover pitch. Its gauge red already uses that env (tests/v70hovercam).
2. **drbc12pit_v70**: no off line, on purpose. The bat's own rem at line 283 says why: off brings back the see-through Drawbridge, and it is read only while drbc12_v69 is ON, which is OFF in data. swman now reads a bat line `rem NAME (flag): no off line on purpose ...` as a written exemption and shows it. A rem without those words still counts as MISSING (selftest red).
3. **buyold_v70 gauge**: tests/v70buyold (g_buyold.gd + run.sh), registered in swreg (gauge, red, note: it is an inverted switch and OFF is the shipped state).
   - Run (on the imported v7b+J4 tree): data-off arm PASS (warthog and mongoose cards absent, 4 plain rows present); env-on arm PASS.
   - Reds: want-on without env FAIL; want-off with env on FAIL. `BUYOLD GAUGE PASS`.
4. **PC row for every switch**: docs/v70_pc_rows.tsv covers 296 v70 switches. It is seeded by tools/v70/swman/pcrows_seed.py and hand-kept after that, and swman reads it with --pcrows. The rule, first match wins:
   1. the K4 unattended run step: 24 switches;
   2. the OFF backlog's PC status: 6;
   3. a PC_ROW file: 2;
   4. the PC full v70 tier row (verify.sh --v70 with real art, owed by K1): 109;
   5. otherwise "cloud gauge only, no PC-only need named": 155.

   NONE: 0.
5. **swdoc** written at v7c with the N1 bat, so docs/v70_switches.md is GREEN (it was stale against v7c).

## Manual counts now (v7c, N1 bat)
- 296 v70 switches in data, 290 of them ON.
- ON with no PLAY_SAFE line: 0 (it was 2).
- Written exemption: 1 (drbc12pit).
- No gauge: 0 (it was 1).
- PC row named: 141; cloud gauge only: 155.

## Gates on the v7c+M1+N1 tree
GREEN or PASS: swman check and selftest, swdoc check, swreg check, exledger 511/0, covmap 289/0 red, gaugecov 270 ok, comdrift, u5scan, lint_skip (testskip). The red controls are the swman selftest (stale manual, changed line, new switch, rem without the words) and buyold's two reds.
Not run: playsafe_gate with Godot, because this v7c tree has no import. The PC or the stack thread should run `playsafe_gate.py . PLAY_SAFE_11273cdc_v7c_N1.bat` for the hovercamlock line.

## For the stack thread
Land N1_on_v7c.diff and swap in the N1 bat at the next cut. After that, add `swman.py check . --playsafe <bat> --pcrows docs/v70_pc_rows.tsv` to ci/verify.sh --v70 (one line).

## Found on plain v7c (not N1's): DUPKEYS RESULT RED, 2 rows
- values.pool_max is a NEW duplicate in data/v70/hotalloc.json and data/v70/longrun.json. Declare it in data/v70/dupkeys.json.
- values.wait_s now also appears in data/v70/autorejoin.json. Look again and re-declare.

It is the same RED before N1 (checked at v7c HEAD without N1). The v7c gates listed dupkeys GREEN, so these came with the late v7c items (hotalloc, longrun, autorejoin). Over to the stack thread.
