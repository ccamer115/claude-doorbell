# g19fix_09 RESULT: sounds the game can play vs Costa's approved set (static sweep)

Fiction: a video game. Diagnosis only. No code change, no commit, no deletion, no Godot launch.
Read: `Experiments\x_rebuild_2026-12-12\source` at HEAD `cb14c736` (main moved during the run), G19 `PLAY.bat`,
and the Sound Review 1 export (122 approved, 11 rejected, 476 undecided; mapping picks).
Full table: `plans\aaa\requests\g19fix_09_out\SOUND_INVENTORY.csv` (385 rows).

**STATUS (written 21:13 ET): PARTIAL. The static sweep is done. The 10-minute runtime sweep was NOT run.** No play was logged, so there is
no measured "top 20 most-played" and no counts. A headless run would not have been enough either: `fps/systems/audio.gd`
records its own events but returns before playing, and other players (vehicles, feel system, effect packages) skip headless.

## Flags first

1. **Almost nothing in the game is from the approved set: 12 of 385 rows are approved** (8 picks + 4 by your note),
   3 are unconfirmed, 370 are not approved. The 12 + 3 are all in `assets/s4g/snd/`, byte-identical to `Sound Library\Picked`.

| Tier of the 15 | Count | Files |
|---|---:|---|
| Recorded mapping pick | 8 | br_c, brburst_a, pistol_a, shotgun6_a, sniper_a, scorpion_b, lightning2_c, lightning3_a |
| Approved by his note, not the recorded pick | 4 | lightning_a, lightning_b, lightning_c, lightning3_c |
| Not a recorded pick | 3 | plasma_a (`plasma` has no pick; current plasma pick is plasmaauto2_b), siltback_a, siltback_b (`siltback` has no pick: "mix of all 3 based on state"; pick is siltbackstates_a) |

   All sources inside those 15 are approved; no rejected or undecided sound is used in them. No game file is a byte copy
   of a library sound.

2. **The beeps and tones are real and they are code-made: 55 files plus 3 sounds synthesised at run time.**
   - `assets/audio/` (all `ui_*`, event stingers, weapon / hit / loop bank): `tools/synth_audio.py`, `tools/audio_synth.py`.
   - `fps/assets/audio/` (20 files: engines, footsteps, jump, land, suspension, rifle, ambience ...): byte-identical to the
     outputs of `art_source/build_audio.py` in `FPS\INT-01 R15` and `R18`. `data/audio/RIPS_REGISTER.json` calls these
     "unknown provenance"; that is now traced and the register is wrong.
   - `fps/weapons/r22/visuals.gd:103`: three chirps generated in GDScript. Fallback only; swapped out in G19.
   "Code-made" is what the ledgers and file matches show. I did not re-run the scripts or listen to anything.

3. **290 rows are game rips** (Halo 3, Halo: Reach, Battlefront, Starsector mods). 264 are unique files.

4. **Your call, Costa (not settled here):** many rips were chosen or OK'd by you earlier, outside the review page
   (SND-04 picks, the 24 Nov Halo/Battlefront feel and reload sounds, SND-01, SFX-STEPS footsteps, WFX-01 vehicle guns,
   DFX-01 damage, the V45 shots). Under tonight's rule they count as unapproved. Does the rule replace those choices?
   - A. Yes, strictly: only the review page and mapping picks count. The game goes nearly silent until more are picked.
   - B. Cut the code-made sounds now; keep the earlier-chosen rips as private placeholders until replaced.

5. **No approved UI ping exists** (all three `uiping` options were rejected) and no approved alarm or beep. UI sounds can
   only be silenced, or wait for more library review.

## Counts (CSV rows)

