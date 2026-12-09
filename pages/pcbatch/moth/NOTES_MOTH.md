# MOTH_V68 notes (Claude2, 9 Dec 2026)

Fiction: a video game. Measured = cloud lab (tests/v68moth/flylab_game.gd: the real controller, jetstall, dropmode, flightctl and real key/mouse events on a flat ground; no desert, no art). The desert rows are the PC's (ROWS_MOTH.md). Guessed = marked GUESS.

## 1. Flight: what was wrong and what changed

| switch (data ON) | what it fixes | measured with it ON | its red (switch off) |
|---|---|---|---|
| banshee_nohandover_v68 | the automatic hand-over to FLIGHT at 0 m/s after takeoff; only Z changes the mode | hover: hands off 3 s lost 0.01 m; W held 6 s: 17.6-18.6 m/s, lowest 0.67-1.43 m, no touchdown | FAIL: not in HOVER after takeoff, 0.5-1.0 m/s at 1.9 m (the 7 Dec crawl) |
| jetstall_nodouble_v68 (fix A, code from 7 Dec, now ON) | the stall sink folded into airspeed every tick | 40 m drop: peak 1.00 g, 38 m in 3.47 s | FAIL: peak 13.6 g, 38.6 m in 1.57 s (60 Hz) |
| jetstall_onegee_v68 (new) | with fix A on, a stalled jet still fell at 1.33 g: gravity counted along the path AND as the sink. Now the sink takes only the share the path does not | Z at 0 m/s: peak 0.97-0.98 g | see ROWS (r24) |
| jetstall_craftstall_v68 (new, Claude1 05:25Z option A) | stall = 0.40 x FLIGHT top = 146 m/s (lab) / 180 (desert), out of reach of HOVER's 55-66 m/s: Z from hover was a deep stall nothing recovered (not even from 400 m) | Moth + space Moth stall 44 m/s (data `stall_mps_by_craft`); Z after building speed: over stall in 0.50 s, climbing after 2.42-2.47 s | see ROWS (r25) |

Every other jet keeps 0.40 x top. 44 m/s is a feel number for Costa after flying it.

**Z after building speed, the margin (REPORT, not a bar):** the gauge builds speed the way HOVER does (W tilts the nose to -35 deg, Shift 12 s: 51-52 m/s), presses Z at 80 m with the nose still about -45 deg, then full W and the mouse pulls up once over stall. It recovers, but low: 74.1 m (60 Hz) / 75.8 m (30 Hz) of height lost from 80 m, bottoming 4-6 m over the ground. The 7 Dec PC handover gauge's bar was < 60 m; that is not met from a -45 deg dive. The pull-out is limited by FLIGHT's own pitch rate (nose -45 to -11 deg in 2 s) - no assist added (flight rule). A player who levels the nose before Z, or presses Z higher, loses less (GUESS, not gauged).

**Gauge fixes made today (the gauge, not the game):** a key tap and the mouse now last / move the same in seconds at 30 and 60 Hz (they were per frame: 30 Hz got half the mouse and a tap twice as long, which made 30 Hz zspeed FAIL at 85 m lost; now 75.8 m, PASS); a later rate starts at the craft's first place (not where the last arm left it); drop40 counts acceleration only while the craft gains speed (a long jet nose-down meets the ground with its centre 14 m up: that stop is an impact, not flight), clears a lab-takeoff crawl state before the teleport, and its time bar is the fall's mean acceleration (2 x drop / t^2 <= 1.2 g; 38 m in >= 2.54 s, the old 2.5 s bar).

## 2. Rename (names on by default: `names_v1` was already true in data; the desert play row also sets REACH_NAMES_V1=on)

Leak found: the names rules match whole words and count `_` as part of a word, so an id shown in capitals, `SPACE_BANSHEE`, never matched "Banshee". Three places show it: the hangar floor label (fps/world/presentation.gd:97, Label3D), the Spirit hangar pad label (data/v59/onebuilder/spirit_hangar.json stands[4].pad.label), the minimap craft icon (fps/ui/minimap.gd:116, drawn through names.t). Fix: one rule `Space_Banshee` -> `Space Moth` (no code change). "BANSHEE" alone was already fine.

