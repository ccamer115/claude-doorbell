# D5 rebased on PC main 9eafa8af (14 Dec ~23:10Z, cloud)
- B10 headclaim and C7 batdead are already in 9eafa8af (via v4). Only D5 is outstanding.
- D5_batdead2_on_9eafa8af.diff is byte-identical to D5_batdead2_on_v4.diff and applies clean on 9eafa8af (git apply --check).
- PLAY_SAFE_9eafa8af_full_d5.bat is the d5 bat plus `set "REACH_DRBFAN_V70=off"` (drbfan_v70 is new ON in 9eafa8af, after HEADCLAIM).
- On 9eafa8af + D5: playsafe_gate static and runtime are GREEN, 215 switches, 0 failing, 0 missing, drbfan OK. readers GREEN with 0 dead.
  batenv check join GREEN, selftest GREEN.
