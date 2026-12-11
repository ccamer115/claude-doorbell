# FIRESND_V68: tank cannon fire sound, one level every shot (10 Dec 2026)

Fiction: a video game. Costa's ~10th report: in the Bull (Scorpion), the tank and the Scorpion a far shot's barrel sound is quiet and a near one is loud.

## What changes
Switch `firesnd_v68`. It is ON in data (`data/v68/firesnd.json`), and the PLAY bat line `set "REACH_FIRESND_V68=on"` is there for belt and braces. `=off` gives V68 exactly.
- **Main cause, found by the gauge:** in the desert the ground has collision only near watched bodies (#114). The effect package's landing prediction therefore misses on every far shot, so the package declines the shot and its fire cue never plays. That fire cue (`wfx01/<id>/audio/fire.wav`) is the big barrel boom. A far shot got only the thin -6 dB 3D report, whose level also moves with the camera's distance to the barrel, and that distance moves with where you aim.
- **When the package declines your own shot,** its fire cue still plays (`FireSndV68.package_fire`).
- **Your own vehicle** (any seat you sit in that fires a shell gun): the cannon report plays non-positional (2D) at `own_db` 0 dB, the same level for every shot, wherever the camera or the shell is. The effect package's own fire cue plays at full gain.
- **The explosion** is heard from where the shell lands (the J-100 landing law). It is no longer pinned to the shooter by tankvol_v67.
- **Other vehicles' cannons** are unchanged: a 3D sound at their muzzle.
- **Files edited:** `fps/v58/vehicle_v58.gd` (_play_shot and the declined branch of _launch_shell) and `fps/v65/vfx2/host.gd` (tank_shot, the cue_started gain, _tr_impact_gain).
- **Files added:** `fps/v68/firesnd/firesnd.gd`, `data/v68/firesnd.json`, `tests/v68firesnd/probe_firesnd.gd`.
- No art, no imports, no .glb or textures, no new sound files.

## Expected shas (sha256[:12], CRLF stripped) of the V68 originals
- `fps/v58/vehicle_v58.gd` 5a86efc8e654
- `fps/v65/vfx2/host.gd` d317b137e3c4

These match `Experiments\x_v68fold2_2026-12-07\source`, the V68_2026-12-09_1146 cut, checked 10 Dec. The patcher goes by its anchors, so it still applies if the shas differ, and it says so.

## Apply (PC)
```
cd "C:\Users\costa\Project Reach - Installation 00\Experiments\firesnd_v68"
python tools\patch_firesnd_v68.py "<V68_1 source root>" --check
python tools\patch_firesnd_v68.py "<V68_1 source root>" --apply
```
To undo: `--revert`. It restores the `.firesnd_bak` copies and removes the 3 new files.
`tree/` holds the same result as whole files at res:// paths (patched from the V68 fold2 originals), for an overlay cut.

## Gauge
```
godot --headless --path <tree> --script res://tests/v68firesnd/probe_firesnd.gd     (PLAY.bat's REACH_* in the env)
```
- **Arm:** `REACH_FIRESND_V68=on`, expect `FSPROBE: PASS`.
- **Red:** `REACH_FIRESND_V68=off`, expect `FSPROBE: FAIL` on the LEVEL rows.
- **What it checks:** for each of the 11 shell-gun vehicles in the desert, the player is really seated, and 4 trigger pulls are made (near and far shell × camera at 8 and 40 m). The fire sound's level must hold within 1.5 dB and stay at or above -9 dB, and every positional fire voice must be within 4 m of the muzzle. The same sound files must also play for every pull (SAME).
- **Note:** the setup witness FS-*-LANDED is informational. It shows whether the near and far shells really landed apart.

## Not covered (follow-ups)
- **Covenant cov-API packages** (Wraith, Revenant): a far shot the package declines also loses their fire cue. Their own report is now 2D and level, which the gauge checks, but the package boom on far shots is not restored.
- **Visuals:** far shells still get the V64 impact, not the package's. The real fix is for `predict_arc` to use the desert height sampler (`s4fix.shell_ground`, the same one bullrange_v67 uses), so that far shells land in the package too.