Probe MOTHNAMES (tests/v68moth/probe_moth_names.gd): STRINGS arm = those texts built the way the game builds them, through both names doors (names.t and the TranslationServer) = 8/8 clean. SCENE arm = R23's scene (demo.gd): 140 Label/Label3D/Button texts read as the engine draws them (Node.atr), 0 show Banshee. Seating the player in each Moth was refused in the cloud tree ("Seat unavailable; stop / land first", no art), so the seated HUD was not read here: a REPORT line, not a bar; on the PC it may seat.
Reds: names off -> FAIL (0/8); the master names_v1.json put back -> FAIL (3 SPACE_BANSHEE leaks).

Audit (tests/v68moth/names_gap.gd over names_items.json, 164 strings that hold "banshee" in code + data): 122 still hold it after the rules, all ids or notes the player never sees: lower-case ids and switch names (banshee, space_banshee, banshee_v59, banshee_nohandover_v68, cov_banshee_wave_v59, stand/parking ids), effect ids (banshee_twin_plasma, banshee_fuel_rod), RIPS_REGISTER audio file names, `_doc`/status notes, the dev TESTS menu ids (the tests page has its own Banshee -> Moth rename). Every player-facing path found (Labels/Label3D/Buttons by Translation; kill feed, notices, tac maps, minimap, objective strip, HUD lines by names.t / hudimp nm()) goes through names. Not covered by a probe: text drawn only in the desert HUD while seated (PC: a screenshot pass would close it).

## 3. Report only: every craft with HOVER and FLIGHT (dropmode) modes, Z from HOVER

Read from code and data (modes.json, vehsweep.json, slice_flight_v571.json, jetstall.applies); only the Moth row is gauged.

| craft (player name) | HOVER top / boost (m/s) | FLIGHT top (m/s) | stall in FLIGHT? | Z from HOVER |
|---|---|---|---|---|
| Moth (banshee) | 55 / 66 | 365 (lab), 450 (desert row) | yes (jetstall): 0.40 x top = 146 / 180 before; **44 with craftstall** | before: **guaranteed deep stall** (66 < 146/180); now over stall in 0.5 s (gauged) |
| Space Moth (space_banshee) | 55 / 66 | 365, 450 (desert row) | yes in air: 44 with craftstall (before 146/180); none in space (jetstall skips in_space) | before: **guaranteed deep stall** in air; now as the Moth (drop40 gauged, zspeed not) |
| Trebuchet (vulture) | 22 / 30 | 180 | no: jetstall skips dropmode craft that are not on the nohandover list; the old speed floor (0.40 x top = 72) pushes it up instead | no stall possible |
| Pelican | 20 / 28 | 60 (300 on the desert vehsweep row) | no: dropship class + dropmode; floor 24 / 120 | no stall possible |
| Cicada (phantom) | 18 / 24 | 60 | no (dropmode); floor 24 | no stall possible |
| Spirit | 16 / 20 | 60 | no (dropmode); floor 24 | no stall possible |

The other stalling jets (Sabre, Seraph, Longsword, Gigas) have no HOVER mode (`jets_nohandover_v68` stays off), so no Z from hover. If step 2 turns them into HOVER craft, the same deep stall would apply (Sabre/Seraph 0.40 x top) unless they get a `stall_mps_by_craft` row too (GUESS: not gauged).

## 4. Other jets, the 40 m drop (game-wide fix A + onegee)

Lab drop40 for Sabre, Seraph, Longsword and the space Moth with every switch on and with the reds: ROWS_MOTH.md r27-r29. Gigas is not in the lab's tuning table (not on the lab map): PC row mo08 has no Gigas either (not on the desert pads that the gauge knows).
