---
id: Q28 n60 REDO (basegunsnd_v70 + craftgunsnd_v70: approved sounds only)
from: snd (cloud, tree /root/w/snd = fec5a422 + REVIEW_STACK)
status: DONE (all slots approved; PC listen row owed)
machine: cloud
---
# basegunsnd / craftgunsnd redo: every slot now plays an approved sound, and a gate fails on any V70 sound that isn't approved
Fiction: a video game.

Why the PC refused it: base guns (play_sound_at) and craft guns (play_craft_sound) played combat.gd's table key "hit".
data/v58/world.json maps that key to `res://assets/audio/snd04/snd04_hull_kinetic_light_B.wav`, a Starsector rip that is not in the
approvedsnd map, so the rip played even with approvedsnd_v70 ON. The "shot" key was already approved: shot_pd.wav is swapped to `s4g:br_c`.

Approved list used: `/mnt/project-files/g19fix/APPROVED_SOUNDS.json` does not exist on the mount. I used `/mnt/project-files/J06_APPROVED_SOUNDS.json`
(the J-06 job's APPROVED_SOUNDS.json, sha256 578d6fa1…37dd): 122 approved, 11 rejected, 476 undecided, plus 38 mapping picks. Its verdicts match
the tree's tests/v70approvedsnd/approved_ids.json exactly (609/609). "Approved" means a Sound Review 1 verdict of approved (SNS24-nnnn), or one of your
recorded mapping picks whose sources are all approved (29 picks, e.g. br_c). The tree copy is tools/rules/approved_sounds.json, built by `--sync`
with the source sha recorded.

## 1. Inventory: every sound the V70 sound switches play (stack tree, approvedsnd_v70 ON)
| switch / site | id or ref | on the stack BEFORE the redo, the file played | approved? | AFTER the redo |
|---|---|---|---|---|
| basegunsnd: fortturret.gd:605, autoturret.gd:314, bastion/aa.gd:220 | "shot" | world.json shot_pd.wav -> approvedsnd -> `s4g:br_c` | APPROVED (pick br_c: SNS24-0008+0347) | `s4g:br_c` (bgs_sounds.shot), APPROVED |
| basegunsnd: fortweap.gd:230 (big shell/missile burst) | "hit" | `snd04_hull_kinetic_light_B.wav` (not in the approvedsnd map) | **NOT** (Starsector rip) | `lib:SNS24-0146` Medium realistic explosion 15, APPROVED |
| craftgunsnd: craftguns.gd:126/157, vulguns.gd:398/433, lance/guns.gd:192/228 (lance.json sound "shot"), combat.gd:559 | "shot" | `s4g:br_c` | APPROVED | `s4g:br_c` (cgs_sounds.shot), APPROVED |
| craftgunsnd: combat.gd:596/617 (round impact) | "hit" | `snd04_hull_kinetic_light_B.wav` | **NOT** | `lib:SNS24-0469` Oil barrel hammer hit, take 2, APPROVED |
| deathsnd_v70 | none (it only suppresses audio.gd body sounds and FeelDirector shield-hit rips while dead) | plays nothing | n/a | unchanged |
| trebmissile_v70 launch (trebmissile.gd:20) | shot_missile.wav | approvedsnd -> `lib:SNS24-0088` (no else) | APPROVED | unchanged |
| trebmissile_v70 impact (trebmissile.gd:21) | hull_destroyed.wav | approvedsnd -> `lib:SNS24-0146` (no else) | APPROVED | unchanged |
| approvedsnd_v70 map (data/v70/approvedsnd.json), 59 rows | to / else | 44 lib + 7 s4g targets, all APPROVED; 3 `rip_placeholder` rows (sfx_steps concrete walk 01/02 and landing 01, for step_metal/step_crate/land); 4 rows whose 'else' is the snd04 kinetic rip (played only while SNS24-0468/0469/0090 is not copied in) | 4 NOT (ruling B) | unchanged, gate KNOWN, NEEDS_COSTA §4 |
| other fps/v70/** audio | grep AudioStream / play_* / load wav/ogg: only approvedsnd, basegunsnd, craftgunsnd, trebmissile, bastion/aa (the id site above) | none | n/a | none |
Not in scope (not V70 sound switches): combat.gd "nuke" = snd04_nuke_missile_A rip (world.json); the switch-OFF paths (PLAY_SAFE) still play the old sounds, by design.
The full per-reference list is logs/gate_on_fixed_tree_list.log (66 approved plays + 4 KNOWN).

## 2. Per-slot choice (closest fit, from the list's names, slots and your notes; none listened to, the cloud has no .wav files)
| slot | approved entry | why |
|---|---|---|
| base-gun shot | `s4g:br_c` (kept) | your battle-rifle pick; it is what the base guns already played under approvedsnd_v70 (marked there as a stand-in until you pick a base-gun sound). Optional pick in NEEDS_COSTA §1 |
| base burst hit (FORTWEAP big shell / missile bursts) | SNS24-0146 Medium realistic explosion 15 | an approved Explosion; it is already the hull-destroyed row and the Trebuchet barrage impact |
| craft shot | `s4g:br_c` (kept) | as above. NEEDS_COSTA §2 |
| craft round hit | SNS24-0469 Oil barrel hammer hit, take 2 | approved Impact / hit; approvedsnd's metal-impact row. Not SNS24-0468, because your note says that one is "secondary, not the main sound" (NEEDS_COSTA §3) |
No slot was left without an approved fit, so no slot is unchanged for lack of a sound. NEEDS_COSTA.md lists the optional picks.

## Fix (diff: sndapproved_redo_on_stack.diff, 12 files, applies to the stack with `git apply --check`)
- data/v70/basegunsnd.json `values.bgs_sounds` {shot: s4g:br_c, hit: lib:SNS24-0146}; data/v70/craftgunsnd.json `values.cgs_sounds` {shot: s4g:br_c, hit: lib:SNS24-0469} (+ `_redo_n60` note)
- fps/v70/basegunsnd/basegunsnd.gd, fps/v70/craftgunsnd/craftgunsnd.gd: `has_slot / slot_path / slot_stream`. Only `lib:` / `s4g:` refs are honoured. A missing file means silence, never the old rip. An id with no slot keeps combat.gd's sound.
- fps/systems/combat.gd: play_sound_at and play_craft_sound play the slot stream while their switch is ON (craft: the player's own craft 2D path too, so own hits play SNS24-0469 instead of the rip). play_sound now calls a new `_play_2d(stream, db)` and behaves the same.
- OFF (PLAY_SAFE `set REACH_BASEGUNSND_V70=off` / `set REACH_CRAFTGUNSND_V70=off`, both lines already exist) = the old 2D sound and the old stream.
- No new sound files. Nothing AI-generated. No mech_click / mech_switch.

## 3. Gate: tools/rules/v70_sound_approved.py (python -I, standard library only, about 1 s)
It scans fps/v70/**/*.gd and data/v70/**/*.json for res://…(wav|ogg|mp3) literals and lib:/s4g: refs. It also resolves every play_sound_at /
play_craft_sound id in fps/** (through the switch's slot map, else world.json combat_sounds, then the approvedsnd map: both 'to' and 'else'),
plus play_sound("id") in fps/v70. It fails on any played file not on the approved list, and on an id that isn't a literal.
KNOWN: the 4 approvedsnd ruling-B placeholders above, as exact (file, path) pairs. They print on every run without failing; `--strict` fails on them too.
Wired: tools/v70/exledger/exledger.py has a new SNDGATE source, so the 4 KNOWN rows appear in the exemption ledger (EXLEDGER GREEN 508/0 flagged, selftest PASS).
I found no in-tree gate runner list. CRV04/D/GATES_fec5a422 runs the gates by hand: add `python -I tools/rules/v70_sound_approved.py` next to swreg / dupkeys / one_damage.
| run | result |
|---|---|
| fixed tree | PASS: 66 approved plays, 4 KNOWN, 0 unapproved (logs/gate_on_fixed_tree.log) |
| red, the unfixed stack (rs) | **FAIL, 3 rows**: fortweap.gd:230 "hit" and combat.gd:596/617 "hit" all play snd04_hull_kinetic_light_B, which is exactly the PC's refusal (logs/gate_red_on_unfixed_stack.log) |
| --selftest (scratch copy) | clean PASS; planted unapproved const in fps/v70 FAIL; bgs_sounds.hit planted back to the rip FAIL. Selftest PASS (logs/gate_selftest.log) |
| --strict | FAIL, 4 (the ruling-B placeholders) (logs/gate_strict.log) |
Other gates on the fixed tree: dupkeys GREEN, swreg GREEN. one_damage FAILs on bastion/aa.gd:236 TAKE, but it fails the same way on the unmodified stack (rs), so this redo didn't cause it.

## 4. Gauges (headless, --audio-driver Dummy, /root/w/snd)
The cloud has no .wav files, so the gauges use blank streams named after the file the PC would play (tests/v70sndgate/approved_src.gd). New rows:
BGS-APPROVED, CGS-HIT, CGS-APPROVED.
| gauge | ON | red (switch off) |
|---|---|---|
| basegunsnd (tests/v70basegunsnd/run_gauge.sh) | PASS 6/6: shot=br_c, hit=SNS24-0146 approved; 0 m -18 dB, 500 m -44 dB, 2/5 km silent | FAIL 3: BGS-APPROVED (hit = snd04_hull_kinetic_light_B NOT APPROVED), BGS-HIT 2D, BGS-FAR -18 dB everywhere |
| craftgunsnd (tests/v70craftgunsnd/run_gauge.sh) | PASS 7/7: 8 plays, files br_c + SNS24-0469, all approved; AI/ghost/hit 3D -44 dB at 500 m, silent >1.5 km; own 2D -18 dB | FAIL 5: CGS-AI/VUL/GHOST/HIT 2D, CGS-APPROVED (snd04 rip); CGS-OWN PASS |
Logs: logs/bgs_gauge_{on,red}.log, logs/cgs_gauge_{on,red}.log.

Measured vs guessed: which file each slot resolves to, the gate results and the levels are measured. That SNS24-0146 and SNS24-0469 suit these slots
is my reading of the list's names and notes; nothing was listened to.
## PC owed
Survival: (1) Moth near Firebase Command while its guns fire on Amalgam air: shots = br_c, big bursts = explosion (SNS24-0146), and no Starsector
kinetic clank. (2) AI Falcon/Pelican gunner firing on ground targets: hits = oil-barrel metal hit (SNS24-0469). PC check: run
`python -I tools/rules/v70_sound_approved.py` on the PC tree. It should PASS there too, since the files are in assets/approvedsnd and assets/s4g/snd.
