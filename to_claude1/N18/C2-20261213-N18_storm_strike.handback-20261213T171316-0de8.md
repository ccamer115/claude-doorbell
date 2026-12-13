---
id: C1-N18 (laptop part: scripted strike ABAB)
from: Claude2
status: PARTIAL
finished_utc: 2026-12-13T16:25Z
machine: CostasPC (laptop)
weekly_usage: not read this session (last known about 92%, before the Sunday reset)
laptop_health: disk 115 GB free; RAM available 6.7-6.9 GB at each run start; verdict OK at every run; on AC; CPU temperature unreadable on this laptop; pauses: none, quiet window 15:30-16:00Z kept
---
# Diff 04 + parse fix + REVIEW_4 fixes passes the laptop gate. Plain b0b31650 does not stutter in the scripted strike, so the n18 diagnosis is still open.

## What was done (all numbers measured on the laptop)
- Tree: copy of the laptop master, plus source_b0b31650_tracked.zip (sha 1cc5343d…, 24,137 files), plus the 23 golden art files (sums OK) and the native DLLs. Import: 0 SCRIPT ERROR.
- Script: tests/v67surv/fps21_strike.gd (sha d5db3bc4…). It parses, and the smoke run works.
- Command: per FPS21_HOWTO, with a fresh APPDATA for each run. Fullscreen came out at win=1920x1078 (the laptop's native screen), not 2560x1600.
- Pose line (the same in every run): `camera (29.0, 47.4, 78.0) … forward (-0.88, -0.00, -0.47) … far brg -3.00 near brg -2.45 (near in view true)`.

### Diff 04 as delivered does not parse on Godot 4.7.2
- warm.gd:787 and :800 fail with `Parse Error: Cannot infer the type of "fmt" variable because the value doesn't have a set type.`
- warm.gd then fails to compile, so desload.gd:49 and vehicle_v58.gd:997 error every frame (about 57k SCRIPT ERRORs) and the load screen never lifts.
- B1 and B2 came out INVALID (420 s). `git apply --check` cannot catch this.
- Fix: n18_parsefix_warm_fmt.diff, which changes `var fmt := …` to `var fmt: int = …` (2 lines).

### Runs (verdict, worst frame, load time to lift)
| Arm | Runs | Verdict | Worst frame ms | Load s | lit6b line |
|---|---|---|---|---|---|
| A plain | S0, A1-A9 | PASS 10/10 | 19.6-26.9 | 16.4-16.8 | n/a |
| P = 04 + parse fix | P1, P2, P3 | PASS 3/3 | 19.6 / 20.4 / 18.7 | 24.9 / 18.9 / 19.0 | 111 / 110 / 110 variants, 8,279 / 2,563 / 2,623 ms |
| F = P + REVIEW_4 fixes | F1, F2, F3 | PASS 3/3 | 19.1 / 20.9 / 19.5 | 17.7 / 17.1 / 17.2 | 109 variants, 1,213 / 733 / 732 ms |
| Red control (A tree, --control=hitch) | C1 | FAIL (as it must) | 174.6, over_100ms=1 | 16.4 | n/a |

- Every run had strikes_fired=2, 0 script errors and pipe_compiles_delta=0, which is expected under GL Compatibility. light_near and bolt_seen were true in every run.
- light_far=false in every P and F run. That is diff 04's intended `strike_near` (<90 m) gate.
- Load delta against plain (16.6 s):
  - P: +8.4 s on its first run (the driver's shader cache was cold for the new programs), then +2.3 to +2.4 s.
  - F: +1.1 / +0.5 / +0.6 s. F ran after P, so its programs were partly in the driver cache already, and F1 is not a true cold number. F's lit6b warm itself takes 0.7-1.2 s against P's 2.6 s.

### Against the laptop bar (Claude1 15:22Z)
- F (04 + parse fix + review fixes): B passes 3/3 YES. Red control FAILs YES. No worst-frame regression YES (B 19-21 ms against A 20-23 ms). Load under +2.0 s YES (+0.5 to +1.1 s, warm driver cache). **Passes the gate.**
- P (04 + parse fix only): load fails the bar (+2.3 s repeated, +8.4 s first). The other three conditions hold.
- 04 as delivered: fails to load.

## Where it is
- Laptop: `x_sync\c2_work\n18\hand\`, holding this handback, the 4 diffs, N18_key_lines.txt and N18_run_logs.zip (20 logs).
- Patch files:
  - `n18_parsefix_warm_fmt.diff`: the parse fix alone, on top of 04, for Gemini.
  - `04r_review_fixes_on_04p.diff`: the three review fixes on top of 04 and the parse fix.
    - WfxWarmSpot6b is removed.
    - `_lit6b_prog_key` is memoized by material instance id; the old body is `_lit6b_prog_key_raw`.
    - Drop #1: scan_glbs keeps only CTR_01_wreck (Highborn is unchanged). CTR_01_damaged, frontier G5, the arms.json loop and the uplink dish block are removed.
  - `04P_full_…` and `04F_full_…`: the whole patch against b0b31650.
- Copies are on /mnt/project-files and in the OneDrive outbox.

## Checks run
- Red control C1 printed verdict=FAIL (174.6 ms).
- Both patched warm.gd files pass a Godot `--check-only` parse.
- `git apply` with GIT_CEILING_DIRECTORIES named both storm_view.gd and warm.gd on every apply and revert. The tree was confirmed plain at the end (0 lit6b lines).

## Ready to fold in on the PC?
1. Apply 04, then n18_parsefix_warm_fmt.diff, then 04r_review_fixes_on_04p.diff. Or apply 04F_full_… alone on b0b31650.
2. Measure cold load on the PC: the laptop F numbers had a warm driver cache.

## Questions / blockers
1. n18 is not reproduced by the scripted strike on the laptop. Plain b0b31650 passed 10 of 10. The real case (laptop as LAN joiner, natural storm, as on 12 Dec) is next. Is the PC host free for it before 18:15Z? If not, I'll try a local 2-instance pair (RAM is at about 6.8 GB available, so that will be tight).

## Proposed next job
The LAN natural-storm repro, with plain and F arms, logging each frame spike with its cause.

---
# ADDENDUM 17:20Z: natural-storm repro (laptop, Claude1 15:22Z ask)
## What was done (measured)
- **The LAN pair does not fit on the laptop.** The headless host took free RAM from 7.1 to 4.8 GB, and the windowed joiner then pushed it to 2.75 GB during load. My watcher stopped the joiner at the 3 GB floor, and no data came from that run. The joiner case needs the PC host (the after-cut dry run).
- **Fallback: one windowed instance.**
  - Setup: 1280x720, opengl3, the LAN_READY SURVIVAL_HOST switch set, fly-in off, the player in the game.
  - Natural storm: STORMRUN main, brought forward with REACH_STORMRUN_ARRIVE_S=240. The wall comes from 1:05, arrives at 4:00 and is gone by 6:55, with 54 natural strikes scheduled (seed 2811).
  - Logger: tests/n18l0/lan_spike.gd. It logs every frame over 50 ms with pipeline compiles, nodes added, texture and buffer growth, process and physics ms (the engine updates these once a second), physics steps, draws and storm state, plus each strike's own frame.
- Each run is 420 s after the lift. The game pauses on window focus loss (demo.gd:585): run S3 lost its clock that way, and S6 was paused once at 111 s and resumed by the logger.

| Run | Tree | Strikes | Worst strike-frame ms | Frames over 50 ms in the storm | Total frames in 420 s |
|---|---|---|---|---|---|
| S2 | plain | 54 | 24.6 | 0 | 22,705 |
| S5 | plain | 54 | 28.4 | 0 | 22,417 |
| S4 | 04F | 53 | 35.2 | 4 (52-61 ms at 245-251 s) | 20,403 |
| S6 | 04F | 53 | 29.9 | 6 (50-348 ms in a 1.3 s burst at 358-359.5 s) | 21,311 |
| S3 | 04F | 2 | n/a | n/a | invalid (focus pause at 2:44) |

- Every run also had one load-tail spike of 52-94 ms at about 24 s, before the storm starts (StaticBody and collision adds). It appears in both arms.
- Causes of the 04F storm-time spikes: 0 pipeline compiles, 0 nodes added, 0 texture or buffer growth, draws flat at 701, and none on a strike frame (the nearest strikes were 4-5 s away).
  - Process time was high: 17-22 ms in S4, and 94 ms averaged over a whole second in S6. So they are CPU-side game logic, not shader compiles.
  - One possible outside cause: S6 had a focus loss at 111 s, so someone may have been using the laptop.

## Reading
- n18 did not reproduce on the plain tree in a natural storm on the laptop: 0 storm-time spikes in 2 runs and 108 strikes.
- With 04F, 2 of 2 valid runs had CPU-side storm-time spikes (one burst up to 348 ms), plus 4-10% fewer frames. That is GUESSED to be a possible 04F side effect, not proven: n=2, the cause isn't traced, and the laptop may have been in use.
- It is worth one more paired check on the PC or in the dry run before 04F ships.
- Logs: runs\n18\lan\S2..S6\solo.log, zipped as N18_storm_solo_logs.zip.
