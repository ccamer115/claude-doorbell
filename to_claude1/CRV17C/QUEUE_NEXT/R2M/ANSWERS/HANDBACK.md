# R2M answers: pool 6, Legend's own table, 128-soldier ceiling (all ON)
Base: fec5a422 + REVIEW_STACK combined diff + vff_fix 01-05 + FALLGUARD v2. Cloud tree /tmp/r31/st3. Diff:
`R2M_ANSWERS_on_fec5a422_after_REVIEW_STACK_FALLGUARD.diff` (5 files, +301/-9; apply after FALLGUARD because the swreg entries sit after fallguard_v70).
PLAY_SAFE: `PLAY_SAFE_lines.txt` (`REACH_SURVPOOL6_V70=off`, `REACH_SURVLEGEND_V70=off`; off = the old data exactly).

## Costa's answers and what shipped
- **Q1 pool 4 -> 6 (survpool6_v70, ON).** Waves now leave on their minute. On Standard and Hard (PC cap, enemies dying) every table wave's last ship is out within 0-48 s (the 6 s launch gap plus a 42-48 s wait on the biggest waves). With pool 4 the same arm had waves 102-156 s late on Standard (red row).
- **Q2 Legend has its own table (survlegend_v70, ON).** Details are below. No health, armour or damage number changes; the gauge checks that.
- **Q3 128 with 2+ joiners is OK.** No per-player cap cut. The gauge now passes up to a 128-soldier ceiling (PC cap 80 + 12 host Marines + 12 per joiner, so 4 players = 128). Over 100 is still listed as **PC AIBUDGET row at 128 owed**.

## Legend for Costa: what is harder (behaviour and guns, never health)
Pick it with `REACH_SURVIVAL_DIFFICULTY=legend` (there is no menu pick yet, same as Hard).
1. **Smarter fighters.** Survival Legend now drives the AI's legend tier (aidiff_v70, already in the stack). Compared with Standard:
   - They react about a third faster.
   - Their aim error is about 28% smaller.
   - Bursts are 30% longer with 30% shorter gaps.
   - They keep firing at the spot you vanished from for 1.5 s.
   - They throw grenades more often (the grenade token is 0.6x as long).
   - 60% are promoted veterans (a further ~15% faster, ~15% better aim and ~10% shorter gaps).
   - On Standard they hesitate, lose you the moment you break line of sight, and none are veterans.
2. **Better guns.**
   - Highborn alternate the **carbine** (fast 95 m/s bolt, 70 m reach, precise) with the plasma rifle. On Standard and Hard they carry only the plasma rifle (slow 55 m/s bolts, 40 m reach).
   - Grubs carry the **plasma pistol with the charged shot** (one slow heavy bolt) alternating with the plasma rifle.
   - Hedgers carry the **carbine** as marksmen.
   - In practice you are shot at from 70 m instead of 40, and the fast carbine bolts are hard to sidestep.
3. **Who comes, and when.**
   - There are no "Grubs and Hedgers" opening waves. Wave 1 at 3:00 is already Highborn with Hedger marksmen.
   - Highborn heavy (8 Highborn per ship) arrives from 14:00 (Hard 15:00).
   - The first Titan Beetle comes at 5:00, and there are 4 Beetles and 14 Dragonflies before 18:00 (Hard 3 and 11).
   - About 150 troops come before 20:00 (Hard 136, Standard 117). Ships carry at most 8, as on Hard, so the cap and pools hold.
4. **Overrun from 20:00.** The rank climbs every 45 s from rank 1 (Hard 60 s, Standard 120 s from rank 0). Endless ships carry 6 Highborn and 2 Hedger marksmen.
5. **Unchanged:** soldier health, shields, damage per shot, cap 80 / laptop 40, the 20:00 overrun time and the Dragonfly/Beetle ramp.

Legend wave table: 3:00 2x(3 Highborn+2 Hedgers), 4:30 2x(2+3 Grubs+2), 5:00 Beetle, 6:00 2x(4+3), 8:00 2x(5+1+2) +2 Dragonflies, 10:00 3x(5+3) +3 Dragonflies, 12:00 3x(6+2) +Beetle, 13:00 4 Dragonflies, 14:00 3x8 Highborn heavy +Beetle, 15:30 5 Dragonflies, 16:30 3x(6+2) +Beetle, 18:00 warning.
Ship counts are sized so the 6-hull pool (~3:40 sortie, a GUESS from cruise speed) lets every wave leave on time. My first draft asked for 3+3+4 ships 10:00-11:30, and the gauge caught waves 7/9/11 running 96-156 s late. I trimmed it before handing over.

## Checks (cloud, measured)
Gauge `tests/v70wavesane/wavesane.gd` drives the real director on the real data with stub ships. New rows:
- H5: legend resolves to legend.
- H6 ONTIME: PC cap with deaths, every wave out within 60 s unless held for the cap.
- H7 CEILING: at most 128.
- H8 LEGEND: no hp/damage keys, guns are Amalgam guns, the aidiff tier is legend.

| run | result |
|---|---|
| ON | rc 0, 0 hard fails (logs/wavesane_ON.txt) |
| red `--red=pool` (REACH_SURVPOOL6_V70=off) | 12 H6 fails, e.g. Standard wave 7 156 s late on pool 4 |
| red `--red=legend` (REACH_SURVLEGEND_V70=off) | H5 fails: legend resolved to standard |
| red `--red=ceiling` (100) | H7 fails for 2/3/4 players (104/116/128) |
| old reds load / nocap | still fail as they must |

- Real survival host boot (desert, LAN host, clock from 2:50):
  - ON + legend: "difficulty legend", 6 Spirits, 29 launches, wave 1 loads 5 aboard.
  - OFF: "difficulty standard", 4 Spirits, 24 launches.
  - Pool build 70.4 vs 71.4 ms. +80 nodes (the 2 extra hulls).
  - Script errors are the cloud placeholder soldier body (no Hips), one per soldier, in both arms.
- boot_world golden ON vs OFF identical (sha 272a6d2c). Survival is not in boot_world.
- warnscan GREEN (0 new), swreg GREEN, dupkeys GREEN.

## Owed (PC)
- PC AIBUDGET row at 128 soldiers (4 players) for Q3.
- Legend feel: eyes-on run (carbine range and veteran share are GUESS values from aidiff_v70).
- Pool 6 perf: SURV-PEAK with 6 hulls (2 more Cicadas can be in the air).
