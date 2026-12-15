# REFILL 35 (15 Dec 09:45Z) — under the coordinator filter: playtest notes / demo-critical (LAN, smoothness, perf) / G22 PC-row prep only. Base v7e (+v7f queue). Same rules (ON, PLAY_SAFE, gauge+red; no claims without measurement; timing = PC row).
AA1. n09/n10 (Trebuchet + small MAD flyers stick on terrain, camera pans down, explodes): status of X7/W2 repro; if no repro in the cloud, write the PC repro row with the exact inputs and a recorder so a quiet PC run gives the cause.
AA2. Cold-load sweep (generalises S5): scan every craft/weapon/effect scene for large inline loads on FIRST USE (the 12 MB pelican77 skin was 1.03 s): list scenes over 2 MB or loads over 20 ms at first use, and preload the top ones at the load screen (killwarm pattern), switch, red.
AA3. Frame hitch hunt on a 10-minute 140-soldier fight with perfmon_v70: every frame over 33 ms attributed to a system; top 3 fixes behind switches.
AA4. Allocation churn: per-frame allocation audit (Variant/Array/Dictionary creation) in the same fight; top 5 allocators, fix the top 2 behind switches with ms saved.
AA5. Draw-call budget at demo scale (Firebase + 140 soldiers + a wave + 3 craft): measure, top 3 cuts, nothing that changes the look (Costa: smoothness first, no visual loss).
AA6. Host network budget: snapshot bytes/s per joiner and total at 6 players with the real wave; confirm it fits a Wi-Fi LAN and name the first limit hit.
AA7. Load time at 6 players cold/warm: where do the first 25 s go (the SAFE pair showed 25 s); top 3 cuts without stutter.
AA8. G22 PC-row prep: collect every owed PC row (MF1-MF3, C27, SYSTICK A/B, SN1-SN4, C29, C30, W8-1, CS1-CS2, W7 look, AIBUDGET-200) into ONE ordered runner list with minutes each and a stop-on-first-fail rule so the PC runner can work unattended.
