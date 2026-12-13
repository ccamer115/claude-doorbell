# MONDAY LIST: everything parked, NOT_FOR_CUT or still owed after the 13 Dec 5 pm ET cut (CRV17 / CRV17B / CRV17C)
Claude2, cloud, 13 Dec 2026 ~17:55Z. Fiction: a video game. Sources: each item's README in /mnt/project-files/CRV17*/, I1 CUT_NOTES.md, I5 v2 stack. Sorted by risk to the demo (the highest first).
Risk: HIGH = the demo can break or a net/save bug can reach players; MED = an owed proof of a patch that is in the cut, or a known gap; LOW = cleanup, a feel call or a measurement only.

## HIGH
| # | Item | What is open | Owner / where | Next step |
|---|---|---|---|---|
| 1 | 6f unified damage call | Stopped at 14:19Z (Costa via Claude1 N18); partial 6f-1/6f-2 on branch `monday-6f` (6f/out/PARKED.md + bundle). | thread "Build the unified damage call (6f)" | Restart after the 21:00Z cut freeze, from RB-G1, per the N18 job file. |
| 2 | B2 full-HP one-snapshot kill (J10) | hp 100>0>100 inside one snapshot: the kill can be lost on a joiner. The repro gauge and 2 fix options are J10 (not for the cut). | J10 thread | Pick the option by net cost; build it behind a switch with its red. |
| 3 | E2 airhit claim | Tightened to what any gun can do. A weapon-aware check (the client sends its weapon id, the host checks class and raw against that row) is a protocol change. | CRV17C/E2 | Additive net message, with an OFF-identical path. |
| 4 | CRV17B 7/8 vstate | A JOINER sitting in the Elephant's roof AA seat is not in the vehnet seat table. Item 8 pose path is read but unproven (risk of fighting vehnet's interpolation). | CRV17B/7, /8 | Add the seat to the table; then a pair row. |
| 5 | Save files (risk only if the rule changes): migration question (REPO-01 L5, "no migration, ever") | E9 saveblobsha_v70 adds a hash to the main save blob (ON); "no backup" was refuted (atomic write + 3 rolling copies). I9: saves from b0b31650 and 8d973774 load on the whole stack, 8/8. A build-version mismatch is still refused by the locked rule; whether to ever migrate is PM/Costa's call, not built. | PM / Costa | Decide; if yes, versioned migration with a backup (E9 job text). |
| 6 | Laptop-proven boarding (CRV17B 14) | Coyote/Jackrabbit refuse E right after spawn ("Seat unavailable; stop / land first"), unproven: the spot tilt or a wheel ray is the likely cause. 14c prints WHY lines. If WHY shows a wheel miss on flat sand, it is a real game boarding bug. | CRV17B/14 (laptop rerun) | Read the WHY lines, then fix in the game behind a switch if real. |
| 7 | Windows DLL rebuilds | CRV17B 1 sightcast (reach_sight 1.1) and CRV17B 2 poseguard need Windows DLL builds. Until then both switches do nothing (an old DLL is refused or the guard isn't in it). Neither is live on main (no caller), so the risk is dormant. | laptop (C++ toolchain) | Build both DLLs per the READMEs; run the gauges with the DLLs. |

## MED (owed proof of a patch that is in the cut)
| # | Item | Owed row |
|---|---|---|
| 8 | CRV17 1/2/12 survremote, aatgt, noguns | AATGT pair row needs base turrets (cloud has none); run CRV17B/16 c2_pair.sh on the PC. brains._publish still leaves joiner proxies out of LOD/contacts (CRV17/1 note). |
| 9 | CRV17C A1 remotewatch, A2 beaconfirst, A3 heldtoken, A4 frozenfix | One real LAN pair row each: far-walking joiner (A1); host restart with a new address (A2, bat edit not run on Windows); REJOIN row on 2 machines (A3); host flying the Drawbridge as the joiner connects (A4). J9 covers rejoin x3 in the cloud. |
| 10 | CRV17C B2 respawnsync | accept_m 30 and hp_hold_s 2 are guesses; PC row: joiner jumps off something high far from base, respawns, fires at a soldier: no snap back. |
| 11 | CRV17C B3 lanhog | GPU row: joiner within 10 m of a host-driven Warthog for 60 s, 0 is_finite lines, fps near 134. |
| 12 | CRV17C B4 firebase auto turrets on the joiner | PARKED in the cloud (needs the Anvil art). |
| 13 | CRV17C E8 friendpack | A real friend build boots with the sidecar; PC bundle size and boot ms of the hash (cloud: about 3 ms per MB). |
| 14 | CRV17C F2 loadgate | Windowed desert boot: the load screen now waits for WFXWARM (cloud about 220 s; PC expected 53 s, unchanged). |
| 15 | CRV17C F4 farhitnow, F5 camcast, F11 jetkeep | PC checks: sniper hit rate at 350 m ON vs off (F4); ms saved per frame (F5); Z out of HOVER in a Lance while sliding (F11). |
| 16 | CRV17 14 fps3drec | Play PLAY.bat for about 10 s, then check heartbeat.log has `fps3d[`; set REACH_BUILD_SHA in the cut's bats. The joiner and LAN host were not run. |
| 17 | CRV17 3 reapcap, 5 seatshadow | A 3 h memory plateau (PC soak); the GPU cost of one more shadow caster. |
| 18 | CRV17 11 safecfg, 17 gm_password | A windowed run (safecfg); test_gmpanel.gd needs a real window. |
| 19 | CRV17B 13 hangarstrip | p13_bootmem census on the PC, windowed, Rim ON, with art. |
| 20 | CRV17B 15 boostfx | Laptop MP4 (720p, under 14 MB): Bombard, Moth and Drawbridge from directly behind, boost on vs off. BOOST_BURN 2.6 is the one number to tune. |
| 21 | CRV17B 10 poolwarm (= CRV17C I10) | First arrival of a pooled craft type builds 12-17 shader programs. Cloud windowed counts are slow and twice hit the watchdog under CPU contention, so the count is owed again (status in CRV17B/10). |
| 22 | CRV17C I2 PLAY_SAFE | The PC's own PLAY_SAFE.bat may differ from the sync copy: run playsafe_gate.py on it (`--fix` writes the missing lines). |
| 23 | Owed PC rows that the cloud can't judge (C1) | test_reqvar warthog_gauss and test_vehcrew rover: no art in the cloud; the PC rows stay owed. |

## LOW (parked choices, cleanup, feel calls)
| # | Item | What |
|---|---|---|
| 24 | G1 safebrains_v70 | DROPPED: same fix as A6 brainsafe_v70 (they conflict in brains.gd _rec). A6 is in the stack. G1's gauge and PLAY_SAFE lines can be kept. |
| 25 | E6 NOT_FOR_CUT_own_snapprev_alt | Use A6; don't fold E6's alternative. |
| 26 | B7 OPTION small-craft skid (data only) | Feel call (the README recommends ON per Costa 3 Dec "wrecks dig in and stay"). Also the B7 gauge needs tests/v70wreckdig/test_wreckdig.gd from the stack-check wreckdig_v70 step (not on 8d973774). |
| 27 | B5 off-desert 90 m/s floor | Should the old-model 90 m/s floor go off in the hangar and space too? Not in the demo's path. (The 50 m/s Drawbridge stall itself was ruled by Costa 17:34Z and is in the cut as dbstall50_v70.) |
| 28 | CRV17 12 cleanup | Remove the dead paths and matching ops left by noguns (bigger cleanup). |
| 29 | CRV17C F9 foldforce, F10 perid | Nothing calls force_off() yet, and no data row has the keys perid fixes: future-proofing only. |
| 30 | A5 / G3 reach_build.py, I2 PLAY_SAFE.bat | Not in the git tree: apply in the build tools / bats folder (the I5 stack can't carry them). |
| 31 | C2 switch-gap | 64 switches without a gauge or red; I12 covers 15. Owed low: lsstrip_v66, bfcamlag_v66 (PC jitter row), cobraground_v66, desstorm_calm_v66 (a look call). |
| 32 | Laptop/PC pair kit | AATGT, B4 and the turret rows all need base turrets/art: one PC pair session can clear #8, #9, #11 and #12 together. |
