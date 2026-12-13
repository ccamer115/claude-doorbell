# Known open risks for Sunday's six-player LAN test (13 Dec, from the LAN handoffs and RESULT files up to lan_15c, 03:40Z)
Ordered by how likely Costa hits them. "Watch" = what to look for on Sunday.

1. **Joiners still can't reliably get into vehicles (HIGH).** lan_15c greens (22:07-22:19Z, contended): Bull rider refused "no available door row"; Falcon driver refused "too far from the vehicle"; door gun refused "seat taken" (host's own squad took it first); VH-VISIBLE own -1 (joiner's own vehicle not tracked); DS-HOSTBODY / DS-EXIT 27-78 m off. Door-gun ride + follow + drawn shots DO pass. Watch: joiner boards a vehicle, does the host see them in it, can they get out where they are.
2. **Vehicle follow/drive reds pre-date the rebuild (HIGH).** veh_pair FOLLOW (p95 6.5 m), DRIVE, REFUSE, SMOOTH red on main and old code; the Bull never moves in gauge runs, so the 5.6 rubber-band fix is unproven. lan_16 (not run yet) splits harness from real bugs. Watch: joiner driving looks jumpy or snaps back on the host's screen.
3. **Wire protocol change (HIGH if mixed).** lan_15c moves the protocol to 8-10. Any PC on LAN_READY_0629 or older can't join the new cut (the beacon skips other builds silently). Every PC runs the same build folder.
4. **Firewall / network profile (MEDIUM).** Game UDP 24567 + host finder UDP 24568 (port+1 broadcast). Friends' PCs never ran it: Windows prompt or a Public network blocks the finder. Fix: SETUP_FIREWALL.bat as admin, network = Private; fallback = type the host code.
5. **Pressing Join before the host has loaded (MEDIUM).** earlyjoin_v69 re-joins, but lan_09 proved an early joiner could sit unwelcomed. Rule: host loads first, then friends press Join.
6. **Host must press Start (MEDIUM).** Lobby Start button or /start in chat; nothing begins until then.
7. **NET-REJOIN broken (MEDIUM).** Rejoin lands ~79 m from where the player stood (regressed after lan_05). Watch: someone who drops and rejoins appears somewhere else.
8. **NET-PAUSE host, NET-HIT host red (LOW-MEDIUM).** Pause with joiners in, and the hit-claim path, are red in gauges (old). Don't pause the host mid-match.
9. **Joiner pad purchases (MEDIUM).** G-PAD red on lan_11/13 (joiner buys, stays on foot); fix rides in lan_15c/11b, not yet green on the PC. Watch: friend buys at a pad, does the vehicle appear and can they get in.
10. **SIX-BRAIN flaky / target.gd:158 Nil error (LOW).** Squad AI picks near zero in some runs; 59 SCRIPT ERRORs on the host in one lan_11 arm. Watch: squads standing still.
11. **Laptop / friend PC load (MEDIUM).** Joiner peak 3.1-3.3 GB (memgate over its 2 GB budget); laptop 15.4 GB with little free ran ~55 fps on 12 Dec. Storm stutter is laptop-side (fps lane). Close browsers on joiners.
12. **Never run six real players (MEDIUM).** Six-player holds were one PC, headless, scripted; the 20-minute hold and the real-LAN laptop smoke never ran. Sunday is the first real six.
13. **Overlay can't delete files (LOW).** land-turrets-4 deleted files that stay in the V69 base pck; check at cut (runbook step 2).
14. **Host name tag (LOW).** Host's own tag was empty on joiners until RB-G7 (in lan_15c). If 15c doesn't land, the host shows no name.
15. **PLAY_SAFE is single player only.** There is no LAN "safe" bat; if LAN fails, fall back to single player (R-T30-20) or the LAN_READY_0629 build on every PC.
16. **Rule conflict to settle:** plan R-T30-10 and Costa's 12 Dec card dropped PLAY_SAFE; project rule 8 (11 Dec) and the coordinator still ask for it. Shipped anyway (harmless, boot check counts only non-off lines).
