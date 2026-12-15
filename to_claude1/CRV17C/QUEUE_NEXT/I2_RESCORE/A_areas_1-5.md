# Blind static review: areas 1-5 (Architecture, Code craft, Calls, Tuning in data, Built for the full game)

Repo: /root/w/v7r at HEAD b41d8750 ("v7b"; base HEAD~1 = 11273cdc). Method: a blind static trace of the source with grep/sed. No Godot runs. Line references are one-based path:line at HEAD. /mnt/project-files was not opened.
Bar: the Desert Firebase survival demo on 26 Dec 2026, at an AAA shipping bar for one PC host, six LAN clients and 200 live soldiers.

Size of the tree as it stands: 4,515 tracked .gd files (about 915k lines). fps/ holds 929 .gd files, and fps/v70 alone has 210 switch folders. data/v70/swreg.json registers 1,027 switches. There are 2,148 test scripts. The HEAD~1..HEAD diff is mostly deletions: -51k lines in fps/, nearly all old `.bak`/`.orig` copies. No `.bak`/`.orig` files are left at HEAD. Only tests/v70oldsave/*_old.gd remain, and they are test fixtures.

| # | Area | Score |
|---|---|---|
| 1 | Architecture | **3/10** |
| 2 | Code craft | **3/10** |
| 3 | Calls | **4/10** |
| 4 | Tuning in data | **5/10** |
| 5 | Built for the full game | **4/10** |

---

## 1. Architecture: 3/10
**Finding.** The project has no real module boundaries. Its dependency mechanism is about 3,684 string `load("res://...")` calls scattered through game code, plus `get_meta` and reflective `.get("...")` property reads (about 7,800). Features are bolted on per version lane (v58 ... v70), each as a hook line in the core loops. demo.gd's `_physics_process` and director.gd's `step` are god routines: they know about menus, tac-map, deathcam, net boot, strike designator, flip-eject, crew, squad minds and objective lanes. The docs say `boot.gd` is "the only door" to the net layer. In the code, 21 files outside fps/v67/net reach through `boot.gd").world` into the world object's internals. About 1,027 registered switches multiply the code paths that must be kept alive.

**Evidence**
- fps/systems/demo.gd:610-673: the frame loop gates `cmd` with 8 separate feature checks (lines 615-635). Feature scripts are pulled in by string path inside the loop (623, 629-632, 640, 648, 655), and per-kind vehicle special-casing sits inline (645-653).
- fps/merge02/director.gd:8-49 and 134-153: about 50 preloads from v58, v59, v61, v63, v64, v66, v67, v68 and v70 into the soldier director. director.gd:983-1027: `step()` calls ObjV58, MapbObjV59, SquadMindUnwedgeV59, NPC60, FoeFireD and CrewV58 directly.
- fps/combat/damage.gd:141, 178, fps/v67/gear/gearnet.gd:210, fps/v67/survival/surv.gd:473, fps/v58/req/req.gd:472: these reach `load("res://fps/v67/net/boot.gd").world`, which bypasses the "one door" claim in docs/v70_architecture.md section 3.
- fps/v67/vehnet/vehnet.gd:279-296 and 552-630: seat logic is interleaved with `seatbool_v70` on/off variants of the same rule (620 vs 630). Two rule orders are kept alive in one function.
- data/v70/swreg.json: 1,027 entries under `switches`. Eight loaders hold `const FOLDED` tables (e.g. fps/v66/bfflight/loader.gd, fps/v69/boost/boost.gd), so for those switches the data flag is dead text.

## 2. Code craft: 3/10
**Finding.** Return types are mostly declared (about 9,361 of 9,673 funcs), but the data model runs on untyped Dictionaries (`remotes[pid]`, `seats[i]`, `drive[i]`, `rec`). Records are spread across meta keys. The same 15-line env-then-JSON `on()` reader is copied into 195 fps/v70 files with no shared base. Folded switches leave dead branches behind (`if true:`, `bool(true)`, `var ghost := true ... if ghost else`). Static variables are used as hidden parameters. Comments describing history (job ids, dates, "off = before") often outweigh the code.

**Evidence**
- fps/v70/holdwalk/holdwalk.gd:23-35, fps/v70/seatcap/seatcap.gd:19-31, fps/v70/cmdbudget/cmdbudget.gd:34-45 and fps/v70/perfload/perfload.gd: the same env/JSON/override switch reader, copy-pasted (195 files have `static func on()`).
- fps/merge02/soldier.gd:452-458: `Motion.slide_scale_v59 = 2.0; motion.sim_step(...); Motion.slide_scale_v59 = 1.0`. A global static is used to pass an argument (read at fps/merge021/motion_sim.gd:68-73), so the step is not reentrant.
- fps/merge02/director.gd:866 and 871: `var ghost: bool = true` followed by `... if ghost else spawn_dummy(...)`, a dead branch. fps/v66/cpp/cpp.gd:292 has `== "cov" and bool(true)`. fps/merge02/brain_act.gd:189-190 has nested `if true:` / `if true:`. More of the same at fps/v67/net/beacon.gd:161 and fps/v66/desert/cities.gd:714.
- fps/systems/demo.gd:783-806 (`_desert_idle_v66`): a 24-line predicate with three `set_meta` counters, a 400-character line at 798, and `load()` of two scripts per vehicle per tick (785, 798).
- fps/v67/net/world.gd:554-646 (`_host_tick`, about 93 lines) and :699-779 (`_capture`): long routines that mix rate limiting, freeze recovery, debug prints and order acks. The `nid` allocation block is duplicated at 716-722 and 735-740.

## 3. Calls: 4/10
**Finding.** There is real work here: PerfLoad caches `load()`, the brain pool is threaded C++ with a new spatial grid (native/reach_soldier/src/brain_core.cpp, HEAD diff), snapshots are encoded once per base, and vehnet rows are built once per tick. The structure still crosses the script/native boundary per soldier for tiny work. The C++ store is a mirror that is re-read from Nodes every tick through Variant dynamic calls, not the source of truth. The host's per-peer and per-vehicle loops still call `load()`, `OS.get_environment()` and string formatting.

**Evidence**
- native/reach_soldier/src/soldier_store.cpp:230-247 (`sync_nodes`): for every soldier, every tick, it makes 4 Variant `call()`s and 1 `get()` back into the scene tree (`is_inside_tree`, `get_global_position`, `get_rotation`, `get_velocity`, `crouch`). That is about 1,000 script-boundary dispatches a tick at 200 soldiers, just to copy state that GDScript owns.
- fps/v66/cpp/cpp.gd:220-266 (`store_sync`): each tick it walks every soldier and allocates a fresh `seen` Dictionary. `store_on()` (cpp.gd:210-211) calls `ClassDB.class_exists` each time, and it is called twice a tick (director.gd:921, 963).
- fps/merge02/brain_act.gd:330-338: the per-soldier aim path allocates a `PackedFloat64Array` and crosses into C++ for about a dozen multiplies. `Cpp.aim_cfg` (cpp.gd:285-299) builds a string key with `team + "|" + type_id` per call. The crossing costs more than the math it replaces.
- fps/v67/net/world.gd:556, 566, 571, 599, 603, 618: per joiner per host tick there are `load()` calls (HoldWalk, dropin) and `OS.get_environment("NET_PRED_DUMP")` inside the per-input loop.
- fps/v67/vehnet/vehnet.gd:449-456: a per-vehicle history Array with `pop_front` up to 400 entries every tick (O(n) shift). vehnet.gd:494-499 runs `val()` plus a `"%d|%d"` string key per peer x vehicle per snapshot. vehnet.gd:410-415 and 476 call `load()` inside per-peer and per-vehicle loops.
- fps/systems/demo.gd:785 and 798: `load()` twice per vehicle per physics tick, not routed through PerfLoad.

## 4. Tuning in data: 5/10
**Finding.** Most tunables do live in data/**.json with documented reasons: survival cap, snapshot rates, net budgets, vehicle rows, aim and soldier defs. Many of those values are self-declared GUESSES ("GUESS", "not measured yet"). Hot code repeats inline fallback defaults that can silently diverge from data. A long tail of magic numbers sits in the hot loops, and at least one roster is hardcoded in script.

**Evidence**
- data/v67/survival_waves.json:96-97 and 500-504: `cap_alive` 80 and `cap_alive_laptop` 40 are in data, but the docs call them "not measured yet" / "a GUESS". The fallback in surv.gd:224 is 60 and differs from data (80). data/v70/netauth2.json:33 says "Rates are GUESSES from code reads".
- fps/v67/net/world.gd:598-607: input backlog 12 and run cap 4 are hard-coded (the comment says ~200 ms). fps/v67/vehnet/vehnet.gd:455: history 400 entries.
- fps/merge02/director.gd:1008 and 1012: corpse reap at 14.0 s and shot-hearing window 4.0 s are literals. fps/systems/demo.gd:631-632: hard-landing threshold 11 and multiplier 5 are literals.
- fps/merge02/soldier.gd:410-411: `def.get("shield_recharge_delay", 4.0)` / `def.get("shield_recharge_per_s", 40.0)` are inline defaults that shadow data. fps/v58/vehicle_v58.gd:702 uses a `ride * 2.4` ray length. vehicle_v58.gd:725-728 uses `VG66.ghost("boost_s", 3.0)` with code-side defaults.
- fps/v66/desert/desert_map.gd:244-254: the desert soldier roster (6 Marines plus a fixed elite/grunt/jackal list and the +500/-500 offset) is hardcoded in script.

## 5. Built for the full game: 4/10
**Finding.** The player cap is data-driven and fits the bar: `max_players` 6 friends + 1 host seat, a +2 slot margin for a clean refusal, and a clamp of 32. The soldier side is demo-shaped. Soldiers are full Nodes ticked from a GDScript loop. The survival enemy cap is 80 and unmeasured, nothing shows 200 live soldiers at budget, and the desert has hand placement for 12 soldiers. Net replication sends the whole world to every peer, with no interest management or priority. Scenario branches (`desert_v66` in 29 files, `"kerel"` checks) and per-version lanes mean each new mode adds more hooks to the core loops.

**Evidence**
- fps/v67/net/session.gd:95-113 with data/v67/net.json:5 and data/v70/seatcap.json:5: 6 friends + host, `create_server(max_players_cap()+2)`. This matches six LAN clients.
- fps/v67/survival/surv.gd:224-231 with data/v67/survival_waves.json:96-97: `cap_alive` 80 (laptop 40), env override, and a data note admitting the 80-100 sweep has not been done. Nothing reaches 200.
- fps/v67/net/world.gd:699-728 (`_capture`) and :780-835 (`_host_snapshot`): every soldier goes into one Dictionary per snapshot for every peer. There is no relevance or distance filter (grep for relevance/interest/aoi in fps/v67 and fps/v70: none). The SNAPCHUNK note in data/v70/snapchunk.json:1 sizes one snapshot at 2.5-6.2 KB at 200 soldiers.
- fps/merge02/director.gd:935-958: the per-soldier GDScript `s.tick()` loop. The 30 Hz parity and far-step divisors (DesFarV66) cut it in half rather than moving soldiers into data-oriented native simulation. The native store only mirrors them (soldier_store.cpp:230).
- fps/systems/demo.gd:643-653: vehicles are special-cased by kind ("DROPSHIP", rover) in the frame loop. 29 fps files branch on `desert_v66`. fps/v58/kerel_v58.gd:100 and fps/v63/ai/alarm_map.gd:77-87 hold per-ship `"kerel"` hacks.

---

## Candidate fixes (up to 6)
1. **One switch reader (S).** Replace the 195 copy-pasted `static func on()` bodies with one `Switch.on(name, data_path)` helper that caches env/data per name. Delete FOLDED switches and their dead `if true`/`bool(true)` branches (director.gd:866, cpp.gd:292, brain_act.gd:189). This raises Code craft and Architecture (upkeep) by removing about 3k duplicated lines and a class of drift bugs.
2. **Typed preloads in hot loops (S/M).** Turn every `load("res://...")` inside `_physics_process`/`_host_tick`/per-peer/per-vehicle loops into `const X := preload(...)`: demo.gd:785/798, world.gd:566/571, vehnet.gd:410-415/476/506/524. Hoist `OS.get_environment("NET_PRED_DUMP")` to a static read once at start (world.gd:556/599/603/618). This raises Calls and Code craft, removes per-tick string-path lookups, and gives static typing.
3. **Make the native store authoritative for the body, or batch the mirror (M/L).** Have motion write pose/velocity into the store directly by slot (the slot is already held in motion_base.gd:126), or have GDScript push one PackedVector3Array per tick. This replaces the 5-Variant-calls-per-soldier `sync_nodes` (soldier_store.cpp:230-247). Fold the aim-sigma kernel into the brain pool batch instead of one crossing per soldier (brain_act.gd:330-338). This raises Calls and Built-for-full-game: it is the path to 200 soldiers.
4. **Interest management in snapshots (M).** Add a per-peer relevance pass in `_capture`/SnapChunk: distance bands with rate divisors, always-send for peer-visible combatants. Use integer keys and ring buffers in vehnet in place of the `"%d|%d"` strings and the `pop_front` history (vehnet.gd:449-456, 494-499). This raises Built-for-full-game and Calls: snapshot cost no longer grows as peers x soldiers.
5. **Move remaining hot-loop literals and inline defaults to data, single source (S).** That covers the input backlog 12/4 (world.gd:598-607), vehnet history 400, reap 14 s and hearing 4 s (director.gd:1008/1012), hard landing 11/5 (demo.gd:631-632) and the desert roster (desert_map.gd:244-254). Make loaders fail loudly on a missing key instead of carrying a code default (soldier.gd:410-411, surv.gd:224). Then run the cap sweep and record measured `cap_alive`. This raises Tuning in data.
6. **Shrink the god loops into ordered system lists (M).** Replace the hand-written hook sequences in demo.gd:610-673 and director.gd:906-1027 with a registered, ordered list of systems (`input_gates`, `pre_tick`, `post_tick`), and have the net layer expose an interface in place of `boot.gd").world` reach-through (damage.gd:141/178, surv.gd:473, gearnet.gd:210). This raises Architecture: new features register instead of editing core loops.
