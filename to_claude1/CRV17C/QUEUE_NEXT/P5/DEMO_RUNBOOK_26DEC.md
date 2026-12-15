# Desert Firebase LAN demo, Sat 26 Dec: one-page runbook
For Costa. PC = host (server); 3-5 friends join on their own PCs. Same build folder on every PC. Fiction: a video game.

## Day before (10 min)
1. Copy the SAME build folder to every PC (the host's code check refuses a different build).
2. Each PC: run SURVIVAL_JOIN.bat once. When Windows asks about the firewall, tick **Private** and allow. Network must be set to Private, not Public.
3. Everyone on the same Wi-Fi/router. Cable for the host PC if you can.

## Start order
1. **Host PC:** double-click **SURVIVAL_HOST.bat**. Wait for the lobby. It shows a join code (RCH-XXXX-XXXX).
2. **Friends, one at a time:** double-click **SURVIVAL_JOIN.bat**. It finds the host by itself. If it asks for a code: type it, or Ctrl+V to paste.
   Their name is their computer name. Wait until each name shows in the host's lobby before the next friend starts (that's the order the rehearsal script proved).
3. **Host:** press **Start** (or type `/start` + Enter). Max 6 friends + host.
4. Late friends can still join after Start: same bat. A friend who drops just runs SURVIVAL_JOIN.bat again and gets their own player back.

## If a join fails (what to say / do)
| They see | Do |
|---|---|
| "Looking for the host..." and nothing | Give the code by hand: `SURVIVAL_JOIN.bat RCH-XXXX-XXXX` (or the host's IP). Check both are on the same network, set to Private |
| Refused (build / version message) | Copy the host's build folder again |
| Refused: game full | 7 players max (host + 6). Someone leaves first |
| Stuck on the load screen over 5 min | Close it, run SURVIVAL_JOIN.bat again |
| "The host left the game" panel | The host quit or crashed. Host starts again; everyone re-runs the join bat |
| Laggy / jumps around on Wi-Fi | Move closer or use a cable; it rejoins by itself after a short drop |

Ending: the host quits from the Esc menu. Every friend gets "The host left the game"; they press Esc and quit.

## Fallbacks (only if something breaks)
- **NOFLYIN:** players start on the ground at the base instead of the dropship fly-in. Add `set "REACH_FLYIN_V69=off"` to the host bat and every join bat (same line on all PCs).
- **Safe mode for LAN (all new switches off): host runs SAFE_HOST.bat, every friend runs SAFE_JOIN.bat** (from CRV17C/QUEUE_NEXT/P5B_LANBATS/, in the same build folder). Never mix SAFE and normal bats in one game.
- **Never use the single-player PLAY_SAFE bat for LAN:** it turns vehnet_v67 and survnet_v68 off, so friends load and walk but get no waves and no vehicles.
- A single switch that misbehaves: its PLAY_SAFE off line (`REACH_<NAME>_V70=off`) goes into the host bat and every join bat, never just one side.

## Keys
| Key | What |
|---|---|
| W A S D, mouse | move, look |
| Shift | sprint (boost in a craft) |
| Space / Ctrl | jump / crouch (rise / lower in a craft) |
| E | use: get in and out of vehicles, seats |
| R | reload |
| 1 / 2, X | weapon slots, swap weapon |
| G / T | throw grenade / change grenade type |
| F | spot (mark a target) |
| U | requisition: buy vehicles, craft, Marines |
| 3 | raise the orbital designator: hold fire on the target to call the strike; T or mouse wheel picks the strike type; 1/2/X put it away |
| M | tac map (orders on the map) |
| Q | brake in a craft |
| Z / C | yaw in a fighter; Z = vehicle mode (hover/flight, tank lockdown) |
| K | engine repair in a pilot seat |
| ` (backquote) | show / hide a vehicle's key list |
| Enter | chat |
| Esc | menu (quit is here) |
| F11 | fullscreen |
| F5 | recover (stuck vehicle) |

## Proven so far (15 Dec)
- Cloud rehearsal (one machine, host + 5 joiners, real network code, stand-in art): join order, Start, host and friend buys seen by all,
  a survival wave seen by all, a friend leaving and rejoining, host quit with every friend told, all clean exits: **10/10 PASS**
  (CRV17C/QUEUE_NEXT/N4). Never yet with 6 real PCs: the PC rehearsal (N4 script on the PC, then PC + laptop) is the next proof.
- Open demo risks are in N7_LANCHECK/DEMO_LAN_CHECKLIST.md (worst first: 6 joiners at once, host frame time with 200 soldiers, real LAN card).
