# Delta re-score after v7d: areas 9 and 11 to 19 (repo /root/w/v7dt, HEAD = v7d caf657d8, HEAD~1 = 40c89b29)

**Bar.** Unchanged from the earlier panel: Desert Firebase survival on 26 Dec 2026, AAA shipping bar, PC host, 6 LAN clients, 200 live soldiers. Legacy code counts only for dead code and upkeep.

**Method.** I checked each of the earlier panel's findings (C_areas_9-11-12-18.md, D_areas_13-17-19.md) against the v7d diff (`git diff HEAD~1`, 259 files) and against the tree at HEAD. The trace is static; there were no Godot runs. I ran read-only python gates with their output going to /tmp/v7d_*.txt.

I changed a score only where v7d materially changes what the panel found. New v7d features that leave the panel's listed defects in place do not move a score on their own.

**Verified in the diff.** These items from the caller's list are real:
- ci/v70_tier.py strict verdict
- tools/v70/respath
- export_presets.cfg version
- savehard, claimtime, playerid, blastlos, loglevel, rings, pumpbudget, envgate
- netdoor (boot.gd `net_world`/`host_world`/`body_positions` plus a lint)
- hostbye, exitlift, beaconbind, lanmenu, verstamp
- the swman and pc_rows docs

v7d also adds the following, which the caller's list did not name:
- hellobuild (a build id in HELLO)
- netinterest (distance-tiered snapshot thinning)
- simdrift, aihot
- the N30 SPLIT refactors (world.gd, surv.gd, rifle.gd)
- swreg owner debt, deadcode orphans
- the gates bigtext, loadguard, offaudit, trustdoc, testhyg/noverdict, tunedup, verstamp_gate and swcopy

