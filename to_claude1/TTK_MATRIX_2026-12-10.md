# TTK matrix, V68 play build (full, 11 Dec 2026). Fiction: a video game.

**Costa's question: how many tank shots to kill each dropship?** Scorpion main gun (160 per shell, heavy, 1 shell every 2.5 s):
- **Cicada (1600 hp): 10 shells, 22.5 s.** After 8 shells (17.5 s) it is *disabled*: engines out, it falls dead-stick.
- **Spirit (1500 hp): 10 shells, 22.5 s.** It is disabled after 8.
- **Dragonfly (450 hp): 3 shells, 5.0 s.**
- Other tanks (150 per shell): Cicada and Spirit take 11 / 10 shells; the time scales with each tank's rate.

Data: V68 laptop tree copy (pages/pcbatch/ttk_v68_data/, 298 files, L0 11 Dec 01:3xZ), with switch values from switches/flags_master.txt. The PLAY bats set no REACH_ env, so data defaults are live. Cell = "TTK s (shots)". TTK = (shots - 1) x interval + reloads. Every shot hits the body. "wk" = headshot (x3), the only weakpoint rule found. A craft counts as killed when it is destroyed (hp 0). Grenade cells give the count only, because throw rate isn't in the data.

## Table A: MAD weapons vs Amalgam
| MAD weapon | Cicada | Spirit | Dragonfly | Titan Beetle | Highborn (Elite) | Grub (Grunt) | Hedger (Jackal) |
|---|---|---|---|---|---|---|---|
| Scorpion main gun (160 heavy vs vehicles/craft, 0.4/s; vs infantry shellkill + splashup_v67 ON: 400 direct, splash 225 to 12.5 m) | 22.5 s (10) | 22.5 s (10) | 5.0 s (3) | 10.0 s (5) [see RECHECK 2] | 0.0 s (1) | 0.0 s (1) | 0.0 s (1) |
| Scorpion coax (10 small, 8/s) | 66.6 s (534) | 62.4 s (500) | 11.1 s (90) | 49.9 s (400) | 2.6 s (22) | 0.5 s (5) | 0.6 s (6) |
| Badger/Cobra main (150 heavy, 0.5/s) | 20.0 s (11) | 18.0 s (10) | 4.0 s (3) | 8.0 s (5) | 12.0 s (7) | 2.0 s (2) | 2.0 s (2) |
| Grizzly main (150 heavy, 0.4/s) | 25.0 s (11) | 22.5 s (10) | 5.0 s (3) | 10.0 s (5) | 15.0 s (7) | 2.5 s (2) | 2.5 s (2) |
| Wolverine main (150 heavy, 0.4/s) | 25.0 s (11) | 22.5 s (10) | 5.0 s (3) | 10.0 s (5) | 15.0 s (7) | 2.5 s (2) | 2.5 s (2) |
| Elephant main (150 heavy, 0.35/s) | 28.6 s (11) | 25.7 s (10) | 5.7 s (3) | 11.4 s (5) | 17.1 s (7) | 2.9 s (2) | 2.9 s (2) |
| Rhino main (150 heavy, 0.25/s) | 40.0 s (11) | 36.0 s (10) | 8.0 s (3) | 16.0 s (5) | 24.0 s (7) | 4.0 s (2) | 4.0 s (2) |
| Warthog LRV chaingun (14 small, 8/s) | 47.5 s (381) | 44.6 s (358) | 8.0 s (65) | 35.6 s (286) | 1.9 s (16) | 0.4 s (4) | 0.5 s (5) |
| Gauss / Rocket Warthog | missing data | missing data | missing data | missing data | missing data | missing data | missing data |
| Firebase AA gun (45 small, 8/s) | 14.8 s (119) | 13.9 s (112) | 2.4 s (20) | X | X | X | X |
| Firebase heavy gun (180, 2/s) | 14.5 s (30) | 13.5 s (28) | 2.0 s (5) | missing data | 0.5 s (2) | 0.0 s (1) | 0.0 s (1) |
| Assault rifle (12, every 0.115 s, mag 30) | 79.1 s (445) | 73.8 s (417) | 12.5 s (75) | 60.3 s (334) | 2.1 s (19) / wk 0.7 s (7) | 0.3 s (4) / wk 0.1 s (2) | 0.5 s (5) / wk 0.1 s (2) |
| Battle rifle (16, every 0.21 s, mag 36) | 87.9 s (334) | 81.5 s (313) | 13.8 s (57) | 64.3 s (250) | 2.7 s (14) / wk 0.8 s (5) | 0.4 s (3) / wk 0.0 s (1) | 0.6 s (4) / wk 0.2 s (2) |
| Shotgun (8x7) (56, every 0.9 s, mag 8) | 107.5 s (96) | 102.1 s (90) | 18.4 s (17) | 79.9 s (72) | 2.7 s (4) / wk 0.9 s (2) | 0.0 s (1) / wk 0.0 s (1) | 0.9 s (2) / wk 0.0 s (1) |
| Sidearm (10, every 0.24 s, mag 12) | 215.9 s (534) | 201.8 s (500) | 35.4 s (90) | 161.8 s (400) | 7.0 s (22) / wk 1.7 s (8) | 1.0 s (5) / wk 0.2 s (2) | 1.2 s (6) / wk 0.2 s (2) |
| Plasma rifle (7, every 0.19 s, mag heat) | 144.6 s (762) | 135.7 s (715) | 24.3 s (129) | 108.5 s (572) | 5.9 s (32) / wk 1.9 s (11) | 1.1 s (7) / wk 0.4 s (3) | 1.5 s (9) / wk 0.4 s (3) |
| Plasma pistol (9, every 0.38 s, mag heat) | 225.0 s (593) | 210.9 s (556) | 37.6 s (100) | 168.7 s (445) | 9.1 s (25) / wk 3.0 s (9) | 1.5 s (5) / wk 0.4 s (2) | 2.3 s (7) / wk 0.8 s (3) |
| Carbine (14, every 0.33 s, mag 18) | 167.4 s (381) | 155.8 s (358) | 27.1 s (65) | 124.1 s (286) | 5.0 s (16) / wk 1.7 s (6) | 1.0 s (4) / wk 0.3 s (2) | 1.3 s (5) / wk 0.3 s (2) |
| Needle gun (8, every 0.17 s, mag 30) | 157.2 s (667) | 146.1 s (625) | 25.0 s (113) | 116.8 s (500) | 4.6 s (28) / wk 1.5 s (10) | 0.9 s (6) / wk 0.2 s (2) | 1.2 s (8) / wk 0.3 s (3) |
| Frag grenade (140 blast) | (15) | (14) | (4) | (11) | (2) | (1) | (1) |
| Plasma grenade stuck (110+80 blast) | (11) | (10) | (3) | (8) | (2) | (1) | (1) |

