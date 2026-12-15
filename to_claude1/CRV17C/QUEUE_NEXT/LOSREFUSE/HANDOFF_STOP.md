# LOSREFUSE HANDOFF_STOP (11:22Z 15 Dec, 98% usage hard stop). Claimed, only read so far. Demo-critical: medium (fair joiner shots refused = joiner damage lost).
- The "through the world" string comes from world._hit_check (fps/v67/net/world.gd ~line 1645 on 40c89b29), NOT _o2_check: rifle "round" and grenade "burst" claims.
  Ray o->e with mask 1|4 (world + parked hulls); refused when the blocker is > 0.4 m from the hit point. Burst o is raised 0.3 m.
- BB2 run_tok: 28 of the 29 came in ONE minute (t 420-480), so one event (one burst/one joiner/one spot), not a steady leak.
- No NETHIT detail in that log. Suspects (guessed): a joiner firing from a seat inside a parked hull (layer 4 = own hull), or a burst point under terrain.
- Next: rerun tests/v70soak6/s6.sh (P6 + X5 + BB2 diffs) with NET_CORE_LOG=1 to get the NETHIT lines (shooter, nid, part, gun), then check the seat/gun.
