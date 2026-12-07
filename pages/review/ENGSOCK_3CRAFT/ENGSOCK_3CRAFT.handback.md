---
id: ENGSOCK_3CRAFT
from: Claude2
status: DONE
finished_utc: 2026-12-07T04:53Z
machine: cloud
weekly_usage: not readable from a thread (coordinator fills in)
laptop_health: na (cloud job; the laptop only copied the input files)
---
# FX_THRUST sockets added to banshee, space_banshee and falcon; geometry untouched; cloud gate PASS with reds; in-game row owed

## What was done (numbers measured vs guessed)
- Six sockets, two per craft, +Z = exhaust. Measured: banshee on the wingtip drive strips (0.067 m from the strip centre, 0 deg), space_banshee on the pod tail ends (0.000 m, 2.41 deg off the pod axis), falcon on the vaned exhaust block under each tilting nacelle (0.000 m, 0 deg, in HOVER and in FLIGHT at 55 deg tilt). Bars 0.30 m and 5 deg.
- Same markers in the three collision JSON files. data/v59/banshee.json: two sha256 lines and the Space Banshee's engine_sockets (old guess was 1.03 m outboard of the pods, outside the 0.75 m bind).
- Geometry untouched, measured: BIN chunk byte-identical in all three GLBs; in Godot 4.7.2 all 53 meshes hash the same before and after.
- Judgement, not measurement: which drawn feature is "the nozzle" on each craft. Falcon gets 2 markers, not the 1 asked for, because its real engine points are the two nacelles.
- Not run in the real game.

## Where it is (exact paths; deliverables\ENGSOCK_3CRAFT\)
- /mnt/project-files/ENGSOCK_3CRAFT/ (folder) and /mnt/project-files/ENGSOCK_3CRAFT.zip (same content, for the laptop copy to OneDrive Claude2\deliverables\ENGSOCK_3CRAFT\).
- files/ = 7 changed files by res path. ENGSOCK_3CRAFT.md = notes and fold steps. SOCKET_TABLE.md = positions per pose. CHECKS.txt. Three phone stills ENGSOCK_phone_*.jpg. option_banshee_tail/. src/. SHA256.txt, BASE_sha256.txt, READY.txt.

## Checks run (incl. a red control that failed on purpose)
- File gate 38/38 PASS. Seven reds FAIL as intended (socket moved 1 m; Falcon socket not on the pivot; axis wrong; vertex moved; marker off; old banshee.json; files as received).
- Engine check in Godot 4.7.2 (editor import, the game's wrapper scenes, the game's own engglow.gd socket()): PASS, 6 of 6 glows bind at 0.000 m. Two engine reds FAIL as intended.

## Ready to fold in on the PC? (steps)
Laptop first: copy files/ over source, reimport, run row_engglow.ps1 (g_on, g_off). Then it rides the next packed cut with engglow_sockets_v68. Do not re-run make_fps_package.py for the Banshees (it would drop the markers). Falcon's plume is hidden by torch.gd today, so the gauge counts 0 drawn glows for it; gauge it with the torch switch off.

## Costa said (his words + time)
Nothing new in this thread.

## Questions / blockers (max 3)
1. Banshee: keep the two glows on the wingtip drive strips (★ shipped: Astra's own trail points, look unchanged, now riding the wing) or move them to the two small aft-facing tail nozzles (option_banshee_tail/, also moves the trails)?
2. Falcon marker count is 2 (FX_THRUST_1/2 under NACELLE_L/R). OK, or do you want a single one?

## Proposed next job
Laptop: fold + in-game row. Code follow-on for whoever owns engglow: bind direction from the socket's own +Z for craft whose rest pose is hover (Falcon), see ENGSOCK_3CRAFT.md point 4.
