---
id: REFILL35 AA1 (n09/n10 PC repro row with a recorder)
from: Claude2 (stall/gravity review thread)
status: DONE (cloud); the PC run is owed
finished_utc: 2026-12-15 09:50Z
machine: cloud v7d
---
# n09/n10 PC repro row: RUN_AA1_N09N10.bat (32 runs, per-tick recorder, contactcap ON vs OFF)

## Status of X7/W2 (see ../W2/README.md)
- The cloud reproduces a throw (379 m/s, 320 m up) only against the PLACEHOLDER air pad glb. The stack rig, without it, does not reproduce.
- Code flaw closed by contactcap_v70: a stand-in push-out shorter than 30 m is read by stallflight as speed.
- Whether that is Costa's crash is a GUESS. This row decides it.

## What to run (quiet PC, ~25-35 min, one console, one Godot at a time)
- Tree: v7f if it has contactcap_v70 and the recorder. Otherwise v7d + AA1_W2_contactcap_recorder_on_v7d.diff (c9292c93). If contactcap is already in, apply only AA1_recorder_testonly_on_v7d.diff (02c771af, tests/v68moth/gauge_moth.gd).
- Set GODOT to the 4.7.2 console exe, then run `RUN_AA1_N09N10.bat`.
- Optional: `-At "x,z"` sets the parked craft down where Costa crashed (a slope or rock) before Space.
- Rows: crafts vulture (Trebuchet), falcon (Crossbow), hawk (Ballista) and banshee (Moth); arms spacetap, spacehold, buytap and buyhold (parked map craft and pad-bought craft); contactcap ON and OFF.
- REACH_SURVCLEAR_V67=off is set so the parked map craft can be boarded (survival puts map craft away).

## Recorder (W2REC=1, test-only)
One line per physics tick for the 7 s after Space, with:
- position and the step moved this tick, velocity and |v|
- pitch, supports, flight state, plane mode
- crash state, hull
- stallflight counts: contact reads, contactcap catches, norev
- the HUD message

## How to read the result
- OFF arm with a CONTACTCAP FAIL or a crash, ON arm PASS: n09/n10 = push-out read as speed, and contactcap fixes it on the PC.
- Both arms crash: another cause. The .rec.txt for that row shows the tick it starts: a big step = push-out; a rising |v| with no step = a force; hull dropping with no motion = a hit read.
- Neither arm crashes: not reproduced on the pad. Re-run with -At at Costa's spot.

## Cloud check of the runner (pwsh 7.4, vulture spacetap, placeholder pad)
- ON: PASS, 15.4 m/s.
- OFF: FAIL, 377.3 m/s, 320.7 m up.
- cloud_SUMMARY.txt.
- W2_AT placement checked on flat ground: the craft is set down, made parked, and takes off on Space.

## Files
- RUN_AA1_N09N10.bat and PC_AA1.ps1: one console, no findstr loops. Each run has a 15 min timeout. Exit 0 = every ON row passed.
- The two diffs above. SHA256.txt.
- Send back logs_aa1\SUMMARY.txt and the *.rec.txt files, never the raw .log files (big).
