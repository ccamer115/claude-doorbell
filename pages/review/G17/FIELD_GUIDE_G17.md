# If something goes wrong tonight (G17): which switch to turn off (FINAL, 21:40Z)
Claude2, cloud, 13 Dec 2026 ~21:35Z. Replaces the 18:39Z guide: most of its switches are not in G17. Fiction: a video game.
How: add the line to the bat above the line that starts the game (or type it in the cmd window first), then restart. Each line below is in G17's PLAY_SAFE.bat.

| # | Symptom | Turn off (copy-paste) | Where | What you lose |
|---|---|---|---|---|
| 1 | Chin gun or gunner seat wrong (pilot can't fire what he should, seat can't be taken, Marines fight over it) | `set "REACH_CHINGUNNER_V70=off"` | each machine (host and joiner the same) | the chin gun goes back to the pilot |
| 2 | Wrecks sink, freeze, float or slide oddly | `set "REACH_WRECKDIG_V70=off"` | each machine | wrecks bounce again (old way) |
| 3 | Drawbridge model wrong, missing parts, can't get in, or fps drops near it | `set "REACH_DRBC12_V69=off"` (PLAY.bat sets it on) | each machine | back to the old Drawbridge model |
| 4 | Low / High setting misbehaves (it shows in PLAY: data/v69/gfxlevel.json is ON) | `set "REACH_GFXLEVEL_V69=off"` | each machine | the setting (hidden) |
| 5 | Bull shells kill aircraft too fast or too slow | `set "REACH_SHELLAIR_V70=off"` | host (and each machine for its own shots) | shells hardly hurt aircraft again |
| 6 | Engines shut off or won't restart | `set "REACH_ENGOFF_V70=off"` | each machine | hold-Ctrl engines off |
| 7 | LAN: shots or hits drawn wrong late in a long match | `set "REACH_NETRING_V70=off"` | both | the capped shot-id memory (grows all match again) |
| 8 | Fly-in freezes on the first play | `set "REACH_FLYIN_V69=off"` | each machine | the intro fly-in. The hitch fix (live in PLAY) has no switch of its own; `REACH_FLYIN_CONTROL=sweep` is only its test red, not for play |

The storm fix (`REACH_N18_V70`) is already OFF. If it isn't in the table: PLAY_SAFE.bat on both machines; if the problem goes away, turn items back on half at a time.
