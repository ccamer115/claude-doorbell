## CRV17C CC1 (fresh-eyes review of the Monday net/guard stack): legit-player rows per switch, run against the REAL readers.
## Run: godot --headless --path . -s res://tests/v70cc1/cc1_legit.gd
## Each switch: >= 3 legit rows (must NOT be refused / must not lose inputs) + 1 attack row (must be refused while ON).
## Red: run with every REACH_<NAME>_V70=off; the attack rows must then fail (the guard is gone).
## Rows marked FINDING are legit play the switch refuses today (see CRV17C/CC1/README.md). Fiction: a video game.
extends SceneTree

var legit_bad := 0
var attack_bad := 0
var rows := 0


class FakeVN:
	extends RefCounted
	var seats := {}
	var riders := {}


class FakePoss:
	extends RefCounted
	var seat = null
	var mode := "ON_FOOT"


class FakeGame:
	extends RefCounted
	var possession = FakePoss.new()


func row(sw: String, id: String, legit: bool, refused: bool, note: String) -> void:
	rows += 1
	var ok := (not refused) if legit else refused
	if not ok:
		if legit:
			legit_bad += 1
		else:
			attack_bad += 1
	print("CC1 %-12s %-4s %-6s %-9s %s  %s" % [sw, id, "legit" if legit else "attack", "REFUSED" if refused else "taken", "ok" if ok else ("FINDING" if legit else "GUARD-OFF"), note])


# ---------------- V2_a inputbudget: the real allow()/spent() inside a mirror of world.gd _host_tick (12-input cut, cap 4) ----------------
func ib_sim(host_hz: float, send_hz: float, spike_at: float, spike_s: float, secs: float) -> Dictionary:
	var IB = load("res://fps/v70/inputbudget/inputbudget.gd")
	var r := {"q": []}
	var sent: Array = []   # arrival times (s)
	var n_send := int(secs * send_hz)
	for k in n_send:
		var t := float(k) / send_hz
		var arr := t + 0.03
		if spike_s > 0.0 and t >= spike_at and t < spike_at + spike_s:
			arr = spike_at + spike_s + 0.03
		sent.append(arr)
	var nxt := 0
	var dropped := 0
	var ran_total := 0
	var n_ticks := int(secs * host_hz)
	for k in n_ticks:
		var now := float(k) / host_hz
		while nxt < sent.size() and float(sent[nxt]) <= now:
			(r.q as Array).append({"seq": nxt})
			nxt += 1
		while (r.q as Array).size() > 12:
			(r.q as Array).pop_front()
			dropped += 1
		var cap: int = IB.allow(r, 4, int(now * 1000.0)) if (IB as GDScript).source_code.contains("now_ms: int") else IB.allow(r, 4)
		var ran := 0
		while not (r.q as Array).is_empty() and ran < cap:
			(r.q as Array).pop_front()
			ran += 1
		IB.spent(r, ran)
		ran_total += ran
	return {"dropped": dropped, "backlog": (r.q as Array).size(), "ran_per_s": float(ran_total) / secs}


func v2a() -> void:
	var cases := [["A1", 60.0, 60.0, 0.0, 0.0, "steady 60 Hz host, joiner 60 inputs/s"],
		["A2", 60.0, 60.0, 3.0, 0.1, "one 100 ms lag spike"],
		["A3", 60.0, 60.0, 3.0, 0.3, "one 300 ms lag spike (wifi hiccup)"],
		["A4", 50.0, 60.0, 0.0, 0.0, "host at 25 fps: stepcap_v67 cap 2 -> 50 physics ticks/s"],
		["A5", 45.0, 60.0, 0.0, 0.0, "host at 22 fps -> 45 ticks/s (desert fight on the laptop host)"]]
	for c in cases:
		var s := ib_sim(float(c[1]), float(c[2]), float(c[3]), float(c[4]), 15.0)
		var bad: bool = int(s.dropped) > (7 if String(c[0]) == "A3" else 0) or int(s.backlog) > 3   # A3: 7 = the old 12-input cut, the same with the switch off
		row("V2_a", String(c[0]), true, bad, "%s: dropped %d inputs, end backlog %d (%.0f ms behind)" % [c[5], s.dropped, s.backlog, float(s.backlog) * 1000.0 / 60.0])
	var a := ib_sim(60.0, 240.0, 0.0, 0.0, 15.0)
	row("V2_a", "Ax", false, float(a.ran_per_s) < 70.0, "cheat 4 inputs a tick: body ticked %.0f/s (legit 60)" % a.ran_per_s)


