# CTR01-FORT: apply on the PC (V68 fold)
Switch: fortturret_v68 (data/v68/fortturret.json, default false). Env REACH_FORTTURRET_V68=on|off beats the data flag.

## 1. New files (copy game/ over the source root)
- fps/v68/fortturret/loader.gd, fps/v68/fortturret/fortturret.gd
- data/v68/fortturret.json, data/v68/fortturret_hulls.json
- assets/c2/ctr01_v68/ CTR_01_intact/far/damaged/wreck.glb + PROVENANCE.md (Astra's files, unchanged)
- tests/v68/fortturret/probe_fort.gd

## 2. Three patched files (patched/ = full copies; orig/ = the V68 fold copy they were made from)
If your copy differs from orig/, paste only the lines marked "V68 FORTTURRET":
- fps/v67/survival/surv.gd: 1 line after the survend attach line in _ready; ["fortturret", "FortTurretsV68"] added to the summary list (~line 711).
- fps/v58/vehdmg_v58.gd: 1 line first in damage(); 1 line in splash() after the VehNetV67.claim_splash return; 3 lines in soldier_round() after the elephantaa host_of line.
- tests/operational/test_old_model.gd: 1 PUTBACK row after survcicada (force_v66 / reset).
Laptop .gd files are CRLF: keep the file's own line endings when pasting.

## 3. Runs (Rim ON, desert play row; one Godot at a time)
Env for every row: REACH_DESERTRIM_V67=on REACH_SURVIVAL_V67=on
- ON:  REACH_FORTTURRET_V68=on  godot --path . --script res://tests/v68/fortturret/probe_fort.gd     -> FORT-PLACE/GROUND/LOS/FIRE/AIR/DAMAGE PASS, FORT: PASS
- OFF: (no env, data false)      ... probe_fort.gd -- --want=off                                     -> FORT-OFF PASS
Reds (each must FAIL the named line):
- REACH_FORTTURRET_V68=on ... -- --want=off                    -> FORT-OFF FAIL
- REACH_FORTTURRET_V68=on REACH_FORTTURRET_CONTROL=count3      -> FORT-PLACE FAIL (3 turrets)
- REACH_FORTTURRET_V68=on REACH_FORTTURRET_CONTROL=shift       -> FORT-PLACE FAIL (6 m off)
- REACH_FORTTURRET_V68=on REACH_FORTTURRET_CONTROL=center      -> FORT-PLACE FAIL (clips the corner post/walkways)
- REACH_FORTTURRET_V68=on REACH_FORTTURRET_CONTROL=nofire      -> FORT-FIRE FAIL
- REACH_FORTTURRET_V68=on REACH_FORTTURRET_CONTROL=nodamage    -> FORT-DAMAGE FAIL
Also: test_old_model.gd put-back row runs green; AIBUDGET not needed (no AI added; turrets are scripted).

## 4. Bats
V68 bats that ship it ON add: set REACH_FORTTURRET_V68=on (next to REACH_DESERTRIM_V67=on). Data default stays false.

## 5. Cloud stand-in (not part of the game)
cloud_tests/stub_game is a tiny Godot project with stub loaders. NEVER copy its files into the game. Run:
  godot --headless --path cloud_tests/stub_game --script res://tests/v68/fortturret/fort_stand.gd -- --gate=off|place|fire|damage|los|walk|hooks [--patched=<path>]
