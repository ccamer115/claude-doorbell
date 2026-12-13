# REFILL 25: FF1 O2, a joiner's grenade / tank-shell / craft-gun hits on soldiers (Claude2 cloud, 13 Dec ~22:00-22:35Z). Fiction: a video game.
(Folder O2HIT: CRV17C/O2 was already taken by the 18:37Z "O2 PC DLL build review" item.)

**Result:** switch `o2hit_v70`, **DEFAULT OFF in data** (Monday). With `REACH_O2HIT_V70=on`, a joiner's frags, plasma sticks, Scorpion shells and craft guns hurt soldiers on the host.
- The gauge runs the real joiner and host code: the 5 legit rows are applied in full ON, and every one is refused in the red (that is today's game).
- 9 forged or over-cap attacks are refused ON.
- Rifle claims are unchanged: same rule, still on hitbudget.

Diff: `o2hit_v70_on_MONDAY_EE1_FF1_seatrole_driveseq.diff` (sha e7b0f9b0). `git apply --check` is clean on MONDAY + EE1_ALL, on + FF1 fix, and on + seatrole + driveseq (it doesn't depend on those two).
PLAY_SAFE line: `set "REACH_O2HIT_V70=off"`. PSGEN on the whole tree with the line: PASS, 85 switches.

## Cause (code)
- **Joiner.** `client_world.emit` (client_world.gd:105) sends every hit on a soldier proxy with `_shot`, the player's LAST RIFLE ROUND. A grenade burst (arms_v58 `_explode`) and `l2feel loader.hurt_soldier` (tank shell, craft guns, craft bolts) never set `_shot`.
- **Host.** `_hit_check` wants the origin near the shooter's body and the end within 1 m of the target, so these claims are refused as "not from the body" or "target not there". Any claim over 150 is refused as "damage" (world.gd:1449), which covers shell splash 180, the shell kill 400 and a plasma stick 190.

## Fix
**Joiner.**
- One `O2.note(gun, origin, at)` line sits just before the shooter's own damage. It is in arms_v58 for the grenade burst point, and in `hurt_soldier` for a shell's burst point or the craft's own place for craft rounds.
- `client_world.emit` sends that note's origin. The end is the victim's chest for a blast, or the round's hit point for a craft round. This applies only to the same frame and the same gun label; anything else keeps the old `_shot`.

**Host.** `_host_hit` sends claims whose gun is one of the kinds to `_o2_check` instead of `_hit_check`.
- First, the same soldier checks as the rifle rule: no such soldier, already dead, friendly, too old.
- Then `o2hit.check` judges the claim by kind (data/v70/o2hit.json values.kinds, numbers from the game's own tables):

| kind | who may claim it | geometry | damage cap | rate |
|---|---|---|---|---|
| grenade_frag | a joiner on foot (not seated); burst within 70 m of the body | victim chest within 7 + 1.5 m of the burst; the end is the victim | 140 | 0.5 bursts/s, bank 2; 12 victims a burst, each once |
| grenade_plasma | same | within 5 + 1.5 m | 190 when stuck (within 1.5 m), 110 outside | same |
| tank_shell | seated in a vehicle whose seat fires its shell gun (airclaim.heavy_gun, seatgun rule); burst within 900 m of the vehicle | within 12 + 1.5 m | 400 in the kill zone (0.45 x radius + 1.5 m), 180 outside | 0.8 bursts/s, bank 2; 14 victims, each once |
| craft_* (craftguns, Lance, craft bolts) | piloting a craft (driver seat of a DROPSHIP-kind vehicle); the origin within 25 m + 0.75 s of the craft's speed | the end within 2.8 m of the target chest; flight under 900 m | 65 (the main-gun bolt; craft guns 14-45) | 34 rounds/s, bank 34 |

- These claims pay `min(dmg, kind cap)` and do **not** draw on hitbudget_v70. EE1's budget is not reopened: they have their own caps and rates. Rifle claims still go through `_hit_check` and hitbudget, exactly as before.
- Claims in one burst share the burst point (snapped to 0.1 m, within 600 ms). The first spends a burst token; each victim counts once.

## Gauge
`tests/v70o2hit/g_o2hit.gd` drives the game's own call sites, the REAL `client_world.emit` and the REAL `world.gd _host_hit`. Soldiers, the tank, the craft and the vehicle table are stand-ins; the cloud has no soldier or vehicle art.
- ON: `O2HIT PASS legit_bad=0 attacks_through=0`.
- `-- red`: `O2HIT FAIL legit_bad=4`, seen failing.

| row | ON | red (today) |
|---|---|---|
| L0 rifle round | applied, 12 | applied, 12 |
| L1 frag into 6 soldiers 1-5.5 m from the burst | 6 applied, 536 dmg | 0, "target not there" |
| L2 plasma stuck to one (190) + 2 around | 3 applied, 311 | 0, "damage" |
| L3 Scorpion shell into 8 (2 at 400, 6 splash) | 8 applied, 1,957 | 0, "damage" / "target not there" |
| L4 Longsword 30 rounds in 3 s + a 65 bolt | 31 applied, 1,115 | 0, "target not there" |
| A1 frag "burst" 200 m from a joiner on foot | refused: out of reach | refused |
| A2 shell kill 400 on a soldier 9 m out | refused: over the splash cap 180 | refused |
| A3 tank shell from a joiner on foot | refused: no shell gun | refused |
| A4 10 shell "bursts" on one soldier in one frame | 2 applied (bank 2, then "victim already hit by this burst") | refused |
| A5 100 craft rounds at once | 3 applied (the bank was spent by L4); "rounds too fast" | refused |
| A6 victim 20 m outside the claimed burst | refused | refused |
| A7 craft round from a joiner on foot | refused: not flying a craft | refused |
| A8 craft round claiming 600 | refused: over the cap 65 | refused |
| A9 craft round from 300 m beside the craft | refused: not from the craft | refused |

The gauge caught a bug of its own on the way: a forger repeating one burst point re-hit the same soldier (A4 got 10 of 10 through). Each victim now counts once per burst.

**Exposure, ON (honest numbers).** A modified client that really sits where the kind needs can claim up to:
- tank shell: 0.8 bursts/s x 14 victims x 400, and only soldiers inside the kill sphere get 400;
- grenade: 0.5 bursts/s x 12 x 140 (the host does not know the grenade count);
- craft: 34 x 65 = 2,210 dmg/s while flying a craft.
Each is bounded by what the real weapon does to the same crowd, and only while the joiner holds that seat. Rifle claims keep EE1's 300/s.

**Not covered (stays the rifle rule):** door guns (troop_gunner seats on craft), the J-97 salvo (none bound today), base guns (crewless, host-run).

## PC pair row spec (host PC + laptop joiner, SURVIVAL_HOST / SURVIVAL_JOIN bats with `REACH_O2HIT_V70=on` on BOTH, then the same with `=off`)
1. The joiner throws **one frag** into a group of 4-6 Grunts/Jackals.
   - ON: `NET_CORE_LOG=1` on the host prints `NETHIT host applied: claim ... (torso, N dmg)` once per soldier in the radius (4-6 lines). The soldiers die or are hurt as on the joiner's screen.
   - OFF: the same claims print `NETHIT host target not there` or `not from the body`, and the soldiers are unhurt on the host.
2. The joiner drives a **Scorpion** and fires one shell into a squad.
   - ON: one `applied` line per soldier inside 12 m, the kill-zone ones at 400.
   - OFF: every line is `damage` (over 150) or `target not there`.
3. The joiner flies a **Longsword or Hawk** and strafes soldiers for about 3 s.
   - ON: `applied` for each round that hits, about 6-10 a second.
   - OFF: `target not there`.
4. Rifle check, both arms: AR fire on a soldier gives the same `applied` count ON and OFF.
5. Mixed bats are not supported: the switch must match on both machines. A host ON with a joiner OFF gets the old rifle shots, which are refused by kind. Note: with a joiner ON and a host OFF, the host refuses the new origins exactly as today.

## Files
- o2hit_v70 diff (data/v70/o2hit.json; fps/v70/o2hit/o2hit.gd; one line each in arms_v58.gd, l2feel/loader.gd and client_world.gd; world.gd `_o2_check` + 2 hook lines; the gauge).
- PLAY_SAFE_O2HIT_line.txt.
- logs/: g_o2hit_{on,red}.txt, pair_o2_a (P5 hostile pair with the switch ON: all 28 rows ran; the script errors are the same stand-in-art families and counts as the FF1 baseline run (rifle.gd, rover, arms_v58 make_drop 5 = 5), none in o2hit / world / client_world; P5's own hit rows use rifle claims, so they are unchanged).
