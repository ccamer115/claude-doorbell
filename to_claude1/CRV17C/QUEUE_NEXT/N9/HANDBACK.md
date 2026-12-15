# N9 dropcmp_v70: handback (Claude2, cloud thread Clear red items; REFILL24 N9). Fiction: a video game.

Tree: /root/w/n9, base d75ba7e0 (v7c), commit f7d46285. Diff: N9_on_v7c.diff (`git diff d75ba7e0 HEAD --binary`),
sha256 af93de834346eccd891e7afa9baa86398ebb224ceb18ea091e27ee62c4c76aa0. 7 files:
data/v70/dropcmp.json, data/v70/swreg.json, docs/v70_switches.md, fps/actors/dropship/controller.gd,
fps/v70/dropcmp/dropcmp.gd, tests/v70dropcmp/g_dropcmp.gd, tests/v70dropcmp/run.sh.

## What the bug actually did
- Line: controller.gd cp66_clear, `if g != null and g.get("desert_v66") == from.y - h < reach: return false`.
- Blame: commit 126285e7 (the cdd5b0f4 import) changed `g.get("desert_v66") == true and from.y - h < reach` into the chained form.
- GDScript (Godot 4.7.2) does not chain comparisons: == and < are one precedence level, left to right, so it is
  `(desert_v66 == (from.y - h)) < reach`. Checked headless on 4.7.2:
  - desert_v66 true/false: `bool == float` -> runtime SCRIPT ERROR "Invalid operands 'bool' and 'float' in operator '=='".
  - parent without desert_v66 (get() = null): `null == float` = false, then `bool < float` -> SCRIPT ERROR (operator '<').
  - A literal bool on the left is even a parse error; here g.get() is a Variant, so it compiles and fails at run time.
  - The error aborts cp66_clear, which hands back its typed default `false`.
- So the old line never computed anything: whenever both rays had found open air, cp66_clear said "not open air" on every
  map (desert, hangar, anywhere), and printed one SCRIPT ERROR per call.
- The brief's red ("desert + below-reach returns the wrong branch") is NOT what happens: desert + below reach is the one case
  where the broken line gives the right answer (blocked). The wrong cases are desert + above reach and every non-desert case
  (blocked, should be open air).
- Reach: only when bombardlag_v67 is OFF (FCTL67.lag_on() false returns FCTL67.open_air first). bombardlag_v67 is true in
  data/v67/flightctl.json, so default play and the goldens never run this line.

## Intended rule (clear, not guessed)
The doc line above cp66_clear ("the desert's own ground (no collider far from the player) not within reach either"), the
pre-126285e7 code, and FCTL67.open_air (`par.get("desert_v66") == true` ... `p.y - height_at < margin`) all say:
blocked = on the desert AND hull centre height over the desert ground < reach. Implemented as
`desert == true and dy < reach` (dropcmp.gd ground_raw on).
Deviation from the brief's literal `bool(g.get("desert_v66")) and ...`: `bool(null)` is itself a script error in Godot 4
("Nonexistent 'bool' constructor", checked on 4.7.2), and parents without the var exist (tests/labs), so I used `== true`
(the original code's form). Same answer for every bool value.

## Switch
- data/v70/dropcmp.json flags.dropcmp_v70 = true; reader fps/v70/dropcmp/dropcmp.gd on() (SwReadV70 pattern as deadstop;
  env REACH_DROPCMP_V70=on|off wins) + generated V70 header.
- controller.gd: `DropCmpV70.blocks(g.get("desert_v66"), from.y - h, reach)`. Off = the old expression verbatim inside
  ground_raw (same script error); blocks() reads the aborted call (null) as blocked, which is exactly the old cp66_clear
  result (false). Same log line text too (location differs: dropcmp.gd instead of controller.gd).
- swreg entry dropcmp_v70 (owner "Claude2 (cloud thread Clear red items; REFILL24 N9)", born 70, default true, expires 73,
  gauge tests/v70dropcmp/run.sh, red line run.sh:4, files incl. controller.gd). Round-trip was byte-identical before editing.

## Gauge tests/v70dropcmp (needs no imported project)
`GODOT=<bin> bash tests/v70dropcmp/run.sh`, exit 0 = ON PASS and off FAIL.
- ON: D-BELOW (desert, 5 m < 20) blocks; D-ABOVE (desert, 300 m) no; N-BELOW / N-ABOVE (desert false) no; N-NULL (no var) no;
  WIRE (cp66_clear source calls DropCmpV70.blocks) -> RESULT PASS.
- Red REACH_DROPCMP_V70=off: D-ABOVE N-BELOW N-ABOVE N-NULL FAIL (D-BELOW passes both ways, see above) -> RESULT FAIL.
- run.sh: DROPCMP GAUGE PASS, exit 0 (run before and after import).

## What the player sees
Default (bombardlag_v67 on): nothing changes; the line is not reached.
With REACH_BOMBARDLAG_V67=off: before, cp66_clear never said "open air", so every craft movement tick slid the 4-box stand-in
(the costly path bombardlag_v67 was made to avoid: 40-88 ms Bombard frames near the ground, here at every height) plus a SCRIPT ERROR per call
in the log, and the CRV17C F6 sweepfast shortcut (controller.gd:597) never fired. After: high over the desert and on the
non-desert maps with nothing within reach of the rays, the craft moves straight (open air), as intended before 126285e7;
low over the desert it still slides the stand-in. Near the ground the stand-in still does real collision, unchanged.

## Goldens
flight_tape cannot move: the golden runner sets no REACH_BOMBARDLAG_V67, data has bombardlag_v67 true, so cp66_clear returns
FCTL67.open_air before the changed line. Tried `GOLDEN_DIRECT=1 ... run_golden.py check --tests flight_tape` after copying
the j4 rig (gitignored files, no .godot) and --import: NOTRUN, the craft model caches are missing (e.g. Barukaza_Chopper_R5.glb,
"D77_Pelican_AIR01_R4_UNSC maintenance trim.png": only their .import files exist in j4 too; j4 relies on its .godot/imported,
which I was told not to copy). -> PC row: run flight_tape check on base and on N9 (expect identical).

## Gates (on the N9 tree, bat = N1 PLAY_SAFE copy + `set "REACH_DROPCMP_V70=off"`, saved as PLAY_SAFE_11273cdc_v7c.bat so
the swdoc input line does not move)
swreg GREEN; exledger GREEN; covmap GREEN (290 switches, 0 red); gaugecov PASS; comdrift PASS; u5scan GREEN; growscan GREEN;
lint_skip TESTSKIP PASS; swdoc write -> check GREEN; hdr check GREEN (hdr write touched only dropcmp.gd);
dupkeys RED with the 2 known rows (values.wait_s and its pair), none new, none naming dropcmp.
swdoc doc diff also carries the N1 bat's hovercamlock line (MISSING -> off line), because the bat given is the N1 copy.

## Notes
- Godot runs left untracked *.gd.uid files across the tree (plus the gitignored rig and .godot); none committed, none deleted.
- PLAY_SAFE line: see PLAY_SAFE_N9_lines.txt.
