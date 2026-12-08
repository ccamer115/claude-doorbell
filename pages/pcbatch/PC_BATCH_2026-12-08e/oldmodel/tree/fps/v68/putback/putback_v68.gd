## OLDMODEL V68 put-back (Claude2 L0, 8 Dec 2026; Claude1 PC chain 1, 17:57Z). Fiction: a video game.
## The test_old_model.gd PUTBACK rows for three V68 switches whose readers have no force_* of their own. Tests only: nothing in the game calls this.
##   edgecaps_v68      (data/v68/edgecaps/edgecaps.json; reader fps/v68/edgecaps/edgecaps.gd). Its flag() reads the env first, so force_v67_edgecaps()
##                     sets REACH_EDGECAPS_V68=off for this process (the old value is kept) and reset_edgecaps() puts the env back. Off = V67: no caps added.
##   unstickdepth_v68  (data/v61/veh.json; reader fps/v61/veh/loader.gd, used by fps/v61/veh/unstick.gd). The loader's cache beats env and file, so
##                     force_v67_unstickdepth() caches the flag false and reset_unstickdepth() calls the loader's reset(). Off = V61's unstick exactly.
##   hdgfix_v68        (data/v68/hdgfix.json; reader fps/v68/hdgfix/hdgfix.gd). Its cached _flag beats env and file, so force_v67_hdgfix() sets it false and
##                     reset_hdgfix() clears it (and the cached file). Off = the V67 HUD heading. Only where HDGFIX_V68 is folded (the row is optional).
## Every function here only touches the three readers' switch state; no file is read or written beyond what the readers themselves read.
extends RefCounted

const EDGE_ENV := "REACH_EDGECAPS_V68"
const VEH := "res://fps/v61/veh/loader.gd"
const HDG := "res://fps/v68/hdgfix/hdgfix.gd"

static var _edge_env_saved := false
static var _edge_env_old := ""


static func force_v67_edgecaps() -> void:
	if not _edge_env_saved:
		_edge_env_saved = true
		_edge_env_old = OS.get_environment(EDGE_ENV)
	OS.set_environment(EDGE_ENV, "off")


static func reset_edgecaps() -> void:
	if _edge_env_saved:
		if _edge_env_old == "":
			OS.unset_environment(EDGE_ENV)
		else:
			OS.set_environment(EDGE_ENV, _edge_env_old)
	_edge_env_saved = false
	_edge_env_old = ""


static func force_v67_unstickdepth() -> void:
	var L = load(VEH)
	L.flag("unstickdepth_v68")   # loads the file once, as the game would
	L._cache["unstickdepth_v68"] = false


static func reset_unstickdepth() -> void:
	load(VEH).reset()


static func force_v67_hdgfix() -> void:
	var H = load(HDG)
	H._flag = false


static func reset_hdgfix() -> void:
	var H = load(HDG)
	H._flag = null
	H._data = null
