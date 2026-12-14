# R3_11 (refill R11) i109 Crossbow engine stutter + i86 Ballista jitter: re-check on main fec5a422 (cloud, 15:24 Z 14 Dec 2026). Fiction: a video game. Nothing pushed.

## Verdicts
- **i109: DONE (diff still to land).** On fec5a422 `data/v67/s4fix.json` still has `"enginehold_v67": false`, so the takeoff engine rev still ships.
  The R4 diff enginehold_v67_on_3b73c817.diff (sha256 afbe2120..., 2 files: data/v67/s4fix.json flag ON + doc, tests/v67s4_fix/r4a_enginehold.gd gauge)
  applies clean on fec5a422. The hover bob 2 km out is already fixed on main by hoverground_v70 (data/v70/mon5.json), confirmed again below.
- **i86: CLOSED-already-landed.** tiltinterp_v66 + tiltcap_v66 default ON on fec5a422 (probe prints "tiltinterp true, tiltcap true").

## Proof (existing, RED R4 on 3b73c817)
/mnt/project-files/CRV17C/RED/R4/i109/i109.md, STATUS.md, logs/, probes/ ; /mnt/project-files/CRV17C/RED/R4/i86/i86.md, STATUS.md, logs/, probes/.

## Re-run on fec5a422 (Godot 4.7.2 linux headless; logs R3_11/logs/)
i109 enginehold (fec5a422 + enginehold diff; tests/v67s4_fix/r4a_enginehold.gd, Space held on pad A-2, 92 frames):
- ON: `S4FIX-ENGINEHOLD: PASS 92 frames on the pad with lift held: 1 engine-load jumps > 0.25 (bar <= 1), 3 landed flips; climbed 14.4 m in 4 s; switch true`, exit 0
- red REACH_ENGINEHOLD_V67=off (= fec5a422 as shipped): `S4FIX-ENGINEHOLD: FAIL ... 3 engine-load jumps > 0.25 ...; switch false`, exit 1
i109 hover bob (tests/v70mon5/hoverbob.gd, HOVERBOB_H=6 HOVERBOB_V=15; height_2m rebuilt from far_16m.r16 with R4's probes/mk_h2m.py in my copy only, restored after):
- ON: `HOVERGROUND PASS (0 spots over 3 m climb or 20 m/s2 jolt; switch true)`
- red REACH_HOVERGROUND_V70=off: `HOVERGROUND FAIL (2 spots ...)`: (1414,1414) y range 25.17 m, (-2000,0) 11.20 m. Same as 3b73c817.
i86 (R4 probe r4a_hawkjit.gd, --headless --max-fps 144 -- --only=hawk; first row "Seat unavailable" SKIP is the known probe artifact):
- ON: hawk FLIGHT 70.8 m/s, drawn-model jitter p95 0.25 / max 0.54 cm vs raw physics p95 138.3 cm; ONEW row MODEL 0.0 cm / 0.04 deg PASS; `ONEWPROBE: PASS (0)`, exit 0
- red REACH_TILTINTERP_V66=off: drawn p95 108.4 cm (= raw); MODEL 105.4 cm / 3.00 deg FAIL; `ONEWPROBE: FAIL (1)`, exit 1
  (3b73c817: ON flight p95 0.22 cm; red flight 95.9 cm / 3.00 deg.)

## PLAY_SAFE
`set REACH_ENGINEHOLD_V67=off` (i109, new default ON). i86 existing switch: `set REACH_TILTINTERP_V66=off`. hoverground existing: `set REACH_HOVERGROUND_V70=off`.

## PC owed
- Land enginehold_v67_on_3b73c817.diff on main (applies clean on fec5a422).
- Optional feel: Crossbow ~2 km out over rough Rim ground, brush slopes, no climb/bounce; hold Space on the pad, steady spool (audio not listened in cloud).
- Optional i86 look: PLAY_DESERT, Ballista from req pad, HOVER ~20 m/s and FLIGHT ~70 m/s: no hull shimmer vs camera; red REACH_TILTINTERP_V66=off shows the hitch.
