# X6 reconnect / rejoin matrix on the real pair: 12 cells, 3 failures found and fixed (Claude2 cloud, 15 Dec ~10:30Z)

**Result:** 9 of 12 cells passed on today's stack. The other 3 failed and now pass, each behind its own switch, ON, with a PLAY_SAFE off line and a red seen failing:
- **join/vehicle:** riderback_v70 fixes a ghost seat.
- **join/dead:** deathskeep_v70 fixes 3 false deaths after a rejoin.
- **host/lobby:** lobbylost_v70 fixes about 11 minutes of "host still loading?" retries.

**Rig:**
- Real two-process ENet pair on 127.0.0.1: a host, plus a headless joiner with the shipped SURVIVAL_JOIN.bat env.
- Tree: 40c89b29 + v7d + Q3/S6 + byeonce + envread + flyineta (cloud; stand-in art).
- **Joiner link drop:** the host calls `peer_disconnect_now()` on the joiner. There is no REFUSE, so it looks like a Wi-Fi drop.
- **Host drop:** the host process kills itself with `OS.kill`. There is no bye and no close, so it looks like a crash or a pulled cable.

## The matrix (expected vs measured)

| who drops | at | expected | before | now |
|:--|:--|:--|:--|:--|
| joiner | lobby | back in the lobby, at most a short "joining again" panel | back 3.3 s; panel said "lost the host **while it loads**: joining again (#1)" (wrong story) | back 3.3 s, panel "lost the host: joining again (#1 of 4)" PASS |
| joiner | load | back, same game, no panel | back 3.0 s PASS | same |
| joiner | fly-in | back, same body (net id) | back 3.0 s, same id PASS | same |
| joiner | ground | back, same body | back 3.0 s, same id PASS | same |
| joiner | vehicle (Falcon door gun) | back in the same seat on both machines | **FAIL**: joiner still in seat 8 / gun on its own screen, host listed no rider (ghost seat; the host's body for it stood beside the craft) | riderback: joiner claims the seat again, host lists it (XM-SEAT PASS) |
| joiner | dead | back, alive, death count unchanged | **FAIL**: host death count reset to 0, so deathsync showed the joiner **3 false deaths** ("the host's copy of me died (3)") | deathskeep: count kept (1 -> 1), no false death (XM-ALIVE + XM-JDEATH PASS) |
| host | lobby | joiner told the host is gone, stops within about 1 min | **FAIL**: EARLYJOIN "host still loading?" retries, **695 s** (20 tries) | lobbylost: 4 tries, then "lost the host: no answer after 4 tries" at **48 s** (XM-GONE PASS) |
| host | load | told, stops | autorejoin gives up at about 45 s, "the host closed the game" PASS | same |
| host | fly-in | told, stops | 45 s PASS | same |
| host | ground | told, stops | 45 s PASS | same |
| host | vehicle | told, stops | 45 s PASS | same |
| host | dead | told, stops | 46 s PASS | same |

On every cell, no SCRIPT ERROR appears after the event (XM-ERR rows) on either side.

## The fixes (all ON; PLAY_SAFE lines after FLYINETA)
1. **riderback_v70** (`REACH_RIDERBACK_V70=off`).
   - What it does: vehnet._join_tick notices a re-welcome (a new session id) while the joiner still holds a seat. It then sends the normal T_VSEAT claim for that seat and role again.
   - The host accepts it (the seat was freed at the drop), or refuses it, and then the normal refusal path takes the joiner out.
   - Files: fps/v70/riderback/, data/v70/riderback.json, and one tick line plus a preload in fps/v67/vehnet/vehnet.gd.
2. **deathskeep_v70** (`REACH_DEATHSKEEP_V70=off`).
   - What it does: the held record keeps `deaths` and `hits_taken`, and world._rejoin gives them back.
   - Before, world._rejoin built a fresh remote dict without them. deathsync_v70 sends the count in 2 bits, so 1 -> 0 read as +3.
   - Files: fps/v70/deathskeep/, data/v70/deathskeep.json, and two lines plus a preload in fps/v67/net/world.gd.
3. **lobbylost_v70** (`REACH_LOBBYLOST_V70=off`).
   - Who it applies to: a lobby joiner that was already **welcomed** and then loses its host, not "game is full" and not "too fast".
   - What it does: each retry gets the same 8 s connect cut that autorejoin uses, there are at most `lobby_tries` (4, GUESS = autorejoin's count) tries, and then a final panel.
   - A joiner that was never welcomed (the host really is still loading) keeps the old EARLYJOIN rule.
   - Files: fps/v70/lobbylost/, data/v70/lobbylost.json, and 3 hooks plus a preload in fps/v67/net/session.gd.

## Checks
- **Gauge:** `GODOT=... sh tests/v70xmatrix/run.sh [lobbylost|riderback|deathskeep|all]` runs one real pair ON and one with the switch off, about 5 min per switch.
  - riderback and deathskeep: GREEN, and the off row FAILs (gauge_all_run1.txt).
  - lobbylost: GREEN on run 2 (gauge_lobbylost_run2.txt). Run 1 failed ON only because the harness limit counted from "welcomed" and the busy box took about 4 min to reach the event. The limit now counts from the drop (harness-only commit).
  - Off rows: XM-SEAT FAIL "riders {}"; XM-JDEATH FAIL "1 at the drop, 2 at the end"; XM-GONE FAIL still retrying at 150 s.
- **Any cell:** `bash tests/v70xmatrix/xm_pair.sh <label> <port> XM_WHO=join|host XM_AT=lobby|load|flyin|ground|vehicle|dead [XM_LIMIT_S=n]`. Row logs for every run are in rows/.
- **Gates (gates.log):** all green. one_damage shows the old aa.gd:242 only. dupkeys caught `tries` (it is autorejoin's key), so I renamed it to `lobby_tries`.

## Not fixed (noted)
- **Host-crash wording:** after a host crash in game the joiner reads "the host closed the game". "Lost the host" would be truer, but g_autorejoin AR5 expects these words, so I left them.
- **vehnet _unride:668:** the engine error `!v.is_finite()` fires when a rider leaves. It is pre-existing and appears in old runs too.
- **Owed:** a two-machine LAN row (pull the laptop's cable in a seat / when dead / in the lobby). Cloud timings are not PC timings.

## Where
- **Diff:** `x6_on_flyineta.diff` (sha 8242adba), on the W1 flyineta diff. The chain is 40c89b29 + v7d + Q3/S6 + byeonce + envread + flyineta. Tree /root/w/m40 branch v7dq, 4 commits 580d8adc..58411d0f.
- **Bat:** `PLAY_SAFE_40c89b29_v7d_q3_s6_byeonce_flyineta_x6.bat` (sha 51c297a7) = the W1 bat plus 3 lines (CRLF).
