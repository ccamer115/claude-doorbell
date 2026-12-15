# Desert Firebase LAN demo: the first 10 minutes, as a script (V5, refill 31). Claude2 cloud, 15 Dec. Fiction: a video game.
For Costa, Sat 26 Dec. Host = PC; 3-5 friends on their own PCs. Written against the v7e safe bats: host **SAFE_HOST.bat**, friends **SAFE_JOIN.bat**.

**Use the pair in `CRV17C/QUEUE_NEXT/V5/v7e_pair/`** (SAFE_HOST 3809b57c, SAFE_JOIN 2b58fc6e). The R7 pair is one cut behind v7e: it lacks 5 off lines that v7e added
(seathelp, stormspace, tunebake, datalits, vehhitauth). `lansafe.py check` was RED on the R7 pair against PLAY_SAFE_40c89b29_v7e.bat (10 problems) and is GREEN on the V5 pair (574 settings each, 0 problems).

Flags: **[M]** measured (cloud run named), **[C]** read from the code/data in the build, **[G]** guess (never seen on a PC or with real people).
Times are from the moment the host double-clicks. The cloud is 5-20x slower than the PC, so every PC time is **[G]**.

## What the safe bats change in these 10 minutes (read once)
The safe pair turns every new switch off except the LAN core (vehicles + survival over the net). Compared with the normal SURVIVAL_HOST/JOIN bats, friends will notice:
- **No fly-in.** The host does not fly the Drawbridge in. A ~30 s skippable cutscene plays instead, then everyone starts inside Firebase Command. [C] (REACH_FLYIN_V69=off, dropin_v67 on)
- **No difficulty picker** in the lobby: the game is Standard. [C] (SURVPICK off)
- **No orbital strike** (key 3 does nothing useful), **no kill feed or points for friends' kills**. [C] (STRIKE_V69, KILLCREDIT_V68/V70 off)
- **No "The host left the game" panel and no automatic rejoin**: a dropped friend restarts SAFE_JOIN.bat. [C] (HOSTLOST, AUTOREJOIN off)
- **The [H] key line does not mention B shop / U vehicles**: say it out loud. [C] (FIRSTHELP off)

