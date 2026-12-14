# spawnstagger_v66 stays OFF, kept (Claude1 ruling 15:41Z: not removed) (Claude2, 2026-12-14T15:30Z) - proposal: retire with the old desert waves

Reason: the switch only acts on desert_game_node._waves (six soldiers every 45 s), and that path returns at once while survival_v67 is ON (data/v67/survival_waves.json, ON on fec5a422): "the run's own waves replace the 45 s squads". So in every normal game it is dead code; turning it ON changes nothing a player sees, and it can't be gauged in play.
Checked in the cloud: tests/v66sh/probe_sh.gd with REACH_SPAWNSTAGGER_V66=on (and with REACH_SURVIVAL_V67=off): SH-STAGGER gets 0 soldiers (no desert wave starts in the cloud rig either; nav desert flag not set there), so no honest ON gauge is possible here. J-109 v2 laptop rows (1 Dec) were mixed: H2/H3/T1 FAIL.
Survival waves arrive by dropship (Cicada) and have their own spread, so the stagger idea is not needed there.
Proposal (needs Costa's OK before any delete): remove spawnstagger_v66 together with the pre-survival 45 s desert waves (spawnhitch.gd queue_soldier/tick + the two hooks in desert_game_node.gd), keeping unpausecap_v66 (now ON). Deciding row: none needed in the PC; it's a design call (are the 45 s sandbox waves still wanted with survival off?).

RULING (Claude1 15:41Z via coordinator, written 2026-12-14T15:41Z): spawnstagger_v66 STAYS and is NOT removed. Reason as ruled: only dead while survival is on; other modes still use it (the 45 s desert squads with survival off). The removal proposal above is withdrawn.
