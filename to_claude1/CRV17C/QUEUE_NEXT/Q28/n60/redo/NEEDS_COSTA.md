# NEEDS_COSTA: base / craft gun sound picks (Q28 n60 redo, 14 Dec 2026). Fiction: a video game.
Every slot now plays a sound from your approved list, so nothing here blocks the build. These are the open choices only you can make.

## 1. Base-gun shot (Firebase Command roof battery + AA pods, CTR-01 corner turrets, Bastion main gun)
Now: `s4g:br_c`, your battle-rifle pick (SNS24-0008 + SNS24-0347). This is what the base guns already played under approvedsnd_v70,
which marked it as a stand-in "until Costa picks a base-gun sound". Approved candidates:
- SNS24-0464 AK5 long bursts, large hall (Weapon fire)
- SNS24-0467 MP5 bursts, large hall, 1 m side (your note: "needs to be tuned but yes")
- SNS24-0088 Steampunk gun shot 026 (your note: "railgun layer or grenade / explosion / shot"; the Trebuchet launch uses it)
- SNS24-0079 Sci-fi cannon shot 002 (heavier; your note: "secondary soft additional sound to plasma weapons")
To change it, edit one value: data/v70/basegunsnd.json values.bgs_sounds.shot.

## 2. Craft-gun shot (nose, chin and door guns, Vulture cannon, Lance, Spirit of Fire turret, LAN ghost bolts)
Now: `s4g:br_c` (same stand-in as above). Candidates: SNS24-0464, SNS24-0467. For Amalgam craft, SNS24-0427 (pulse blaster) or the
plasmaauto2_b pick, but that pick has no file in assets/s4g/snd/ yet. Edit data/v70/craftgunsnd.json values.cgs_sounds.shot.

## 3. Craft round hit (picked, please confirm)
Now: SNS24-0469 "Oil barrel hammer hit, take 2". I didn't use SNS24-0468 "Thick iron hammer hit" as the main sound because your note on
it says "should be a secondary soft addition not the main sound". Other options: SNS24-0091 Stone impact 041, or SNS24-0005 Saiga
designed shot (your note: "a bullet hits the sand").

## 4. Outside these two switches (left unchanged, for your list)
The approved-sound gate prints these as KNOWN (your ruling B, J-20261214-15: rips stay as placeholders until you pick). They are not new:
- footsteps on metal and crates, and landing: approvedsnd_v70 plays the SFX-STEPS concrete rips (step_concrete_walk_01/02, step_concrete_landing_01).
  There is no approved footstep or landing sound.
- the 'else' fallback snd04_hull_kinetic_light_B (a Starsector rip) plays only while SNS24-0468, 0469 or 0090 is missing from assets/approvedsnd/.
`python -I tools/rules/v70_sound_approved.py --strict` fails on these. Once you pick replacements, drop them from KNOWN.
