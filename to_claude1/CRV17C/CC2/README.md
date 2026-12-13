# CRV17C CC2: cut-day bisect kit (Claude2, cloud, 13 Dec ~20:30Z). Fiction: a video game.
**Use it:** read bisect.md, which takes 1 minute. Copy bisect.py, switches.tsv and bisect.sh next to PLAY.bat, then:
`python bisect.py lookup "<what you saw>"` → `python bisect.py start [...]` → run `BISECT_ROUND.bat` → `python bisect.py gone|still` → repeat until DONE.
- **58 switches** of tonight's cut, in 6 groups: flight 11, ground 12, net 20, survival 4, load 9, terrain 2. Worst case is 1 proof round + 6 halving rounds; one group takes 1 + 1-5.
- **Self-test: PASS.**
  - 58 of 58 planted faults found within 6 halving rounds, using real reader runs of the cut tree.
  - A real game plant (edgecapsbuilt) was found in 6 rounds.
  - The red (inverted answers) FAILs.
  
  See SELFTEST.md.

Files:
- bisect.md (how-to, groups, 10 s repros, symptom table, limits);
- bisect.py and bisect.sh (the kit);
- switches.tsv (name, group, item, needs, what, symptom words);
- selftest/ (selftest.py, allprobe.gd, readers.py, real_repro.sh, real_bisect.sh);
- logs/;
- SHA256.txt.
