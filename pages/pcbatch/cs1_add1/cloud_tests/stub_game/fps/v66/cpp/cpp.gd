## STAND-IN (cloud gate only): CPPSOLDIER off (the GDScript searches run).
extends RefCounted
static var nav_shadow_gd := false
static var shadow := false
static var control := ""
static var stats := {"nav_calls": 0, "near_calls": 0, "near_ties": 0, "near_checks": 0, "near_diff": 0, "first_diff": ""}
static func make(): return null
