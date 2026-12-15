# N11 STATUS: datalits_v70 batch 1: DONE (green)

- Commit a8f68cf8 on v7c d75ba7e0 in /root/w/n11 (not pushed). Diff: N11_on_v7c.diff, 11 files, sha256 7776e80bd011c5ae6a9a4a458aae370797477e6119aad40b07080b3d372e5686.
- Scope done: world.gd (12 / 4), vehnet.gd (400), director.gd (14 s / 4 s) read from data/v70/datalits.json with the same numbers. surv.gd: a missing required key is loud when ON.
- Gauge tests/v70datalits/run.sh: GREEN. ON passes PARITY, J8 x3 and MISS. Red arm REACH_DATALITS_V70=off: J8 x3 + MISS FAIL, PARITY still PASS.
- Goldens damage_table and wave_schedule: PASS on base and on N11 (the same).
- Gates: swreg, exledger, covmap, gaugecov, comdrift, u5scan, growscan, warnscan, lint_skip, swdoc and hdr are GREEN. dupkeys is RED with the same 2 known rows as plain v7c; N11 adds no rows.
- PLAY_SAFE: `set "REACH_DATALITS_V70=off"` (PLAY_SAFE_N11_lines.txt).
- Next: batch 2, 8 sites listed in REST_LIST.md. demo.gd needs a ruling (a script path, not a number).
- Fiction: a video game.
N11 DONE (in O1)
