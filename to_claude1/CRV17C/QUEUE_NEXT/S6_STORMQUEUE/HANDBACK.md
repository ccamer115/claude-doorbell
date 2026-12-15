# S6 sandstorm vs waves: stormspace_v70 ON (Claude2 cloud, 15 Dec ~08:45Z)

**Result:** waves the sandstorm held now launch at their own free slot after the storm, and table waves keep their slot. Before this, they all left at once.
Measured in a real cloud survival run (standard): 5 Cicadas left within 24 s at 15:40-16:04 before; with the fix it is 3 at 15:40, 2 at 16:41 and 2 at 17:45.

## What was measured (real run, cloud, headless, standard, clock from 10:50, nolose)
Probe: `tests/v70stormspace/storm_tl.gd`; reader: `tl_judge.py`. Logs are in runs/.

| | Spirit (Cicada) launches after the storm (m:ss run clock, wave.ship) | most in 60 s | 15:30 wave's first ship |
|:--|:--|--:|--:|
| before (stormspace off) | 15:40 w7.2, 15:46 w7.3, 15:52 w8.1, 15:58 w8.2, 16:04 w10.1 (w10.2/.3 still queued at 17:30) | 5 | 16:04 |
| after (stormspace on) | 15:40 w10.1-3, 16:41 w7.2-3, 17:45 w8.1, 18:06 w8.2 | 3 | 15:40 |

- **Storm window:** it grounds launches 11:30 to 15:25 (warn_at 690, clear_at 925). That confirms the I11 finding.
- **The 15:25 to 15:40 gap:** nothing launched in either run. That was aipulse's lull: Dragonflies came back on a bomb run at 15:30, and the lull also held the 15:30 wave's due time. The aipulse lull also explains the later times: 16:41 instead of 16:30, and 17:45 instead of 17:30.
- **Before:** at 15:40 the queue held 7 table ships (wave 7 x2, wave 8 x2, wave 10 x3, about 53 troops). They left front-first at the 6 s gap. Once the troops landed, aipulse held the rest.
- **Why wave 11:30 has one ship before the storm:** its ship 1 left at 11:10, early by aipulse.

## The fix (stormspace_v70, ON; env REACH_STORMSPACE_V70=off)
- **While the storm grounds launches:** every queued table ship gets tagged as held. Endless ships are never tagged.
- **At the first launch chance after the storm:** each held wave, in wave order, gets a release time. It is the earliest time that is at least slot_gap_s (60 s, GUESS) from three things:
  - every table ship wave still to come;
  - a table wave that is due but still queued;
  - the previous held wave.
  No held wave goes later than latest_s (19:30), so the 20:00 stand-down never drops it.
- **Ship choice:** the queue launches the first ship that may go. Untagged (table) waves never wait behind the backlog.
- **Unchanged:** ships inside a wave keep launch_gap_s, and survadmit/cap, aipulse, the 20:00 stand-down and the endless queue are all as before.
- **Off:** pick() returns 0 and mark() does nothing, which is the old pop_front.
- **Log line:** `SURVIVAL m:ss STORM SPACE: held waves go at their own slot: wave 7 (2 ships) at 16:30, wave 8 (2 ships) at 17:30; table waves keep their slot (15:30)`, plus stats.storm_spaced.
- **Files:**
  - fps/v70/stormspace/stormspace.gd and data/v70/stormspace.json (new);
  - fps/v67/survival/surv.gd `_launch_queue` (3 marked spots: mark in the storm branch, pick before the cap check, remove_at(qi));
  - swreg entry;
  - tests/v70stormspace/ (g_stormspace.gd, run.sh, storm_tl.gd, tl_judge.py).

## Effect on the P7 table (fixed waves 0:00-18:00)
Standard, as played with the storm:

| table slot | before | after |
|:--|:--|:--|
| 11:30 (3 Cicadas, 21 troops) | 1 at 11:10, 2 at 15:40 with the rest | 1 at 11:10, 2 at **16:30** (own slot) |
| 13:00 (2 Cicadas, 16 troops; Beetle + 2 Dragonflies still go at 13:00) | at 15:52 / 15:58 | **17:30** |
| 15:30 (3 Cicadas, 24 troops + Beetle) | behind the backlog (16:04, then held) | **15:30** (its own slot; aipulse may add seconds) |
| 16:30 (3 Dragonflies), 17:00 (Millipede + Bombardier) | unchanged | unchanged (no Cicadas there before) |

- Standard per minute, troops arriving by Cicada after the storm. Before: 15-16 min, 37+ troops in 24 s. After: 15:30 24, 16:30 14, 17:30 16. That fills the quiet 16:00-18:00 stretch the table had, instead of a 53-troop spike at 15:40.
- Hard (gauge only, not played): the 12:00 wave (4 Cicadas, 32 troops) and the 15:00 wave (4, 32) were held. Before: 8 Cicadas from 15:25 in 42 s (64 troops). After: 4 at 15:25 and 4 at 16:25.
- **What it means for P7:** the storm stretch (11:30-15:25) stays an infantry-free stretch either way. With the fix, the table's 15:30 spike is again the one in the data, and the two held waves become new 16:30 and 17:30 rows. For hard, the held waves become 15:25 and 16:25 rows.
- **For Costa (one call):** if he'd rather drop the held waves than move them, that is a data/design change, not in this diff.

## Checks
- **Gauge:** `GODOT=... sh tests/v70stormspace/run.sh` gives "STORMSPACE run.sh: GREEN (red failed as it must)" (runs/gauge_run.txt). It steps the real table (surv.gd _build_plan, standard + hard) and the real mark/pick through 10:00-20:00 in surv._launch_queue order, with the Cicada pool (8) and a GUESS 190 s ship cycle.
  - SS1: the 15:30 wave launches on time.
  - SS2: no 60 s window after 15:25 launches more than the biggest table wave (3 standard, 4 hard).
  - SS3: every held ship launches before 20:00.
  - SS4: wave starts are 59 s or more apart.
  - SS5: with no storm, ON equals OFF exactly.
- **Red (`-- off`):** SS1 FAIL (15:30 wave first ship 15:55), SS2 FAIL (8 standard, 8 hard), SS4 FAIL (12 s / 24 s).
- **Real runs:** runs/storm.log (before), runs/on.log (after), runs/nohold.log (REACH_STORMRUN_CONTROL=nohold reference; the ships still land for the storm in that arm).
- **Gates on the m4 branch with the new bat:** SWREG, DUPKEYS, PLAYSAFE (263 switches), HDR, U5SCAN, GROWSCAN, GAUGECOV, COMDRIFT, flagdoc, EXLEDGER and DEADCODE are GREEN. one_damage shows only the pre-existing fps/v70/bastion/aa.gd:242 (no damage code touched). Log: runs/gates.log.

## Where
- `stormspace_on_q3.diff` (sha 1d034d18). Range fabd7a34..9d8fac4b on /root/w/v7 branch m4 = v7c + I4 + J8 + M4 + N7 + Q3. It touches only the files above. The surv.gd hunk is 3 small edits in `_launch_queue`.
- `PLAY_SAFE_11273cdc_v7c_i4_j8_m4_n7_q3_s6.bat` (sha 8b468152) = the Q3 bat plus `set "REACH_STORMSPACE_V70=off"` after SEATHELP (CRLF).

## Owed
- A PC row: the same storm_tl run windowed on the PC. That is timing only; the logic is not machine-bound.
- A LAN joiner sees the same launches, because the host owns the queue; not run on a pair.