# ---------------- V2_b respawnproof: the real note_tick / note_hit / refuse_why ----------------
func rp_case(id: String, legit: bool, note: String, prep: Callable) -> void:
	var RP = load("res://fps/v70/respawnproof/respawnproof.gd")
	var r := {"hp": 100.0, "name": "J"}
	var body := CharacterBody3D.new()
	var vn := FakeVN.new()
	prep.call(r, body, vn)
	RP.note_tick(r, body, 2, vn)
	var why: String = RP.refuse_why(r)
	body.free()
	row("V2_b", id, legit, why != "", note + ("" if why == "" else " -> \"" + why + "\""))


func v2b() -> void:
	var now := Time.get_ticks_msec()
	rp_case("B1", true, "host-caused death: on_proxy_hit 7.5 s ago (deathcam 7 s), hp put back to 100", func(r, b, vn): r["rp_hurt_ms"] = now - 7500)
	rp_case("B2", true, "wreck while seated (driver row in vn.seats)", func(r, b, vn): vn.seats[3] = {"peer": 2, "role": "driver"})
	rp_case("B3", true, "hard landing: host copy falling at 15 m/s", func(r, b, vn): b.velocity = Vector3(0, -15, 0))
	rp_case("B4", true, "chipped earlier (host hp record 80), then any local death", func(r, b, vn): r["hp"] = 80.0)
	rp_case("B5", true, "killed by a Dragonfly bomb at full hp (survnet.gd:660-666 joiner-local; host surv.gd:833-837 hurts only its own player)", func(r, b, vn): pass)
	rp_case("B6", true, "killed by its OWN orbital strike at full hp (strike/node.gd:575-584 game.player local)", func(r, b, vn): pass)
	rp_case("B7", true, "troop-bay RIDER whose Pelican crashed (vn.riders row, not vn.seats; host body still)", func(r, b, vn): vn.riders["5|2"] = {"i": 5, "peer": 2, "role": "troop_l1"})
	rp_case("B8", true, "two deaths 4 s apart (deathcam seconds 3, the data clamp minimum)", func(r, b, vn):
		r["rp_ok_ms"] = now - 4000
		r["rp_hurt_ms"] = now - 3500)
	rp_case("Bx", false, "attack: full hp, 233 m out, no hit/fall/seat", func(r, b, vn): pass)


# ---------------- V2_c reqpoints: the real counts() + the real Ledger, the joiner's book vs the host's seat net:<peer> ----------------
func v2c() -> void:
	var RQ = load("res://fps/v70/reqpoints/reqpoints.gd")
	var Ledger = load("res://fps/points/ledger.gd")
	var host = Ledger.new()
	var join = Ledger.new()
	var start: int = host.points("net:2")
	var price := int(start / 4) if start > 0 else 1000
	var refused_legit := 0
	var buys := 0
	for k in 6:   # buy until the joiner's own book says no; the host must never say no first
		var j_ok: bool = join.reserve_pad("local", price)
		if not j_ok:
			break
		var h_ok: bool = (not RQ.counts("net")) or host.points("net:2") >= price
		if h_ok:
			host.spend("net:2", "requisition x", price)
			join.settle_pad("local", "x", price, true)
			buys += 1
		else:
			join.settle_pad("local", "x", price, false)
			refused_legit += 1
	row("V2_c", "C1", true, refused_legit > 0, "start %d, price %d: %d buys until the joiner's own book ran out, host refused %d first" % [start, price, buys, refused_legit])
	join.spend("local", "strike", price)   # a joiner-local spend the host never sees (strike) makes the host the more generous side
	var h2: bool = (not RQ.counts("net")) or host.points("net:2") >= 0
	row("V2_c", "C2", true, not h2, "joiner-local strike spend: host seat %d >= joiner %d" % [host.points("net:2"), join.points("local")])
	row("V2_c", "C3", true, not ((not RQ.counts("net")) or host.points("net:7") >= price), "rejoin = new peer id 7: fresh seat %d" % host.points("net:7"))
	row("V2_c", "C4", true, host.points("local") != start or not RQ.counts("player"), "the host's own seat is a separate book (still %d) and still counted (counts(player)=%s)" % [host.points("local"), str(RQ.counts("player"))])
	var h3: bool = (not RQ.counts("net")) or host.points("net:2") >= price * 100
	row("V2_c", "Cx", false, not h3, "attack: forged REQBUY for %d with seat at %d" % [price * 100, host.points("net:2")])


