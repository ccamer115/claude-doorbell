# I6 (refill 19): orbital cannon designator look + firing film (05:37Z 15 Dec, cloud)

## Result
- **Stand-in v2:** orbitalopen_v70's held designator is now an original UNSC-style boxy laser designator. It has 23 parts (body, front hood round the emitter, battery pack with a green status strip, top rail with 6 ribs, rangefinder scope with its own small lens, eyepiece, raked pistol grip, trigger guard, fore handle, sling loop, a tan stencil panel and a data plate) plus the amber lens. All parts are merged into one mesh, one surface per colour, so it costs **6 draws** (v1 was 5 parts and 5 draws). No ripped model was used. See i6_designator_v1_vs_v2.jpg.
- **Real-art bind slot (for the PC):**
  - data/v70/orbitalopen.json gains values.designator_scene ("" = the stand-in), designator_scale and designator_rot_deg.
  - When the scene exists, the held node is that art. Its collision is stripped, its shadows are turned off, and the laser starts at its Lens, Muzzle or Emitter node (else its front centre). A missing file falls back to the stand-in.
- **Film:** i6_orbital_lance_firing_designator_v2.mp4 (13.8 s, 1280x720, 0.95 MB, 30 fps, normal speed, sha256 f6be3a7d). It shows:
  - key 3 raising the designator;
  - the lance selected and the trigger held for a 3 s lock, with the laser from the lens;
  - **a view from behind the shooter, over his shoulder, while he lases**;
  - the 2,000 cr taken;
  - a camera behind the shooter for the impact.

  The 12 s countdown is cut: the rig sets t_land to now + 3.5 s, in the test rig only. Contact sheet: i6_film_contact_sheet.jpg.
- **Film caveats:** the cloud rig uses stand-in soldier bodies (the player's body is not drawn, so in the over-the-shoulder shot the designator floats where his hands are) and the llvmpipe renderer. The real look needs the PC.

## Diffs (one switch, orbitalopen_v70, still ON; no new switch)
- **i6_designator_v2_on_v6v7c_a9510084.diff** (sha256 75237562, 8 files): **for the stack** (v7c). It changes orbitalopen.gd and orbitalopen.json, adds the swreg controls entry REACH_ORBITALOPEN_CONTROL, and adds tests/v70orbitalart/ (run.sh, ri_art.gd, sheet.gd, rec_i6_rig.gd).
  - It also carries a one-line fix to tests/v70squadhold/run.sh. Its last line piped echo into grep -q; with pipefail that can return 141 and fail a passing run. It now uses a here-string.
- i6_designator_v2_on_11273cdc_v6_orbitalopen.diff (sha256 16aa5a01): the same change on 11273cdc + v6 + the ORBITAL diff (the rig the film was made on).

## Checks
| check | result |
|---|---|
| tests/v70orbitalart/run.sh (v6 rig and v7c tree) | A1 stand-in (lens child, 6 draws, 0.12 x 0.25 x 0.33 m, no collision) PASS; A2 bind (test scene with a StaticBody and a Muzzle: collision stripped, lens on the Muzzle, shadows off) PASS; A3 missing file = stand-in PASS; 3/3 |
| red REACH_ORBITALOPEN_CONTROL=nobind | A2 FAIL (2/3) |
| tests/v69strike/game.gd --arm=open (v6 rig) | 10/10 PASS: held designator on the camera, laser 0.00 m from the lens to the aim point, put away, rifle back (strike_open_arm.txt) |
| swreg | GREEN (the control arm is registered) |
| dupkeys | GREEN |

## PC row owed: bind and check the real designator look
Prerequisite: a real designator model from the model thread or Astra (original UNSC boxy, no ripped model). It must face forward along -z, be in metres, and have a node named Lens, Muzzle or Emitter at the laser exit.
1. Put it at e.g. res://assets/v70/designator/Designator_LOD0.glb and import it.
2. Set data/v70/orbitalopen.json values.designator_scene to that path. Fix the units and facing with designator_scale and designator_rot_deg if needed.
3. Run `ART=res://assets/v70/designator/Designator_LOD0.glb tests/v70orbitalart/run.sh` (Git Bash). It must print A2 PASS with source "scene", and the line gives the size and lens position. Size should be about 0.1-0.2 m wide and 0.25-0.45 m long. stripped >= 0.
4. Look check: run the desert with the PC's PLAY bat, then key 3. Is the designator in the right hand at the rifle's hip spot, not clipping the camera, and does the laser leave its lens? Hold fire 3 s on a target 100 m or more away. Also film a clip with tests/v70orbitalart/rec_i6_rig.gd (env REACH_STRIKE_V69=on and REACH_FLYIN_V69=off on top of the survival bat; frames go to /tmp/i6rec, so change the out path on Windows) and compare with this film.
5. Draws: the art should merge to 6 draws or fewer, like the stand-in (Rule 11 budget).
- **Red on the PC:** REACH_ORBITALOPEN_CONTROL=nobind must turn A2 FAIL.
- PLAY_SAFE is unchanged: REACH_ORBITALOPEN_V70=off already covers it (the old gate and empty hands).

## Cloud rig notes
The survival bats set REACH_STRIKE_V69=off, so the film rig needs REACH_STRIKE_V69=on. With the fly-in on, the software renderer took over 80 minutes to reach the landing, so use REACH_FLYIN_V69=off.