| Provenance | Rows | Approved |
|---|---:|---|
| Ripped | 290 | no |
| Generated, code synthesis (files) | 55 | no |
| Generated at run time in GDScript | 3 | no |
| Free CC0 download, not on the review pages | 22 | no (20 are audition cuts bound nowhere) |
| Built from approved library sounds | 15 | 8 pick + 4 by note; 3 unconfirmed |
| Sound Library file copied as is (not approved) | 0 | |
| Unknown / no provenance at all | 0 | |

Ripped by folder: sfx_steps_v1 84, wfx01 77, snd04 52, audio/rips 39, shot_v45/v46 19, unsc_mac 12, dfx01 6, wall kit 1.

## Most likely what you heard (A GUESS from code, not a play count)

| # | Sound | What it is | Why |
|---|---|---|---|
| 1 | `assets/audio/shot_pd.wav` (synth, 0.05 s) | Firebase base guns | 2D, same loudness at any range (`data/v58/world.json:41` -> `fps/systems/combat.gd:539`; g19fix_05 M) |
| 2 | `rover_idle/load`, `thruster_idle/load` (synth loops) | Vehicle and craft engines | Every vehicle without a picked engine; only Scorpion and Siltback have one (`fps/v58/vehicle_v58.gd:466`) |
| 3 | `suspension.wav` (synth) | Craft impact thump | Re-arms every 0.3 s (`fps/systems/audio.gd:251-253`; g19fix_05 L3) |
| 4 | `reach_shield_depleted.wav` (rip) | Shield-empty alarm | Every 2.3 s, also while dead (`fps/v64/vitals/vitals.gd:101-120`; g19fix_05 L2) |
| 5 | `step_metal`, `step_crate`, `jump`, `land` (synth) | Body sounds | Ground types in the desert use the ripped step set instead |
| 6 | `swbf2_kill_confirm_add_v03.wav` (rip) | Kill blip | Default HUD profile (`fps/v64/feel/profiles/unified.tres:39`) |
| 7 | `hit_hull.wav` (synth) | Crate / wall hits | `data/v58/world.json:36,38` |
| 8 | `ui_click`, `ui_hover`, `ui_select` ... and stingers (synth) | Menu / RTS-view beeps | `data/audio/mix.json`; `client/audio/mixer.gd:317-373`. **Whether they sound inside first-person survival is unconfirmed** |

Heard for real (from the g19fix_05 death probes, not from this job): a landing step, `gear_creak`, and
`snd04_missile_detonation_light_B`. Nothing repeated in those probes (no enemies were running).

## Approved replacements already picked but not in the game

reload_a (rifle reload), overheat_c, shield2_b, sandbag_a, shell4_a, railgun_a / railguncharge_c (Cobra),
tortoisestates_b / tortoise2_b, siltbackstates_a, shipamb_a, plasmaauto2_b, and the far-off sets distbr, distshotgun,
distplasma2. Nothing approved yet for: engines other than these, UI, alarms, most other guns.

## Suggested fix (for a later job, after the A/B call)

One gate every play goes through, behind a switch (for example `sndapproved_v70`): a data list of allowed files; anything
else is silent, not substituted. There are several separate players today (`client/audio/audio_layer.gd`,
`fps/systems/audio.gd`, `combat.gd`, `feel_director.gd`, vehicle voices, `wfx01` and `dfx01` packages, `sndpick.gd`,
wall line, survival drop), so the gate has to reach all of them.

## Limits

- `used_by`, `switch` and `live_in_g19_survival` are from reading code and data, matched largely by file name. Treat them
  as leads, not proof. "unconfirmed" and "no loader found" mean exactly that.
- `sound_snd04` events you have not reviewed (all `ui_*` and ambience ones) have no replacement bound, so by the data they
  still play the synth files. The 13 `.tres` rows have no duration.
- `runtime_heard` is "not measured" except the three probe sounds above.
- Git history gave no provenance: audio files are not tracked in that repo. Provenance comes from the in-repo ledgers,
  `RIPS_REGISTER.json`, the `RIPS_USED.md` files and hash matches.
