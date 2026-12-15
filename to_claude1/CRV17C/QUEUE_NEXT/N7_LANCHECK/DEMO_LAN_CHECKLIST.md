# N7: 26 Dec demo, pieces not yet proven on a real LAN pair (cheapest test + owner each)
Claude2 cloud, 15 Dec ~06:40Z. Base: v7c (PC main 11273cdc + REVIEW_STACK v6 + v7a/b/c), plus v7d items (L3, L4, L7, I4, J8, M4) where they matter. Fiction: a video game.

## What "proven" means here
- **2M** = two machines on a real LAN (PC host + laptop joiner, real art, Windows, real Wi-Fi/Ethernet). This is the only level that counts for the demo.
- **CP** = cloud pair: two or more Godot processes with real ENet over 127.0.0.1, Linux, stand-in art. It catches logic bugs. It does not catch adapters, firewall, Wi-Fi jitter, Windows DLLs, real art or real frame time.
- Demo bar (CRV-05 reviews, both): survival on Desert Firebase, **PC host + 6 LAN joiners, 200 live soldiers**, hours long.

**Last 2M evidence found:** the 12 Dec LAN smoke on pck aef96143. JOIN, link and vehicle table PASS. The joiner turret count was MISMATCHED (0+2 vs 3+2, order race).
I found **no result file** on sync (0385612) or in /mnt/project-files for:
- the 13 Dec 15-min PC + laptop dry run (N18 item 3);
- MONDAYSTACK2 PC_ROWS 1-7;
- Q27 block C (C1-C13).

Every 2M row below is "not found", not "failed". If the PC or laptop ran any of them, tick them off from those logs.
**Largest ever pair:** host + 3 joiners (R2F rejoin soak, cloud). **6 joiners: never run, at any level.**

## The checklist (worst risk first)
Owner key:
- PC = Claude1 PC runner.
- LAP = the laptop thread (joiner side).
- 2M = both together, one session.
- CL-<thread> = a cloud thread, for a CP pre-check that costs nothing on the machines.