## Script
| Time | Host (Costa) sees / does | Friends see / do | Flag |
|---|---|---|---|
| 0:00 | Double-clicks **SAFE_HOST.bat**. A console flashes, the game window opens on the load screen. | Wait. | [C] |
| 0:00-1:00 | Load screen. The desert, the parked fleet and the base load. | Wait. | load time [G] (PC ~30-60 s) |
| ~1:00 | **Lobby panel**: "Lobby (you host; Start or type /start). Friends join with this code:" and a code **RCH-XXXX-XXXX**. Start button. No difficulty picker. **Read the code out loud.** | | [C] lobby.gd text; [M] N4 |
| ~1:00 | | Friend 1 double-clicks **SAFE_JOIN.bat**. Console line: "Looking for the host on this network. If it is not found, type or paste (Ctrl+V) the code the host shows." Then the load screen. | [C] bat text |
| ~1:00-2:00 | Each friend's name (their computer name) appears in the lobby list. **One friend at a time**: wait for the name before the next starts (the rehearsal's order). | Joiner lobby: "Lobby: <host PC name>'s game", "waiting for the host to start". If no host is found: type the code in the lobby box, Enter. | [M] N4 JOINORDER (welcome ~0.5 s after the link); auto-find with BEACONPICK off [G]: have the code ready |
| ~2:00 | Presses **Start** (or types `/start` + Enter). | The lobby closes; their game loads the run. | [M] N4 START |
| 2:00-2:30 | **Cutscene**: a low camera as the Drawbridge roars past, a chase shot across the desert, then a wide shot: the Drawbridge flares over Anvil's pad while Firebase Anvil drops out of the sky, building by building, and the walls and turrets rise. Skip = **hold Space or Esc for 1 s** (ignored the first 3 s; a ring fills). | Friends do **not** see the cutscene. They wait at the base spawn; their body is held still until the base has landed (they can look around). | [C] dropin.gd + dropin.json (flyby 5 s, chase 8 s, drop from 12 s); length ~25-35 s [G]; friend hold [C] world.gd floor guard, HOLDWALK off |
| ~2:30 | Fade, Costa stands inside **Firebase Command** with control. The HUD appears. **The survival clock starts now** (SURVIVED 0:00). | Friends are released at the base spawn (courtyard/floor of Firebase Command). | [C] dropin.holding(); spawn [M] R7 ls_pair J60-SPAWN PASS |
| 2:30-3:30 | Says: **"B = shop (guns, kit, Marines). U = vehicles and craft. You have 100,000 points."** | Everyone has 100,000 points. Press B or U; buying is a click then YES. Terminals at the **Vehicle Depot** and **Air Pad** also open the menu with E. | [C] s4g.json start_credits 100,000 (Costa 14 Dec); [M] M4 walk (real clicks) |
| 3:00-5:00 | Buys a craft (e.g. Falcon) or a tank (Scorpion). It appears on its pad at the Depot / Air Pad. E to get in. | Friends buy too. **Everyone sees every buy**; the buyer gets in with E. Back-quote (`) shows a vehicle's keys. | [M] N4 BUY-HOST + BUY-COPIES (falcon, scorpion) and R7 LS-CORE (vehicle table of 50); "Warthog" is not on the survival menu [M] |
| ~5:30 (clock 3:00) | **Wave 1 launches**: 2 Cicada dropships, each 3 Grubs + 1 Hedger (light infantry). | Same. | [C] survival_waves.json Standard id 1 at 3:00 |
| ~6:45 (clock ~4:15) | First Amalgam troops land near the base. Fight. | Friends see the same Amalgam and can shoot them. | [M] N4 WAVE-HOST: troops landed by clock 4:13; WAVE-SEEN: every joiner drew them. Real fight feel with 4-6 people [G] |
| ~7:00 (clock 4:30) | **Wave 2**: 1 Cicada, 4 Grubs + 2 Hedgers. | | [C] |
| ~8:30 (clock 6:00) | **Wave 3**: 2 Cicadas, 4 Grubs + 3 Hedgers each. | | [C] |
| ~9:30 (clock 7:00) | **Wave 4**: 1 Cicada, 5 Grubs + 3 Hedgers. End of the first 10 minutes. | | [C] |

## If something goes wrong in these 10 minutes
| Moment | They see | Do | Flag |
|---|---|---|---|
| Join | "Looking for the host..." and nothing | Type the code in the lobby box (or run `SAFE_JOIN.bat RCH-XXXX-XXXX`). Same network, set to Private. | [C] bat |
| Join | Refused: build/version | Copy the host's build folder again (all PCs must have the same folder **and the same safe bats**). | [C] |
| Any time | A friend drops (Wi-Fi) | They run SAFE_JOIN.bat again **within 30 s** to get their own body back (host keeps it 30 s). No auto-rejoin in safe mode. | [C] net.json grace_s 30 |
| Any time | Host's game closes | Friends see a frozen world and **no message** in safe mode: everyone presses Alt+F4, host restarts, friends rejoin. | [C] HOSTLOST off |
| Cutscene | Nothing happens after the drop | Hold Space for 1 s to skip. | [C] s4gskip |
| Never | Someone runs PLAY_SAFE.bat or a normal SURVIVAL bat | Mixing bats breaks the game (no waves/vehicles, or settings that differ). Everyone closes and starts again with the pair. | [C] P5 runbook |

## What is not proven yet
- No step has been run by real people on real PCs. The cloud runs (N4: host + 5 joiners on one machine, 10/10; R7 ls_pair on the safe join bat) use stand-in art and the normal-bat route for N4. [M]
- The safe-bat route (no fly-in, cutscene) was checked in a real ENet pair only for load, spawn, HUD and the LAN core (R7). A full 10-minute safe run with 3-5 joiners has **not** been timed. [G]
- PC load time, cutscene length on the PC, and the clock times above (lobby ~1:00, Start ~2:00) depend on how fast people join. [G]
- Next proof: run this script on the PC with the laptop as one friend (P5 runbook "next proof"), and write the real times into this table.

## Same 10 minutes on the normal bats (for contrast, not the safe route)
Host flies the Drawbridge in himself from ~4 km up and ~11 km out (about 80-100 s plus the landing, Firebase Anvil drops in front of him); the survival clock starts as soon as he has control in the air (n08), so wave 1 (clock 3:00) comes ~3 minutes after Start; friends wait and can walk at the base spawn (holdwalk); difficulty picker in the lobby; strike on key 3. [C] flyin.json + g19fix.json; times [G].
