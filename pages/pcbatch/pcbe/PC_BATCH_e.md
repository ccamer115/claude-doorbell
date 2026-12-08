# PC_BATCH 2026-12-08e (Claude2 L0, 8 Dec 2026, about 11:50Z)

One batch, three parts. Fiction: a video game. No bar or pass rule is loosened, and nothing assists the craft. Use the V68 fold tree as before (TREE / GODOT at the top of each bat, or set them first). One Godot at a time. Every row bat sets `REACH_DESERTRIM_V67=on`.

| part | folder | what | rows |
|---|---|---|---|
| 1 | `trbeye\` | TRBEYE_V68: the Trebuchet E2 cockpit camera on the approved point 6.35 m (Claude1 11:01Z, review 6239079304; Costa approved 11:32Z), plus the TRBE2 PIT v2 gauge (Trebuchet thread) | 40t, 41t, 05t, 05r, 05p |
| 2 | `e2b\` | EDGECAPS_V68 e2b (edge-caps thread): the E2 interior after the PC's row 34 lock | 31b-35b (replace e2's 31-35) |
| 3 | `lip\` | EDGECAPS_V68 08e (edge-caps thread): fbwalk.gd lip-stop counting | 01f, 02f (replace 08d's 01e/02e) |

## Run order
1. `lip\`: `bat\00f_preflight.bat` (expect fbwalk.gd DIFF = 08d's 07e45a63), copy `lip\tree\tests\v68\unstick\fbwalk.gd` in (ed344b0c), then 01f, 02f (`bat\99f_run_08e.bat`). See `lip\APPLY_08e.md`, `lip\ROWS_08e.md`.
2. `trbeye\`: `bat\00t_preflight.bat`, `bat\01t_install.bat -DryRun`, `bat\01t_install.bat`, then 40t, 41t, 05t, 05r, 05p (`bat\99t_run_trbeye.bat`).
3. `e2b\`: e2 must be folded first. `bat\00c_preflight_e2b.bat` (expect `2 SAME` once its 2 files are copied in), then 31b-33b (headless, about a minute each) and 34b-35b (desert, windowed, up to 40 min each, timeout 2400 s; `bat\99c_run_e2b.bat`). See `e2b\APPLY_E2b.md`, `e2b\ROWS_E2b.md`.

Desert rows (05t, 05r, 05p, 34b, 35b) last in each part; the headless ones first.

## Part 1: trbeye (Claude2 L0)
**The fix.** The E2 cockpit eye is `seat_anchor + aim.json cockpit_eye_offset[actor] + ffx02 e2_cockpit_eye_dy` (fps/v58/aim_v58.gd `_eye_offset`). aim.json has no `vulture` row, so the Trebuchet uses `default` [0, 0.45, -0.4]; E2 adds dy 0.30. Seat 5.45 + 0.45 + 0.30 = 6.20 m, 0.15 m under the approved camera point 6.35 m (the view Costa approved on 7 Dec; `cockpit.camera_point_model_m` in the E2 sockets file).
- New switch `trbeye_v68` (data/v66/ffx02/ffx02.json flags, **data default true**; env `REACH_TRBEYE_V68=off` = today). On: dy = new value `e2_cockpit_eye_dy_trbeye` 0.45, so the eye is 5.45 + 0.45 + 0.45 = 6.35 m. Off: dy = `e2_cockpit_eye_dy` 0.30 (6.20 m), unchanged.
- **E2 only. T1 is untouched**: T1 shares the actor id `vulture` but gets no dy (the dy applies only while E2 is the Vulture's model and `e2_cockpit_drawn` is on), so T1 stays on the default row (5.90 m) with the switch on or off. The PIT v2 APPLY suggested a new aim row `vulture` y 0.90; that would have given E2 1.20 (6.65 m, with the dy on top) and moved T1 too, so the dy route is used instead (Claude1 told).
- No other game value changes. The two game files are PATCHED in place by `install_t.ps1` (exact anchors, line ends kept, the original saved to `putback\<UTC>\` first), so your versions keep everything else:
  - `data/v66/ffx02/ffx02.json`: + flag `trbeye_v68`: true, + value `e2_cockpit_eye_dy_trbeye`: 0.45, `_e2_cockpit_doc` updated.
  - `fps/v58/aim_v58.gd` `_eye_offset`: the one dy line becomes 4 lines (trbeye on ? e2_cockpit_eye_dy_trbeye : e2_cockpit_eye_dy).
  - `ref\patched_on_laptop_fold\` holds the laptop fold's patched copies (aim 9723587b, ffx02 548fe221) for comparison; their bases there were aim 611f2d0f, ffx02 cb040644. `00t_preflight` prints READY (anchors found), PATCHED or ANCHOR (install will refuse that file: send me the preflight line).
- Test files copied in (`tree\`): `tests/trbe2_smoke/smoke.gd` (PIT v2, b9662425; base 07a8684f), `tests/trbe2_smoke/pitview.gd` (new, 4d705053), `tests/trbe2_smoke/trbeye_probe.gd` (new, 7cb933f5).
- Put-back: `09t_putback.bat <UTC>` restores the replaced smoke.gd and both unpatched game files; new files are listed, not deleted.

**Rows** (`trbeye\bat\`; `run_row.ps1` is the main batch's, with the Rim default):
| row | env | green / red |
|---|---|---|
| 40t | headless probe | `TRBEYE: PASS` (E2 on: 6.350; trbeye off: 6.200; T1 5.900 with it on and off) |
| 41t | probe `--expect-on=6.20` | red: `TRBEYE: FAIL` (exit 1) |
| 05t | row 05 env + `REACH_TRBEYE_V68=on` | `TRBE2 PITREDS PASS`, `PIT PASS` (open 53-57 %), `PITEYE PASS camera height 6.35 m`, VERDICT PASS |
| 05r | row 05 env + `REACH_TRBEYE_V68=off` | red: `PITEYE FAIL` (6.20 m, -0.15), `PIT FAIL` (about 49 % open, under 50) |
| 05p | `TRBE2_PITRED=eye` (as sent) | red: `PIT FAIL` (about 34 %), `PITEYE FAIL` (5.90 m) |
Gates as Claude1 ruled: PIT open 50-99 %, glass light 0.75 or more, PITEYE within 0.05 m. 05t/05r replace the main batch's row 05 for the PIT lines (row 05's other steps run as before, a few seconds later). Expected lines: `ref\pit_v2_as_sent\ROWS_TRBE2_PIT.md`.

## Part 2: e2b (edge-caps thread, as sent)
- 234 files, hashed by its sender: `SHA256_as_sent.txt`. **One change in this copy:** rows 31b, 32b and 33b (bare, headless) had no Rim line and e2b's own `run_row.ps1` has no Rim default, so `REACH_DESERTRIM_V67=on` is added at the front of their env (Rim is standing for every row; bare mode does not load the desert, so it changes nothing there). 34b/35b already set it. `SHA256.txt` here is over this copy.
- The as-sent package, untouched: `Claude2\deliverables\EDGECAPS_V68\e2b\`.
- Rows 34b/35b set `E2BIND=REACH_FFX02_TREBUCHET_E2_V66=on` unless you set E2BIND first; desert timeout 2400 s.

## Part 3: lip (edge-caps thread 08e, as sent)
- 14 files, unchanged (its own `SHA256.txt`). The as-sent copy is also at `Claude2\deliverables\EDGECAPS_V68\08e\`.
- Rows 20e/21e need no rerun (the lean route is unchanged).

## Checked on the laptop
- Fold copy: the 3 test files copied, both game files patched (backups fold_backups\trbe2pit08e). `--check-only`: aim_v58.gd, pitview.gd, smoke.gd and the ffx02 loader exit 0, 0 errors; red (a broken script) Parse Error.
- trbeye_probe on the fold: green PASS (6.350 / 6.200 / 5.900 / 5.900), red `--expect-on=6.20` FAIL exit 1 (`ref\trbeye_probe_laptop_*.log`).
- Install drill on a throwaway tree holding the fold's pre-change files: preflight `1 DIFF, 2 MISSING; 2 READY`; install `2 new, 1 replaced, 2 patched`; the patched files are byte-identical to the fold's (aim 9723587b, ffx02 548fe221); a second install gives `3 same, 2 already patched`; put-back restored aim 611f2d0f, ffx02 cb040644, smoke 07a8684f. Red: an aim_v58.gd with the anchor line changed gives preflight `ANCHOR` and install `REFUSED ... left alone`, exit 1 (the ffx02 flag is still added there; harmless without the aim patch, and put-back restores it). No project.godot: `REFUSED`.
- **Not run on the laptop:** rows 05t/05r/05p and 34b/35b load the desert (7.2 GB free needed; the laptop has about 4.4 GB). 31b-33b and 01f/02f were run by their senders in the cloud (see their CHECKS.txt).

## Contents
- `trbeye\`: `tree\` (3 test files), `bat\` (00t, 01t, 09t, 40t, 41t, 05t, 05r, 05p, 99t, install_t/preflight_t/putback_t.ps1, run_row.ps1), `ref\`
- `e2b\`: as sent + Rim on 31b-33b; `SHA256_as_sent.txt`, `SHA256.txt`
- `lip\`: 08e as sent
- `SHA256.txt` (every file but SHA256.txt / READY.txt), then `READY.txt` written last