| # | Demo piece | Proof today | Cheapest test that proves it | Owner |
|---|---|---|---|---|
| 1 | **6 joiners at once** (lobby fill, seat 7, snapshots, bandwidth, host frame time) | none (max 3 joiners, cloud) | CP first: host + 6 headless joiners on one box, 10 min survival. Log host frame p95, bytes/s per joiner, T_SNAPPART <= 1,200 B. Then 2M: PC host + laptop running 1 windowed + 2 headless joiners + 3 headless joiners on the PC itself (6 total) for 20 min | CL-N4 rehearsal script ("Clear red items" thread, claimed 05:33Z), then PC+LAP |
| 2 | **Host frame time with 200 soldiers + joiners** (C20 cap: only I1 C20_SOLDIERCAP_V2 -Apply unlocks 200) | PC alone only (C20 row owed); never with joiners | In the #1 2M session, after C20 -Apply: perfmon readout p95/p99 + hitches for 10 min with 6 joiners vs 0. One number pair | PC |
| 3 | **Join over the real LAN card** (lanpick + lanonecard rebind, lanbind, firewall Private/Public, proto 10, same build) | 2M 12 Dec (old build); lanonecard only CP (the J3 owner disputes bind-one-card) | 2M: laptop on Wi-Fi joins the PC host on v7c; read the host "bound" line and the joiner's beacon list. Repeat once with the laptop's network set to Public: expect a clear message, not silence | PC+LAP (Q27 C6 + K4 "lanonecard LAN row") |
| 4 | **Joiner load and first minute** (load screen, hostgone/hostbye, holdwalk during the host fly-in, focus menu on frame 1) | CP (J60 windowed joiner ~140 s on llvmpipe); 2M none | 2M: time join-to-play on the laptop (windowed); joiner walks during the host's fly-in (Q27 C11). Open Costa Q: Esc menu on the joiner's first frame | LAP |
| 5 | **Wi-Fi jitter and loss** (netclock min-RTT, cmdbudget, inputbudget, netinterest dead-band, B2 snap under loss) | CP with synthetic RTT/loss only | 2M: laptop on Wi-Fi sprints 30 s, drives a Warthog 60 s, and is shot at; count snap-backs (Q27 C5, MONDAYSTACK2 row 5). Host perfmon "peer N ms loss %" line gives the real RTT | LAP |
| 6 | **Joiner hits, kills, kill feed, points** (6f-7 claims, killcredit ON, killfeednet, o2hit, salvo/airclaim) | CP (kf_pair, PAIRSOAK, o2hit); 2M none | 2M: joiner kills 5 grunts with AR then BR, throws a frag, fires a Scorpion shell; check feed rows and points on both screens (MONDAYSTACK2 rows 2-3, 7) | PC+LAP |
| 7 | **Joiner death and respawn** (deathsync flags, respawnonce, respawnauth, lifecount, own-strike death, bomb, crash) | CP PASS (deathsync, respawnonce, J10); 2M none | 2M: joiner dies 4 ways (high jump, vehicle crash, Dragonfly bomb, own orbital strike): 1 death each, respawn at base (MONDAYSTACK2 rows 1, 6; Q27 C4) | PC+LAP |
| 8 | **Joiner vehicle buys and seats** (pad buy via host, gearspawn ground spot, seatconfirm, crewseat both ways, seatrole swap, chin-gun gunner seat, pilotlost/door gunner bail) | CP PASS (gearspawn LAN pair, crewpair, u4race, seatrole); 2M none since 12 Dec | 2M: joiner buys a Bull and a Lance with air pads taken, boards the host's Warthog as gunner, then both rush one seat (Q27 C2, C8; K4 G1/G2) | PC+LAP |
| 9 | **New Amalgam armour and transports on the joiner** (wavemix Bombardiers + Millipedes, wavevar fixed rows, dropoff 150 m + leave, shellfeel lob + shake) | CP PASS 15 Dec ~07:30Z (tests/v70wmpair): craft shown and placed right, every shell drawn. It FOUND every drawn Bombardier shell hanging at the muzzle on the joiner, fixed by ghoststep_v70 + ghostshake_v70 (WMPAIR/) | 2M: laptop joiner at the firebase in the endless start: shells arc in, burst, shake (PC_ROW_GHOST.bat step 3) | PC+LAP |
| 10 | **Marines with the joiner** (marinelan buy, followlan, carry on rejoin, spawnslide) | CP PASS; 2M none | 2M: joiner buys Marines, walks 30 m, drops and rejoins; Marines follow and stay his (Q27 C9-C10) | PC+LAP |
| 11 | **Host quit, joiner drop, rejoin** (autorejoin, peerkey, linkrefuse, hostbye, exitpaths, netquit crash fix) | CP PASS (ep_pair, rj_soak 20 cycles); 2M none; netquit PC row owed | 2M: pull the laptop's Wi-Fi 20 s mid-wave (auto rejoin), then quit the host from the Esc menu (joiner shows "host closed"); 3 host quits exit 0 | PC+LAP (K4 list) |
| 12 | **Host Alt-Tab / popup soft-lock** (focusmenu, Gemini risk 8) | CP alttab mode only | 2M: host Alt-Tabs 10 s during a wave and back; joiner keeps playing, host has the menu and mouse back | PC (G8-PC) |
| 13 | **Orbital strike on LAN** (strike_v69, 6f-7b networked strikes, orbitalopen no-Uplink) | CP (B6F gauge); orbitalopen never paired | 2M: joiner calls the Lance without an Uplink near the host; both see the beam, kills credited | PC+LAP |
| 14 | **Storm** (n18 / stormwarm / stormfeel) on the joiner | laptop ABAB owed since 13 Dec | 2M: one strike near the joiner, check for a joiner hitch | LAP |
| 15 | **Joiner AI and proxy drawing** (joinerai with the new reach_soldier DLL set, proxyrig) | CP with the Linux .so; Windows DLL never on a pair | 2M after the DLL swap: joiner frame p95 with 100+ soldiers in view; UNSC rounds pass the joiner | PC+LAP (K4 G6/G7) |
| 16 | **Bastion with a joiner** (helm, gunner, rider carried) | single machine only; D8 rider not carried (platform velocity 0) | 2M: joiner rides the Bastion deck while the host drives 200 m. Known gap: expect him to slide (decides fix or "no riders" for the demo) | PC+LAP |
| 17 | **Hours-long session** (growcap, sharecap, tilecap memory; marker_rows churn, Gemini risk) | CP 30 min with 2-3 joiners; host memory soak done alone | 2M: leave the #1 session running 2 h with bots (the plan's "4-6 bot soak", Tue 15-Wed 16); log host MB and p95 every 10 min | PC |
| 18 | **Game over and play again** (survival end, lobby restart with joiners, sessfresh static reset) | single process only (U8) | CP: host + joiner, end the run (base falls; the cloud headless base falls ~20:47 with no defenders), restart; joiner rejoins with fresh points. Then one 2M repeat | CL-N4 thread, then PC+LAP |
| 19 | **Mixed presets** (host PC preset, laptop REACH_SURVIVAL_PROFILE=laptop, wavebudget PC 4 / laptop 1) | not checked | 2M: confirm the host's preset decides the wave (tank count = 4 on the joiner's screen too) | PC+LAP |
| 20 | **Turret count on the joiner** (12 Dec MISMATCH 0+2 vs 3+2) | 2M FAILED 12 Dec; no re-run found | 2M: one line from the joiner log after "FORTRESS GUNS bound" | LAP |

## Cheapest way to clear most of it
One **2M session, about 90 minutes**, on the v7d cut, in this order: 3 -> 4 -> 20 -> 8 -> 6 -> 7 -> 10 -> 13 -> 14 -> 9 -> 5 -> 11 -> 12 -> 16 -> 19.
Rows 1, 2 and 17 (6 joiners, 200 soldiers, 2 h) follow in the same session, once N4's script exists.
A joiner action script for this session is N4's job. Until then, the rows are by hand from the table.
CP pre-checks that cost no machine time: #9 done (WMPAIR/, one bug fixed); #18 (N4 thread) can run today.

## Not covered here
- Single-machine PC rows: K4's PC_RUN_V7C.bat.
- Looks for Costa.
- Anything with no LAN side: firsthelp, flight feel, rocks.
