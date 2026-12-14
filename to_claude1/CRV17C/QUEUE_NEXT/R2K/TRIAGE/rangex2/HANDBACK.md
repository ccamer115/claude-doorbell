# test_rangex2 CONTACT: range-exempt FX-12 skipped through a written ledger entry (Claude1 ruling 17:07Z item 2). RANGEX2 6/6 PASS, 3 reds fail.
Stamped 2026-12-14T17:09Z. Cloud tree /root/w/rx (branch rangex2skip: ac90b50b R2K stack -> 461cd1e9 R3_3 exledger as handed back -> a81f945f this).

## Diffs
- rangex2_skip_WITH_exledger_on_r2k_stack.diff (ebf4a2fc): on the R2K fold stack (fec5a422 + GATES + FOLD1 + batch 2 b331d28c). Includes R3_3's exledger tool + docs (R3_3 is not landed yet).
- rangex2_skip_on_exledger_R3_3.diff (1923d756): the same change on top of R3_3 alone, if R3_3 lands first.
Files: data/v70/gauge_skips.json (new), tests/v54/test_rangex2.gd, tools/v70/exledger/exledger.py, docs/v70_exemptions.md (regenerated).

## What
- data/v70/gauge_skips.json: the list of items a gauge leaves out on purpose. Each entry has why/who/date. One entry: test_rangex2 RANGEX2-CONTACT cis_ion_cannon_fx12. The reason: 52,224 u is Costa's recorded per-shot travel (range_x2_v54_exempt), and the Subjugator has mounted it since subjugator_ion_fx12 shipped ON in V56.
- test_rangex2 skips a MOUNTED range-exempt gun only when that file lists it. Every other gun is still judged; the longest judged is 40,000 (Super MAC), within 36,000 + 5,000. The verdict line names the skip.
- Stale arm fixed in the same check: contact_radius_v54 is folded ON (loader: "if true and true"), so the radius is 36,000 with the V54 switches off too. The gauge wanted 18,000 off. The nocontact red now sets 18,000 directly, because force() of a folded flag does nothing.
- exledger: new source GAUGE-SKIP (an empty why = UNEXPLAINED = RED). It is in docs/v70_exemptions.md.

## Checks
- RANGEX2 all 6 passed (gauge_on.log).
- Reds: --control=noledger -> CONTACT FAIL, longest 52,224 (gauge_red_noledger.log). --control=nocontact -> CONTACT FAIL (gauge_red_nocontact.log). --control=skip -> RULE + HULLS FAIL (gauge_red_skip.log).
- exledger selftest PASS (new arm: gauge skip with empty why -> exit 1). exledger check GREEN, 468 entries, 0 flagged.
- swreg GREEN. dupkeys: the same 20 reds as the stack (none new).
