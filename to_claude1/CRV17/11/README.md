# CRV17 item 11: settings .cfg writes go through safe_cfg (tmp + rename)

Base: main 8d973774. **Apply CRV17/00_switches first** (crv.gd + data/v70/crv17.json), then this diff (`git apply crv17_11_safecfg.diff`).
Diff sha256 aa540881 88eec3d0 e936d136 fcbff024 efc6e457 e57b73fb 8a00dae1 b3835fb3. Touches no F1-F4 file (net.json, world.gd, host bat).

## Diagnosis
safe_cfg.gd (Step 1.2 / RV-4) was used by settings.gd and demo.gd only. 11 game writes still called ConfigFile.save in place
(a kill mid-write can leave a half file), found by scanning client/, fps/, sim/ for `<ConfigFile var>.save(`:
app.gd:355 and :422 (display.cfg), health_bars.gd:39, dev_view.gd:44, esc_menu.gd:736, ui_v54/loader.gd:140, quotes.gd:98,
vehicle_tuning.gd:102, v65/hud2/loader.gd:89, v64/feel/loader.gd:87, v59/escmenu/body_settings.gd:122.
Tests and tools/ probes were left alone (not game code).

## Change
- New fps/v70/crv/cfg11.gd `save(c, path) -> Error`: crv.on("crv11_safecfg") -> safe_cfg.save, else the old c.save(path).
- Each of the 11 lines now calls cfg11.save(<same var>, <same path>). All were bare statements; no return value was used before.
- Switch crv11_safecfg: data default ON (Claude1 16:56Z ruling). `REACH_CRV11_SAFECFG=off` = old in-place save, byte-identical behaviour.

## Gauge: tests/crv17/g11_safecfg.gd (`godot --headless --path . -s tests/crv17/g11_safecfg.gd`, exit 0 = PASS)
A) static scan: 0 direct ConfigFile.save calls left outside safe_cfg.gd/cfg11.gd. B) a folder squats on <path>.tmp so the tmp write
fails: safe path must return an error and leave the old file as it was.
Cloud results (Godot 4.7.2 headless):
- 8d973774 + 00 (unpatched): FAIL, A writers_direct=11.
- patched, switch ON: PASS (A 0, B err=12 file_now=old).
- red REACH_CRV11_SAFECFG=off: FAIL (B err=0 file_now=new, the in-place overwrite).
- Parse check of all 11 touched scripts + cfg11.gd: 0 errors.

## Owed / not measured
Not run in a windowed game. Note: safe_cfg (RV-4) keeps the old file and returns an error if the rename fails, where the old in-place
save would have written; every caller ignores the return as before, so a failed save is silent in both paths.