## Table B: Amalgam weapons vs MAD vehicles and the player on foot
| Amalgam weapon | Player on foot | Scorpion | Warthog | Mongoose | Badger/Cobra | Wolverine | Grizzly | Rhino | Elephant | Drawbridge (Pelican row) | Lance (Sabre) | Trebuchet (Vulture) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Amalgam plasma rifle (6 small, 5.2/s, mag 100, reload 3 s) | 5.4 s (29) | 162.0 s (734) | 33.2 s (158) | 10.4 s (55) | 58.3 s (273) | 146.1 s (667) | 219.1 s (1000) | 323.9 s (1467) | 473.2 s (2134) | 170.4 s (778) | 27.4 s (128) | 323.9 s (1467) |
| Amalgam plasma pistol (5 small, 2.6/s, mag 60, reload 2 s) | 12.7 s (34) | 366.1 s (880) | 78.7 s (190) | 26.6 s (65) | 135.8 s (328) | 333.3 s (800) | 499.2 s (1200) | 734.5 s (1760) | 1068.2 s (2560) | 388.8 s (934) | 62.5 s (153) | 734.5 s (1760) |
| Titan Beetle main (90 heavy veh / 35 player, 0.9/s) | 4.4 s (5) | 8.9 s (9) | 5.6 s (6) | 2.2 s (3) | 10.0 s (10) | 7.8 s (8) | 12.2 s (12) | 17.8 s (17) | 25.6 s (24) | 16.7 s (16) | 3.3 s (4) | 26.7 s (25) |
| Titan Beetle secondary (40 small veh / 6 player, 5/s) | 5.6 s (29) | 21.8 s (110) | 4.6 s (24) | 1.6 s (9) | 8.0 s (41) | 19.8 s (100) | 29.8 s (150) | 43.8 s (220) | 63.8 s (320) | 23.2 s (117) | 3.8 s (20) | 43.8 s (220) |
| Titan Beetle focus beam (52 heavy / 12 player a 0.2 s tick; 3.5 s beam, 9 s cooldown + 0.9 s charge) | 2.8 s (15 ticks) | 2.8 s (15 ticks) | 1.8 s (10 ticks) | 0.8 s (5 ticks) | 13.1 s (18 ticks, 2 beams) | 2.4 s (13 ticks) | 13.5 s (20 ticks, 2 beams) | 15.3 s (29 ticks, 2 beams) | 27.6 s (42 ticks, 3 beams) | 14.9 s (27 ticks, 2 beams) | 1.2 s (7 ticks) | 27.8 s (43 ticks, 3 beams) |
| Dragonfly bomb (220 blast direct; 6 a run, 0.22 s apart) | 0.0 s (1) | 2 runs (8) | 0.4 s (3) | 0.0 s (1) | 0.9 s (5) | 2 runs (7) | 2 runs (10) | 3 runs (15) | 4 runs (21) | 2 runs (8) | 0.2 s (2) | 3 runs (13) |
| Amalgam plasma grenade (110 / stuck 190 blast) | (2) | (9) | (3) | (2) | (5) | (8) | (12) | (17) | (25) | (10) | (3) | (15) |
| Cicada chin gun | missing data | missing data | missing data | missing data | missing data | missing data | missing data | missing data | missing data | missing data | missing data | missing data |

