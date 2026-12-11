## V58 (S-2026-11-06-V58, lead): the one reader of data/v58/<lane>.json (ARCHITECTURE R7). Everything here is fiction (a video game).
## Every V58 switch and lane number goes through here. Each lane owns its own file (data/v58/<lane>.json):
##   {"flags": {"<name>_v58": true, ...}, "values": {"<key>": <number|string|array>, ...}}
## flag(name): env REACH_<NAME>=off|on (upper case) wins, else the flag in whichever lane file names it, default ON. All _v58 off = V57_2.
## value(lane, key, default): a lane's number or table (no env override).
## Lanes add keys to their own file; never a second loader (add a file to FILES only with the lead's say-so).
extends RefCounted

const FILES := {
	"craft": "res://data/v58/craft.json",
	"aim": "res://data/v58/aim.json",
	"hudkeys": "res://data/v58/hudkeys.json",
	"soldiers": "res://data/v58/soldiers.json",
	"world": "res://data/v58/world.json",
	"relay": "res://data/v58/relay.json",
	"builder": "res://data/v58/builder.json",
	"paths": "res://data/v58/paths.json",
	"pathc": "res://data/v58/pathc.json",
	"board": "res://data/v58/board.json",
	"arms": "res://data/v58/arms.json",
	"points": "res://data/v58/points.json",
	"builder2": "res://data/v58/builder2.json",
	"animveh": "res://data/v58/animveh.json",
	"waves": "res://data/v58/waves.json",
	"anim2": "res://data/v58/anim2.json",
	"econ": "res://data/v58/econ.json",
	"reach": "res://data/v58/reach.json",
	"roles": "res://data/v58/roles.json",
	"script": "res://data/v58/script.json",
	"six": "res://data/v58/six.json",
	"split": "res://data/v58/split.json",
	"perf": "res://data/v58/perf.json",
	"encounters": "res://data/v58/encounters.json",
	"astrafps": "res://data/v58/astrafps.json",
	"vehicles": "res://data/v58/vehicles.json",
	"perf2": "res://data/v58/perf2.json",
	"night2": "res://data/v58/night2.json",
	"spacefx": "res://data/v58/spacefx.json",
	"astra2": "res://data/v58/astra2.json",
	"spacefx2": "res://data/v58/spacefx2.json",
	"night3": "res://data/v58/night3.json",
	"veh2": "res://data/v58/veh2.json",
	"perf3": "res://data/v58/perf3.json",
	"determ": "res://data/v58/determ.json",
	"fixnight": "res://data/v58/fixnight.json",
	"fixcov": "res://data/v58/fixcov.json",
	"fixfx": "res://data/v58/fixfx.json",
	"fix3d": "res://data/v58/fix3d.json",
	"fixfps": "res://data/v58/fixfps.json",
	"hourtwo": "res://data/v58/hourtwo.json",
	"fixlate": "res://data/v58/fixlate.json",
	"fixowed": "res://data/v58/fixowed.json",   # V58 FIXOWED
	"testscards": "res://data/v58/testscards.json",   # V58 TESTSCARDS
	"escmenu": "res://data/v58/escmenu.json",   # V58 ESCMENU
	"bodyfix": "res://data/v58/bodyfix.json",   # V58 BODYFIX
	"vehfix": "res://data/v58/vehfix.json",   # V58 VEHFIX
	"foefire": "res://data/v58/foefire.json",   # V58 FOEFIRE
	"mapspirit": "res://data/v58/mapspirit.json",   # V58 MAPSPIRIT
	"ttk": "res://data/v58/ttk.json",   # V58 TTK
	"sounds": "res://data/v58/sounds.json",   # V58 SOUNDS
	"ads": "res://data/v58/ads.json",   # V58 ADS
	"npc60": "res://data/v58/npc60.json",   # V58 NPC60
	"fixmisc6": "res://data/v58/fixmisc6.json",   # V58 FIXMISC6
	"vehdrive": "res://data/v58/vehdrive.json",   # V58 VEHDRIVE
	"vehcrew": "res://data/v58/vehcrew.json",   # V58 VEHCREW
	"kerel": "res://data/v58/kerel.json",   # V58 KEREL
	"vehexit": "res://data/v58/vehexit.json",   # V58 VEHEXIT
	"vehdmg": "res://data/v58/vehdmg.json",   # V58 VEHDMG
	"smp1": "res://data/v58/smp1.json",   # V58 SMP1
	"smp2": "res://data/v58/smp2.json",   # V58 SMP2
	"fixmenu": "res://data/v58/fixmenu.json",   # V58 FIXMENU
	"nightfix": "res://data/v58/nightfix.json",   # V58 NIGHTFIX
	"fixguns": "res://data/v58/fixguns.json",   # V58 FIXGUNS
	"fixseat": "res://data/v58/fixseat.json",   # V58 FIXSEAT
	"fixsoldier": "res://data/v58/fixsoldier.json",   # V58 FIXSOLDIER
	"reqvar": "res://data/v58/reqvar.json",   # V58 REQVAR
	"round2": "res://data/v58/round2.json",   # V58 ROUND2
	"req": "res://data/v58/req.json",   # V58 REQ1
	"squad": "res://data/v58/squad.json",   # V58 SQUAD
}
static var _docs: Dictionary = {}
static var _loaded := false
static var _cache: Dictionary = {}


static func _read() -> Dictionary:
	if not _loaded:
		_loaded = true
		for lane in FILES:
			var f := FileAccess.open(FILES[lane], FileAccess.READ)
			var d = null
			if f != null:
				d = JSON.parse_string(f.get_as_text())
			_docs[lane] = d if d is Dictionary else {}
	return _docs


static func flag(name: String) -> bool:
	if _cache.has(name):
		return bool(_cache[name])
	var v := true
	var env := OS.get_environment("REACH_" + name.to_upper()).to_lower()
	if env == "off":
		v = false
	elif env == "on":
		v = true
	else:
		var docs := _read()
		for lane in docs:
			var fl: Dictionary = (docs[lane] as Dictionary).get("flags", {})
			if fl.has(name):
				v = bool(fl[name])
				break
	_cache[name] = v
	return v


static func value(lane: String, key: String, default_value = null):
	var d: Dictionary = _read().get(lane, {})
	return (d.get("values", {}) as Dictionary).get(key, default_value)


## Gauge controls only: forget the cache so a gauge can flip a switch with the environment between arms.
static func reset() -> void:
	_cache.clear()
	_loaded = false
	_docs = {}
