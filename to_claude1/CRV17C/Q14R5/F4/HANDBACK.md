# F4: E6 findings on 11273cdc (cloud, 15 Dec ~00:25Z)
Base: 11273cdc (fec5a422 -> cdd5b0f4 -> e7219965 -> 9eafa8af -> MAIN_9eafa8af_to_11273cdc). PC bat: PLAY_SAFE_11273cdc_PC.bat (sha 325c9bf8).

| E6 finding | status on 11273cdc |
|---|---|
| 1 drbfan_v70 ON with no frame number (Costa's frame rule) | STANDS, PC row owed. The cloud can't measure it: the fan glbs and C12 art are not in the cloud tree. Row: PC fly-in, real Drawbridge C12, the same seed, REACH_DRBFAN_V70=on vs off, 3 runs each, median ms/frame over the hover + chase window (ri_drbfan.gd --want=on / --want=off with its --hold timing aid). Expected (a guess): under 0.3 ms, from four shader meshes and one transform per fan per frame. The swreg note now says this. |
| 2 drbfan swreg entry lists only the json | FIXED: F4_drbfan_swreg_on_11273cdc.diff (swreg only: files = data, binding.gd, dropship controller, crash hulldmg + mgr, drbc12.gd; note = frame row owed). Gates on 11273cdc + diff: swreg GREEN; swdoc and hdr GREEN with the PC bat (named PLAY_SAFE.bat). |
| 3 no 9eafa8af bat in the mailbox | CLOSED (the PC bat is in RED/in/MAIN_11273cdc). |
| 4 PC headers vs the v4 bat | CLOSED (the PC bat was right; hdr 0/188 stale). |
| 5 squadreturn_v70 OFF (Costa said no) | CLOSED: Costa turned it down at 23:20Z, and that ruling covers the removal. The LAN quit thread removes it in the squadhold diff for v6. Nothing for me to do. |
| minor: OFF_BACKLOG packsign row says "Mon 15 Dec" | 15 Dec is a Tuesday. Left to the table owner. |
| minor: swdoc stamps the bat's FILE NAME into the doc | The doc only matches when the bat is literally named PLAY_SAFE.bat (with PLAY_SAFE_11273cdc_PC.bat, check reads RED). Run swdoc/hdr with a copy named PLAY_SAFE.bat. Noted, no change. |
