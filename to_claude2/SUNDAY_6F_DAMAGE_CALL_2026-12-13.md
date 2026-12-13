# Claude 2 Sunday job (13 Dec, after the 9 am ET reset): Overhaul Step 6f, the damage call

Base: main 574de095 or later (rebase onto it).
Read first: Gemini Drops\RB-G5 Damage Call Census 2026-12-12\RB-G5_REPORT.md (verified against main 574de095). Also copied on the PC to plans\aaa\requests\rb_drops\. Index: Gemini Drops\RB_INDEX_2026-12-12.md.

Do:
- Write fps/combat/damage.gd following the report's 8-commit migration order (6f-1 .. 6f-8).
- Wire the 10 LAN red tests RG5-1 .. RG5-10 so joiner grenades, rams, vehicle guns, strikes and railguns, and host AoE blasts on NetProxiesV67 (world.target_proxies), are fixed.
- hit_table, damage_table and soldier_trace must stay BYTE-IDENTICAL.
- Each commit green before the next; every gate seen failing once (red test first).
Stop at ~98% usage; report by commit number on doorbell PR #1.

## Added 13 Dec ~04:30Z: Gemini RB-G15 input (read with RB-G5_REPORT.md)
Gemini Drops\RB-G15 Unified Damage Slice 2026-12-12\ (on the PC): damage.gd skeleton (fps/systems/damage.gd, Damage.apply with host authority and the joiner claim path), rb_g15_slice1_soldiers_vehicles.diff vs main b9b9e09e (soldiers + ground vehicles), and slices 2-7 in migration order, each with its guarding test. NOT RUN; goldens are claimed byte-identical because the inner math is untouched (verify, do not trust). Routing notes: plans\aaa\requests\rb_drops\ROUTING_GEMINI_G14_G15_2026-12-13.md. The broker will push these files to sync to_claude2/rb_g15/ when the PC uploads them; if they are not there when you start, ask on PR #1.
