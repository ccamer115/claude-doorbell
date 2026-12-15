# K2: 5 missing res:// preloads (respath gate) - 15 Dec, cloud
Diff: K2_on_v7b_J4_K1.diff (sha256 e81c8ad8...), on v7b b41d8750 + J4 9ab53915 + K1 0596c6f6. Tests and baseline only; no game code, data or switch. Nothing deleted.

| file | missing path | verdict | action |
|---|---|---|---|
| tests/v68/crushcover/lab_crushcover.gd | fps/v68/shellopen/shellopen.gd | BROKEN (const preload: Parse Error) | FIXED: run-time load after ResourceLoader.exists(); absent = "CRUSHCOVER-LAB: NOTRUN" exit 3 (never PASS) |
| tests/v68/crushcover/real_mgr_crush.gd | same | BROKEN (unguarded load) | FIXED: same guard, NOTRUN exit 3 |
| tests/v68/ri_flight/ri_flight.gd | fps/v68/gscrape/gscrape.gd | gs_* rows already SKIP in _requirements(); one diagnostic read was unguarded | FIXED: read behind FileAccess.file_exists() |
| tests/v70u4race/ri_seatrace.gd | fps/v70/oneseat/oneseat.gd | guarded already (prints "absent") | LIST only, harmless |
| tests/v67s4_bombardlag/probe_cause.gd | tests/v67s4_bombardlag/prof.gd | guarded already (measurement-build-only file) | LIST only, harmless |

Root cause: shellopen_v68 and gscrape_v68 were never landed on PC main (no history in this repo); the labs were written against laptop/cloud copies.
Consequence for the game: crushcover_v68 (fps/v66/crash/mgr.gd:212) only shields players inside an E2 in shellopen's drawn form, so without shellopen it
can never spare anyone inside an E2. It is OFF in data (data/v68/crushcover/crushcover_v68.json on=false), so nothing changes today.
For Costa's list (rule 14): land shellopen_v68 + gscrape_v68 from the laptop, or retire crushcover's E2 arm and these 2 labs + the gs_* rows.

Evidence (Godot 4.7.2 headless, cloud):
- before: lab_crushcover.gd -> "SCRIPT ERROR: Parse Error: Preload file res://fps/v68/shellopen/shellopen.gd does not exist."
- after: "CRUSHCOVER-LAB: NOTRUN (shellopen_v68 is not in this tree ...)" rc 3; "REAL-MGR-CRUSH: NOTRUN" rc 3.
- respath check GREEN (5 known, reasons updated), respath selftest PASS, lint_skip PASS (0 rows).
