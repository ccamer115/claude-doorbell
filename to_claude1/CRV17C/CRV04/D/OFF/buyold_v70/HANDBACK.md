# buyold_v70: STAYS OFF, with a written reason (no code change). 14:16Z 14 Dec (date -u), cloud, main fec5a422
- The backlog lists it as "0 code refs, likely dead". It is NOT dead. data/v58/req.json rows "Warthog (old)" (line ~51) and "Mongoose (old)" (line ~77) carry "flag": "buyold_v70", and fps/v58/req/cfg.gd:53/57 reads any row's flag generically (V58.flag(d.flag)). That is why a name grep finds no reader.
- It is an INVERTED switch: OFF is the new behaviour. Costa, 13 Dec, said "the buy menu shows and spawns old vehicles", so the old cards were hidden. PLAY_SAFE sets REACH_BUYOLD_V70=on to bring the old cards back. Turning it ON in data would undo Costa's ruling.
- Reason to stay OFF: Costa's 13 Dec buy-menu ruling (req.json _buy_v70_doc).
- Retirement date: the first build Costa plays with buynew_v70 ON (swreg note CRV04 D4). After that, delete the 2 old card rows and the flag line in req.json (data only, about 52 lines), and move the PLAY_SAFE line. The removal waits on his OK. Nothing changed now.

## Go-ON / decide date (Claude1 ask 14:21Z)
- It never goes ON: it is inverted, so ON brings back the cards Costa asked to hide. The decision is to REMOVE it.
- Deciding row: Costa's first play of a cut with buynew_v70 ON (tonight's 14 Dec cut). Check: the buy menu shows Coyote + Jackrabbit and no "(old)" card, and both spawn. PC check row: PC_ROW BUYMENU_NEW in tests/v58 req stubs, or just the eye check in his play.
- Date: Tue 15 Dec. If the play passes, the removal diff (2 card rows + flag + PLAY_SAFE line) lands with the 15 Dec cut. Latest removal: Wed 16 Dec (friend build).

## Missing-flag trap for the planned removal (15:07Z 14 Dec, date -u)
- req cfg.gd reads card-row flags through V58.flag, where a MISSING flag reads ON. Removing only the flag line would bring the old cards back. The planned removal deletes the 2 old card rows together with the flag, so nothing is left to read it. Never land a flag-only removal.
