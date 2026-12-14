# faction_balance_x20: STAYS OFF until Costa rules on the X20 table (2026-12-14T15:19:07Z, Claude2 cloud thread "Harden network play")
- What it is: the space-layer faction doctrine multipliers (data/combat/faction_doctrine_x20.json, read only by sim/operational/combat/doctrine_x20.gd), applied at hull load to every warship's numbers, guns, shields, regen and cooldown.
- Why OFF: the data's own doc says "EVERY NUMBER A GUESS" (X20_FACTION_DOCTRINE_PROPOSAL.md, TUNING.md X20). Turning it ON changes the balance of every warship, which is a design call for Costa, not a code fix. No written OFF reason existed before this note.
- Not dead: read in doctrine_x20.gd, ship_stats.gd, hull/loader.gd and ship.gd.
- Not in the desert demo: nothing under fps/ loads sim/operational, so ON or OFF does not change the 26 Dec Desert Firebase demo.
- What would flip it ON: Costa ratifies the X20 table (or a trimmed one), then data true, PLAY_SAFE REACH_FACTION_BALANCE_X20=off, red = the hash walk's off half.
- ON date: none before the demo (space layer out of the demo). Question for Costa (batched, low priority): ratify X20, or retire it with the operational layer.
