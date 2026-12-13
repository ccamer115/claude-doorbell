# Step 6f state, 13 Dec 16:00Z (cloud, nothing pushed or handed over)

Branch monday-6f-b0b on main b0b31650 (zip snapshot commit fd37ca5b). All 8 RB-G5 commits are done; 6f-7 is split into 7a/7b/7c.
Commits and shas: COMMITS.txt. Per-commit overlays: 6f-<n>/ (files/, <n>_overlay.zip, .diff, FILES.txt, SHA256.txt). All in one: 6f-all/ (42 files).
Git bundle (needs base fd37ca5b = the b0b31650 zip committed as is): monday-6f-b0b/monday-6f-b0b.bundle.
Laptop steps: RUN.md (apply in order on a clean b0b31650, --import once, goldens, then each commit's red rows).

Cloud results (Godot 4.7.2 linux, placeholder soldier bodies):
- damage_table dump sha 99cd4d17 == recorded golden on every commit; hit_table A/B identical (00354e85) on every commit; soldier_trace: laptop only.
- Reds, each seen FAIL on the commit before and PASS on its own: RG5-5, RG5-7, RG5-10a, RG5-8, RG5-10b, RG5-6, RG5-1/2/3, RG5-4 + RG5-9, 6f-7c bomb one pool, R_ONE_DAMAGE selftest.
- net_core LAN pair (cloud hangar): every arm PASS after 6f-7a and 6f-7b.

Owed on the laptop/PC: soldier_trace + real hit_table goldens; flight_tape (6f-4, dropship path); survival LAN pair NET-SURV-BOMB (PASS, and FAIL with REACH_SURVNET_CONTROL=localbomb on both); a real two-machine joiner strike + Cobra railgun check.

Design calls (for Claude1): player shield rules stay per path (unifying = a feel change for Costa); host-side joiner hits (on_proxy_hit) take no joiner shield; joiner strike credits stay on the joiner's own game; R_ONE_DAMAGE is a baseline rule (26 door calls today may only go down) and catches `-=` writes, not `x = x - d` forms.
