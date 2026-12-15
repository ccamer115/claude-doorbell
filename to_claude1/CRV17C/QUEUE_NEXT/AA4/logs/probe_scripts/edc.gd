extends RefCounted
static var c := {}
static var done := false
static func e(site: String) -> Dictionary:
	var f := Engine.get_physics_frames()
	if f > 600 and f <= 3000:
		c[site] = int(c.get(site, 0)) + 1
	elif f > 3000 and not done:
		done = true
		var ks := c.keys()
		ks.sort_custom(func(a, b): return c[a] > c[b])
		var tot := 0
		for k in ks: tot += int(c[k])
		print("AA4ED total_per_tick=%.1f sites=%d" % [tot / 2400.0, ks.size()])
		for i in range(min(50, ks.size())):
			print("AA4ED %.2f %s" % [c[ks[i]] / 2400.0, ks[i]])
	return {}