## X cells (cannot kill)
- Firebase AA gun vs ground targets (Titan Beetle, infantry). It only bursts on craft (flak), so these are out of reach, not immune. Rule 21 is not broken by it.
- No 0-damage or immune pair was found.

## Things that look off (for Costa / Claude1)
1. ~~A tank shell does only 36 to infantry~~ WRONG, see RECHECK 1: shellkill is ON in the play rows, so a Scorpion direct hit does 400 and one shell kills any infantry. The other tanks have no shellkill row, so they still do 36 (7 shells for a Highborn).
2. **The Titan Beetle has the Wraith's 1000 hp** (data/v65/vehicles/scarab.json damage.hp_from "wraith"; data/v58/vehdmg.json). It dies to 5 Scorpion shells, sooner than a Cicada.
3. **Small arms vs dropships are very long**: AR 445 rounds / 79 s on a Cicada. That's because small x0.3 (data/v66/crash.json craft.phantom). The AA gun takes 119 rounds / 15 s.
4. ~~splashup_v66 is OFF~~ RESOLVED (see SPLASHUP_V67 below): the play build runs splashup_v67, not v66. v67 changes only the shell's splash on soldiers. Vehicle and craft shell damage is unchanged, so the Cicada stays at 10 shells.
5. The Grizzly does 150 a shell, not the Scorpion's 160 from the #21 ruling. That is still true in play: grizzly_from lives only in splashup_v66, which is OFF in V68_2 (fps/v58/vehdmg_v58.gd:267-269). It is a real gap if #21 is meant to hold.
6. A Dragonfly bomb kills the player on foot in one direct hit (220 vs 170) and a Mongoose in one.

