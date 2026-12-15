# ORBITAL: orbital lance without the Uplink + a designator in hand (orbitalopen_v70 ON), 02:31Z 15 Dec, cloud

Costa (playtest, relayed 02:02Z): "The missile salvo worked, but the orbital cannon did not ... It says need orbital link. Let's get rid of that. And then there was no gun that popped up."

## Why it happened
- Link gate: data/v69/strike.json gives the lance `needs_uplink: true`. It was refused until a 1,500 cr "Orbital Uplink" dish was bought from the requisition menu (strike.gd rows(); node.gd buy_uplink/make_uplink put it at xz [-38,34]). Nothing else grants it, except the PC perf autofire, which builds one for free. Five places read it: strike.gd refusal(); node.gd net_strike (LAN joiner), _autofire, hud_lines sub ("OFFLINE: no Orbital Uplink"), and the HUD chips ("ORBITAL OFFLINE").
- No gun: key 3 hides the rifle (node.gd _hide_gun) and no designator model exists, so the hands go empty. The only visual was the amber laser while the trigger is held. That laser was also drawn sideways unless you faced north or south: Basis.scaled() stretched world z, not the beam.

## Fix (switch orbitalopen_v70, default ON)
- New fps/v70/orbitalopen/orbitalopen.gd: on(), needs_link(row) (= needs_uplink and not on), build_designator() (a boxy olive UNSC stand-in, 5 parts, amber lens; an art pass can swap the mesh).
- All 5 reads go through needs_link(). rows() stops offering the Uplink while ON, because it would buy nothing.
- raise() and lower() show and hide the held designator, parented to the player camera like the rifle. The laser starts at its lens and is stretched along the beam (ON only).
- Unchanged: range 1,500 m (refusal + FF3 strikerange_v70 for joiners), cost 2,000, cooldown 240 s, netauth strike_pay, and the Uplink damage pool. Nothing became immune: the Titan Beetle and friendly-fire rules are untouched.
- PLAY_SAFE: PLAY_SAFE_add.txt (`set "REACH_ORBITALOPEN_V70=off"` = the old gate and empty hands). Swreg entry added.

## Checks (cloud, 11273cdc+v6 rig)
- tests/v69strike/game.gd new arm `open`: 10/10 PASS. No Uplink row or dish; the HUD has no OFFLINE; the lance is accepted and 2,000 cr taken; it lands; a second lance is refused for cooldown; 1,700 m is refused for range; 100 cr is refused for credits; real key 3 shows the designator on the camera; the laser runs from the lens to the aim point (0.00 m off); key 1 hides it and the rifle is back.
- Red: REACH_ORBITALOPEN_V70=off gives FAIL 8 checks ("ORBITAL LANCE offline: no Orbital Uplink", the row is back, empty hands). Logs: logs/open_on.txt, logs/open_off_red.txt.
- Still PASS: unit (now also checks the ON refusals; the nogate red still FAILs), uplink (runs with the switch off by itself), auto (accepts no dish when ON), key, netauth2 (strikepay and strikerange).
- Gates: swreg GREEN, dupkeys GREEN, warnscan GREEN, playsafe orbitalopen OK. The only RED is the old hitfill_v70 gap, which isn't ours.
- The diff applies clean on 11273cdc+v6 and on v6+v7a.

## Files
- orbitalopen_v70_on_11273cdc_v6.diff (sha256 ac3fd59ac2bc, 390 lines)
- orbitalopen_v70_lance_no_uplink.mp4 (17 s, 720p, normal speed; first person raise + lock with the held designator, then a camera behind the shooter for the impact, with the 12 s countdown cut). orbitalopen_v70_impact_sheet.jpg. rec_clip_rig.gd (clip rig, not shipped).
- Clip caveats: cloud rig with stand-in soldier bodies, a stand-in rifle and llvmpipe. Real look = PC.

## Open
- The designator is a stand-in box model. If Costa wants a real one, that's a model-thread job.
- PC row owed: play the desert, key 3, wheel to ORBITAL, hold 3 s on a target at least 100 m away.
