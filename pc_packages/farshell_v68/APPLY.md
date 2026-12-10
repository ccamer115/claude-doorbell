# FARSHELL_V68: far shells keep their package boom and newer explosion (10 Dec 2026)

Fiction: a video game. Follow-up to FIRESND_V68 (`/mnt/project-files/firesnd_v68/`). Costa's rule: the barrel sound always plays the same; the explosion sound and effect depend on where the shell hits.

## What was still wrong after firesnd
- The effect packages draw a shell only when their landing prediction (`host.predict_arc`) finds ground with the physics ray. The desert has ground collision only in 128 m tiles around watched bodies (#114), so every shell landing outside those tiles was **declined**.
- A declined shell has no package: no package barrel boom (Wraith, Revenant: firesnd only restored this for the tank packages), no package flight, and **V64's older explosion** where it lands (all four: Scorpion, Grizzly, Wraith, Revenant).

## What changes (switch `farshell_v68`, OFF in data)
- **Landing prediction** (`FireSndV68.predict`, called by `glue.vehicle_shell`): the same arc, and each step also tests the desert ground with `s4fix.shell_ground` (the sampler the sim shell already bursts on under bullrange_v67). The physics ray is tried first, so near shots are the same hit. A far shell is now drawn by its package: barrel boom, flight and newer explosion, for every vehicle (yours and the AI's).
- **Your own Wraith/Revenant**: the package's fire cue plays at `own_cue_gain` (1.0), not the host's camera-distance gain (`host.cov_shot` / `_cues` take an optional gain; -1 = the old gain). Tank packages already get this from firesnd.
- **Last fallback**: a shell that lands nowhere at all (off the heightfield or past its life) still gets a cov package's fire cues for your own vehicle (`package_fire`).
- The explosion still depends on where the shell lands (package impact cue by landing distance, as firesnd set).
- Off: `FireSndV68.predict` calls `Host.predict_arc` on `veh._ray` exactly as V68; `cov_fire_gain` returns -1 (the host's own gain).
- Needs `bullrange_v67` on and the desert (PLAY.bat has both). Without them `shell_ground` returns INF and nothing changes.

## Files
- Edited: `fps/v65/vfx2/glue.gd` (3 anchors), `fps/v65/vfx2/host.gd` (4 anchors).
- Replaced with v2 (a superset; firesnd_v68 behaves exactly as before): `fps/v68/firesnd/firesnd.gd`, `data/v68/firesnd.json` (adds `"farshell_v68": false`), `tests/v68firesnd/probe_firesnd.gd` (adds `FS_MODE=far`; the level mode is unchanged).
- No art, imports, .glb, textures or sound files.
- Shas (sha256[:12], CRLF stripped), V68 fold2 + firesnd applied: glue.gd `1cd0da3f1342` -> `065700967d0b`; host.gd `af4f8b58d7aa` -> `5ebc394a7848` (fold2 original host.gd `d317b137e3c4`). The patcher goes by anchors.

## Apply (PC), after firesnd_v68
```
cd "C:\Users\costa\Project Reach - Installation 00\Experiments\farshell_v68"
python tools\patch_farshell_v68.py "<V68 source root>" --check
python tools\patch_farshell_v68.py "<V68 source root>" --apply
```
`--revert` restores every `.farshell_bak` (the firesnd v1 files included). `tree/` holds the result as whole files (fold2 + firesnd + farshell) for an overlay cut.
To turn it on in a play build: `set "REACH_FARSHELL_V68=on"` in the PLAY bat (or flip the data flag at the fold).

## Gauge: probe_firesnd FS_MODE=far
```
godot --headless --path <tree> --script res://tests/v68firesnd/probe_firesnd.gd    (PLAY.bat REACH_* env + the row env below)
```
Per vehicle: seat the player, teleport the vehicle 1500 m out along its heading to open desert (around the base, soldier and vehicle tiles cover a Wraith's whole ~390 m reach), fire a near shell (bore 10 deg down), then a far shell at the lowest bore elevation whose arc the physics ray misses and the desert ground meets 150 m+ out, both through the vehicle's own `_launch_shell`.
- FW-<id>-BEYOND (setup witness), FW-<id>-NEAR (witness), FW-<id>-PKG (package draws the far shell), FW-<id>-BOOM (far package fire voices = near, within 1.5 dB), FW-<id>-NEWFX (far shell lands in the package).
- Arm: `REACH_FARSHELL_V68=on` -> `FSPROBE: PASS`. Red: `=off` -> `FSPROBE: FAIL` on PKG, BOOM, NEWFX.
