# CRV17C V2_c: REQBUY points check on the host for joiner seats (reqpoints_v70). MONDAY. Fiction: a video game.
Base: v3 + main 895bbfae + N1b. Small switched diff: `V2_c_reqpoints_v70_on_v3_main_N1b.diff`. Data ON (data/v70/reqpoints.json); red: `REACH_REQPOINTS_V70=off`.

## Cause (P5 row 12, read and repro'd)
req.gd `request` skipped both the points check and the charge for a joiner's seat (`a.kind == "net"`). The joiner's own machine reserved points before sending, so a forged REQBUY stream passed every host check (P5: 50/50).

## Fix
For `net:<peer>` seats the host checks and charges its own ledger seat, the same rule as the host's player:
- refused when points < price;
- charged once the vehicle is made.

That seat starts with the same start credits as everyone (survpad/s4g start_points). The joiner side is unchanged: it still reserves points, and settles on the host's answer, which now can be "Not enough points".

**Limit (say it plainly):** the host doesn't see points a joiner earns on its own machine. Today the LAN code sends no points between machines, and the host does not credit a joiner's kills to `net:<peer>`. So a joiner can now buy up to its start credits (10,000 survival / 50,000 S4g). Anything it earned beyond that would be refused by the host. If LAN play should let joiners spend earned points, the host needs to credit them (a follow-on, not built).

## Gauge (real 2-process P5 pair; tests: P5 diff + V2_gauge_tests_on_P5.diff)
`P5_NETPTS=300 GODOT=... tests/v70redteam/v2_gauge.sh buy_spam REACH_REQPOINTS_V70 <port>`
P5_NETPTS sets the host's `net:<peer>` seat to 300 points; Coywolf costs 450.
- ON: 0 passed, 50 refused for points (blocked).
- OFF (red): 50 passed (open).
- Result: V2GAUGE PASS. The cloud factory makes no vehicle, so "charged once made" is a PC row: buy 2 with 1,000 points, and the 3rd must be refused.

## PLAY_SAFE (all three V2 items)
`PLAY_SAFE_N1b_plus_V2.bat` adds REQPOINTS, PARKSIDE and CHATROLE off lines (diff `PLAY_SAFE_V2_add3_vs_N1b.diff`).
- playsafe_gate on v3+main+N1b+V2 c/d/e: GREEN, 61 switches, 0 missing, and all three read back off.
- Red: the N1b bat without them is RED, 3 missing.

## Apply
On v3 + main + N1b, apply: `git apply V2_c_*.diff`. Gauge files: P5_redteam_tests_only_on_cut.diff, then V2_gauge_tests_on_P5.diff (tests only).
V2_c, V2_d and V2_e each apply alone and all together (checked).
