# seatshadow_v70: ON (data flip only, base PC main fec5a422), written 2026-12-14T14:33Z
What it is: Perf68 shadowcut_v68 turns off shadows of parts past shadow_cut_m (60 m) from the camera. It was meant to spare the vehicle the player sits in, but it read possession "current", which does not exist, so the player's own vehicle lost its shadow like any other. seatshadow_v70 reads possession.seat instead (fps/v68/perf68/perf68_node.gd:123).
Why it was OFF: landed false on main cb14c736 while the 13 Dec 16:56Z ruling said ON, waiting on a frame row.
Change: data/v70/seatshadow.json flag false -> true + comment (diff e99229ad, 2 lines). No code change.
Gauge tests/v70seatshadow/seatshadow.gd (reads the data default): ON = PASS (MINE keeps its shadow, OTHER cut, FOOT cut after getting out). Red env REACH_SEATSHADOW_V70=off = FAIL MINE (gauge_red.log). Before the flip the same gauge FAILED on fec5a422 data (it expects ON): the shipped gauge was red on main.
Frame cost (GUESS, not measured; cloud has no GPU): only parts of the player's own vehicle that are more than 60 m from the camera keep a shadow, so only very long hulls (Mammoth, Bastion, Elephant) can change; on foot nothing changes.
PLAY_SAFE line: set "REACH_SEATSHADOW_V70=off"
PC row owed (decides if it stays ON): G200 desert, seated in the Mammoth driver seat, 60 s, frame time on vs REACH_SEATSHADOW_V70=off. Revert = the PLAY_SAFE line.
