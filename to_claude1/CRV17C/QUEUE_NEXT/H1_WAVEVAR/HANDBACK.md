# H1 wavevar_v70: Bombardier armour + Millipede transports in the fixed survival waves (REFILL 18 H1)
Cloud, 15 Dec ~03:50Z. Base 11273cdc + v6 + v7a (7a8bfc17). Default ON; PLAY_SAFE `set "REACH_WAVEVAR_V70=off"`.

## What it does
- Costa 01:03Z: "I would love different vehicles, Wraith equivalents and troop transports". wavemix_v70 already added them to the endless waves; wavevar adds them to the fixed waves (same rows every game, by difficulty).
- fps/v70/wavevar/wavevar.gd, ticked from surv._physics_process just before WaveMix.tick. Rows in data/v70/wavevar.json (GUESSED times/counts, Costa can tune):
  - standard: 9:00 Millipede, 12:00 Bombardier, 13:30 Millipede, 15:00 both, 17:00 both (3 tanks, 4 transports)
  - hard: 7:00 M, 9:00 B, 11:00 M, 12:30 B, 14:00 both, 16:00 both, 17:30 M (4 tanks, 5 transports)
- Uses the wavemix pools only (4 Bombardiers, 3 Millipedes): no new nodes, no net format change (joiners already mirror the pools).
- Budget: tanks only when heavies out (Dragonflies + Beetles + Bombardiers) < budget (wavebudget preset budget if on, else 20); laptop also max 1 tank out. Millipedes go through wavemix pending, so survadmit (ceiling 140) and the storm wait still hold them.
- Rows are NOT added to surv.plan: data/v67/survival_waves.json untouched, golden wave_schedule PASS (run here). Endless untouched (wavevar stops at endless; wavemix owns it).

## Checks
- Gauge tests/v70wavevar (run.sh): SCHED, SAME (two runs equal), HARD, BUDGET (laptop: capped), ADMIT (136 live, ceiling 140: Millipede waits), ENDLESS: 6/6 PASS. Red (`-- off`): SCHED/SAME/HARD FAIL = RED OK. logs/gauge_and_red.txt.
- Real cloud survival (probe_surv --gate=peak, start 8:50, nolose): all 5 standard rows fired on time; Millipedes 0/1/2 walked in at ~13 m/s and unloaded 6 of 6 each (9:37, 14:07, 15:37); Bombardiers 0/1/2 launched 12:00/15:00/17:00 and drove in to ~200 m. Only SCRIPT ERROR = cloud terrain image (terrain_view.gd:94, no art in cloud). logs/real_run_wavevar_lines.txt.
- Gates on the commit: swreg, dupkeys, playsafe, hdr, u5scan, growscan, gaugecov, comdrift, flagdoc, exledger, deadcode, rmflag all GREEN.

## Finding (not changed)
- Millipedes stay busy ("hold" ~250 m out) after unloading until destroyed, so with the 3-Millipede pool the 17:00 transport waited in pending in the headless run (no defenders kill them). In play the player kills them and the pool frees. Hard asks 5 transports; pool growth = net change (Costa call, as in POOLCLAMP).

## Files
- wavevar_on_v7a.diff (git diff 7a8bfc17..wavevar; hdr write also refreshed test lines in survadmit.gd and wavebudget.gd headers)
- PLAY_SAFE_11273cdc_v7_wavevar.bat (v7 bat + the off line)
- PC_ROW_WAVEVAR.bat: gauge + red, then ABAB ON/OFF from 8:50 with frame timing (p95 <= 16.67 ms, draws <= 1,000). PC numbers owed; no cloud timing claimed.
- Owed: PC row, LAN pair row (joiner sees the fixed-wave Bombardiers/Millipedes).
