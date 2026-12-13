# fl_01 (thread "Fix weak Drawbridge forward flight", cloud, 13 Dec 2026 ~15:45Z): apply + golden + gauges + bot + land FLIGHT OOMPH + GROUNDHIT. Fiction: a video game.

Costa asked for it at Check A on G16_2026-12-13_0935 (main ed0cec89): hover craft have no push in forward flight, a 25 m/s belly hit in HOVER costs nothing, and a nose-down ground touch in FLIGHT "backs the craft up". Target: the Check B cut (2:15 pm ET).
No new switch (burn the boats; rollback = git). Logic only, watchdog on every run, no timing (no perf risk: 3 arithmetic lines per tick). No Godot during Costa's play windows.

## Files
`fl_01.patch` (sha256 6fcb02f473e838b6037ec49603ffcefbbaea54d89acfa488767c2b4944afb6db), made against main ed0cec89 for controller.gd / stallflight.gd / stallflight.json / the gauge, and against snapshot 3369a934 for `fps/vehicles/flight_hover.gd` and `data/v58/craft.json` (those two could not be read from the PC: hardlinked). 6 files, +184 -13:
- `fps/v69/stallflight/stallflight.gd`: a flying craft may have its own `induced` (drag from lift); without a value it is the Crash Lab number as before.
- `data/v69/stallflight.json`: rows pelican, falcon, hawk, vulture get `induced 0.8` (was the falling-wreck 3.2) and `thrust_static_g 0.8` (was 0.6). Fighters untouched.
- `fps/actors/dropship/controller.gd`: `v69_hover_hit()` (HOVER impact damage through the one hull pool); in `v58_crash_tick` a FLIGHT hit from 12 m/s costs hull, no CRAWL after a hit, no stuck-CRAWL for a craft with a HOVER mode.
- `fps/vehicles/flight_hover.gd`: `_move` reads the closing speed (and the sink the landing feet take away) and calls `v69_hover_hit`.
- `data/v58/craft.json`: the new numbers (damage_from_mps 12, soft_share 0.25, crawl_on_hit 0, stuck_crawl_hover 0, hover_impact_from/hard/kill 12/25/40, hard_share 0.5).
- `tests/v69stallflight/stallflight.gd`: new arms `oomph`, `hithover`, `hitplane` (red for the last two: `--control=old`).

## Steps
1. Lane worktree from integration main (your usual recipe, branch `lane/flightoomph`). From the worktree root: `git apply -p2 --check <requests>\fl_01.patch`, then `git apply -p2 <requests>\fl_01.patch`. If `--check` fails on ANY file: STOP, write the RESULT with the failing file (most likely flight_hover.gd or craft.json moved since 3369a934), no landing.
2. Parse: `--check-only --script` on the 3 changed .gd under fps/ : 0 errors.
3. Golden `check --jobs 2`. EXPECTED TO MOVE: `g_flight_tape` (the Drawbridge now flies with less drag and more push in FLIGHT). Paste the diff head; if flight_tape is the only red, treat it as re-record request RR-F2 for the coordinator (do not land before the coordinator records it). Any OTHER red: STOP.
4. Gauge rows (headless, PLAY.bat env as base, `--fixed-fps 60 --script res://tests/v69stallflight/stallflight.gd -- <args>`, 400 s watchdog, output to a file). Expected, with the cloud's numbers:
   a. `--arm=oomph` PASS (Drawbridge: never stalled, 122 m/s after 12 s, 152 m lost)
   b. `--arm=oomph --craft=falcon --table` PASS (109 m/s, 114 m lost)
   c. `--arm=oomph --craft=trebuchet` PASS (127 m/s, 165 m lost)
   d. RED `--arm=oomph --set=induced=3.2 --set=thrust_static_g=0.6` FAIL (stalled after 6.1 s, 85 m/s, 251 m lost) = the bug
   e. `--arm=hithover` PASS and `--arm=hithover --craft=falcon --table` PASS (25 m/s hit leaves hull 75 % / 68 %; 5 m/s landing 100 %)
   f. RED `--arm=hithover --control=old` FAIL HITHOVER-DAMAGE (hull 100 %) = the bug
   g. `--arm=hitplane` PASS and `--arm=hitplane --craft=falcon --table` PASS (hull 87 % / 89 %, never in the CRAWL, 0.00 m backward)
   h. RED `--arm=hitplane --control=old` FAIL HITPLANE-DAMAGE, HITPLANE-NOCRAWL = the bug
   i. Unchanged arms, all PASS: `topspeed` (224-225 of 225), `climb`, `boost`, `nostop`, `dive`, `handsoff`, `unit`, `off`, `entry`, `flyseq`, `nohelp`; and `topspeed|climb|boost|nostop --craft=falcon --table`.
   The cloud rig had no hull art (stand-in model): on the PC the real hull collides, so e/g numbers may differ a little; the verdicts must hold. If g shows any backward movement on the PC (HITPLANE-NOBACK), paste the line: the cloud could not reproduce the push-out itself, only the CRAWL that causes it.
5. Bot check (far10 recipe, label fl01): rc 0, SCRIPT ERROR 0.
6. Land: integration tree clean on main, no Godot running on it, old-sha guard, `git merge --ff-only lane/flightoomph`. Tag `land-oomph-1`. No push. No bat changes.
Write `fl_01_RESULT.md`: landed sha, golden line, every gauge verdict line, bot line.

Cloud verdict lines for every row above: `/mnt/project-files/flight-oomph/cloud_logs/` (Godot 4.7.2 headless, tree 3369a934 + the current PC flight files, G16 PLAY.bat env).
