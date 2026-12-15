# CRV-05 Gemini item 7: proxyrig_v70 (ON). A LAN joiner's far soldiers get hit boxes posed from the host's snapshots.
Done 03:32Z 15 Dec, cloud, base v7a + I6 (the code-only diff also applies on plain v7a). Builds on headclaim_v70 (DEDUP.md): it now gets boxes that match its own head-height rule.

## Gemini's claim, checked (real-ENet pair, tests/v70proxyrig/pr_pair.sh)
- True: net proxies skip hitrig_v63. Their boxes hang on the drawn parts. Past 60 m, CrowdV66 stops motion.render, so the boxes keep the last drawn pose.
- Measured off: an Elite crouched near, then moved 90 m and stood. His head box stayed at y -48.10, below headclaim's head line of -47.90, so a shot at his drawn head flies over or is paid as torso. The claim's drawn host ms was 2.49 s stale.
- Not true in the default build: "frozen position". With crowd_unhook off, the frozen box still rides the body (0.12 m off after a 12 m walk).

## Fix (fps/v70/proxyrig/proxyrig.gd + 3 lines in merge02/soldier.gd)
- Proxies get a hitrig_v63 rig. Near (after motion.render), the rig copies the drawn joints and the drawn model's place, so the boxes sit where they did before (measured 0.000 m). Far (the crowd took him), the rig is posed from the snapshot state at his body, where the crowd draws him. poseskip_v70 skips that until a snapshot changes, and the claim's drawn host ms is set to the newest snapshot.
- Host soldiers are unchanged. The host's own proxies of joiners get the rig too, which uses the same near/far rule.

## Gauge (pair) ON: rc 0, 4/4 PASS (logs/pr_on_rows.txt)
PR-NEAR 0.000 m; PR-FARHEAD box -47.57 >= line -47.90; PR-HM 0.01 s; PR-FARMOVE 0.08 m.
## Red REACH_PROXYRIG_V70=off: rc 1, PR-FARHEAD FAIL (-48.10) and PR-HM FAIL (2.49 s). NEAR and FARMOVE pass both ways (logs/pr_off_rows.txt).

## Gates: as I6 (one run on the combined tree): swreg, playsafe, dupkeys and warnscan GREEN; hdr written.

## Files
I7_proxyrig_v70_on_v7a_plus_I6.diff (full), I7_proxyrig_v70_code_only_no_swreg.diff + swreg_entry_proxyrig_v70.json, PLAY_SAFE_add_PROXYRIG.txt.

## PC rows owed
1. Joiner frame row ON/off at a full wave. This is a real frame cost: each near proxy copies its joints every drawn frame, and each far proxy poses once per changed snapshot. The cloud only counted calls (46k near / 4.2k far in ~1 min with 15 proxies), with no timing.
2. LAN pair: the joiner shoots a far Elite that stood up after crouching near. The headshot should be paid (headclaim kept).
3. Goldens: none move. Host soldiers are untouched and proxies exist only on LAN.
