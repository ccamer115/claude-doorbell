extends SceneTree
## LABELFIX unit gauge (#118): plan() on fixed screen layouts. Prints LABELFIX-UNIT PASS/FAIL. Env LABELFIX_CONTROL=nomove = red (old offsets kept).
## Cases: A last seen ON you; B three groups last seen in one spot on you; C one just above you; D far away (must keep the old offsets exactly). Fiction: a video game.
const LF := preload("res://fps/v68/labelfix/labelfix.gd")

func _initialize():
	LF.control = OS.get_environment("LABELFIX_CONTROL")
	var font := ThemeDB.fallback_font
	var me := Vector2(800, 450)
	var cases := {"A": [me], "B": [me, me, me + Vector2(4, 2)], "C": [me + Vector2(0, -20)], "D": [me + Vector2(300, -200)], "E": [me + Vector2(0, 30), me + Vector2(-10, 14)]}
	var ok := true
	for k in cases:
		var p := LF.plan(font, me, cases[k])
		var n := LF.overlaps(LF.last)
		var line := "case %s: overlaps %d you %s ls %s" % [k, n, str(p.you), str(p.ls)]
		if n != 0:
			ok = false
		if k == "D" and (p.you != me + Vector2(0, 26) or p.ls[0] != (cases[k][0] as Vector2) + Vector2(0, 22)):
			ok = false
			line += "  (D moved: old offsets not kept)"
		print("LABELFIX-UNIT " + line)
	print("LABELFIX-UNIT %s (control %s)" % ["PASS" if ok else "FAIL", LF.control if LF.control != "" else "none"])
	quit()
