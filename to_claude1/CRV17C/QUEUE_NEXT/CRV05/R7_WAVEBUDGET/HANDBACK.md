# wavebudget_v70: CRV-05 risk 7, option A (REFILL 17 G4). Claude2 cloud, 15 Dec ~01:30Z

**What it does:** the endless heavy wave (Dragonflies + Titan Beetles) is sized from a fixed budget per preset, not from the host's frame time.
- The ramp's want is cut to `heavies_max` (PC 20, which is the full ramp capped by the 10/10 pools) or `heavies_max_laptop` (5, what today's governor hold gives the laptop).
- The preset is picked from `surv.is_laptop()`. On LAN the host runs the director, so the host's preset applies.
- The frame ms and draws are still logged on every cycle line, along with "governor would hold", but they decide nothing.
- Off: today's governor and heavy reserve, byte for byte.

**State of the default:** this diff ships the switch **OFF in data** (`_off_reason`: awaiting Costa's A/B/C pick). Costa's pick of A (via Claude1 01:23Z) reached me as a relay. Flipping the default here was blocked pending his own confirmation in the thread.
- The flip is: `data/v70/wavebudget.json` flags.wavebudget_v70 true, swreg default true, then `v70hdr write` and `swdoc write`.

## Files (base 11273cdc + REVIEW_STACK v6 + loadfinish v2)
- `wavebudget_v70_on_11273cdc_v6_loadfinish.diff`: 6 files, +205/-4. It is one commit on top of the loadfinish v2 commit (its swreg entry sits after loadfinish_v70).
  - New: fps/v70/wavebudget/wavebudget.gd, data/v70/wavebudget.json, tests/v70wavebudget/wavebudget.gd.
  - Changed: fps/v67/survival/surv.gd (_cycle), data/v70/swreg.json, docs/v70_switches.md.
- `PLAY_SAFE_11273cdc_v6_plus_loadfinish_wavebudget.bat`: adds `set "REACH_WAVEBUDGET_V70=off"`.
- `WAVEBUDGET_AB.ps1` / `.bat`: PC row C21 (Tue 15 Dec), also added to Y9/PC_ROWS_TUE.ps1.
- `selftest/`, `logs/`.

## Checks
- **Gauge** tests/v70wavebudget/wavebudget.gd: the real surv.gd _cycle on a stand-in, endless at 21:00, ramp want 13+13. **PASS 5/5:**
  - SAME: 13 ms and 16 ms both send 10+10.
  - DRAWS: 500 and 1,200 draws send the same.
  - PC: 20.
  - LAPTOP: 3+2 at both 13 and 16 ms.
  - LOGGED: frame ms and "governor would hold" are in the line.
- **Red** `-- --control=off` (the governor decides): FAIL on all 5 rows.
  - SAME: 13 ms gives 10+10, 16 ms gives 8+7.
  - LAPTOP: 10+10 vs 3+2.
- **Gates GREEN:** swreg, playsafe 219/0/0, dupkeys, hdr, swdoc, gaugecov, growscan, exledger, rmflag, u5scan, deadcode, warnscan (one integer_division warning was fixed).
- **Goldens:** not run. This tree has no C++ .so, so wave_schedule crashes at boot whatever the change. With the data OFF the only code-path change is an if on WB.on(). Once ON, the endless cycle wants change only where the governor used to hold.
- **C21 runner** self-tested with a fake bash: PASS exit 0, p95 18.2 gives COST exit 1, different wants per cycle gives NOT-SAME exit 1, a missing ON tag gives INCOMPLETE exit 3.

## Note
The laptop preset's budget is 5 at any frame time. Today a laptop under 14 ms got 10+10. That is the cost of "same wave every game" within a preset.
