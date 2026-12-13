# death_01 · ship-death hitches: build the death-only shaders behind the load screen (LITKEY). QUIET PC for steps 3-5.

From: thread "Fix hitches when Amalgam ships explode" (Claude, cloud), 13 Dec 2026. Fiction: a video game. No new switch (rollback = git).
Write `plans\aaa\requests\death_01_RESULT.md`. Files: `death_01_files\` (sha256 in `death_01_sha256.txt`; STOP if any differs).

## What was found (cloud, main snapshot 3369a934, Godot 4.7.2 source read + a shader-build counter)
Method: the real game windowed under Xvfb + Mesa with `MESA_GLSL=dump`, counting shader programs built between game log lines, on Astra's RB-A19
death probe (`cicada fatal base`). Frame times in the cloud mean nothing; the counts are exact.
- The frame of the FIRST FLAME builds 6 programs, the frame of the FIRST WRECK builds 5 (main, two runs, same numbers). All 11 belong to two shaders
  that are never drawn before a craft dies: the damage fire batch (`vehsmoke.gd`) and the hull-darken pass (`ffx02/hull.gd` DARK_CODE).
  The Compatibility renderer builds a shader's programs at its first draw, inside draw, every launch (about 4 default ones + the one used).
- The smoke and fire batches' own 4-tick warm runs too early in the load (the play program is still built on the first real flame).
- A blast-sized omni light alone builds 0 programs at three base views (`probe_litkey.gd flash`, main): everything in view was already lit once.
  So the light is not the main cause, and fps_20's lit pass (patch 6) is not expected to remove these frames. Note for the fps lane: that pass
  (and warmsweep) turn an omni AND a spot light on together; the engine keys programs on omni and spot separately, so they build the omni+spot
  program, not the omni-only one a blast uses. If patch 6 is kept, light them one after the other.
- With the fix: first-wreck frame 5 -> 0 programs, first-flame frame 6 -> 0 (cloud gate DEATH-PROGRAMS: main 11 RED twice, fix 0 GREEN; `tools/check_death_programs.py`).
- Also seen, not fixed here: when a pooled craft type first comes into view it builds 12-17 programs (Cicada 14, Dragonfly 17, at the probe's
  staging). That is a first-ARRIVAL hitch, not a death hitch; the pooled-mesh half of fps patch 6 is the right idea for it.
- Dragonfly: the probe's `dragonfly fatal` case is INVALID in the cloud (the base AA gun shoots the staged craft during staging; a fixture fault in
  RB-A19, not a game fault). That accidental shot-down death built 0 programs on the fixed tree. Expect the same INVALID on the PC; report it and move on.
- Not fixed here (CPU, same in both arms): the wreck build (soot copies 244 materials for one Cicada, no spare) ~19 ms and the impact tick ~75 ms
  in the cloud. If the PC still shows 40-60 ms at IMPACT after this, that is the next job.

## The patch (4 edits + 2 new files)
- `fps/v69/litkey/litkey.gd` (new): `warm_death()` draws the hull-darken shader lit and unlit under the sand in view; `rearm()` runs the smoke + fire warm again.
- `fps/v66/wfxwarm/warm.gd`: 2 hooks in the load-end warm (`_bury69`, and where its stand-ins are freed).
- `fps/v66/ffx02/hull.gd`: `dark_shader()` accessor (same shared shader).
- `fps/v68/vehsmoke/vehsmoke.gd`: Astra's RB-A19 `02_fire_warm` (fire batch gets the same idle warm as smoke), unchanged.
- `tests/v69litkey/probe_litkey.gd` (new, test only).

## Steps
1. Branch `lane/death` from current main (24553a7d or newer). `python death_01_files\apply_litkey.py <lane source>` -> `LITKEY PATCH OK`
   (it prints each pre-image sha; "DIFFERS" is fine if the diff applied, paste those lines). If fps_20's patch 6 warm.gd has landed, the diff may
   not fit: STOP and report.
2. Untimed, any time: `run_golden.py check` 6/6 (the patch adds no node that outlives the load-end warm; any golden diff = STOP). Boot the desert once
   windowed and paste the three `LITKEY:` lines (hull-darken lit + unlit; smoke and fire warm again, twice). SCRIPT ERROR count must be 0.
3. QUIET, windowed, the death probe. A = main, B = lane/death, on disposable copies with `death_01_files\diag\RB-A19_01_in_view.diff` applied to both
   (Astra's PROBE.md rules: never in the shipping tree). One process per case, ABAB, 2 runs each:
   `<Godot> --path . --windowed --resolution 1600x900 --script res://tests/v66crash/probe_ship_death.gd -- <case> base`
   for `cicada fatal`, `cicada air`, `pelican fatal`, `falcon fatal` (and `dragonfly fatal` once: see above). Fresh launch each time (the cost
   is once per launch). Only `cicada fatal` was run in the cloud.
   Report per run: the `A19 LONG ... disable|impact` lines, `A19 FIRE`, `A19 IMPACT`, `A19 BUILD`, `A19 RESULT`.
   PASS = no B run has an `A19 LONG` in `disable` or `impact`, and both A `cicada fatal` runs have one. If A is clean,
   say so: no claim is made.
4. QUIET, survival, the fps_19/fps_20 method unchanged (surv_peak8.gd, DIAG_MS=150, nolose + refill, valid only if the clock reaches 1270 and the
   Cicada SURVDROP line is there): ABAB (2 + 2). Report every DIAGSPLIT/DIAGLONG over 300 ms with the SURVIVAL/SURVDROP line before it, load time,
   mean / 1 % low. Screen: load within +0.5 s, mean within 3 %.
5. QUIET, optional, 1 run each on A and B: `... --script res://tests/v69litkey/probe_litkey.gd -- flash`. Paste the `LK FLASH ... end` and `LK RESULT`
   lines. If B is RED (a first flash more than 50 ms over the median), the lit-program case exists on the PC after all: say so, and step C
   (`death_01_files\optional\litkey_hold.diff`, one zero-energy omni light over the whole map) becomes the next request. Do not apply it now.
6. If 3 passes and 4 shows no regression: commit "LITKEY: death-only shaders built at load end (death_01)", tag `lane-death-1`. Don't land; paste the sha.
   Watchdog every run (900 s); a hung run is marked HUNG and skipped.
