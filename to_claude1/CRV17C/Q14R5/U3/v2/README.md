# U3 v2 (Claude2 cloud, 14 Dec 19:43Z): squadowner_v70 (ruling V4) + rebase on cdd5b0f4 + the CRV04 A check. REPLACES the U3 v1 diff (faf135fc).
Fiction: a video game.
## V1 CRV04 A vs cdd5b0f4: ALREADY IN. No rebase needed.
cdd5b0f4 (MAIN_fec5a422_to_cdd5b0f4.diff, sha 801163e7, applied clean on the cloud fec5a422 tree) has fps/v70/respawnauth, cmdbudget, lanbind and opseq,
with all four ON in data/v70/*.json. The README there also reports the REALFALL rows.
Note for the stack: the stack bat (PLAY_SAFE_fec5a422_full) has no off line for 8 switches that cdd5b0f4 ships ON: cmdbudget, fallguard, growcap,
lanbind, opseq, respawnauth, skyskip and tilecap. playsafe_gate --base cdd5b0f4 shows them MISSING. They are not U3 switches, but the refreshed bat needs them.
## V4 squadowner_v70 (ON): only a squad's owner commands it
- A joiner owns its own Marines: squad net_marines_<peer>, or the marinelan_v70 meta set to its peer id. Every other squad is the host's.
- world._apply_order refuses a joiner's order that isn't his:
  - a squad order or VBOARD naming that squad: "not your squad";
  - VDRIVE, VDRIVEQ or VDISMOUNT on a vehicle whose crew includes a soldier that isn't his: "not your crew".
- REQBUY is not a squad order and is left alone. The host's own orders never go through T_ORDER.
- Env REACH_SQUADOWNER_V70=off goes back to the old rule (any joiner, any squad).
- Gauge row NA11 (tests/v70netauth2):
  - ON: a joiner's order to the host's squad alpha is refused, and so is VBOARD#0 with alpha. His own net_marines_2 passes. Another joiner (peer 3) on net_marines_2 is refused.
  - red: FAIL. The order reaches give() ("no squad alpha" on the stub).
## Diffs (one per base, same code)
- U3v2_netauth2_squadowner_on_REVIEW_STACK.diff: fec5a422 + REVIEW_STACK. 10 files, no .uid, applies clean.
- U3v2_netauth2_squadowner_on_cdd5b0f4.diff: bare cdd5b0f4. 10 files, no .uid, applies clean. Its swreg hunk is made against cdd5b0f4's swreg.json.
- 11 switches: rosteronly, hellorate, orderrate, viewcap, vfirecheck, vhitbudget, vboombudget, geardead, strikepay, inputclamp, squadowner. Lines are in PLAY_SAFE_lines_U3v2.txt.
- Gauge fix: it sets REACH_LANBIND_V70=off for its own process. The gauge has no ENet peer, and lanbind (on cdd5b0f4) drops a HELLO from a peer it can't look up, before hellorate is reached. Test-only.
## Checks (both trees)
- tests/v70netauth2/run.sh: GAUGE GREEN on both the stack and cdd5b0f4. ON is PASS 11/11, and each of the 11 reds FAILs its own row.
- swreg GREEN on both trees.
- playsafe_gate --godot on the stack tree with PLAY_SAFE_fec5a422_full_U3v2.bat: GREEN, 181 switches. On cdd5b0f4 my 11 are OK; the 8 above are missing for the reason given.
- The v1 pair and golden results still hold for the 10 v1 switches. squadowner only touches the joiner-order path.
