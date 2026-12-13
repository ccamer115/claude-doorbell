# CC2 cut-day bisect kit: which switch broke it? (Claude2, 13 Dec 2026). Fiction: a video game.

**What it is for:** tonight's cut is v3 + main 895bbfae + N1b + diff-03 + seatbool. If Costa or the PC runner sees a new bug, this finds the guilty V70 switch by turning half of the suspects off each round with the same `set "REACH_<NAME>=off"` lines PLAY_SAFE.bat uses.
- **All 58 switches:** 1 proof round + at most **6** halving rounds.
- **One group only:** fewer rounds, see the table below.
- **Proven in the cloud:** 58 of 58 planted faults were found within 6 halving rounds, plus one real-game plant. See SELFTEST.md.

## The 60-second version
1. Copy `bisect.py`, `switches.tsv` and `bisect.sh` into the build folder, next to PLAY.bat. Python 3, no packages.
2. Narrow it down: `python bisect.py lookup "what you saw, in plain words"`. It prints candidate switches and a ready `start` line.
3. Start: `python bisect.py start` (all 58), or `start --group net`, or `start --only a,b,c` (from the lookup).
4. Each round: run **`BISECT_ROUND.bat`** (it sets that round's off lines, then calls PLAY.bat with your arguments). Do the group's 10-second repro below, then type **`python bisect.py gone`** (bug did not happen) or **`python bisect.py still`** (bug happened).
5. Repeat step 4 until it prints `BISECT DONE ... culprit <switch> -> set "REACH_<NAME>=off"`. Put that one line in the cut's bats.

- **Round 0 is the proof:** every suspect is off. If the bug still happens, it is **not a switch**. Look at code with no switch: diff-03's unswitched part, main 895bbfae, data, or the base. Skip round 0 with `start --no-proof` if you have already seen PLAY_SAFE clean.
- **Made a wrong call?** `python bisect.py undo`. To see where you are: `python bisect.py status`.
- **Bash or Git Bash:** `bash bisect.sh <same commands>`, and run the game with `env $(cat BISECT_ROUND.env) <play command>`.

## Rounds, worst case
| start with | switches | rounds (proof + halving) |
|---|---|---|
| all | 58 | 1 + 6 |
| --group net | 20 | 1 + 5 |
| --group ground | 12 | 1 + 4 |
| --group flight | 11 | 1 + 4 |
| --group load | 9 | 1 + 4 |
| --group survival | 4 | 1 + 2 |
| --group terrain | 2 | 1 + 1 |
| --only (lookup's list, usually 1-8) | n | 1 + ceil(log2 n) |

## Groups and the 10-second repro for each
Do the same short repro every round, the same way. "Bug shows within 10 s" assumes you already know what the bug looks like.

| group | switches | 10-second repro |
|---|---|---|
| **flight** | dbstall50, jetkeep, crv17c_f6_sweepfast, engoff, foldforce, perid, heli2once, boostfx, lancetick, shellair, cutsync | PLAY → board the craft from the bug (pad or parked) → take off → do the move that broke (hover-exit to jet, slow to stall, tight turn by the ground, Ctrl on the ground, fire the Lance). Fly-in bug: watch the first 10 s of the fly-in. |
| **ground** | seatbool, coyoteboard, seatshadow, tacsort, deadstop, camcast, mergecap, poseskip, poseguard, longray, farhitnow, sootshare | PLAY → walk to the vehicle or soldier from the bug → hold E to board / exit (Coyote, Jackrabbit, dropship), or shoot a far soldier, or open the tac map, or watch a corner turret's target die. |
| **net** | tokenkick, heldtoken, ctlrole, beaconfirst, remotewatch, respawnsync, netlast, crv17c_e7_snaponce, drivewall, drivewall2, drivetop, vstate, vsync8, aatgt, survnet_noguns, crv17c_e2_airhit, friendpack, seatrace, frozenfix, desfarall | Needs both bats: SURVIVAL_HOST + SURVIVAL_JOIN, **both with the same round's off lines** (copy BISECT_ROUND.bat's set lines into both). Join → do the bug (rejoin after a kill, drive onto a bridge or wall, deploy the Elephant, shoot a craft from the joiner). |
| **survival** | survremote, blastq, crv17c_f1_stalecap, reapcap | Survival host (a joiner too if the bug needs one) → wait for wave 1 to arrive (or the bomb run / Titan Beetle) → watch who they target and whether the wave count moves. |
| **load** | loadgate, crv13_hangarstrip, navbakesafe, saveblobsha, crv11_safecfg, fps3drec, brainsafe, sightcast, stormwarm | PLAY from cold → watch the load screen until play starts (and the first storm). For save/settings bugs: change a setting, quit, start again. |
| **terrain** | edgecapsbuilt, crv16_desertroute | PLAY → walk or drive into the Anvil base edge where you got stuck. crv16 only touches the test harness. |

**Two-machine bugs:** set the same off lines on both machines in every round. The host decides almost everything, so if you can only change one machine, change the host.

## Symptom → candidate switches (from each switch's README and gauge; `python bisect.py lookup` searches the same words)
| you see | start with |
|---|---|
| Drawbridge/Pelican stalls or drops its nose too early | dbstall50, foldforce, perid |
| Craft drops or pitches oddly leaving hover | jetkeep, foldforce, perid |
| Craft clips the ground or a wall while turning | crv17c_f6_sweepfast |
| Craft won't lift off after landing, or engines stay off | engoff |
| Bull/tank shells do far too much or too little to aircraft | shellair (then crv17c_e2_airhit for joiners) |
| Lance rounds miss or hit late | lancetick |
| Fly-in / drop-in hitch or freeze at the start | cutsync |
| "Seat unavailable", can't board, rider kicked by AI | seatbool, coyoteboard, seatrace |
| Can't board a dropship on LAN | seatbool |
| Own vehicle's shadow missing | seatshadow |
| Tac-map icons missing or wrong | tacsort |
| Corner turret keeps shooting a dead target, or idles | deadstop |
| Chase camera jumps or clips | camcast |
| Soldiers pop in late, T-pose or hitch when many arrive | mergecap, poseskip |
| Crash when soldiers die (PC DLL) | poseguard, sightcast |
| Far or long shots don't register | longray, farhitnow |
| Rejoin gives a new body or "Friend 2" | tokenkick, heldtoken |
| Host's roster empties, or host session stops | ctlrole |
| Can't join, or joins slowly | beaconfirst, friendpack |
| Joiner falls through the ground or walks through rocks | remotewatch, frozenfix |
| Joiner snaps back after respawning, hits refused | respawnsync |
| Joiner sees soldiers in the wrong state, or flickering | netlast, desfarall |
| All joiners jitter or teleport | crv17c_e7_snaponce |
| Joiner's vehicle rubber-bands near walls or bridges | drivewall, drivewall2, drivetop |
| Elephant / Badger state wrong on the joiner | vstate, vsync8 |
| Joiner's AA missile goes the wrong way | aatgt |
| Joiner's rockets or hits on craft don't count | crv17c_e2_airhit |
| Survival enemies ignore the joiner | survremote |
| Waves stop coming | crv17c_f1_stalecap |
| Memory grows over a long survival run | reapcap |
| Load screen stuck, or lifts too early | loadgate, stormwarm, navbakesafe |
| Hangar / Spirit interior pink or missing | crv13_hangarstrip |
| Save won't load, or settings lost | saveblobsha, crv11_safecfg |
| PLAY_SAFE crash with brain threads | brainsafe |
| Stuck on a sharp edge at the Anvil base | edgecapsbuilt |

## Limits (read before trusting a result)
- **One culprit assumed.** If two switches each cause the bug, the halving ends on one of them. Turn that one off and run again to find the next.
- **Children before parents.** tokenkick needs heldtoken, drivewall2 needs drivewall, vsync8 needs vstate, perid needs foldforce. The kit never turns a parent off while its child stays on the other side. A DONE on a parent can still mean a child is involved, so read both READMEs.
- **Not in the list:**
  - poolwarm_v70 ships OFF in data, so it can't be the culprit.
  - Code with no switch: diff-03's core, main 895bbfae, and older V66-V69 switches (PLAY_SAFE covers those). Round 0 tells you when the bug is outside the list.
- brainsafe_v70 is exempt in PLAY_SAFE (an off line would undo PLAY_SAFE's own safety). The bisect may still turn it off for a round; that is harmless outside PLAY_SAFE.
- seatbool_v70's PLAY_SAFE line comes from X2 (`set "REACH_SEATBOOL_V70=off"`). `python bisect.py check PLAY_SAFE.bat` lists switches without an off line. On N1b's bat it lists seatbool (X2 adds it) and brainsafe (exempt).
