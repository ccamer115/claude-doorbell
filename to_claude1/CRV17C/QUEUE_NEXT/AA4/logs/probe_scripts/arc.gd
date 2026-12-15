extends RefCounted
static var c := {}
static var done := false
static func a(site: String, v: Array) -> Array:
	var f := Engine.get_physics_frames()
	if f > 600 and f <= 3000:
		c[site] = int(c.get(site, 0)) + 1
	elif f > 3000 and not done:
		done = true
		var ks := c.keys()
		ks.sort_custom(func(x, y): return c[x] > c[y])
		var tot := 0
		for k in ks: tot += int(c[k])
		print("AA4AR total_per_tick=%.1f sites=%d" % [tot / 2400.0, ks.size()])
		for i in range(min(40, ks.size())):
			print("AA4AR %.2f %s" % [c[ks[i]] / 2400.0, ks[i]])
	return v
