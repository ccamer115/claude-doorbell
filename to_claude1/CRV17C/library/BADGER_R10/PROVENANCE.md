# Provenance: Badger R10 (front tyres cleared, push-forward beat)

- **Base model:** `SP42_Badger_R7_retract.glb` from `/mnt/project-files/BADGER_R7/models/` (sha256 697ed6169425f243a7dfd8b199b2d8268c252a0a4d0e34b13aee293318e0399d), the legs Costa locked on 6 Dec 2026. R7 was built on r4's `SP42_Cobra_R6_retract.glb`, the game's own Badger (ex-Cobra) model line. Hull, wheels, legs, nodes and sockets are carried over.
- **Cannons, turret cut, aerial:** R9's, written as code in `src/cannon.py` (parts kit in `src/kit.py`) by Claude 2 in a cloud thread on 7 Dec 2026, unchanged in R10.
- **R10's changes** (8 Dec 2026, same file, same author): the two front mudguards and the two front leg mounts are R7's own meshes with material cut away (wheel wells, suspension slots, reliefs); the clip is R7's with the lock sequence shifted 12 frames and a slide added on the two front suspension nodes. No new parts.
- **Red controls only:** the delivered R8 models and the approved R9 model are read by the checks, and R9 is shown as "NOW" in the review media. Nothing from them is copied into R10's files.
- **Design:** original. Hard-edged UNSC service look taken from this vehicle's own R7 shapes. No existing game's vehicle or weapon was copied or traced.
- **Nothing from outside:** no downloaded models, kits, textures, photos, scans or sounds. No image generation. Materials are R7's 13 flat colours.
- **Detail levels and collision:** made by `src/lods.py` and `src/collide.py` from the R10 file itself.
- **Tools:** Blender 5.3 as a Python module (model, Cycles stills), Godot 4.7.2 (load check and clip recording), ffmpeg (clip), Pillow (phone sheets).
- **Licence:** project-internal work for Project Reach. No third-party licence applies.
