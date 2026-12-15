# Refill 25 O5 (N37-N44; N45-N49 moved to FF3 at 06:19Z) - Claude2 cloud, done 06:45Z 15 Dec

Base: v7c (plain 11273cdc + v6 + v7a + v7b + v7c f7195b1b) + N6 01 dupkeys declare (547c1e2b). Tree /root/w/o5 (branch o5, tag o5base).
Diffs: O5_on_v7c_dupfix.diff (sha cc0903f5, on v7c + 547c1e2b), O5_with_N6fix_on_v7c.diff (sha e910eae6, on plain v7c, includes 547c1e2b), patches/0001-0004.
Bat: PLAY_SAFE_11273cdc_v7c_O5.bat (sha 5004f7da = v7c bat + 1 line, CRLF); new line only: PLAY_SAFE_lines.bat.

| N | Result | Switch / gate | Red seen failing |
|:--|:--|:--|:--|
| N42 trustdoc | BUILT: docs/v70_architecture.md section 3a (LAN trust model for driver-sent vehicle poses: vmax, drivepace, driveseq, drivewall, drivewall2, seat owner) | gate tools/v70/trustdoc/trustdoc.py check + selftest (3 planted reds) | old doc: RED (exit 1) |
| N39 beaconbind | BUILT: joiner beacon listener drops beacons from non-LAN sources (lanbind.is_private; loopback kept for same-PC play + pair tests) | beaconbind_v70 ON, PLAY_SAFE off line, gauge tests/v70beaconbind/g_beaconbind.gd | -- red: BB1 joins the "public" source -> FAIL exit 1; ON PASS 2/2; beaconpick gauge still PASS |
| N40 swowners | BUILT: 165 swreg owners filled from the M1 manual, 51 marked "GUESS from its data file note"; 813 remaining defaults listed in data/v70/swreg_owner_debt.json; swreg check RED on a seeded default owner not in that list | swreg.py check/selftest (new row) | a newly seeded entry: old gate GREEN, new gate RED |
| N41 testhyg | BUILT: tests/v70flyhitch/ri_flyhitch.gd watches 30 play frames (was 3); --plant=<n> teleports a box through 6,000 stand-in statics | gauge itself | --plant=5: 3-frame window PASS (the hole), 30-frame FAIL 6131 pairs; plant 40 (outside) PASS; plain row PASS 131 pairs |
| N41 list | tools/v70/testhyg/noverdict.py: 2,367 test files, 567 with no FAIL string: helper 143, probe 180, wrapper 95, missing 149 (N41_NO_VERDICT.tsv). LIST only | report | - |
| N43 hudalloc | MEASURED, not changed: a hudimp.state()-shaped build (25 keys, 24 radar blips, feed rows) costs ~33 us per frame (cloud CPU proxy, 0.2 % of 16.7 ms). Reuse would save part of that only. | - | PC row if wanted: HUD frame ms with hudimp on, 600 frames |
| N44 terrainboot | MEASURED, not changed: the 4096 compress runs only with groundskin_v66 (OFF). update_lods replica (36 tiles, 576 chunks) ~125 us per update, every 0.25 s. | - | PC row: load ledger terrain stage ms |
| N37 storeauth, N38 poolscale | NOT BUILT: both need the native DLL (reach_soldier / reach_ai) rebuilt and timed on the PC. | - | PC rows (L and M) |

Gates on the O5 tree: swreg GREEN, rmflag PASS, dupkeys GREEN, swdoc GREEN, hdr GREEN (258), covmap GREEN, growscan GREEN, u5scan GREEN, deadcode PASS, exledger GREEN, deadfiles GREEN, ticklint GREEN, warnscan GREEN (0 new), playsafe_gate GREEN (282 switches, beaconbind OK).

Passed to FF3 (their items now), in for_FF3/: N46 tacidle is already met (the closed map gathers at contact_hz 2/s, 20 books in 600 ticks, tactick gauge); N47 measured 27.1 nodes and ~0.8 ms main thread per cov_grunt spawn (probe p_spawncost.gd, placeholder glbs); N48 list (2 text blobs over 10 MB: floor_kerel.json 29.7 MB, pelican77_skin.tscn 12.1 MB; proposed .gitattributes).
Also: N9 released at 05:53Z; WIP + finding in QUEUE_NEXT/N9_RELEASED_WIP/ (the chained comparison is a SCRIPT ERROR that makes cp66_clear return false; only reached with bombardlag_v67 off).
Note for the stack: the v7c bat has 67 LF-only lines (556-622) among CRLF lines; mine are CRLF.
