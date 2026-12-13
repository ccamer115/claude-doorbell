# engoff_01 · hold Ctrl 3 s on the ground = engines off, Space = back on (new switch engoff_v70, ON in data). Logic only, no timing, no quiet PC needed.

From: thread "Add hold-Ctrl engine shutdown on landing" (Claude, cloud), 13 Dec 2026. Fiction: a video game.
Costa 14:40Z: in HOVER, once on the ground, hold Ctrl ~3 s with a circular ring like the hold-E exit to shut the engines off (thrust, FX, sound); Space restarts.
Write `plans\aaa\requests\engoff_01_RESULT.md`. Copy this folder to `plans\aaa\requests\engoff_01_files\` (sha256 in `SHA256.txt`; STOP if any differs).
NO Godot during Costa's play windows (10:30-11, 2:45-3:15, 6-6:40 ET). Watchdog on every run (kill past limit, mark HUNG, move on).

## What it does (switch engoff_v70; data/v70/engoff.json flag true; env REACH_ENGOFF_V70=off = G16 exactly)
- Seated hover pilot, craft resting (>= 3 gear rays, < 1.5 m/s), Ctrl held (Space not): a ring fills for 3.0 s (CTRL label, amber, like the E exit ring). Let go early = nothing.
- Ring full = ENGINES OFF: the hover step is skipped; gravity only, the hover tick's own rest-on-gear / slide / foot settle with the lever at zero. Throttle, boost,
  load and turn rates 0. Rotors spin down and plumes go out through the existing "engines off" reader (settle.engines_off, read by vehsweep/clips.gd + ffx02/bind.gd);
  vulengines + lance engines flame out; engine voices fade over 2.5 s (audio.gd). Screen note "ENGINES OFF · SPACE to restart".
- Space = engines on; the normal hover tick resumes and its rotor lift spools up from the gear by itself (no scripted lift, no levelling: no assist).
- Leaving HOVER (Z), leaving the seat, a crash, or no tick for > 5 frames drops the state (re-boarding starts as before).

## The patch (2 new game files + 1 data + 1 test, 5 one-line hooks)
- new `fps/v70/engoff/engoff.gd`, `fps/v70/engoff/engoff_ring.gd`, `data/v70/engoff.json`, `tests/v70engoff/ri_engoff.gd` (test only).
- hooks: `fps/vehicles/flight_model.gd` (hover branch), `fps/v66/l2feel/settle.gd` engines_off(), `fps/v66/vulghost/vulengines.gd`, `fps/v66/lance/engines.gd`, `fps/systems/audio.gd`.
- Base: main ed0cec89 (land-g16-1). Pre-image sha256s are in apply_engoff.py; the hook files are unchanged between v69 and ed0cec89 except audio.gd (main copy used).

## Cloud proof (Linux headless, V68 cache tree + main text overlay; logs in results/)
`ri_engoff.gd`, Drawbridge on its pad, real keys: REST PASS · CANCEL PASS (1.5 s hold: ring 0.49, still on) · SHUTDOWN PASS (off at 3.03 s) ·
QUIET PASS (3 s: rose 0.00 m, speed 0.00, load 0, rotor/plume reader off) · DEAD PASS · RESTART PASS (on in 0.03 s, rose 9.5 m in 4 s) · AIR PASS (60 m, Ctrl 4 s: never off).
Red `--control=off`: FAIL 4 (CANCEL/SHUTDOWN/QUIET/DEAD) = RED OK; RESTART rose the same 9.5 m with the switch off (take-off from the gear unchanged).
Limits: the cloud tree is not byte-identical to main (demo.gd + dropship controller.gd were the 3369a934 copies there: main's demo calls vehnet.holds_body, which the
cloud overlay lacked). DEAD does not discriminate (resting on the gear already zeroes turn rates with engines on). Sound and visuals not seen (headless).

## Steps
1. Lane `lane/engoff` from current main (ed0cec89 or newer; if rulings ffc9bfd0 landed, from that). `python engoff_01_files\apply_engoff.py <lane source>` -> `ENGOFF PATCH OK`
   (paste the 5 `pre` lines; DIFFERS is fine if git apply succeeded). `--check-only` parse of the 7 changed/new .gd files: 0 errors.
2. `ri_engoff.gd` twice (on, then `-- --control=off`), headless, REACH_NOGRAB=1, watchdog 900 s:
   `<Godot> --headless --path . -s res://tests/v70engoff/ri_engoff.gd [-- --control=off]` -> on: `ENGOFF: PASS (0)`; off: `ENGOFF: FAIL (...) RED OK`. Paste the 7 step lines of each.
3. `run_golden.py check` -> 6/6 (expected: no diff; the switch adds nothing at boot and nothing runs unless a pilot holds Ctrl on the ground).
4. Once by hand if possible (not timed, outside play windows): a Crossbow (falcon) on its pad, same keys; say if the plumes and rotor go out.
5. Switch ledger: one NEW name REACH_ENGOFF_V70 (expected; Costa-requested feature, rule 8 "new work behind switches"). rule_checks boot will name it RED until the
   ledger takes it: let a green run write it, as usual for a new switch.
6. Land when green (ff-only with old-sha guard, tag land-engoff-1) for the next cut. Bats: PLAY.bat nothing (ON from data); PLAY_SAFE.bat add `set REACH_ENGOFF_V70=off`.
