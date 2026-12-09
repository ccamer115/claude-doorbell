# builds ADD2 shellopen.gd from ADD1's (LF copy); Claude2 9 Dec 2026
p='/home/user/w/shell/add2/src/fps/v68/shellopen/shellopen.gd'; s=open(p).read()
old_hdr='## cut) or noplate (no "add" shapes).\n'
assert s.count(old_hdr)==1
new_hdr=old_hdr+"""## ADD2 (Claude1 04:12Z + 05:04Z 9 Dec: pod trim permanent in both ramp states; trim the remaining open air: pods, strip, gear well, part 8 under the
## shut ramp, part 7 under the hinge and the cockpit stair; a red per region). The data file's "always" list cuts parts 22/23 in BOTH ramp states (the
## pods' convex pieces now follow the drawn pod, strip and gear well); "replace_up" gives parts 7/8 cut to the shut ramp's top face, ON while the ramp
## is up (part 4 still shuts the opening); part 7's ramp-down set has its stair and hinge pieces split to the drawn faces. So the state is built when
## the craft is set up (ensure(), a second hook line in aboard.gd setup()), not at the first ramp change: the always pieces and the ramp-up set are on
## from the start. Lab reds only (REACH_SHELLOPEN_CONTROL, the data file's "lab" list): nopods, add1pods (ADD1's pod pieces, ramp down only), noup
## (parts 7/8 whole with the ramp up), oldstair / oldhinge (ADD1's single stair / hinge piece).
"""
s=s.replace(old_hdr,new_hdr)
o='static var stats := {"built": 0, "pieces": 0, "added": 0, "opened": 0, "shut": 0, "refused": ""}'; assert o in s
s=s.replace(o,'static var stats := {"built": 0, "pieces": 0, "added": 0, "always": 0, "up": 0, "opened": 0, "shut": 0, "refused": ""}')
old_ramp="## aboard.gd: the ramp starts down"; assert old_ramp in s
s=s.replace(old_ramp,"""## ADD2: aboard.gd setup() (second hook line): builds the state when the craft is set up, so the always pieces (the side pods) and the ramp-up set are
## on from the start. Nothing with the switch off or for another craft.
static func ensure(craft) -> void:
	if craft != null and on():
		state(craft)


"""+old_ramp,1)
a=s.index("static func _apply(st: Dictionary, open: bool) -> void:"); b=s.index("static func _shells(craft)")
s=s[:a]+"""static func _apply(st: Dictionary, open: bool) -> void:
	if bool(st.open) == open:
		return
	_flags(st, open)
	stats[("opened" if open else "shut")] = int(stats[("opened" if open else "shut")]) + 1


## every shape's flag from scratch (ADD2): a part listed for the ramp-down set is off while open, one listed for the ramp-up set is off while shut, an
## "always" part is off; the ramp-down pieces are on while open, the ramp-up pieces while shut, the always pieces always.
static func _flags(st: Dictionary, open: bool) -> void:
	st.open = open
	for c in st.orig + st.orig_up + st.orig_always:
		if is_instance_valid(c):
			(c as CollisionShape3D).set_deferred("disabled", (c in st.orig_always) or (open and c in st.orig) or (not open and c in st.orig_up))
	for c in st.pieces:
		if is_instance_valid(c):
			(c as CollisionShape3D).set_deferred("disabled", not open)
	for c in st.up:
		if is_instance_valid(c):
			(c as CollisionShape3D).set_deferred("disabled", open)
	for c in st.always:
		if is_instance_valid(c):
			(c as CollisionShape3D).set_deferred("disabled", false)


"""+s[b:]
a=s.index("static func _build(craft):")
s=s[:a]+open('/home/user/w/shell/add2/tools/build_part.gd.txt').read()
open(p,'w').write(s)
print('ok')
