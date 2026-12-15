# I4: Millipede drop-off at the base edge + the Bombardier mortar lands where it aims (dropoff_v70 + shellfeel_v70)
Cloud, 15 Dec ~05:10Z. REFILL 19 I4. Base 11273cdc + v6 + v7a + v7b + survceilfloor + bgnodraw (commit e430f5ff). Both default ON.
PLAY_SAFE: `set "REACH_DROPOFF_V70=off"` and `set "REACH_SHELLFEEL_V70=off"` (after REACH_WAVEMIX_V70).

## Shell feel (shellfeel_v70): found a real bug
- The tank gun's solver raises the barrel to the lob and works out the speed that lands on the aim, but _launch_shell then always fired at the round's full 60 m/s. A 35-degree lob at 60 m/s carries ~347 m on flat ground, so a wave Bombardier at its 220 m standoff threw every shell ~130 m over the base (gauge SF1 off: +130.8 m), and it fired at targets up to 500 m that it cannot reach (338 m).
- On, for AI wave drives only: the shell leaves on the solver's lob at the solver's speed (+ a fixed scatter of up to 6 m, so it can be dodged); the drive fires only inside 0.92 x the round's 45-degree reach; an AI burst shakes the player's camera by distance (full within 12 m, none past 70 m, CFXShake). A player at the wheel keeps the bore rule (Costa's no-arc-assist rule): gauge SF2 checks it is unchanged.
- Real cloud survival (endless start, stand-in Bombardier with a turret): 50 shells, mean miss 7.6 m, worst 14.4 m, at a mean range of 205 m; 50 camera shakes.
- Not changed: the round's look (speed 60, size, colour, the VFX2 package flight/impact). The package draws the flight on the PC; the cloud only has the plain ball and blast sphere.

## Drop-off (dropoff_v70)
- Before: the Millipede stopped 260 m out, unloaded, then sat ~250 m from the firebase until no player was within 350 m, which at a defended base was never. Its pool of 3 ran dry, so later transports waited for good (seen in the H1 run). Every trip of one Millipede also reused one squad name (surv_mx<wave>_<i>), so a second trip's squad joined the first one's.
- On: it drives in to 150 m (just outside widefront's 110 m front ring), 6 step out on both sides with a front-arc goal exactly like a Spirit's squad, after 15 s it turns round and drives back out, and at 550 m (no player within 250 m) it returns to its pool. Every trip's squad has its own name.
- Real cloud run: unloads at 148 / 145 m, both Millipedes drove off, one was back in its pool by 22:41 and Millipede 1 relaunched while Millipede 0 drove away.
- "Soldiers join the attack": the Millipede squad gets the same ADVANCE order and front-ring goal as a Spirit squad. In the cloud rig both drift OUTWARD (Millipede squad 150 -> 196 m, Spirit squad surv_w2001 239 -> 270 m, all alive, all ADVANCE), so the cloud rig (stand-in nav and soldiers) moves both the same way. The PC row reads the I4SQ lines; if real squads also drift out, that is the squad AI's issue for Spirits too, not the drop-off.

## Checks
- Gauge tests/v70i4 (run.sh GREEN): SF1 LOB +0.8 m, SF2 PLAYER +130.8 m (unchanged), SF3 REACH 300 yes / 400 no, SF4 SHAKE 25 m yes / 100 m no; DO1 stop 150, DO2 6 out + goal inside the stop, DO3 leave, DO4 back to pool, DO5 new squad per trip. red=dropoff fails DO1 DO3 DO4 DO5; red=shellfeel fails SF1 SF3 SF4. logs/gauge_and_reds.txt.
- Real runs: logs/real_run_on.txt (shells, trips), logs/squads.txt (squad ranges + brain states).
- Gates on the commit (bat = v7c + SURVCEILFLOOR + BGNODRAW + DROPOFF + SHELLFEEL): swreg, dupkeys, playsafe 257, hdr, u5scan, growscan, gaugecov, comdrift, flagdoc, exledger, deadcode, rmflag GREEN; one_damage only the pre-existing aa.gd:242. survadmit gauge PASS, golden wave_schedule PASS.

## Film
I4_film.mp4: cloud software render (llvmpipe), BOX stand-ins at the real sizes (the cloud has no Millipede/Bombardier art), flat sand, tiny stand-in soldiers, no sound, normal speed. 97 s, 720p, 2.1 MB. 1) the Millipede drives to the base edge and its squad steps out; 2) it turns for home; 3) Bombardier lobs dropping in beside their aim point. PC look owed with real art.

## Files
i4_dropoff_shellfeel_on_v7b_scf_bgnd.diff (e430f5ff..add3e4cb, local branch i4b; J8 diff applies on top unchanged), PLAY_SAFE_11273cdc_v7c_i4.bat, PC_ROW_I4.bat, I4_film.mp4, logs/, SHA256.txt. J8 (survcapdata) sits on top of this commit.
Cloud rig only (not in the diff): /root/w/i4rig/box_glb.py box stand-ins with TURRET/BARREL/MUZZLE.
