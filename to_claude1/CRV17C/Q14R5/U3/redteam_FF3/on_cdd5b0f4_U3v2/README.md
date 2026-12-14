# strikerange_v70 rebased on cdd5b0f4 + U3v2 (3bdb4873) as row NA12

- Diff: strikerange_v70_on_cdd5b0f4_U3v2.diff, 6 files, sha 425b940d. It applies clean on cdd5b0f4 + U3v2_netauth2_squadowner_on_cdd5b0f4.diff (checked with git apply --check on those exact files).
- Files changed:
  - fps/v69/strike/node.gd: net_strike hook, +3 lines, placed before the cooldown and the payment.
  - fps/v70/netauth2/netauth2.gd: strike_far().
  - data/v70/netauth2.json: flag strikerange_v70 true, strike_range_slack_m 100, plus a doc line. Edited by parse and dump.
  - data/v70/swreg.json: strikerange_v70 entry added by key. Parse and dump round-trips byte-identical. swreg.py check is GREEN with 982 switches.
  - tests/v70netauth2: row NA12, plus the red list in g_netauth2.gd and run.sh.
- Gauge on cdd5b0f4 + U3v2 + this diff, measured in the cloud: ON passes 12/12, all 12 reds fail, GAUGE GREEN. Log: netauth2_gauge_cdd5b0f4_U3v2_strikerange.txt.
- PLAY_SAFE line: set "REACH_STRIKERANGE_V70=off".
- Rule: a joiner's strike must land within range_m (1,500 m) + 100 m of that joiner's body on the host. If the host has no body for the joiner, the call is allowed.
