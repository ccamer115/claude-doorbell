# R3_17 caps + MEM_RESIDUAL items 2/3 (Claude2 cloud, FF3 thread, 2026-12-14 ~17:20Z). Base fec5a422. Terrain cap = terrain/ (LAN thread).

## 1. caps_v70 (squad_v58 tracks, surv _stale_mark): DONE, default ON, PLAY_SAFE `set REACH_CAPS_V70=off`
- Diff: caps_v70_on_fec5a422.diff (sha256 118b6ad6...). New fps/v70/caps/caps.gd, data/v70/caps.json; hooks fps/v58/squad_v58.gd (1 line), fps/v67/survival/surv.gd (2 lines). Applies by hand on the review stack (done in cloud tree /home/user/w/stk; same hook lines).
- tracks: keeps the newest 20,000 rows (trim in one slice past 25,000). Only test harnesses read it (test_squad / feelb2 / look2 short rounds). Measured rate in survival: ~5,800 rows per 10 min (scan counted 52k elements = rows x 9 keys), so the trim first bites at ~35 min; cap ~= 20k rows.
- _stale_mark: every 10 s of run clock, erase entries whose soldier object was FREED. A freed object id never comes back, so the stale check answers the same (gauge M2: real surv._stale, 400 steps, prune every step vs none: identical answers, 90 stale each).
- effects.gd particles: NOT capped, already bounded (MAX_PARTICLES 1100 + pop_front; the deep scan counted dict keys too). effects history: erased when the trail ends.
- Gauge tests/v70caps/g_caps.gd: ON 6/6 PASS exit 0; red `-- off` FAIL T1 (30,000 kept) + M1 (freed mark kept), exit 1 (logs/gauge_on.txt, gauge_red.txt).
- 10-min host + 1 joiner A/B (tests/v70caps/caps_pair.sh, sharecap ON both, MEMORY_STATIC): caps ON 789 -> 833 MB (+44), OFF 790 -> 835 MB (+45). _stale_mark OFF 870 elements at t602, ON below the scan line. MEASURED: these caps are long-match hygiene (~0.1-1 MB per 10 min), NOT the PC's +10-15 MB/min residual.

## 2. squad_v58 pending_orders (MEM_RESIDUAL item 2): measured, NOT a grower, no fix shipped
- fps/merge02/squad_v58.gd queue_advance() is called only from squad.gd tick's non-owned path (line 264); deliver() runs on that same path every tick and in bound_v64 mind_coord for mind-owned squads. So orders are never queued on the owned path; the only leftover is one batch (<= members) on a squad the mind adopts mid-beat.
- Measured with an exact counter (ps_soak PS_DEEPKEYS) in the 30-min stack soak, endless survival, host + 2 joiners: rc squad.gd.pending_orders 0 / 4 / 4 at t 122 / 242 / 362 s; order_log 0; director.squads 2 -> 4. Compare squad.pending before sharecap: 675,850 at 4 min.
- If the PC deep scan shows pending_orders growing, send its numbers: that would mean a different build path, and I'll trace it.

## 3. PC ~2.27 GB vs cloud ~760 MB static after load (item 3): cloud breakdown + exact PC row
Cloud (tests/v70memwhy/mem_why.gd, headless, fec5a422 + caps, SURVIVAL env; memwhy/cloud_mem_why.txt): static 762 MB after load, 42k objects, 1,207 resources, 19.9k nodes.
- Reachable from the tree, measured: ~235 MB. Biggest: DesWarm 6001x6001 RGB8 Image 68.7 MB held TWICE (the Image and its ImageTexture's CPU copy = 137 MB); 90 ArrayMesh 54 MB (Cities/CityChunk_*/Merged 1-7 MB each); TacMap PlaneMesh 9.8 MB; 102 SphereMesh 14 MB.
- The other ~520 MB is not reachable as Resources: terrain heights (r16 data), nav, physics server shapes (15,753 BoxShape3D), scripts. Same in both machines (cloud has the same-size r16 stand-ins).
- What the cloud does NOT load (so the PC's extra ~1.5 GB is very likely here; GUESS until the PC row): real glb models (cloud has placeholders for soldiers, vehicles, buildings, Millipede), all imported textures (.ctex missing in cloud), the renderer's CPU-side copies (cloud is headless, vram 0).
- Trim candidate already visible: DesWarm keeps a 6001x6001 Image AND an ImageTexture of it (~69 MB that could be freed once uploaded), if nothing reads the Image later. Not changed; needs a read of DesWarm first.
- **PC ROW (exact):** on the PC tree at fec5a422 + mem_why_probe_on_fec5a422.diff (test-only), with the SURVIVAL_JOIN.bat REACH_* lines set and REACH_NOGRAB=1:
  `godot --path . --script res://tests/v70memwhy/mem_why.gd > mw_pc_window.txt` (with the renderer, as played), then
  `godot --headless --path . --script res://tests/v70memwhy/mem_why.gd > mw_pc_headless.txt`.
  Optional `MW_TEXREAD=1` reads ImageTextures back for real sizes (slow on the GPU, once). Return both files. window minus headless = the renderer's share; headless PC minus cloud 762 MB = real assets (MW TYPE/TOP rows name them).

## Files
caps_v70_on_fec5a422.diff, logs/ (A/B host lines, gauge on/red), memwhy/ (probe diff a5fe95c0..., cloud output). Soak with caps in the review stack: CRV17C/REVIEW_STACK/SOAK.md (running).
