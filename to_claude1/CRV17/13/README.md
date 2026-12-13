# CRV17 item 13: EDGECAPS_V68 "522/532 Anvil caps fail to place in merged mode" (Claude2 cloud, 13 Dec 2026). Fiction: a video game.

**Verdict: no cap fails to place. All 10 caps that have a body to go on are placed. The other 522 belong to buildings and wall pieces that the S4g base does not build.
They were logged as 79 warnings and 47 `refused` entries. The patch skips them on one print line. Switch `edgecapsbuilt_v70`: data default ON (Claude1 16:56Z). The off switch and red control is `REACH_EDGECAPSBUILT_V70=off`.**

## Diagnosis (measured, cloud, headless Godot 4.7.2)
- 532 = the caps in `anvil_v68.json` (42 entries) times the places of **all ten buildings + the full wall kit** (walkway 198, firing step 172, titanium 91, gate 44, sensor tower 9, Command 8, reactor 3, shield tower 3, depot 2, barracks 1, research 1).
- PLAY/HOST set `s4gstart_v67=on`, so `anvil_layout.gd` builds only Command, the Vehicle Depot and the Air Pad, and **no wall kit** (`s4g.keep_building` / `walls_on`). Command 8 + Depot 2 = **10 = "10 caps added"**, which is exactly what the smoke log shows.
- The rest: "no place for piece" once per cap (32) and "cap 38/39 wants place N of unsc_firing_step_R4.glb, which has 0" (47). That is **79 warnings**, 2 log lines each in Godot, which matches the review's "60+ EDGECAPS warnings drown real errors". There are also 47 `refused` entries.
- To show placement itself works: with `REACH_S4G_CONTROL=allbuildings` (all ten buildings + walls) the loader adds **532 of 532**.
- So there is nothing to snag on where the caps are missing: those pieces are not in the world. The real defect is log noise plus false `refused` entries.

## Fix (`13_edgecapsbuilt_v70.diff`, `git apply` -p1 on 8d973774; also applies after flyhitch and item 15)
- `fps/v68/edgecaps/edgecaps.gd` `apply()`: when the switch is on and `places` is non-empty, a piece that is absent from `places` (not built) is skipped and counted, with no warning and no refusal. One line names the skipped pieces: `EDGECAPS_V68 anvil_v68: 32 cap entries skipped, their pieces not built in this layout: ...`.
- These still warn and refuse as before: an empty `places` map (probe_anvil68 `--redrefuse`: the layout lost all its pieces), an `only` index past the end of a piece that IS built, a stamp mismatch, and a missing node body.
- `data/v68/edgecaps/edgecaps.json`: `"edgecapsbuilt_v70": true`. Off = the old code path byte for byte (`built` is false).
- Gauge `tests/v70capsplace/ri_capsplace.gd` (headless, 2 s): it builds the real AnvilLayoutV66 and computes the expected count itself from the layout json + s4g keep list + `only` lists. ADDED: shapes == loader `added` == expected. REFUSE: no `anvil_v68` refusals.

## Checks (logs/)
| Row | Env | Result |
|---|---|---|
| on (data default), S4g base | PLAY.bat env | **PASS** added 10 / expected 10, refused 0, 0 EDGECAPS warnings |
| RED off | `REACH_EDGECAPSBUILT_V70=off` | **FAIL** as wanted: refused 47 [REFUSE], 79 warnings |
| all buildings, on | `REACH_S4G_CONTROL=allbuildings` | **PASS** 532 / 532 |
| all buildings, off | + `=off` | PASS 532 / 532 (off = identical placement) |
Parse: 0 errors for edgecaps.gd and the gauge.

## Cloud stand-ins (read before trusting)
- No art in the cloud. **25 stand-in GLBs** (one triangle each, gitignored, NOT in the diff) were put at the Anvil building/kit paths so the layout builds its places. Cap counts depend only on which pieces load, not on their meshes. On the PC the real GLBs do this.
- Flat stand-in desert heights. No native .so.
- Not run: probe_anvil68 (windowed walk). It does not need to change: its CAPS check counts the full 37/42-cap set on a non-S4g desert row, and `--redrefuse` passes `{}`, which keeps the old refusal.

## On the PC
`git apply 13_edgecapsbuilt_v70.diff`, run `godot --headless --path . --script res://tests/v70capsplace/ri_capsplace.gd` with PLAY.bat env: expect PASS 10/10. Red: add `REACH_EDGECAPSBUILT_V70=off` and expect FAIL [REFUSE].
