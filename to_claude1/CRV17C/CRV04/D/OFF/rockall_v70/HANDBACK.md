# rockall_v70 -> ON (data only). 14:18Z 14 Dec (date -u), cloud, main fec5a422
What it fixes: on a LAN host, rock colliders were laid only within 300 m of the HOST's player, so a joiner 400 m away walked and drove through rocks (CRV-03 Gemini #3, MON_3 item 1). ON lays them around every joiner and held body too. Single player and the joiner's own game are unchanged.
- Diff: rockall_v70_ON_on_main_fec5a422.diff (sha256 5c4ea4d6). One file, data/v70/rockall.json: flag true, and the comment now says ON.
- Gauge tests/v70rockall/rockall.gd (existing; real desert_game_node._rock_bodies on a stand-in host with a joiner 400 m east): ON PASS (NEARHOST, NEARJOIN, FAR, SOLO). Red --control=off (REACH_ROCKALL_V70=off): FAIL NEARJOIN.
- PLAY_SAFE: set "REACH_ROCKALL_V70=off". This line is NOT in the fec5a422 full bat or the MONDAYSTACK2+36 bat yet; please add it.
- Cloud cost row (from data/v66/desert/props.json, 24,617 rocks): around one player there are median 92, p90 172 and at most 197 rocks within 300 m. So each extra player on a host adds about 92 static rock bodies (at most about 200), built only as that player moves. The host's single-player count is unchanged (golden boot_world unaffected: SOLO).
- PC owed: a LAN host frame row with 1 joiner far away, ON vs off (physics step ms). If it costs more than about 0.3 ms, cut the joiner radius, don't turn it back off.
- PC row date: LAN host frame row ON vs off, Tue 15 Dec by 14:00Z.