# ---------------- V2_d parkside: the real why() ----------------
func pk(id: String, legit: bool, aid: String, note: String, game = null, seat_it := false, pad := false) -> void:
	var P = load("res://fps/v70/parkside/parkside.gd")
	var k = load("res://tests/v70parkside/fakecraft.gd").new()
	k.actor_id = aid
	if pad:
		k.set_meta("req_v58", {"item": aid})
	if seat_it and game != null:
		game.possession.seat = k
		game.possession.mode = "DROPSHIP"
	var why: String = P.why(game, k)
	k.free()
	row("V2_d", id, legit, why != "", note)


func v2d() -> void:
	pk("D1", true, "phantom", "empty Amalgam Cicada (survival pool) on the pad")
	pk("D2", true, "banshee", "empty Banshee/Moth (Amalgam id)")
	pk("D3", true, "gigas", "empty gigas (aircraft_fx faction amalgam)")
	pk("D4", true, "seraph", "Seraph, no crew script")
	pk("D5", true, "longsword", "UNSC Longsword the HOST flies (possession DROPSHIP): left to AirDmg's team rule", FakeGame.new(), true)
	pk("Dx", false, "pelican", "attack: parked UNSC Pelican, nobody aboard", null, false, true)


# ---------------- V2_e chatrole: the real refuse() ----------------
func v2e() -> void:
	var C = load("res://fps/v70/chatrole/chatrole.gd")
	row("V2_e", "E1", true, C.refuse("join", 1), "joiner gets the host's relayed line (from 1)")
	row("V2_e", "E2", true, C.refuse("join", 1), "joiner gets its own line echoed back with the stamp (session.gd:565, from 1)")
	row("V2_e", "E3", true, C.refuse("join", 1), "rejoined joiner (start_join sets role join before connect) gets the history replay (session.gd:497)")
	row("V2_e", "Ex", false, C.refuse("host", 2), "attack: joiner 2 sends T_CHAT named Host to the host")


# ---------------- M2 salvoclaim: the real per_craft()/per_joiner() in a mirror of survnet _airhit_rate_why/_rate (1 s sliding window) ----------------
var _sq := {}


func _rate(key: String, per_s: float, now: int) -> bool:
	var q: Array = _sq.get(key, [])
	while not q.is_empty() and now - int(q[0]) > 1000:
		q.pop_front()
	if float(q.size()) >= per_s:
		return false
	q.append(now)
	_sq[key] = q
	return true


func _why(cls: String, i: int, now: int) -> String:
	var SC = load("res://fps/v70/salvoclaim/salvoclaim.gd")
	if cls == "heavy" and SC.on():   # E2 on (crv17c_e2_airhit, default ON in the stack)
		if not _rate("h@%d" % i, SC.per_craft(), now):
			return "too many heavy claims on one craft"
		if not _rate("h_all", SC.per_joiner(), now):
			return "too many heavy claims"
		return ""
	if not _rate("airhit", 30.0, now):
		return "too many claims"
	if cls in ["heavy", "blast", "missile"] and not _rate("airhit_" + cls, 8.0, now):
		return "too many heavy claims"
	return ""


func salvo_run(crafts: int, jitter_ms: int, spike_from: float, spike_s: float, flood_hz := 0.0) -> int:
	_sq = {}
	var arr: Array = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	if flood_hz > 0.0:
		for k in int(flood_hz * 5.0):
			arr.append([int(1000.0 * k / flood_hz), 0])
	else:
		var t := 0.0
		while t < 12.0:
			for tube in 12:   # salvo_12: 12 tubes 0.11 s apart, then reload_wait_s 1.6
				var send := t + 0.11 * tube
				var a := send + 0.03 + float(rng.randi_range(0, jitter_ms)) / 1000.0
				if spike_s > 0.0 and send >= spike_from and send < spike_from + spike_s:
					a = spike_from + spike_s + 0.03
				for c in crafts:
					arr.append([int(a * 1000.0), c])
			t += 0.11 * 11 + 1.6
	arr.sort_custom(func(x, y): return int(x[0]) < int(y[0]))
	var refused := 0
	for e in arr:
		if _why("heavy", int(e[1]), int(e[0])) != "":
			refused += 1
	return refused


