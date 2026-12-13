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
