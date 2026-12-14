# Q13 chain on PC main fec5a422 (cloud, 2026-12-14T13:57Z)
- 01 aidiff (0e7ca114..): applies unchanged.
- 02 aipulse: did NOT apply (surv.gd _launch_queue context moved by landed stormq lines). REBASED -> 02_aipulse_v70_on_fec5a422_01.diff (sha256 24340766...). Same 4 files. Lull check still sits after launch_gap and before survadmit's hold.
- 03 aitells (8175e9d5..) and 04 micro bench (14514b39..): apply unchanged on 01 + new 02.
- Q29 vsnapchunk (592d95f6..) applies on top too.
Gauges on fec5a422 + 01..04 (logs/): AIDIFF PASS 5/5 (red --control=off FAIL), AIPULSE PASS 3/3 (red FAIL, every release on time), AITELLS PASS 5/5 (red FAIL). Same numbers as on 3b73c817.
Order on fec5a422: 01 (old) -> 02 (this folder) -> 03 (old) -> 04 (old).
