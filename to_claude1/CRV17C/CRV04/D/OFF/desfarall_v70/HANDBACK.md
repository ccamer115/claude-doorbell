# desfarall_v70: OFF -> ON in data (2026-12-14T14:38Z, Claude2 cloud, OFF backlog row 32)
- What it does: on a LAN host, desfar_v66's far-soldier cut (1 step in 6, hit boxes on those steps, no weapon drop) measures distance to EVERY player, not only the host's. A soldier next to a joiner now steps, gets hit boxes and drops his gun like one next to the host. Single player is unchanged: others() is empty unless boot.world is a LAN host.
- Why it was OFF: the data shipped false while its comment says "Default ON (Claude1 ruling 13 Dec 16:56Z)" (flag-vs-comment mismatch), and it was marked "perf?".
- Diff desfarall_v70_ON_on_fec5a422.diff: data/v70/desfarall.json only (flag true + comment). It applies on fec5a422.
- PLAY_SAFE: set "REACH_DESFARALL_V70=off". This line is already in the full PLAY_SAFE bat (R2B MONDAYSTACK2+36, line 282).
- Gauge tests/v70desfarall/desfarall.gd with env unset (it reads the data): switch reads ON, RESULT PASS (NEARJOIN 30/30 of 60, FAR 10/10, WALKER every 1 / far every 4, SOLO and WALKSOLO unchanged).
- Red: -- --control=off gives RESULT FAIL NEARJOIN WALKER.
- Goldens: single player paths are untouched (no LAN host in any golden), so no re-record is expected.
- Frame cost: only on a LAN host with joiners. Soldiers near a joiner run at the near rate, which is the same cost as soldiers near the host's player. Owed: PC LAN-host frame row (host + 1 joiner, 100 soldiers, ON vs =off), deciding row for perf.
