# If something goes wrong at 6 pm: which switch to turn off (LAN night field guide)
Claude2, cloud, 13 Dec 2026, delivered 18:39Z. Fiction: a video game.

**How to flip a switch.** Add the line to the bat you launch, above the line that starts the game, or type it in the cmd window before you run the bat. Then restart the game.
- **Net items (marked BOTH):** set the line on the host AND the joiner. Mixed settings work for most of them, but the same on both machines is the safe rule.
- **Host-only items (HOST):** only the host needs the line.
- **Everything at once:** start from PLAY_SAFE.bat. It turns every new item off, and if the problem stays, it is not from today's work.
- **Proof:** a symptom that goes away with the line and comes back without it (one A/B) proves the switch. Where a log line exists, it is given.
- The names are today's v3 + main names. Check them again against the PC's final PLAY_SAFE when the cut lands (wreck names are marked TBD).

| # | Symptom | Turn off (copy-paste) | Where | What you lose | Log line that points at it |
|---|---|---|---|---|---|
| 1 | Joiner can't see a vehicle, or sees it frozen or in the wrong state (Elephant deploy, roof gun) | `set "REACH_VSYNC8_V70=off"`, then if still wrong `set "REACH_VSTATE_V70=off"` | BOTH | the Elephant's deploy, roof seat and feet on the joiner; faster vehicle sync | none of its own: A/B it |
| 2 | Joiner snaps back after respawn, or after respawning takes no damage / can't be hit | `set "REACH_RESPAWNSYNC_V70=off"` | BOTH | own-game deaths (crash, own strike) snap back to the death spot again (the old n20 bug) | `RESPAWNSYNC join: my game respawned me at ...` then `RESPAWNSYNC host: ... refused (N m from the base and the start)` |
| 3 | Rejoining gives a NEW body ("Name 2") instead of your old one | `set "REACH_HELDTOKEN_V70=off"` | HOST | anyone using your name inside 30 s can take your held body | `HELDTOKEN host: <name> (peer N) is not the machine body M is held for` |
| 4 | Stutter or long freeze at the first lightning strike, or a slower load | `set "REACH_STORMWARM_V70=off"` (the bigger storm fix, `REACH_N18_V70`, is already OFF in this cut) | each machine that stutters | the first-strike shader warm-up | `STORMWARM_V70 drew N signatures ... in M ms` (a big M is a load cost) |
| 5 | Load screen stuck, or lifts too late | `set "REACH_LOADGATE_V70=off"` | each machine | back to the old fixed 120 s lift (it can lift before the warm-up is done: a stutter just after) | `DESLOAD lifted after N s (cap: stalled N s ...)` or `(cap: hard 600 s ...)` |
| 6 | Chase camera feels sticky, or is late swinging back after a wall | `set "REACH_CAMCAST_V70=off"` | each machine | a small per-frame saving | none: A/B it |
| 7 | Wrecks look wrong: sink, freeze mid-air, or smoke looks wrong | wreck settle/bounce: **TBD, the cut's names** (land-wreckdig-1 / land-wreckbounce-1, check the final PLAY_SAFE); wreck smoke: `set "REACH_SOOTSHARE_V70=off"` | HOST (wreck motion), each machine (smoke) | wrecks bounce again (n29); smoke copies made per wreck | none: A/B it |
| 8 | Firebase turrets don't fire, or the joiner sees turret missiles fly straight | `set "REACH_AATGT_V70=off"` (missile target on the joiner); turrets ignoring targets: `set "REACH_DEADSTOP_V70=off"` | AATGT BOTH, DEADSTOP HOST | missile homing on the joiner's screen; turrets may waste shots on the dead (old) | none: A/B it |
| 9 | Joiner's hits on aircraft don't count, or far soldiers can't be hit | craft hits: `set "REACH_CRV17C_E2_AIRHIT=off"`; far soldiers: `set "REACH_FARHITNOW_V70=off"` | E2 HOST, FARHIT each | E2: one flat 200 cap again (a Bull shell is cut from 720 to 200); farhit: far hit boxes trail one step | `SURVNET host: refused a craft hit from N: too many heavy claims` (E2) |
| 10 | Low fps near vehicles, or on the joiner when it walks far | own vehicle: `set "REACH_SEATSHADOW_V70=off"`; far joiner: `set "REACH_REMOTEWATCH_V70=off"`; general: `set "REACH_DESFARALL_V70=off"` | SEATSHADOW each, REMOTEWATCH HOST, DESFARALL HOST | your vehicle's shadow; the far joiner's ground collision (it can fall through); half-rate far motion | none: A/B it, one at a time |
| 11 | Boarding a seat refused, or a vehicle rubber-bands when the joiner drives | seat: `set "REACH_SEATRACE_V70=off"`; driving: `set "REACH_DRIVEWALL_V70=off"` | HOST | seat: two people can grab the same seat again (swaps, ejections); driving: the wall/ground check on joiners | driving: `VEHNET host: refused a drive state on <vehicle> (..., through the world (<name>))` or `under the ground (N m)` |
| 12 | Drop-in odd: joiner arrives frozen in the air, or lands wrong while the host flies; cutscene hitch | `set "REACH_FROZENFIX_V70=off"`; cutscene: `set "REACH_CUTSYNC_V70=off"` | FROZENFIX HOST, CUTSYNC each | a joiner placed while the host flies may stay frozen (Astra #4); the cutscene hitch comes back | `NETREJOIN host: <name> back during the drop: body N stays frozen until a floor is under it` |

**If it isn't in the table:** run PLAY_SAFE.bat on both machines. If the problem goes away, turn items back on half at a time until it comes back.
