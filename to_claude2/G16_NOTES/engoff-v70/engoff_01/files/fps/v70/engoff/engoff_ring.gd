## V70 ENGOFF (engoff_v70): the ring that fills while Ctrl is held on the ground to shut the engines off, and the ENGINES OFF note after.
## Drawn like the hold-E exit ring (fps/v66/bfflight/exit_ring.gd): grey track, amber fill from the top, key label in the middle. One CanvasLayer.
## Everything here is fiction (a video game).
extends Control

const EO := "res://fps/v70/engoff/engoff.gd"

var p := -1.0
var note := ""


static func make(c) -> Node:
	if c == null or not (c is Node) or not (c as Node).is_inside_tree():
		return null
	var layer := CanvasLayer.new()
	layer.name = "EngOffRing_v70"
	layer.layer = 60
	var r = load("res://fps/v70/engoff/engoff_ring.gd").new()
	r.name = "Ring"
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(r)
	(c as Node).get_tree().root.add_child.call_deferred(layer)
	return r


func set_state(v: float, n := "") -> void:
	if v == p and n == note:
		return
	p = v
	note = n
	visible = p >= 0.0 or note != ""
	queue_redraw()


func _draw() -> void:
	if p < 0.0 and note == "":
		return
	var E = load(EO)
	var vs := get_viewport_rect().size
	var a: Array = E.value("ring_anchor", [0.5, 0.70])
	var c := Vector2(vs.x * float(a[0]), vs.y * float(a[1]))
	var font := get_theme_default_font()
	var amber := Color(1.0, 0.78, 0.25, 0.95)
	if p >= 0.0:
		var r := float(E.value("ring_radius_px", 22.0))
		var w := float(E.value("ring_width_px", 4.0))
		draw_arc(c, r, 0.0, TAU, 48, Color(1, 1, 1, 0.25), w, true)
		if p > 0.0:
			draw_arc(c, r, -PI / 2.0, -PI / 2.0 + TAU * p, maxi(4, int(48 * p)), amber, w, true)
		var k := String(E.value("key_label", "CTRL"))
		var kw := font.get_string_size(k, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
		draw_string(font, c + Vector2(-kw * 0.5, 5), k, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, amber)
		if note != "":
			draw_string(font, c + Vector2(r + 10.0, 6), note, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(1, 1, 1, 0.85))
	elif note != "":
		var tw := font.get_string_size(note, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
		draw_string(font, c + Vector2(-tw * 0.5, 6), note, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, amber)