## Sources (V68 copy, pages/pcbatch/ttk_v68_data/)
- Craft hp, hit-class shares, disable lines: data/v66/crash.json values.craft (phantom = Cicada actor per data/v67/survival_waves.json ship_cicada.actor; seraph = Dragonfly per endless.bombers.craft) and classes.*.disable_frac. Logic in fps/v66/crash/airdmg.gd:135-185 (disabled at hp <= 20 % medium / 10 % small; destroyed at 0 once disabled; overkill 15 %).
- Land vehicle hp and shares: data/v58/vehdmg.json values.vehicles. Package rows: data/v65/vehicles/*.json damage.row (Cobra/Badger, Elephant, Grizzly, Rhino, Wolverine).
- Shell 160 / default 150: data/v58/vehdmg.json values.guns.shell; fps/v58/vehdmg_v58.gd:267. Direct hit = full: vehdmg_v58.gd:216-218. Tank rates: data/v65/vehicles/*.json weapons[].rate.
- Coax 10, chaingun 14: vehdmg.json guns; rates veh2.json secondary.scorpion.rate 8, warthog_lrv.json rate 8.
- Base guns: survival_waves.json basegun.aa / .heavy (air_class "small").
- Player guns: data/v58/arms.json weapons (damage, cooldown_s, mag); reload 2.0 s data/v58/astrafps.json:38. Grenades: arms.json grenades.
- Amalgam infantry hp/shield and head x3: data/merge02/soldiers.json types / hit_multipliers. **This file is from the 28 Nov repo snapshot (ProjectReach-Source @4a44dd4), because it isn't in the V68 copy.** Damage logic: fps/merge02/soldier.gd:313-330 (shield first).
- Amalgam guns: plasma rifle / pistol from data/merge02/soldiers.json weapons (same 28 Nov snapshot). Titan Beetle guns: data/v67/beetleguns.json. Dragonfly bomb: survival_waves.json endless.bombers (bomb_damage 220, 6 bombs, 0.22 s); fps/v67/survival/surv.gd:756-777.
- Player: 70 shield + 100 health = 170 (data/v64/vitals/vitals.json, 28 Nov snapshot; feelshield_v64 True).

## Assumptions
- Tanks marked fill:scorpion_cannon with no shell row of their own (Cobra/Badger, Grizzly, Wolverine, Elephant, Rhino) use shell_spec's default 150.
- Player rounds on craft and vehicles use the weapon's own damage with class small. The 3x headshot also applies before the Elite shield. There is no shield regen during continuous fire, and no falloff at mid range (none found in data).
- Heat weapons (plasma rifle/pistol): no overheat stop counted. The overheat time isn't in the copied data.
- Shotgun: all 8 pellets hit.

## Still missing (marked "missing data")
- Gauss and Rocket Warthog hit class and their soldier path. Cicada chin gun damage. Firebase heavy gun vs the Titan Beetle path. Drawbridge / Lance / Trebuchet / Moth guns as attackers (Table A rows): their craft-gun damage files (fps/v66/l2feel/craftguns.gd values, data/v66/lance.json) weren't checked in this light pass.

## RECHECK (11 Dec, Claude1 6291543057, Costa's play)
The V68_2 PLAY.bat / play-row env could not be seen. PLAY_env_lines.txt in the copy came from PLAY_DESERT/PLAY_V65 bats with no REACH_ lines, and the desert play-row file (data/ui/tests_menu_v59.json) is not in the copy. Where a switch is set per play row, the deciding line is the laptop FOLD_LOG.
1. Shell vs infantry 36 / shellkill_v66 OFF: **WRONG**. The data default is false (data/v66/l2feel.json:16), but FOLD_LOG.txt:52 (29 Nov 23:40Z) says "SWITCH-ON J-97 l2feel (... SHELLKILL) in 7 rows, off in CLASSIC". In the play rows REACH_SHELLKILL_V66=on, so a Scorpion direct hit does kill_damage 400 and splash 180 in a 10 m radius (l2feel.json shellkill.scorpion). One shell kills any infantry. Fixed in Table A. Only scorpion and wraith have rows, so the other tanks stay at 36.
2. Titan Beetle 1000 hp: **CONFIRMED in data, NOT confirmed in play**. data/v65/vehicles/scarab.json tables_from "wraith" gives the Wraith row in data/v58/vehdmg.json (1000 hp, heavy x1.5), read by fps/v58/vehdmg_v58.gd:69-76. No env or play-row line changes it (no FOLD_LOG line). Costa's "many shells" fits shells that don't count as direct hits: full damage needs `col == collider` (fps/v58/vehicle_v58.gd:1124). A hit on a walker leg or part that isn't the vehicle body only gets falloff splash, counted from the hull centre minus half-size (vehdmg_v58.gd:226-231). That is a guess until a PC row counts hits (probe: Scorpion vs survival Titan Beetle, log VehDmg st.hits/taken per shell). The matrix number stays 5 (data) with this note.
3. splashup_v66 OFF: **CONFIRMED** as far as visible. Data default false (data/v66/splashup.json flags; flags_master.txt:1065). FOLD_LOG.txt:172 only folds the files ("5 rows: 3 new, 2 copy" = files). There is no SWITCH-ON line for SPLASHUP anywhere in FOLD_LOG. If the V68_2 bat sets REACH_SPLASHUP_V66=on, the vehicle shell damage becomes 200 (Cicada 8 shells).
4. Grizzly fallback 150: **CONFIRMED**, because it follows 3. With splashup OFF, shell_spec returns the default 150 (fps/v58/vehdmg_v58.gd:267-269). grizzly_from scorpion only acts with splashup ON (fps/v66/splashup/splashup.gd:104-111).

## SPLASHUP_V67 (11 Dec, Claude1 6291587714: the PC read V68_2 PLAY.bat: REACH_SHELLKILL_V66=on (line 119), REACH_SPLASHUP_V67=on, no REACH_SPLASHUP_V66)
What v67 changes (data/v67/s4fix.json `_splashup_v67_doc` and values.splashup; the code file fps/.../s4fix.gd is not in the copy, so this rests on the data doc):
- It changes only the shellkill soldier row. Scorpion splash radius 10 -> 12.5 m, splash damage 180 -> 225, edge share 0.15 -> 0.25. Kill damage 400 inside 45 % of the radius (now 5.6 m) is unchanged. The Wraith row keeps radius 12 m (rows.wraith radius_k 1.0).
- It does NOT touch the vehicle/craft shell (data/v58/vehdmg.json guns.shell, 160 Scorpion / default 150). That path is splashup_v66 only (fps/v58/vehdmg_v58.gd:269), which is OFF.
Matrix effect:
- Scorpion vs infantry: 1 shell (direct, 400), unchanged. Near misses hit harder and wider: 225 falling to an edge of 56 at 12.5 m, so the edge alone still kills a Grub (45). The exact falloff curve is in shellkill/s4fix code, which is not in the copy, so the near-miss shot counts are not given. The Table A label is updated.
- Cicada 10 shells / 22.5 s (disabled after 8), Spirit 10, Dragonfly 3, Titan Beetle 5: unchanged.
- Grizzly 150 a shell (Cicada 11 / 25.0 s): unchanged. The fallback is decided by splashup_v66 (OFF), not v67.
- The earlier RECHECK 3 line ("if the bat sets REACH_SPLASHUP_V66=on ...") no longer applies: the bat has no such line.
