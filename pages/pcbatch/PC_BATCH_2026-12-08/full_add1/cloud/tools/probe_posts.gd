	# POSTS (ADD1) at ground 0
	var posts_ok := true
	var pline := []
	if String(a.get("posts", "1")) == "1":
		var PO := await _posts(0.0)
		for oi in DRAWN.size():
			var o: Array = PO[oi]
			pline.append("%s %d/%d in (touched %d)" % [DRAWN[oi][0], o[2], o[0], o[1]])
			if int(o[1]) == 0 or int(o[2]) > 0:
				posts_ok = false
			print("ELEDGE68 POSTS %s: %d walk-ins, %d touched it (within 0.40 m), %d went into it (within 0.30 m), closest %.2f m" % [DRAWN[oi][0], o[0], o[1], o[2], o[3]])
		print("ELEDGE68 POSTS: %s -> %s" % [", ".join(PackedStringArray(pline)), "PASS" if posts_ok else "FAIL"])
	else:
		posts_ok = false
		pline.append("not run")
