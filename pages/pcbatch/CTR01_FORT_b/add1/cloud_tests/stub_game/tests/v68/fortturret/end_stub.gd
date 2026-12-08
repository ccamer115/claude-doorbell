## V68 FORTTURRET stand-in of fps/v67/survival/survend.gd's end-screen lines; the marked lines are byte for byte the patched file's (FT-HOOKS checks).
extends RefCounted

func lines(surv) -> PackedStringArray:
	var bg = surv.get_node_or_null("SurvBaseGuns")
	var gun_kills := int(bg.stats.kills) if bg != null else 0
	gun_kills += load("res://fps/v68/fortturret/fortturret.gd").end_kills(surv)   # V68 FORTTURRET: the fortress turrets' kills are base-gun kills (0 off)
	var killed := 3
	var out := PackedStringArray()
	out.append("Amalgam killed  %d  (base guns %d, on foot and squad %d)" % [killed, mini(gun_kills, killed), maxi(0, killed - gun_kills)])
	load("res://fps/v68/fortturret/fortturret.gd").end_line(surv, out)   # V68 FORTTURRET: each turret's own kills and craft (no line off)
	return out