func m2() -> void:
	row("M2", "S1", true, salvo_run(1, 0, 0, 0) > 0, "salvo_12 on one craft, 12 s of fire")
	row("M2", "S2", true, salvo_run(3, 0, 0, 0) > 0, "each rocket's burst catches 3 craft")
	row("M2", "S3", true, salvo_run(1, 150, 0, 0) > 0, "0-150 ms arrival jitter")
	row("M2", "S4", true, salvo_run(1, 0, 3.0, 1.0) > 0, "1.0 s lag spike mid-salvo (claims bunch)")
	var n5 := salvo_run(1, 0, 0.2, 3.6)
	row("M2", "S5", true, n5 > 0, "3.6 s freeze spanning the end of one salvo and the start of the next: %d refused" % n5)
	var nx := salvo_run(1, 0, 0, 0, 40.0)
	row("M2", "Sx", false, nx > 0, "attack: 40 heavy claims/s on one craft for 5 s: %d of 200 refused" % nx)


# ---------------- M4 respawnhold: the real skip_reconcile() ----------------
func m4() -> void:
	var RS = load("res://fps/v70/respawnsync/respawnsync.gd")
	var spawn := Vector3(0, 0, 0)
	var death := Vector3(230, 0, 0)
	var now := Time.get_ticks_msec()
	var w := RefCounted.new()
	# H1: host answer from before the respawn arrives 200 ms later (still at the death spot): held
	w.set_meta("respawnsync_spawn", spawn)
	w.set_meta("respawnsync_confirm_ms", now + 2800)
	var held1: bool = RS.skip_reconcile(w, death)
	row("M4", "H1", true, not held1, "old host answer (death spot) inside confirm_s: reconcile held (no snap back)")
	var rel: bool = RS.skip_reconcile(w, spawn + Vector3(2, 0, 1))
	row("M4", "H2", true, rel or w.has_meta("respawnsync_spawn"), "host applied the respawn: hold released at once, normal reconcile")
	w.set_meta("respawnsync_spawn", spawn)
	w.set_meta("respawnsync_confirm_ms", now + 2000)
	var held3: bool = RS.skip_reconcile(w, spawn + Vector3(25, 0, 0))
	row("M4", "H3", true, held3, "host copy 25 m from the spawn (inside accept_m 30): taken as confirmed, not held")
	w.set_meta("respawnsync_spawn", spawn)
	w.set_meta("respawnsync_confirm_ms", now - 1)
	var held4: bool = RS.skip_reconcile(w, death)
	row("M4", "H4", true, held4, "reliable T_RESPAWN still unanswered after confirm_s 3 s (big spike): hold ends, joiner corrected to the death spot until the host catches up")


# ---------------- K6 savefallback: the real SaveFile in a scratch folder ----------------
func k6() -> void:
	var SaveData = load("res://sim/save/loader.gd")
	var SaveFile = load("res://sim/save/save_file.gd")
	var FB = load("res://fps/v70/savefallback/savefallback.gd")
	SaveData.dir_override = "user://cc1_k6"
	var d := ProjectSettings.globalize_path("user://cc1_k6")
	DirAccess.make_dir_recursive_absolute(d)
	for f in DirAccess.get_files_at(d):
		DirAccess.remove_absolute(d.path_join(f))
	row("K6", "K1", true, FB.path() != "", "first run, no save at all: no fallback (LOAD says no save yet, as X16)")
	SaveFile.write_bytes("first".to_utf8_buffer())
	SaveFile.write_bytes("second".to_utf8_buffer())
	row("K6", "K2", true, FB.path() != "", "save.json present (good save): fallback stays out, X16 path unchanged")
	SaveFile._roll("")   # the K6 drill: the writer dies between the roll and the rename
	var tf := FileAccess.open(SaveFile.save_path() + ".tmp", FileAccess.WRITE)
	tf.store_buffer("third".to_utf8_buffer())
	tf.close()
	var p: String = FB.path()
	var txt := FileAccess.get_file_as_string(p) if p != "" else ""
	row("K6", "K3", true, txt != "second", "crash after the roll: LOAD offers %s = \"%s\" (newer complete save.json.tmp \"third\" ignored)" % [p.get_file(), txt])
	SaveFile.write_bytes("fourth".to_utf8_buffer())
	var live := FileAccess.get_file_as_string(SaveFile.save_path())
	var s2 := FileAccess.get_file_as_string(SaveFile.save_path(SaveFile.rolled_name(2)))
	row("K6", "K4", true, not (live == "fourth" and s2 == "second" and FB.path() == ""), "next save after the fallback: save.json \"%s\", save.2 \"%s\", fallback off again" % [live, s2])
	SaveData.dir_override = ""


