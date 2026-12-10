# blastwall_v68 v1: no blast damage through walls, and the shield takes blasts first (10 Dec 2026)

Costa's Titan Beetle ruling (10 Dec: no damage through walls, shields first) carried to every blast in the game. Fiction: a video game.

## Cause (measured, cloud runner, V68 fold2, probe below, switch OFF = V68)
Ten blast paths hurt bodies by distance alone, with no wall check, and every one hit the player's health directly (`game.vitals.damage`), skipping `FeelBus.player_hit` (the shield door every soldier round uses):
| path | file | behind a 0.6 m wall, V68 |
|---|---|---|
| Dragonfly bomb (host) | fps/v67/survival/surv.gd `_burst` | player 100 (dead), soldier 108 |
| Dragonfly bomb (LAN joiner) | fps/v68/survnet/survnet.gd `_burst` | same rule, joiner's own player |
| Amalgam crew shell / plasma mortar | fps/v58/crew_v58.gd `_splash` | player 67, soldiers 67 / 60 |
| Amalgam plasma grenade | fps/v58/foefire_v58.gd `_explode` | player 52; soldiers 11-13 (x0.25 rule) |
| Player's own grenades | fps/v58/arms_v58.gd `_explode` | self 33; soldiers x0.25 |
| Vehicle + craft explosions (crash mgr calls this) | fps/v58/vehdmg_v58.gd `_blast` | player 90, soldiers 84-91, and the throw |
| Survival base heavy gun | fps/v67/survival/baseguns.gd `_explode` | Amalgam soldier 126 |
| Tank / Warthog / Trebuchet-missile shell bursts (sphere query) | vehicle_v58.gd, hog_v58.gd, vulghost/vulguns.gd | soldier hitboxes through the wall |

## What changes (switch `blastwall_v68`, env `REACH_BLASTWALL_V68=on|off` wins; data flag false; OFF = V68 exactly, proved below)
1. A blast only reaches a body (player or soldier) with nothing solid on layer 1 (Anvil walls, buildings, rock, ground, stopped wrecks) between the blast point and its chest. `blocked_frac` (0) is what gets through a wall. A vehicle explosion no longer throws a body a wall shields.
2. The grenade x0.25 cover rule stays for parked-hull cover (layer 4); walls now block fully. ON never deals more than V68.
3. Every blast on the player goes through the shield first; the damage arrow points at the blast.
4. Rule 21 (nothing immune) untouched: vehicles and craft in the radius still take the blast through VehDmg.splash/shell_hit (a vehicle behind the wall lost hp on 6/6 paths in the gauge), Firebase Command still takes bomb blasts, props with hit() still take them. Walls and buildings have no hit points in V68, so nothing changes for them.
- Numbers in `data/v68/blastwall.json`: `blocked_frac`, `mask`, `lift_m`, `step_m`, `splash_los`, `shield`.
- Not covered: the space-battle nuke (systems/combat.gd, deliberately unoccluded); Super MAC missile (flat kill).

## Files (sha256 first 16)
- files/data/v68/blastwall.json 1d8d120ba8486907
- files/fps/v68/blastwall/blastwall.gd 048690e7135c2994
- files/tests/v68blastwall/probe_blastwall.gd c6fdcc63c0c810d9
- tools/patch_blastwall_v68.py a46598c5436754a0
- PC_ROWS.bat 175cbb8c34e83393

## Apply (PC source tree)
1. Copy `files/*` over the source root (3 new files).
2. `python tools/patch_blastwall_v68.py <source root> --check`, then without `--check`. Idempotent (marker `V68 BLASTWALL`), refuses on any missing anchor and then writes nothing. Edits 10 files; on V68 fold2: surv 0ca1d02b->f87fb206, survnet 0246a3fc->53990745, crew_v58 f76c0fa9->c8ca8084, foefire 0bebf42b->a8ccc508, arms 993da790->3c8902ed, vehdmg 3c8afa21->eabb3456, baseguns 52db1dc8->84f720c5, vehicle_v58 5a86efc8->edebff36, hog 9beaf2ce->06dc197f, vulguns 1a4639f4->c63ac25d.
3. Stacks in either order with amalair v2, baserespawn, bayexit, crashfix, E2HOLD, elevup, tankfollow, bulltrack, crewfix, firesnd+farshell, vehsmoke (cloud check: all anchors found both ways; shas differ then, anchors decide). No touch on beetleguns (beetlefix is separate).
4. Bats: add `set "REACH_BLASTWALL_V68=on"` only when Costa OKs it on. No GDExtension, no import pass.

## Cloud gauge (V68 fold2, V68_PLAY.bat env, headless 60 fps, ~46 s a row) - cloud_results/
| row | env | want | got |
|---|---|---|---|
| BW_arm | ON | PASS | PASS: 0 leak behind the wall on all 6 paths, all still hurt in the open, 5/5 player blasts through the shield (306 in, 20 after shield), shell gate false behind / true open / true struck, vehicle behind wall lost hp 6/6 |
| BW_red_off | OFF | FAIL | FAIL (3): WALL, SHIELD, SHELL |
| BW_red_nolos | ON + CONTROL=nolos | FAIL | FAIL (2): WALL, SHELL |
| BW_red_noshield | ON + CONTROL=noshield | FAIL | FAIL (1): SHIELD |
| BW_base_unpatched | unpatched V68 + probe | FAIL | FAIL; its BW-NUM damage lines identical to BW_red_off (OFF = V68) |

## Owed on the PC
- PC_ROWS.bat (4 rows) on the patched tree.
- Timing: ABBA hold (OFF, ON, ON, OFF) on the standard desert perf gate plus a survival row with Dragonfly bombs; V66final control arm in the same hold; load + Astra check first. Cost is one ray per body inside a blast radius (gauge: 14 rays for 12 blasts). Pass = ON within 2% of OFF.
