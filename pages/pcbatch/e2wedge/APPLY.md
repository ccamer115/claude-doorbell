# E2WEDGE (edges lane, 9 Dec 2026 ~22:00Z). New switch e2wedge_v68, OFF by default. Not for tonight's V68. Fiction: a video game.

## Why (PC row e2s1, run 3, EDGES_LOGS_1640\run3\run3_e2s1.log)
26 player set-downs, all in the 'wedge' zone. Note: the SETDOWN line's `at` is AFTER the pop and `moved` is in WORLD axes, so the body was really
at `at - moved`. 24 of 26 were a crouched body perched on the upper console screen's front-bottom lip (base piece t1_29: x 1.25-2.45, lip at
y 5.149 z -10.919, overhanging the lower console by 11 cm) or its -x end, which stands 0.2 m above the slot fill's mouth (top 4.945): the height of a
body's lower sphere. The body rides up onto the lip, sinks 2-4 cm into the screen and its leaning edge cylinder (e2_console_corner_2), and unstick
pops it out. Cloud lab: a crouched capsule at those poses overlaps exactly t1_29 + that cylinder. Same answer whether the desert E2 sits at yaw 0 or 31.
Not explained in the cloud (2 of 26, walks 243 and 255: near the wedge centre at feet 5.18) and 1 standing (walk 65: head in the -x ceiling notch).
The new WHO line names what they overlap on the PC.

## Fix (walk-only layer 512, shots pass, nothing drawn changes)
data/v68/edgecaps/vulture_e2wedge_v68.json, read as an add-on of vulture_v68.json only when edgecaps_v68 AND e2wedge_v68 are on:
- e2wedge_console_skirt: the console front (x 1.25-3.1) becomes one upright face at the lip line z -10.919 from the floor up to the lip. No overhang,
  no ledge, no upward-facing edge low on a body.
- e2wedge_slot_landing: over the slot fill (x 0.7-1.25) the front rises to the lip height 5.149 and the top runs to the cockpit floor (5.2 at
  z -11.4), meeting the screen's -x end face as an inside corner.
- fps/v68/edgecaps/edgecaps.gd: walk_fix / walk_caps now apply add-on files behind their own switch (ADDONS = {"vulture_v68": ["e2wedge_v68"]}).
  Switch off = exactly today's walk floor. No hook change (the 2 aboard.gd lines stay as they are). edgecaps.json NOT shipped: an absent flag reads
  false, so the switch is OFF until a row sets REACH_E2WEDGE_V68=on (or the fold adds "e2wedge_v68": true to edgecaps.json flags).
- Tests: probe_e2_68.gd counts the add-on in WALK (112 with it on), expects its t1_28-anchored entry refused in REFUSE, prints
  `E2EDGE68 E2WEDGE: ...` and fails the verdict if the switch is on and the 2 pieces aren't in. sdwatch_68.gd prints a `SETDOWN n WHO:` line after
  every SETDOWN line: pre-pop pose and offset in the craft frame, capsule height, and every shape the capsule overlaps (body/shape, layer, box).

## Apply (on x_pcbatch; x_v68fold2 untouched)
1. Back up the 3 files it replaces to a LOCAL folder outside OneDrive (e.g. Installation 00\Experiments\backup\E2WEDGE_pre\):
   fps\v68\edgecaps\edgecaps.gd, tests\v68\edgecaps\probe_e2_68.gd, tests\v68\edgecaps\sdwatch_68.gd.
2. Check the bases (sha256), stop if any differs and send the sha:
   | file | base sha256 (first 16) |
   |---|---|
   | fps/v68/edgecaps/edgecaps.gd | f5b764df888ec626 |
   | tests/v68/edgecaps/probe_e2_68.gd | eea2cd664293df1d (E2HOLD_FIX1) |
   | tests/v68/edgecaps/sdwatch_68.gd | d1ddad70240f8f1a (E2HOLD_FIX1) |
   | data/v68/edgecaps/vulture_v68.json (read, not replaced) | cb514fd8722ad766 |
   | assets/v66/ffx02/trebuchet_e2/trebuchet_e2-collision.json (read) | 69eb44ca7e246f99 |
3. Copy tree\ over x_pcbatch. New sha256 (full list in SHA256.txt):
   | file | sha256 (first 16) |
   |---|---|
   | fps/v68/edgecaps/edgecaps.gd | 0fe2a63354309502 |
   | data/v68/edgecaps/vulture_e2wedge_v68.json (new) | a36bdab3d7217bf5 |
   | tests/v68/edgecaps/probe_e2_68.gd | 2aa1d70a53832894 |
   | tests/v68/edgecaps/sdwatch_68.gd | 57a6e3242ae0e9a6 |
4. Put back: copy the 3 backed-up files back and delete data\v68\edgecaps\vulture_e2wedge_v68.json.

## Rows (desert rows = the e2s1 command line, REACH_E2HOLD_LOG=1, REACH_PARKHOLD_V68=on, REACH_ABOARDCRUSH_V68=on, watchdog 30 min each)
| row | mode | REACH_E2WEDGE_V68 | expect |
|---|---|---|---|
| w0 | bare yaw=31 (1 min) | on | E2EDGE68 PASS, WALK 112/112, `E2WEDGE: ... 2 expected, 2 found`, REFUSE ok, set-downs 0 |
| w1 | desert (e2s1) | on | E2EDGE68 PASS: SETDOWNS player in the verdict zones 0 (run 3: 26), E2WEDGE 2 found, ROUTES 23/23 both, LOCK 0, SWEEP 0 |
| w2 (red) | desert (e2s1) | off | FAIL: wedge set-downs > 0 again (as run 3), each now with a WHO line |
| w3 (red) | bare yaw=31 (1 min) | on, add-on file moved aside for the row | FAIL (exit 1): `E2WEDGE: ... file absent ... 0 found` |
Send back: from w1 and w2 the SETDOWNS line, the E2WEDGE line, the verdict line, and every SETDOWN + WHO line (w2's first 12 is enough); w0/w3 verdict lines.
GUESS: if w1 still shows wedge set-downs, the WHO lines say what holds the body (that is the point of them); send them as they are.

## Cloud (Godot 4.7.2 stub, real aboard.gd/edgecaps.gd/unstick.gd, stand-in controller)
bare yaw 0 and 31, switch on and off: all PASS (on: WALK 112/112, REFUSE ok; off: 110/110), ROUTES 23/23 both heights, LOCK 0 of 29, SWEEP 0 of 964,
JAMB34C 0, set-downs 0. A first skirt shape (79.5 deg face from z -10.70) made a new lock at (2.75, 4.0, -10.41) (a 0.69 m slot to the seat front)
and was dropped. The stand-in body never pins at the lip, on or off (the PC's real game does): the red has to come from the PC (w2).
Summaries in cloud\.
