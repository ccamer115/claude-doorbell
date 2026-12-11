# CREWFIX_V68: Bull kill credit, side Marines shoot, gunner works the MG

Costa, 10 Dec 12:03Z (V68_2, driving the Bull): "if I get a kill with the machine gun, I'll get the sound that you got a kill, but I don't get it ... when I shoot with the main gun. When I shoot with the main gun, I don't even get any of the medals ... I want my Marines on the side to actually shoot, and the one in the turret front seat should actually control the machine gun. I shouldn't control the machine gun as the driver."

Fiction: a video game. Three switches, all ON in `data/v68/crewfix.json`; env `REACH_KILLCREDIT_V68` / `REACH_RIDERFIRE_V68` / `REACH_TANKGUNNER_V68` = on|off win.

## Causes (confirmed in the cloud on the V68 fold2 tree)
1. **Kill credit.** The kill sound, hit marker sound and medals (FEEL1 `FeelBus.on_damage`, V59 `HitFeed.on_damage`) only accept hits with shooter -1000 AND a gun name starting `player_`. The coax MG goes through `director.player_hit` ("player_rifle"), so it worked. The main gun's shell lands through shellkill_v66 as `"tank_shell"`; a vehicle it wrecks blasts as `"vehicle_blast"`; rams are `"ram"`, craft guns `"craft_*"` / `"salvo"`, grenades `"grenade_*"`. All are shooter -1000, so points counted (score_v64 keys on -1000 only) but no kill sound and no medal. Cloud red row: one real main-gun impact killed 2 Grunts with 0 credited kills, 0 kill sounds, no medal. **Applies to every vehicle the player drives, not just the Bull** (and to his grenades on foot).
2. **Side Marines.** Two things. (a) A rider's sight ray starts inside his own vehicle's collision box (the tread pads are inside the Bull's hull box), so it hit his own Bull 0.6-1.3 m out: 3 of 4 riders never saw anyone (12 s, Grunts on all sides). (b) Riders are in brain state CREW, which `_fire_control` never allows to fire; only closethreat_v63 let a very close target through. Also their rounds did not leave their own hull out.
3. **Gunner / MG.** The Bull package's `SEAT_GUNNER` is `"via": "pending"`, so the V65 loader never built it (bfseats_v66 builds pending seats for the Shadow only). The coax MG (TURRET_SECONDARY) was the driver's, on RMB. Nobody could sit at it.

## Fix
- `killcredit_v68`: `killcredit.gd player_gun()` replaces the `player_` test in both doors. These count as the player's when shooter is -1000: tank_shell, vehicle_blast, ram, craft_*, salvo, grenade_*. Left out on purpose: base_heavy_gun (survival base guns) and net_* (a LAN joiner's round).
- `riderfire_v68`: a rider's sight rays and rounds pass through the vehicle he rides (bodies cached per vehicle). A tread-pad rider sees only within 220 deg about his outward flank (GUESS, `rider_arc_deg`); other riders all round. A rider on a rifle seat may fire from state CREW.
- `tankgunner_v68` (packages scorpion, grizzly, wolverine, only if they have the secondary gun): the Bull's gunner seat is built (the squad's free-seat list puts it right after the driver). The driver keeps the main gun and no longer fires the MG. A player in the gunner seat fires the MG on LMB/RMB, not the main gun. An AI Marine in the gunner seat works the MG from crew_v58's gun tick: his brain's target, the MG turret slewed at its own yaw rate, hitscan rounds through `director._resolve_hit` as HIS shots (12 dmg, the package's own fire rate). His kills are his, as with the Warthog's AI gunner. With no gunner, the MG is silent.

## Apply
`python -I tools/patch_crewfix_v68.py <source_root> --check`, then without `--check`. 11 hooks in 7 files, insert-only or one-line swaps, LF or CRLF, idempotent per file, refuses if any anchor is missing or not unique:
- `fps/v64/feel/feel_bus.gd` (1), `fps/v59/feela/hitfeed.gd` (1), `fps/merge02/brain.gd` (3: a const, `_can_see` first lines, `_fire_control` CREW line), `fps/merge02/director.gd` (1, `_shot_exclusions`), `fps/v65/vehicles/loader.gd` (1, seat build), `fps/v58/vehicle_v58.gd` (3: main fire, MG trigger, `_slew_sec`), `fps/v58/crew_v58.gd` (1, `_gun`).
- Copies `fps/v68/crewfix/{loader,killcredit,riderfire,tankgunner}.gd`, `data/v68/crewfix.json`, `tests/v68crewfix/crewfix_gauge.gd`.
- Applies clean on fold2 AND on fold2 + BULLTRACK_V68 (tested both). vehicle_v58.gd sha before: fold2 `5a86efc8e654`, with bulltrack `6ea2eeeedb51`.
- No art, no .glb, no new GDExtension.

## Gauge `tests/v68crewfix/crewfix_gauge.gd` (real desert, real Bull, player in the driver seat; `CFX_PART` = kill|ride|gun|all)
- KILL: K-SHELL (real `_detonate` between two Grunts: 2 credited kills, 2 kill sounds, double_kill medal), K-COAX (real `_fire2`, control), K-RAM, K-BLAST, K-GREN, K-CRAFT, K-NOT (base gun and another shooter's shell are NOT credited).
- RIDE: R-FIRE, four Marines on the tread pads with Grunts on all sides for 12 s. Every rider must fire.
- GUN: G-SEAT (Bull has a gunner seat), G-DRIVER (driver RMB doesn't fire the MG), G-AI (a Marine in the gunner seat fires and hits).

### Cloud results (Linux headless, fold2 + BULLTRACK + CREWFIX, V68_PLAY.bat env + survival off): 5/5 as expected (cloud_results/)
| row | want | got |
|---|---|---|
| CFX_on | PASS | PASS. K-SHELL 2 kills, 2 kill sounds, double_kill. Riders 4/4 firing (39/41/30/26 rounds; before: 7 rounds from 1 rider). Gunner 74 shots, 61 hits. |
| CFX_red_off | FAIL | FAIL. K-SHELL credited 0, no medal (Costa's bug); riders 2/4; no gunner seat; driver RMB fires MG. |
| CFX_red_nocredit | FAIL | FAIL (K-SHELL/RAM/BLAST/GREN/CRAFT 0; COAX still 1) |
| CFX_red_ownhull | FAIL | FAIL (riders 2/4) |
| CFX_red_drivermg | FAIL | FAIL (driver fires MG; gunner 0 shots) |

## PC rows owed
`PC_ROWS.bat` (5 rows, about 2 min each, quiet PC, row env only, not under V68_PLAY.bat). Then timing, because AI riders and gunners now fire: AIBUDGET n=200 plus desert des_skirmish/profrow, CREWFIX on vs off (`REACH_RIDERFIRE_V68`/`REACH_TANKGUNNER_V68`), with the V66final control arm in the same hold. Plus a Costa drive: Bull with squad aboard (followers fill gunner first, then pads).

## Notes / open
- `rider_arc_deg` 220 is a guess. The gunner's MG cone is 8 deg yaw with pitch up to 40 deg, also guesses.
- The gunner Marine's seated pose at SEAT_GUNNER is the stock crew pose. If he shows through the hull, he needs an inside_seats entry like crew76's Rhino operator.
- Kill credit for an AI gunner's kills goes to him, not the player (Halo rule). Say if you want shared credit.
