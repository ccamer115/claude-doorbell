# strike_v69: ON (data flip only, base PC main fec5a422), written 2026-12-14T14:39Z
What it is: Costa's player-called missile and orbital strikes (10 Dec 11:44Z/11:47Z; 11:50Z card: designator gun on key 3). It was landed OFF, with no reason in its data comment except "every number is a first guess for Costa's tuning pass".
Change: data/v69/strike.json flag false -> true + comment (diff 983c021a). No code change.
Checks on fec5a422, cloud, desert survival (logs filtered to verdict + SCRIPT ERROR lines):
- unit gauge tests/v69strike/unit.gd: PASS; red --control=unitred FAIL (UNIT-HOLD, DRIFT, SIGHT).
- in-game tests/v69strike/game.gd with the data default (ON): key PASS, hold PASS, credits PASS. Red REACH_STRIKE_CONTROL=nohold on hold: FAIL (HOLD-SHORT, LOCK, COOL).
- PLAY_SAFE arm REACH_STRIKE_V69=off: arm off PASS (no node, key 3 does nothing, no Uplink row); key arm FAILS (KEY-RAISE) = the switch really turns it off.
- SCRIPT ERROR sites with ON = the same set as OFF (rifle.gd:298/96, vehicle_v58.gd:197, arms_v58.gd:345, dropship controller.gd:114: cloud placeholder models). Strike adds no new error site.
- LAN: the Q6 pair soak ran strikes in both arms (REACH_STRIKE_V69=on): each own strike = 1 death + 1 respawn on every peer (Q6/logs).
PLAY_SAFE line: set "REACH_STRIKE_V69=off"
Owed on the PC: boot_world golden re-record (ON adds the StrikeV69 node); no frame row (only a node while the designator is up, plus the strike FX on a call). Tuning numbers stay first guesses for Costa's pass.