| Area | 40c89b29 | v7d | Why (one line) | Key evidence (HEAD) |
|---|---|---|---|---|
| 9 Correctness and robustness | 5 | **5** | Real new fixes (player id collision, typed settings, a crash dump that cannot deadlock), but none of the panel's listed defects is closed. | world.gd:1613/1641/1691 `(r.body as Node3D)` still unguarded; session.gd:624-641 `T_CHAT` still ungated; client/hud/settings.gd:71-73/95-97 still overwrites a corrupt file |
| 11 Networking | 6 | **6** | Good additions (netinterest, hellobuild, playerid, hostbye, pumpbudget), but all three named deductions stand and beaconbind widens the LAN-only one. | netred2.gd:132-160 still drops reliable packets; lanbind.gd:73-89 unchanged; beacon.gd:116 + beaconbind.gd now drop 169.254/IPv6 beacons too; world.gd:1026 `_host_view` (same nested scan) |
| 12 Save safety | 6 | **7** | Four of the panel's six findings are fixed or partly fixed: `.tmp` read fallback, typed and clamped settings values, atomic writes for navbake and ship_pilot, logged write codes. | savehard.gd (`load_cfg`, `num`/`flag`/`choice`/`volumes`, `write_text`, `write_var_zstd`, `check`); demo.gd:719-731; navbake.gd:106; ship_pilot.gd:150 |
| 13 Built-in measuring | 5 | **5** | simdrift adds a persisted drift, drops and worst value to the heartbeat and crash JSON. perfmon p95/hitch/RTT are still not persisted, not gated, and TELEMETRY.md is not updated. The new counters stay in memory only. | fps3drec.gd:91/128/161; perfmon.gd has only a config read (`FileAccess` at :47); `grep perfmon ci/v70_tier.tsv` = 0 |
| 14 Logging and crash trail | 6 | **6** | `crash_dump` no longer waits on a held mutex, net and survival lines become breadcrumbs, the ring is fixed-size, and OPEN carries the build id. There are still no symbols, no collection from clients, ad-hoc prints, and the binaries cannot be verified. | recorder.gd:390/437-466 (`_crash_trail`, `_crash_line`); loglevel.gd `info`; `native_stamp.py check .` = RED "missing" (3 libs) |
| 15 Testing | 5 | **5** | Two of the five gaps are fixed (SCRIPT ERROR can no longer pass; stale preloads fixed and now gated by respath). Crash-as-red still holds. New: NOTRUN rows keep the tier GREEN, PC-owed rows went up, and 9 new gates are not wired into CI. | ci/v70_tier.py:84-99 (`judge`), :174 `red_bites = b[1]`, :183-187; `docs/v70_pc_rows.tsv` "K1 owed" 109→115; ci/verify.sh:47-48 (only selftest and respath) |
| 16 Dead code | 3 | **3** | Switches went from 1,059 to 1,086 (each new one adds a dual path). 758 are still expired and still GREEN. The orphan scan is wider but only reports outside v66-v70. A second host-goodbye path duplicates the first. | `swreg.py check` = "1086 switches (1043 ON)… 758 EXPIRED… GREEN"; `deadcode.py orphans` = "6 on report lanes, 33 orphan .uid… PASS"; boot.gd:99 + session.gd:180 |
| 17 Build and upkeep | 3 | **3** | The version is now from one source and bats check out with CRLF; LAN play is reachable from the menu. `main_scene`, the export filter, art outside git and the snapshot commits are unchanged. More gates and switches; the envgate list is built from a bat outside the tree. | project.godot:14; export_presets.cfg:10-12, :39 ("V58" description); tools/v70 29→39 dirs; data/v70/envgate_names.json "bats" names a PLAY_SAFE bat not in git; `git log` "v7d \| c <a@b>" |
| 18 Net/cheat safety | 5 | **5** | blastlos adds line-of-sight to `T_VHIT`, small/plasma `T_VBOOM` and airhit; claimtime refuses future-dated claims. Still open: no seat/class check on `T_VHIT`, no line-of-sight on `what==3`, backdating, and chat spoofing. | vehnet.gd:1549-1575 (no seat/class); survnet.gd:1203-1206 + else branch; claimtime.gd `judge` (future only); session.gd:624 |
| 19 Files and secrets | 5 | **5** | No change. The profile path count is identical at both commits, the scratch files are still tracked, and the export filter is the same. v7d added no secret or email. | `git grep` count of profile paths at HEAD~1 = HEAD = 1385 hits / 190 files (wider regex than the panel's); 4 scratch files still tracked; export_presets.cfg:10-11 |

---

## Per-area check of the earlier findings

### 9 Correctness and robustness: 5, unchanged
**Earlier findings at HEAD**
- **`r.body` without `is_instance_valid`: still true.** `_host_hit` world.gd:1613, `_o2_check` :1641, `_hit_check` :1691.
- **Host runs the joiner-only `T_CHAT`: still true.** session.gd:624-641 has no `role` or roster gate, and `from == 1` still sends `T_CHAT_SEEN` to itself at :638-641.
- **Corrupt settings file silently wiped: still true.** client/hud/settings.gd:71-73 and :95-97 ignore the `load_cfg` return value and then `set_value` + `save`. A corrupt file with no `.tmp` still becomes a file holding one key. settingsmerge.gd:30 keeps its "a damaged file loads as empty" comment.
- **Per-packet `load()`: unchanged in substance.** Counts of the `load("res://` pattern (preloads included): session 25→28, world 59→61, vehnet 73→75, survnet 43→44. Only 2 world.gd sites moved to `PerfLoadV70.ld`.
- **Untyped `demo.gd` values: fixed by savehard.** demo.gd:719-731 now goes through `num`, `flag`, `choice` and `volumes`.

**What v7d fixes that the panel did not list**
- **playerid.** The 99th player net id no longer collides with soldier id 100.
- **loglevel.** `crash_dump` uses `try_lock`.
- **exitlift.** A rider of a sunk craft is no longer trapped.

**N30 SPLIT refactors.** I traced `_host_tick` → `_host_tick_body`/`_host_frozen` (the -1 return replaces `continue` correctly), `_capture` → `_capture_*`, `_on_packet` → `_host_input`/`_host_view`/`_join_order_ack`, and rifle `_throw_blocks` (`return false` is kept at :239-240 and :490-491). All are behaviour-preserving.

**New risks**
- The savehard debounce means a hard kill within 0.5 s of a slider move loses that change. This is minor; it is flushed on close and on exit-tree.
- loglevel `_crash_trail` may copy the ring without the lock. That is accepted on a dying path.

### 11 Networking: 6, unchanged
**Earlier findings at HEAD**
- **Flood limiter drops reliable traffic: still true.** netred2.gd:132-160 is called at session.gd:250.
- **LANBIND refuses link-local IPv4 and IPv6: still true, and now wider.** lanbind.gd:73-89 is unchanged. beaconbind (beacon.gd:116, `drop()` → `lanbind.is_private`) now also drops discovery beacons from 169.254/16 and from IPv6 LAN addresses. On a cable link or a switch with no DHCP, a joiner now can't even see the host.
- **`T_VIEW` diagnostic scan: still true.** It only moved to `_host_view` at world.gd:1026; `DELAYS` is at :98 and the scan in `_host_pos_at` at :894.

**What v7d adds**
- **netinterest.** Soldiers more than 450 m from every player get held records, for 27-32 % fewer snapshot bytes by its own measurement.
- **hellobuild.** A build id is sent in HELLO; a mismatched or missing one gets a clean REFUSE (session.gd:500-507).
- **playerid.** Ids are reused, with a clean REFUSE when all 98 are in use.
- **hostbye.** The lobby is told when the host closes.
- **pumpbudget.** The pump is capped at 4 ms / 2000 packets a frame and 32 orders a tick, carried over in order.

**New overlap.** boot.gd:99 `HostByeV70.bye` (wait up to 400 ms) and then `session.stop()` → session.gd:180 `AutoRejoin.bye` (wait up to 300 ms more) both send a REFUSE and `peer_disconnect_later`. That is two goodbye mechanisms and a quit stall of up to about 0.7 s.

### 12 Save safety: 6 → 7
**Earlier findings at HEAD**
- **Read side never looks at a leftover `.tmp`: fixed.** `savehard.load_cfg` is used in settings.gd, settingsmerge and `demo.load_settings`.
- **Untyped values: fixed for demo.gd.**
- **ship_pilot and navbake direct writes: fixed.** They now use tmp + rename: ship_pilot.gd:150, navbake.gd:106.
- **Writers ignore return codes: fixed.** `savehard.check` logs them.

**Still true**
- There is no fsync/flush before the rename (safe_cfg.gd `_replace`, savehard `_swap`).
- A corrupt file with no `.tmp` is still overwritten (settings.gd:71-73).
- navbake.gd:121 `var cells: PackedInt32Array = v.cells` still throws on a mistyped field.
- saveblobsha is still used only by legacy sim/save/save_file.gd.

**New.** `.tmp` recovery trusts any `.tmp` that parses. A torn `.tmp` that happens to parse could be loaded with fewer keys. This is rare and acceptable.

### 13 Built-in measuring: 5, unchanged
**Still true**
- perfmon has no persistence. The only `FileAccess` in perfmon.gd is the config read at :47.
- perfmon is not in ci/v70_tier.tsv (0 rows).
- docs/TELEMETRY.md is unchanged.
- There is no per-peer bandwidth figure.

**What v7d adds**
- **simdrift_v70.** `drift_ms`, `drops` and `worst` go into the heartbeat's fps3d field and the crash JSON. That is a real persisted sim-health number.
- **New counters.** blastlos `stats.refused`, claimtime `stats.future`, pumpbudget `pump_cut` and savehard `recovered`/`write_errors` are static vars that nothing reports or writes out.

### 14 Logging and crash trail: 6, unchanged
**What v7d fixes**
- `crash_dump` could deadlock on the recorder mutex. It now uses `try_lock` (recorder.gd `_crash_trail`, `_crash_line`).
- `session.say` and `surv.say` become breadcrumbs, with `REACH_LOG_LEVEL`.
- The trail is a fixed ring.
- The OPEN line carries the build id (verstamp).

**Still true**
- There is no PDB or separate-symbol flag. native/ build files are untouched apart from the stamp.
- There is no log collection from the clients.
- Raw `print()` use is largely untouched; only the two say-doors have levels.
- The binaries cannot be verified. `native_stamp.py check .` is RED: all 3 libs are missing. The stamp now also covers reach_ai and checks against DLL_SHA256.txt, but that only makes the gap more visible.

### 15 Testing: 5, unchanged
**Fixed**
- **Summary PASS overriding SCRIPT ERROR.** The strict `judge()` is at ci/v70_tier.py:84-99, and `--selftest` passes 9/9 fixtures (/tmp/v7d_tiersel.txt).
- **Stale preloads.** lab_crushcover and ri_flight are now guarded. The new `respath` gate is GREEN: 4 missing, all baselined with reasons (/tmp/v7d_respath.txt).

**Still true**
- **A crash still counts as a red that bites.** :174 `red_bites = b[1]`, where `fail` is set by rc≠0. Under the strict rule a red run's SCRIPT ERROR now also counts as biting. Only 9 of 120 rows use an `rmatch`. This contradicts docs/v70_ship_checklist.md:15.
- **No CI server.**
- **Full tier owed on PC.** "K1 owed" rows went up from 109 to 115. There is no run record in the tree.
- **Soak and pair tests are not gated.**

**New problems**
- NOTRUN rows (`golden_cloud` needs `rig`, `six_hold_v69` needs `pc`) are left out of `bad`. A run where the needs aren't met still prints GREEN and exits 0 (:183-187).
- 9 new python gates are referenced by nothing in ci/ or verify.sh: netdoor, loadguard, envgate, bigtext, offaudit, trustdoc, verstamp_gate, tunedup and noverdict.
- TESTHYG itself reports 581 of 2,435 test files with no FAIL string.

**Tier size.** 112 → 120 rows.

### 16 Dead code: 3, unchanged
**Still true**
- **swreg.** The register now has 1,086 switches, 1,043 of them ON (it was 1,059 and 1,016). There are still 758 expired entries, and the gate is still GREEN. A new owner-debt rule makes entries with no named owner RED, but the 818-line debt list grandfathers today's.
- **deadcode.** The symbol scan still covers only fps/v66-v70. A new `orphans` mode scans every lane but only reports: 6 orphan scripts on report lanes and 33 orphan .uid files (/tmp/v7d_orph.txt).

**New**
- The hostbye/autorejoin goodbye logic is duplicated.
- aihot `reset_stats` is kept with a note that it is unused.
- Every v7d feature keeps an "off = old code" branch: 27 more switches.

### 17 Build and upkeep: 3, unchanged
**Improved**
- The version now comes from one source: split.json says 70.0.0, `export_presets.cfg` file/product_version is 70.0.0.0, and make_friend_build syncs it.
- .gitattributes makes bats check out with CRLF.
- lanmenu adds HOST/JOIN to the front door, with env from data/v70/play_env.json. I checked that envgate's allow-list covers every value that list sets: 0 gated out (/tmp/v7d_lanenv.txt).

**Still true**
- project.godot:14 `main_scene` is still `client/app.tscn`.
- The export include/exclude filter is unchanged (:10-11).
- `export_presets.cfg`:39 still describes "V58 friend test build". This is a new inconsistency with the 70.0.0 version.
- Art and the toolchain are still outside git.
- Commits are still the snapshot kind ("v7d", author `c <a@b>`).
- The upkeep gate still has 3 rows (it is GREEN).

**Upkeep load grew**
- tools/v70 went from 29 to 39 directories.
- Generated data was added: data/v70/envgate_names.json (4,124 lines), swreg_owner_debt.json (818) and off_reasons.json.
- envgate_names.json is built from a "PLAY_SAFE_40c89b29_v7d.bat" that is not in git, so a clean clone cannot rebuild or check it. `envgate.py check` needs that bat as an argument.

### 18 Net/cheat safety: 5, unchanged
**Earlier findings at HEAD**
- **`T_VHIT` checks neither seat nor weapon class: still true.** vehnet.gd:1549-1575 checks only index, numbers, the 12 m point and `_claim_ok`'s 600 m/30 per second. blastlos now adds a static-geometry line-of-sight ray (`_ride_of` at :1531). A joiner on foot can still claim up to 300 raw damage a second on any vehicle it can see within 600 m.
- **`T_VBOOM`: partly fixed.** Small and plasma blasts get line-of-sight. Class is still not tied to a held weapon.
- **Survnet heavy-gun splash (`what==3`): still true.** survnet.gd:1203-1206 checks only range and rate, with no line-of-sight. blastlos covers only the airhit path at :1294.
- **Hit time: partly fixed.** claimtime refuses a claim more than 50 ms in the future and clamps to the newest record. Backdating anywhere inside the history window is still accepted.
- **Chat spoofing: still true** (session.gd:624).

**New**
- envgate keeps stray `REACH_*` levers from changing an exported build. It is a footgun guard, not cheat safety: its own switch `REACH_ENVGATE_V70=off` (which PLAY_SAFE sets), `REACH_DEV_CONTROLS=on`, or any .bat dropped next to the exe turns it off or whitelists. It does not matter to host authority.
- hellobuild stops mixed-build sessions. That is a mild plus.

### 19 Files and secrets: 5, unchanged
- **Profile path.** The occurrence count is identical at HEAD~1 and HEAD: 1385 hits in 190 files with a broader regex than the panel's, value not copied. v7d adds 0 new lines with a `C:\Users\` path.
- **Scratch files.** claude_jobs.txt, logs_b0_import.out, stats.jsonl and .apply_all_v67.json are all still tracked.
- **Export filter.** Unchanged: provenance JSON still ships.
- **New in v7d.** No secrets or emails. The one hit is the env var name `REACH_GM_PASSWORD` in envgate_names.json, which is a name with no value (it is read at client/v58/roles_v58.gd:91).
- **New shipped data.** envgate_names.json goes into the pck through `*.json` and lists every REACH_* lever name plus internal bat names. That is a minor internal-info leak, not a secret.

## Gate runs (all read-only, output in /tmp)
| Gate | Result | Output |
|---|---|---|
| `ci/v70_tier.py --selftest` | GREEN, 9/9 | /tmp/v7d_tiersel.txt |
| `respath.py check` | GREEN | /tmp/v7d_respath.txt |
| `swreg.py check` | GREEN, with 758 EXPIRED | /tmp/v7d_swreg.txt |
| `deadcode.py` | PASS | /tmp/v7d_dead.txt |
| `deadcode.py orphans` | PASS (report only) | /tmp/v7d_orph.txt |
| `upkeep.py check` | PASS | /tmp/v7d_up.txt |
| `native_stamp.py check` | RED, binaries missing | /tmp/v7d_ns.txt |
| `noverdict.py` | 581 test files with no verdict string | /tmp/v7d_nov.txt |
| netdoor, loadguard, offaudit, verstamp_gate | GREEN | /tmp/v7d_g_*.txt |
