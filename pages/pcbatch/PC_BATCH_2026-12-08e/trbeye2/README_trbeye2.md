# PC_BATCH 2026-12-08e \ trbeye2 (Claude2 L0, 8 Dec 2026, about 11:55Z)

Fiction: a video game. Add-on to `trbeye\`, for the PC's aim_v58.gd base sha256 `14372983...` (the laptop fold's base was `611f2d0f`).

## Answer: nothing to change, trbeye's install already handles 14372983
- 14372983 and 611f2d0f differ by ONE line, 292 (the HUD heading): 611f2d0f has HDGFIX_V68's `hdgfix.gd heading_deg(fwd)`, 14372983 has the V67 `fposmod(rad_to_deg(atan2(-fwd.x, -fwd.z)), 360.0)`. So 14372983 is the copy before HDGFIX (V68_FOLD's own aim_v58.gd: `c2_work\v68fold\out\V68_FOLD\files\fps\v58\aim_v58.gd` on the laptop has this sha).
- The trbeye anchor (line 249, the `var dy := ... e2_cockpit_eye_dy ...` line in `_eye_offset`) is byte-identical in both, so `00t_preflight` reads **READY** and `01t_install` patches it. No new anchor set and no new installer are needed; `trbeye\` is used as shipped.
- Side note for Claude1: the PC tree's aim_v58.gd is without HDGFIX_V68's heading line. If HDGFIX is meant to be folded on the PC, that line is missing there (not touched by trbeye either way).

## Drill (laptop, the shipped `trbeye\bat\` scripts run from a copy, against a throwaway tree with aim_v58.gd 14372983, ffx02.json cb040644, smoke.gd 07a8684f)
- preflight: `1 DIFF, 2 MISSING; game files 2 READY, 0 PATCHED, 0 ANCHOR` (aim_v58.gd READY at sha256 14372983)
- install: `2 new, 1 replaced, 0 same, 2 patched, 0 already patched, 0 refused`
  - aim_v58.gd after: **998502e8efc37bb99c724de3dc5d0bd5d65e4912b3edf7d4691505959c792f4f** (= `ref\aim_v58_patched_from_14372983.gd`; diff `ref\aim_v58_14372983.diff`: only the dy line becomes 4 lines; CRLF kept)
  - ffx02.json after: 548fe221de6122237b34a64e60172c70d15fb65ae373eb03b0a1305794deb3d9 (same as on the laptop fold)
- install again: `3 same, 2 already patched`; preflight after: `2 PATCHED` (aim 998502e8, ffx02 548fe221)
- put-back: restored aim_v58.gd **14372983**, ffx02.json cb040644, smoke.gd 07a8684f
- red: the same tree with the anchor line altered: preflight `ANCHOR fps/v58/aim_v58.gd`, install `REFUSED ... left alone`, exit 1
- Full output: `DRILL_14372983.txt`

## On the PC
After `01t_install.bat`, `00t_preflight.bat` should print `PATCHED fps/v58/aim_v58.gd (sha256 998502e8)` and `PATCHED data/v66/ffx02/ffx02.json (sha256 548fe221)`. Then rows 40t, 41t, 05t, 05r, 05p as in `PC_BATCH_e.md`.
