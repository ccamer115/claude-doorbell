## T4 scratch counter (instrumented copies only). Fiction: a video game.
class_name CallCountT4
extends RefCounted
static var c := {}
static var on := false
static func _h(k: String) -> void:
	if on:
		c[k] = int(c.get(k, 0)) + 1
static func env(k: String, n: String) -> String:
	_h(k + ":env")
	return OS.get_environment(n)
static func fopen(k: String, p: String, m: FileAccess.ModeFlags) -> FileAccess:
	_h(k + ":fopen")
	return FileAccess.open(p, m)
static func fstr(k: String, p: String) -> String:
	_h(k + ":fstr")
	return FileAccess.get_file_as_string(p)
static func jparse(k: String, s: String) -> Variant:
	_h(k + ":json")
	return JSON.parse_string(s)
static func ld(k: String, p: String, t: String = "", m: ResourceLoader.CacheMode = ResourceLoader.CACHE_MODE_REUSE) -> Resource:
	_h(k + ":load")
	return load(p) if t == "" and m == ResourceLoader.CACHE_MODE_REUSE else ResourceLoader.load(p, t, m)
