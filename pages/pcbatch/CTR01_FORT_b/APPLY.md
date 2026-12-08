# CTR01_FORT_b: apply on the PC (V68 fold). REPLACES CTR01_FORT (v1): apply this one only.
Changes since v1 (Claude1 rulings 8 Dec 12:28Z): a damaged turret keeps firing until 0 hp (no partial-disable state); Amalgam AI targets the
turrets (4 marked lines in director.gd + brain.gd); offset stays 2.75 m outward (Costa's review page: media/CTR01_FORT_before_after_v0.png).
Switch: fortturret_v68 (data/v68/fortturret.json, default false). Env REACH_FORTTURRET_V68=on|off beats the data flag.

## 1. New files (copy game/ over the source root)
- fps/v68/fortturret/loader.gd, fps/v68/fortturret/fortturret.gd
- data/v68/fortturret.json, data/v68/fortturret_hulls.json
- assets/c2/ctr01_v68/ CTR_01_intact/far/damaged/wreck.glb + PROVENANCE.md (Astra's files, unchanged; damaged.glb is now unused but kept)
- tests/v68/fortturret/probe_fort.gd

## 2. Five patched files (patched/ = full copies; orig/ = the V68 fold copy they were made from)
If your copy differs from orig/, paste only the lines marked "V68 FORTTURRET" (keep the file's own line endings):
- fps/v67/survival/surv.gd: 1 line after the survend attach line in _ready; ["fortturret", "FortTurretsV68"] in the summary list.
- fps/v58/vehdmg_v58.gd: 1 line first in damage(); 1 line in splash() after the VehNetV67.claim_splash return; 3 lines in soldier_round() after the elephantaa host_of line.
- fps/merge02/director.gd: 1 line in _enemies_of_build after the NET_V67 net_enemies line; 2 lines in target_by_id before `if tid == -1000:`.
- fps/merge02/brain.gd: 2 lines in _can_see before `if CrewV58.riding(e):`; 1 line in _perceive before `var checked := 0`.
- tests/operational/test_old_model.gd: 1 PUTBACK row after survcicada (force_v66 / reset).
Off cost: each hook returns at once when the game has no "fortturret_v68_node" meta (one has_meta per call).

## 3. Runs (Rim ON, desert play row; one Godot at a time)
Env for every row: REACH_DESERTRIM_V67=on REACH_SURVIVAL_V67=on
- ON:  REACH_FORTTURRET_V68=on  godot --path . --script res://tests/v68/fortturret/probe_fort.gd
       -> FORT-PLACE / GROUND / LOS / AITARGET / FIRE / AIR / DAMAGE / DAMAGE-LOW PASS, FORT: PASS
- OFF: (no env, data false)      ... probe_fort.gd -- --want=off -> FORT-OFF PASS
Reds (each must FAIL the named line), all with REACH_FORTTURRET_V68=on:
- -- --want=off                            -> FORT-OFF FAIL
- REACH_FORTTURRET_CONTROL=count3 | shift | center -> FORT-PLACE FAIL
- REACH_FORTTURRET_CONTROL=nofire          -> FORT-FIRE FAIL
- REACH_FORTTURRET_CONTROL=nodamage        -> FORT-DAMAGE FAIL
- REACH_FORTTURRET_CONTROL=quiet           -> FORT-DAMAGE-LOW FAIL (silent below 30% hp)
- REACH_FORTTURRET_CONTROL=noaitarget      -> FORT-AITARGET FAIL
- AIBUDGET (rule 11, the AI hooks are new): 100 soldiers, switch on vs off; each Amalgam soldier within 150 m checks at most 2 more targets per think.
- test_old_model.gd put-back row green.

## 4. Bats
V68 bats that ship it ON add: set REACH_FORTTURRET_V68=on (next to REACH_DESERTRIM_V67=on). Data default stays false.

## 5. Cloud stand-in (not part of the game)
cloud_tests/stub_game is a tiny Godot project with stub loaders. NEVER copy its files into the game.
  godot --headless --path cloud_tests/stub_game --script res://tests/v68/fortturret/fort_stand.gd -- --gate=off|place|fire|damage|los|walk|ai|hooks [--patched=<patched>/fps/v58/vehdmg_v58.gd]
