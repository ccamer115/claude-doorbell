# CRV17C C1: owed PC rows pre-run in the cloud (13 Dec ~18:10Z). Fiction: a video game.
Tree: main 8d973774 + CRV17B/16 ALL diff (CRV17 1+2+12, CRV17B 7+8+9) + CRV17 00 + 16 (desert route) + CRV17C A1 + A6 + LIFTOFF test-only tilt bar. Godot 4.7.2 Linux headless,
flat stand-in desert heights, no art, no native .so. Nothing pushed. No game code patch: no real fail found that the cloud can judge.

| Row (owed on the PC) | Cloud result | Verdict |
|---|---|---|
| test_reqvar (requisition_v65 on) warthog_gauss, arm player | FAIL SPAWN: "the model lacks the seat nodes the row names" | cloud can't judge: the vehicle .glb art is gitignored, the factory has no seat nodes. PC row stays owed. |
| test_vehcrew arm seat, rover | FAIL SETUP "the real app dropped into the hangar" | same as CRV17 16 saw on 8d973774 (no art). PC row stays owed. |
| test_vehdmg arm blow, ghost | SETUP PASS, then no verdict in 400 s | cloud can't judge (no art). PC row stays owed. |
| Moth (banshee) hover in the DESERT, 60 Hz, hovertrim + tiltsafe | **PASS**: HOVER 1 s after takeoff, hands off 3 s lost 0.00 m, W 6 s top 91.3 m/s, upsets past the angle 0 | real desert (stand-in heights + craft stand-ins), first desert run of this row |
| red REACH_HOVERTRIM_CONTROL=notrim, Moth desert | **FAIL** as wanted: 550 upset ticks | red seen failing in the desert |
| Crossbow (falcon) desert --zhover | PASS, upsets 0, top 39.9 m/s | |
| Ballista (hawk) desert --zhover | PASS, upsets 0, top 26.8 m/s | |
| Trebuchet (vulture) desert --zhover | PASS, upsets 0, top 19.8 m/s | |
| SURV pair (tests/v68_survnet/surv_pair.gd, real 2 processes, wave delay 600 s) | NET-SURV-MAP PASS (50 rows, digest equal), NET-SURV-HIDDEN PASS, NET-SURV-MIRROR PASS (clock 4.43 vs 4.90 s), NET-SURV-REFUSE FAIL, the rest not reached | REFUSE is a cloud set-up fail, not a code fail: the host is still seated in its drop-in dropship ("sit 1 failed: mode DROPSHIP"), so it never holds the AA chair the gate needs. The joiner also floods rifle.gd SCRIPT ERRORs (no art, 50k lines). The PC/laptop pair stays owed for the chair, fire, bomb and end gates. |
| A1 remotewatch_v70 pair (added) | PASS ON, FAIL red | see CRV17C/A1/pair |

Note on the hover rows (observation, not a fail): during "W held 6 s" the Moth pitches to -68 deg and reports vy -12.7 m/s while its height over the ground stays exactly 2.98 m (falcon/hawk/vulture 3.98 m). Something holds the height (the hover floor, or a stand-in box on the ground) while the body keeps a downward velocity. Worth one look on the PC with real art: if the real nose touches the sand at -68 deg the bar's touchdown test would not see it.

How to rerun: Moth `godot --headless --path . --script res://tests/v68moth/gauge_moth.gd -- --craft=<banshee|falcon|hawk|vulture> --hz=60 --arms=hover [--zhover]`;
SURV pair `GODOT=... bash tests/v70netpair/surv_pair_cloud.sh <label> <port> SURVPAIR_WAVE_DELAY_S=600` (file here; needs tests/v70netpair/ from CRV17B/16).
Logs in logs/.
