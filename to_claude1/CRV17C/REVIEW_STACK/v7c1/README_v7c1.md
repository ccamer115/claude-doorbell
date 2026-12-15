# REVIEW_STACK v7c.1 (O6, refill 25), 15 Dec ~06:20Z, cloud. Fiction: a video game.
v7c.1 = v7c + N6 dupkeys declare (547c1e2b) + N1 (c0c46555: M1 swman on v7c + hovercamlock off line + buyold gauge + docs/v70_pc_rows.tsv) + swdoc regen.
Base for refill 25 O1-O5 batches.

Files:
- REVIEW_STACK_v7c1_on_v7c.diff (f9fa8764, 10 files): apply on v7c (11273cdc + a9510084).
- REVIEW_STACK_v6v7c1_on_11273cdc.diff (9555b331): combined on plain PC main 11273cdc. Clean-apply test: git archive 11273cdc + this diff == v7c.1 tree, 0 differences.
- PLAY_SAFE_11273cdc_v7c1.bat (48dd39d6) = N1's bat unchanged (v7c bat + hovercamlock off line + rem). New bat per cut; v7c bat 0dc2c56b frozen.

About "547c1e2b-b": not needed. 547c1e2b already declares values.wait_s with data/v70/autorejoin.json added
(diff line 17-25). Measured: fresh git archive of v7c = DUPKEYS RED 2 (pool_max, wait_s); + 547c1e2b = DUPKEYS RESULT GREEN.
GATES_v7c erratum: v7c said dupkeys GREEN; it was RED. My gate script read the rc (dupkeys exits 0 on RED). Fixed: re_gates.sh now flags any "RESULT RED" text.

Checks (gates_summary_v7c1.txt):
- Godot playsafe_gate on the N1 bat: PLAYSAFE RESULT GREEN, 281 switches, 0 failing, 0 missing lines (playsafe_gate_godot_N1bat.txt, --godot, imported rig tree).
- All gates GREEN incl. dupkeys, swdoc (after regen), hdr, gaugecov, testskip. verstamp/offaudit are not in v7c (they land in v7d).
- buyold gauge PASS. Game code unchanged from v7c (docs, data/v70/dupkeys.json, swreg, tests, tools only): golden = v7c (5/6 SAME, boot_world +35 as GATES_v7c).
- N6 note 3 for GATES_v7c: boot_world also moves positions: the Drawbridge fly-in Pelican start drops y 6,876 -> 4,027 m (flyinalt, intended) and stallreview moves x/z. "+35" counts nodes only.
