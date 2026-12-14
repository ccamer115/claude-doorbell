# raider_retask_v58: removal candidate, its reader is hard-wired false (14:19Z 14 Dec, date -u, cloud, main fec5a422)
- sim/v58/waves/director.gd:753 reads var retask: bool = false. The data flag (data/v58/nightfix.json) is never read, so neither data nor env can turn it on.
- Why it was off: nightfix.json's comment (D-V58-LEAD-W15-8) says that with it on, FIXNIGHT's ARRIVE went wrong. This is the space-game wave director, not on the desert demo path.
- Proposal after Costa's OK: remove the 4 if retask blocks (lines 753-756, 788, 794-799), _adopt_strays/_retire_idle if nothing else calls them, the flag, the RETASK arm of tests/v58/test_nightfix.gd, and its test_old_model.gd entry. Nothing deleted now.
