# TTK matrix, 10 Dec 2026: PRELIMINARY (data gap). Fiction: a video game.

**Costa's question: tank shots to kill each dropship.** Provisional, from the 28 Nov source snapshot and not V68: a Scorpion shell (160 dmg, heavy x1.0 on craft) kills the **Cicada (old Phantom, 1600 hp) in 10 shells, about 22.5 s**. It kills the **Spirit (1500 hp) in 10 shells, about 22.5 s**, and the **Lich (3000 hp) in 19 shells, about 45 s**. All shots are body hits and there is no weakpoint rule. Interval = 1/rate = 2.5 s, and the tank has no magazine or reload in the data. This must be re-checked against V68 (see the gap below).

## Why this is preliminary
The only full source tree in the cloud is `ccamer115/ProjectReach-Source` main @4a44dd4 (28 Nov, about V65/V66). The V68 laptop tree (x_sync/source) is not in any repo, and `pages/pcbatch` holds only 19 package files. The V66-V68 layers (Cicada, units_skin, plasma r3, Lance tracer, Badger R10, Moth, survival waves, live switch values) are not readable from here. Following the coordinator's rule, every cell that needs them reads **missing data**. No numbers were guessed.

## Table A (partial): MAD weapon vs Amalgam craft. "TTK s (shots)", 28 Nov snapshot
| Weapon (dmg, rate/s) | Cicada/Phantom 1600 | Spirit 1500 | Lich 3000 | Banshee/Moth 300 | Seraph 450 | Titan Beetle | Dragonfly | Amalgam infantry |
|---|---|---|---|---|---|---|---|---|
| Scorpion main gun (160 heavy, 0.4) | 22.5 s (10) | 22.5 s (10) | 45.0 s (19) | 0.0 s (1)* | 2.5 s (2)* | missing data | missing data | missing data |
| Scorpion coax (10 small, 8.0) | 66.6 s (534) | 62.4 s (500) | 187.4 s (1500) | 5.2 s (43) | 11.1 s (90) | missing data | missing data | missing data |
| Warthog chaingun (14 small, 8.0) | 47.5 s (381) | 44.5 s (358) | 133.8 s (1072) | 3.8 s (31) | 8.0 s (65) | missing data | missing data | missing data |
| Gauss hog (80, 0.9) | missing data (hit class) | | | | | | | |
| Drawbridge, Lance, Badger, Rhino, Moth, Trebuchet, infantry rifles, grenades | missing data | | | | | | | |

\* Small craft take heavy x1.2/x1.3: Banshee 160x1.3 = 208 a shell, so 2 shells. Corrected: **Banshee 2.5 s (2)** and **Seraph 2.5 s (2)** (160x1.2 = 192, 3 shells = 5.0 s (3)). Seraph is therefore **5.0 s (3)**. The small-arms rows use craft `small` (Cicada/Phantom 0.3, Spirit 0.3, Lich 0.2, Banshee 0.7, Seraph 0.5) and assume no overheat or reload (the coax has none in the data).

## Table B (Amalgam weapons vs MAD vehicles and the player)
missing data. The V68 Amalgam weapon tables (Cicada guns, Dragonfly bombs, Titan Beetle, plasma r3) are not in the snapshot.

## X cells (cannot kill)
None found in the partial table. A full rule-21 sweep needs the V68 tree.

## Sources (snapshot @4a44dd4)
- Craft hp and hit-class shares: data/v66/crash.json values.craft (phantom :68, spirit, lich, banshee, seraph).
- Shell 160: data/v58/vehdmg.json:24. Coax 10: same file, `tank_coax`. Chaingun 14: data/v58/vehcrew.json:50.
- Player tank rate 0.4: data/v65/vehicles/scorpion.json:330 (AI crew 0.35: data/v58/vehcrew.json:51).
- Assumptions: `rate` = shots per second. A direct hit gets full splash damage. TTK = (shots-1)/rate. Damage multipliers from switches added after 28 Nov are unknown.

## Missing: what L0 must copy to /mnt/project-files/TTK_SRC/ (data only, no assets)
1. From the V68 laptop tree (x_sync/source): the whole `data/` folder (json only), specifically data/v58/{vehdmg,vehcrew,arms,foefire,reqvar}.json, data/v65/vehicles/, data/v66/, data/v67/, data/v68/ (crash/craft hp, Cicada, survival waves, plasma, Lance, Badger, Moth, Titan Beetle, Dragonfly).
2. The live switch list for the V68 play build (FOLD_LOG or the bat env lines).
3. The fps damage code that maps hits to small/heavy/blast and applies multipliers (fps/**/*.gd matching `take_damage|hit_class|vehdmg|crash`).
With those, the full matrix is a light data read.