# ---------------- M1 airclaim: the REAL survnet._host_airhit (E2 + M2 + M1 in force) on a stood-in vehicle table; hp the craft really lost ----------------
## Craft: Trebuchet "vulture" (airbal + SHELLAIR on, as ri_airclaim). Joiners: 11 drives a Scorpion stand-in (vehicle_v58 fields), 12 is the GUNNER of a
## host-driven Scorpion, 13 is the gunner of a rocket Warthog stand-in (hog weapon row = data/v58/reqvar.json warthog_rocket), 14 on foot,
## 15 in a troop_gunner door row. A legit row is "refused" when the craft lost less than the round's real damage (refused or clamped).
class M1VN extends RefCounted:
	var list: Array = []
	var applying := false
	var drive := {}
	var seats := {}
	var riders := {}


class M1World extends RefCounted:
	var remotes := {}


func _m1_script(src: String) -> GDScript:
	var s := GDScript.new()
	s.source_code = src
	s.reload()
	return s


func _m1_claim(n: Node, i: int, from: int, raw: float, cls: String) -> void:
	var b := StreamPeerBuffer.new()
	b.put_u16(i)
	b.put_float(raw)
	b.put_utf8_string(cls)
	b.put_utf8_string("")
	b.put_u8(0)
	b.put_float(0.0); b.put_float(0.0); b.put_float(0.0)
	b.put_utf8_string("cc1")
	b.seek(0)
	n._host_airhit(from, b)


## the hp the craft lost to these claims with airclaim as set, and (ref) the same claims with REACH_AIRCLAIM_V70=off = E2 + M2 alone (the craft's own
## class armour applies to both, so a legit row compares like with like)
var m1_ref := 0.0


func _m1_taken(n: Node, c, i: int, from: int, raws: Array, cls: String) -> float:
	var env := OS.get_environment("REACH_AIRCLAIM_V70")
	OS.set_environment("REACH_AIRCLAIM_V70", "off")
	n.shot_q = {}
	m1_ref = _m1_once(n, c, i, from, raws, cls)
	OS.set_environment("REACH_AIRCLAIM_V70", env)
	n.shot_q = {}
	return _m1_once(n, c, i, from, raws, cls)


func _m1_once(n: Node, c, i: int, from: int, raws: Array, cls: String) -> float:
	var AirDmg = load("res://fps/v66/crash/airdmg.gd")
	AirDmg.st(c).hp = 1e9
	for raw in raws:
		_m1_claim(n, i, from, float(raw), cls)
	return 1e9 - float(AirDmg.st(c).hp)


