		# REAR (ADD1): the grid round both rear corners
		if String(a.get("rear", "1")) == "1":
			var rs := _rear_spots(g)
			var n1: int = PT.nudges + PT.start_nudges
			var RW := await _walkin(rs)
			var rns: int = PT.nudges + PT.start_nudges - n1
			rear_sd += rns
			for l in RW.locked:
				print("ELEDGE68 REAR ground %+.2f LOCKED %s" % [g, l])
			var nk2 := []
			for k2 in PT.where:
				if String(k2).begins_with("NUDGE"):
					nk2.append("%s x%d" % [k2, PT.where[k2]])
			print("ELEDGE68 REAR ground %+.2f: %d spots round the rear corners, %d walk-ins, %d stopped at their spot, %d LOCKED (%d spots); unstick set-downs %d %s" % [
				g, rs.size(), RW.walkins, RW.stops, (RW.locked as Array).size(), RW.poses_locked, rns, ("(all set-downs so far: %s)" % str(nk2)) if rns > 0 else ""])
			rl_total += (RW.locked as Array).size()
			rr_line.append("%+.2f: %d" % [g, (RW.locked as Array).size()])
