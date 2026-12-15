# U3 viewgate_v70: the T_VIEW diagnostic now runs only when asked; host saves ~68 ms of script per second at 6 joiners (15 Dec ~09:00Z, cloud, v7d)
## What
- Before: every joiner sent T_VIEW (up to 12 drawn bodies, 4 times a second). The host checked each row against its snapshot history
  at the joiner's delay and at 9 shifts around it, which is 10 linear scans of hist_ms (64) per row. Nothing in play reads the result.
  Only the NET-WALK row (tests/v67net/net_row.gd) and the netcap and netauth2 gauges read it.
- On (viewgate_v70, DEFAULT ON): the joiner does not send T_VIEW, and the host drops one unread. The diagnostic runs when it is asked for:
  - env REACH_NETVIEW_DIAG_V70=on; or
  - ViewGateV70.diag_force = true. net_row.gd, nc_pair.gd and g_netauth2.gd now set this in _initialize, so their numbers are unchanged.
- Why the diagnostic is off for play (written reason): it is a measurement only. Remove it from play code, or move it to the test rig, by V73 (swreg expires 73).
- PLAY_SAFE: set "REACH_VIEWGATE_V70=off" turns the old always-on diagnostic back on. The line is in PLAY_SAFE_40c89b29_v7d_plus_viewgate.bat, after FXBUF.
## Numbers (measured, cloud, real world.gd handlers, stand-in session/game)
- 6 joiners x 4 Hz x 12 rows, 64-snapshot history, 10 s: diagnostic running 68.3 ms per second of play (2,880 rows read); gated 0.07 ms.
  MS_SAVED 68.2 ms/s on the host, about 1.1 ms per 60 Hz frame. That is about 0.37 us per scan step, matching P1's ~180k iterations/s.
  The cloud CPU is slower than the PC, so the PC saving will be smaller but the same order. U3 viewcap (netauth2) was off in the gauge to count every packet.
- Also saved on the wire: ~4 packets/s per joiner (12 x 17 bytes each).
## Gauge
- tests/v70viewgate/g_viewgate.gd: VG1 host read 0 rows, VG2 joiner sent 0, VG3 asked = rows read + sent, VG4 cost < 10 %.
- ON: PASS bad=0.
- Red (-- off): FAIL bad=3 (VG1 2,880 rows read, VG2 4 sent, VG4 55.7 vs 53.8 ms).
- g_netauth2 still PASS (NA4 viewcap reads rows with diag_force).
## Gates (v7d + this)
- GREEN: swreg, hdr (wrote 2), swdoc (rewritten), dupkeys, gaugecov, growscan, exledger, rmflag, u5scan, deadcode, ticklint, offaudit, swcopy, trustdoc, batdead.
- GREEN: envgate (rebuilt with PLAY_SAFE_40c89b29_v7d.bat + SURVIVAL_JOIN.bat: +2 names), playsafe static (311), warnscan 0 new.
- swman: I added the row by hand (+ the 3 counts) because the cloud rig's swman is already RED on plain v7d (the pc_row column comes out "-"). The stack's runner should rewrite it.
- Not run: nc_pair.sh (needs the full desert world) and the Godot runtime playsafe_gate.
## Files
- viewgate_on_v7d.diff (sha256 ac903794..., applies clean on 40c89b29 + REVIEW_STACK_v7d), PLAY_SAFE_40c89b29_v7d_plus_viewgate.bat.
## PC row
- LAN pair NET-WALK row with REACH_NETVIEW_DIAG_V70=on on both sides: the same p95 as before.
- Host frame p95 with 2+ joiners: ON vs REACH_VIEWGATE_V70=off.
## Follow-up (not done)
- vehnet T_VVIEW (fps/v67/vehnet/vehnet.gd view_err) is the same kind of diagnostic. It is smaller (one row per driven vehicle) and is left as is.