func m1() -> void:
	if OS.get_environment("REACH_AIRBAL_V68") == "":
		OS.set_environment("REACH_AIRBAL_V68", "on")
	if OS.get_environment("REACH_SHELLAIR_V70") == "":
		OS.set_environment("REACH_SHELLAIR_V70", "on")
	var VehDmg = load("res://fps/v58/vehdmg_v58.gd")
	var SA = load("res://fps/v70/shellair/shellair.gd")
	var c := CharacterBody3D.new()
	c.set_script(_m1_script("extends CharacterBody3D\nvar kind := \"DROPSHIP\"\nvar actor_id := \"vulture\"\n"))
	var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(12, 5, 18); cs.shape = bx; c.add_child(cs)
	root.add_child(c); c.global_position = Vector3(0, 30, 0)
	var tank_src := "extends Node3D\nvar actor_id := \"scorpion\"\nvar rounds_cfg := {\"speed\": 100.0}\nvar guns := {\"rate\": 0.4}\nfunc _tid():\n\treturn actor_id\n"
	var t1 := Node3D.new(); t1.set_script(_m1_script(tank_src)); root.add_child(t1); t1.global_position = Vector3(30, 0, 0)
	var t2 := Node3D.new(); t2.set_script(_m1_script(tank_src)); root.add_child(t2); t2.global_position = Vector3(40, 0, 0)
	var hog := Node.new(); hog.set_script(_m1_script("extends Node\nvar weapon := {\"kind\": \"rocket\", \"rate\": 1.4, \"damage\": 120.0, \"radius\": 5.0}\n"))
	var rover := Node3D.new(); rover.set_script(_m1_script("extends Node3D\nvar actor_id := \"warthog_rocket\"\nvar hog\n")); root.add_child(rover); rover.add_child(hog)
	rover.set("hog", hog); rover.global_position = Vector3(50, 0, 0)
	var vn := M1VN.new()
	vn.list = [c, t1, t2, rover]
	vn.drive = {1: {"peer": 11}}
	vn.seats = {1: {"peer": 11, "role": "driver"}, 2: {"peer": 12, "role": "gunner"}, 3: {"peer": 13, "role": "gunner"}}
	vn.riders = {"1|15": {"i": 1, "peer": 15, "role": "troop_gunner_l"}}
	var w := M1World.new()
	for pid in [11, 12, 13, 14, 15]:
		var body := Node3D.new(); root.add_child(body); body.global_position = Vector3(30, 0, 0)
		w.remotes[pid] = {"body": body, "net_id": pid}
	var n := Node.new()
	n.set_script(_m1_script("extends \"res://fps/v68/survnet/survnet.gd\"\nvar t_vn\nvar t_w\nfunc _vn():\n\treturn t_vn\nfunc _world():\n\treturn t_w\n"))
	n.set("t_vn", vn); n.set("t_w", w)
	var x: float = float(SA.x(c))
	var shell: float = float(VehDmg.shell_spec("scorpion").get("damage", 0.0)) * x
	var rocket: float = 120.0 * x
	var got := 0.0
	got = _m1_taken(n, c, 0, 11, [shell], "heavy")
	row("M1", "L1", true, got < m1_ref - 0.01, "joiner DRIVES a Scorpion, one shell (raw %.0f, x%.2f SHELLAIR): craft lost %.0f, E2 alone %.0f" % [shell, x, got, m1_ref])
	got = _m1_taken(n, c, 0, 12, [shell], "heavy")
	row("M1", "L2", true, got < m1_ref - 0.01, "joiner is the GUNNER of a host-driven Scorpion, one shell: craft lost %.0f, E2 alone %.0f" % [got, m1_ref])
	got = _m1_taken(n, c, 0, 13, [rocket, rocket], "heavy")
	row("M1", "L3", true, got < m1_ref - 0.01, "joiner guns a rocket Warthog, 2 rockets (raw %.0f each) in one second (pod 1.4/s): craft lost %.0f, E2 alone %.0f" % [rocket, got, m1_ref])
	got = _m1_taken(n, c, 0, 11, [shell, shell, shell], "heavy")
	row("M1", "L4", true, got < m1_ref - 0.01, "Scorpion, 3 shells (7.5 s of fire) bunched by a 7 s freeze, arrive at once: craft lost %.0f, E2 alone %.0f" % [got, m1_ref])
	got = _m1_taken(n, c, 0, 14, [12.0, 12.0, 12.0], "small")
	row("M1", "L5", true, got < m1_ref - 0.01, "joiner on foot, 3 rifle rounds (small 12): craft lost %.1f, E2 alone %.1f" % [got, m1_ref])
	# shell in flight when the joiner gets out: the release (vehnet, channel 0 reliable) reaches the host before the hit (survnet, channel 0 reliable)
	var keep_d: Dictionary = vn.drive.duplicate(); var keep_s: Dictionary = vn.seats.duplicate()
	var AC = load("res://fps/v70/airclaim/airclaim.gd")
	if AC.has_method("note_leave"):   # the CC1/M1 fix's one line in vehnet._release, run exactly as there (before the rows go)
		AC.note_leave(vn, int(vn.seats[1].peer), 1, String(vn.seats[1].get("role", "driver")))
	vn.drive.erase(1); vn.seats.erase(1)
	got = _m1_taken(n, c, 0, 11, [shell], "heavy")
	row("M1", "L6", true, got < m1_ref - 0.01, "Scorpion driver fires, then gets out before the shell lands (the seat release reaches the host first): craft lost %.0f, E2 alone %.0f" % [got, m1_ref])
	vn.drive = keep_d; vn.seats = keep_s
	# Gauss Warthog (data/v58/reqvar.json warthog_gauss: kind gauss, vehicle_raw 90, no damage): its round on a craft is player_round "small" 90
	var ghog := Node.new(); ghog.set_script(_m1_script("extends Node\nvar weapon := {\"kind\": \"gauss\", \"rate\": 1.1, \"vehicle_raw\": 90.0}\n"))
	var grover := Node3D.new(); grover.set_script(_m1_script("extends Node3D\nvar actor_id := \"warthog_gauss\"\nvar hog\n")); root.add_child(grover); grover.add_child(ghog)
	grover.set("hog", ghog); grover.global_position = Vector3(60, 0, 0)
	vn.list.append(grover)
	vn.seats[4] = {"peer": 16, "role": "gunner"}
	var b16 := Node3D.new(); root.add_child(b16); b16.global_position = Vector3(30, 0, 0)
	w.remotes[16] = {"body": b16, "net_id": 16}
	got = _m1_taken(n, c, 0, 16, [90.0], "small")
	row("M1", "L7", true, got < m1_ref - 0.01, "joiner guns a Gauss Warthog, one Gauss round on the craft (small 90): craft lost %.1f, E2 alone %.1f" % [got, m1_ref])
	got = _m1_taken(n, c, 0, 16, [120.0 * x], "heavy")
	row("M1", "A4", false, got < m1_ref - 0.01, "forged: Gauss Warthog gunner claims heavy %.0f (120 x SHELLAIR): craft lost %.0f (E2 alone %.0f)" % [120.0 * x, got, m1_ref])
	if AC.has_method("note_leave"):   # left the Scorpion long ago: the remembered seat has run out
		AC.note_leave(vn, 17, 1, "driver")
		if AC.recent.has(17):
			(AC.recent[17] as Dictionary).until_ms = 0
	var b17 := Node3D.new(); root.add_child(b17); b17.global_position = Vector3(30, 0, 0)
	w.remotes[17] = {"body": b17, "net_id": 17}
	got = _m1_taken(n, c, 0, 17, [shell], "heavy")
	row("M1", "A5", false, got < m1_ref - 0.01, "forged: on foot, left a Scorpion more than recent_seat_s ago, claims a shell: craft lost %.0f (E2 alone %.0f)" % [got, m1_ref])
	got = _m1_taken(n, c, 0, 14, [1170.0], "heavy")
	row("M1", "A1", false, got < m1_ref - 0.01, "forged: joiner on foot claims heavy 1170: craft lost %.0f (E2 alone would pay %.0f)" % [got, m1_ref])
	got = _m1_taken(n, c, 0, 15, [shell], "heavy")
	row("M1", "A2", false, got < m1_ref - 0.01, "forged: door gunner of the Scorpion claims a shell (%.0f): craft lost %.0f (E2 alone %.0f)" % [shell, got, m1_ref])
	n.shot_q = {}
	var many: Array = []
	for k in 20:
		many.append(shell)
	got = _m1_taken(n, c, 0, 11, many, "heavy")
	row("M1", "A3", false, got < m1_ref - 0.01, "forged: 20 shells at once from the Scorpion: craft lost %.0f (E2+M2 alone %.0f)" % [got, m1_ref])


func _init() -> void:
	if "m1" in OS.get_cmdline_user_args():   # CRV17C CC1/M1: only the M1 rows (a tree without the V2 switches)
		_finish.call_deferred()
		return
	v2a()
	v2b()
	v2c()
	v2d()
	v2e()
	m2()
	m4()
	k6()
	_finish.call_deferred()


func _finish() -> void:
	m1()
	print("CC1 rows %d: legit refused %d (FINDING), attack rows not refused %d (GUARD-OFF)" % [rows, legit_bad, attack_bad])
	quit(0)
