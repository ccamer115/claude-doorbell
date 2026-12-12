# PATCH_CAPSULES_WIRE.md — Step 6a: Wire `ReachCapsules` in Place of `LAYER_HIT` Physics Bodies

**Target build:** Live V69 (`Experiments\x_v69fold3\source\`) + C++ native source (`DLL_2026-12-10\native_src\`)  
**Status:** PROPOSAL ONLY (no live project source files modified; Claude 1 & Claude 2 apply, compile GDExtension, and verify against Step 0.4 golden files)  
**Feeds:** Weekend Rebuild Plan **Step 6a — Body Split (`S2` Soldier Drawing and Hits)**

---

## 0. Plain-English Summary (For Costa)

### Why this matters
Today, every single soldier on the battlefield (~198 soldiers) spawns **8 to 10 separate moving 3D physics bodies** (`AnimatableBody3D` + `BoxShape3D` + `CollisionShape3D` on physics layer `32`, `LAYER_HIT`) — one for the head, chest, upper arms, forearms, thighs, and shins — plus an **11-node hidden mirror skeleton** (`HitRigV63`) that re-poses all those physics bodies on the CPU every physics tick. At 198 soldiers, that adds **~1,600–1,980 moving physics bodies** inside Godot's 3D physics broadphase and **~5,700 extra scene-tree nodes** before a single bullet is even fired.

Claude 2 already wrote and compiled a fast C++ capsule hit-tester (`ReachCapsules` in `capsules.h` / `capsules.cpp`), which checks a bullet ray against 200 soldiers in a few microseconds using a bounding-sphere broadphase + capsule narrowphase — **but it was never wired into the game**, and wiring it straight in as-is would hit three real gameplay bugs:

1. **Seated & Prone Soldiers (3D Tilt Bug):** `capsules.cpp` currently takes only 5 numbers per soldier (`x, y, z, yaw, crouch`) and assumes every soldier stands straight up along world `+Y`. The moment a Marine sits in a banked Falcon, rides a Warthog/Ghost up a sloped dune, mans a rotating turret, or drops prone, an upright cylinder hovers in empty air above his actual body while missing his folded thighs or horizontal torso.
   - **Fix:** Upgrade `ReachCapsules` (`set_bodies_xf`) to accept each soldier's full 3D `Transform3D` (`origin` + 3×3 `Basis` + `crouch`), register **both standing and seated-folded-leg capsule layouts** automatically from each species' glTF part meshes at first spawn, tilt prone soldiers horizontal (`-90°` pitch), support multi-rider skip lists (`ray_ex` so a crewed Warthog/Falcon never shoots its own 2–5 riders), and return exact analytic outward surface normals for blood/shield/spark FX.
2. **Bullets Shooting Through Walls (World-First Clamping):** If bullets query C++ capsules without checking walls, rocks, dunes, and vehicle hulls first, a shot can register a hit on a soldier hiding behind solid cover.
   - **Fix:** Route every shooter raycast through one shared helper, `SoldierHits.shot_ray(...)`, which **casts against the physics world & vehicles FIRST** (`mask & ~32` — plus far-dune terrain heightfield fallbacks for Cobra railguns and Fortress heavy guns), **clamps the C++ capsule ray's maximum distance** to that exact world impact distance, and only returns a soldier hit if the capsule is strictly closer than the wall/hull.
3. **Zero-Breakage Hit Compatibility + Splash/Grenades:** Downstream damage, headshot multipliers, hitmarkers, blood decals, `BlastWall` line-of-sight checks, `ShellKill` tank shells, sticky grenades, and `NetV67` LAN hit claims (`T_HIT`) all expect `hit.collider` to be a `Node3D` carrying `meta("m02_soldier")`, `meta("part")`, and `meta("surface")`. And 6 explosion/pad `intersect_shape` queries also looked for layer `32`.
   - **Fix:** Give each `Soldier` a lazy, zero-physics `Node3D` `hit_proxy(part)` child (0 physics bodies, 0 RIDs, works even when `CrowdV66` unhooks `s.model`), index **both** `game.soldiers` and host `NetBoot.world.proxy_dir` (so single-player, host AI→joiner hits, and joiner→AI hit claims all work seamlessly), and route the 6 sphere/box `intersect_shape` queries through `SoldierHits.intersect_shape_with_soldiers(...)`.

### Expected Gain
- **Physics 3D body count:** Drops by **~1,600–1,980 `AnimatableBody3D` bodies** (and ~5,700 scene-tree nodes) at 198 soldiers.
- **CPU physics & `HitRigV63` tick cost:** Saves **~1.4–2.8 ms/frame** of `HitRigV63.pose()` + Godot physics broadphase maintenance while accelerating every shooter raycast (`mask & ~32` skips 1,800 moving soldier shapes in Godot's BVH).
- **Built-in Step 6a verification harness:** Setting `REACH_CAPSULES_SHADOW=1` runs both the legacy `LAYER_HIT` physics bodies and `ReachCapsules` side-by-side during the 20-minute bot run and counts any disagreement (`SoldierHits.stats.shadow_diff`).

---

## 1. C++ Native Upgrade — `native/src/capsules.h` & `native/src/capsules.cpp`

Verified against `DLL_2026-12-10\native_src\capsules.h` (`lines 1-39`) and `capsules.cpp` (`lines 1-174`).

### Why the C++ upgrade is required
1. **Full 3D `Transform3D` (`set_bodies_xf`, 13 floats/body):** Transforms both the broadphase sphere center `O + B.y * (cy * drop)` and narrowphase capsule endpoints `O + B.x * ax + B.y * (ay * drop) + B.z * az` for seated vehicle crews on slopes/banks, rotating turret gunners, and prone soldiers. Preserves 100% backward compatibility with existing 5-float `set_bodies(xyz_yaw_crouch, kinds)`.
2. **Exact Analytic Ray-vs-Capsule Intersection + Surface Normal:** Replaces `capsules.cpp:109-113`'s `s - sqrt(r^2 - d2)` sphere approximation (which underestimates entry distance by `1 / sin(theta)` on steep oblique shots along a torso/limb) with exact analytic ray-cylinder + hemispherical endcap intersection, returning `[body_idx, part_code, t_dist, nx, ny, nz]`.
3. **Multi-Body Skip List (`ray_ex`):** Accepts `PackedInt32Array skip_bodies` so multi-seat vehicles (`crew_v58.gd`, `tankgunner.gd`, `hog_v58.gd`, `vehicle_v58.gd`) skip all 2–6 aboard crewmen in one C++ call.

### 1.1 Full Replacement for `native/src/capsules.h` (`lines 1-39`)

```cpp
// CAPSULES (Step 6a upgrade: full 3D basis for seated/prone soldiers, exact analytic capsule entry + normal, multi-skip ray_ex).
// Fiction: a video game; "hits" are hit points in a simulation.
#pragma once
#include <godot_cpp/classes/ref_counted.hpp>
#include <godot_cpp/variant/packed_float32_array.hpp>
#include <godot_cpp/variant/packed_int32_array.hpp>
#include <godot_cpp/variant/vector3.hpp>
#include <vector>

namespace godot {

class ReachCapsules : public RefCounted {
	GDCLASS(ReachCapsules, RefCounted)

	struct Cap { float ax, ay, az, bx, by, bz, r; int part; };
	struct Kind { std::vector<Cap> caps; float cy = 0.9f, rad = 1.25f; };
	std::vector<Kind> kinds_;
	// 13 floats per body:
	//   [0..2]  origin (ox, oy, oz)
	//   [3..5]  basis.x column (bxx, bxy, bxz)
	//   [6..8]  basis.y column (byx, byy, byz)
	//   [9..11] basis.z column (bzx, bzy, bzz)
	//   [12]    crouch (0..1)
	std::vector<float> xf13_;
	std::vector<int> bkind_;
	float crouch_drop_ = 0.36f;
	float margin_ = 0.6f;
	mutable int64_t broad_tests_ = 0, narrow_tests_ = 0;

	struct RayHit {
		int body = -1;
		int part = -1;
		float t = 1e30f;
		float nx = 0.0f, ny = 1.0f, nz = 0.0f;
	};
	RayHit _trace(const Vector3 &origin, const Vector3 &dir_in, double max_len, int64_t skip_one, const int32_t *skip_ptr, size_t skip_n) const;

protected:
	static void _bind_methods();

public:
	void set_kind(int64_t kind, const PackedFloat32Array &caps);   // 8 floats per capsule: a(3) b(3) radius part
	void set_bodies(const PackedFloat32Array &xyz_yaw_crouch, const PackedInt32Array &kinds);   // legacy 5 floats/body
	void set_bodies_xf(const PackedFloat32Array &xf13, const PackedInt32Array &kinds);          // 13 floats/body (full 3D Basis)
	void set_crouch_drop(double d) { crouch_drop_ = (float)d; }
	void set_margin(double m) { margin_ = (float)m; }
	PackedInt32Array sphere_candidates(const Vector3 &center, double radius) const;
	PackedFloat32Array ray(const Vector3 &origin, const Vector3 &dir, double max_len, int64_t skip) const;   // [body, part, t] or [-1]
	PackedFloat32Array ray_ex(const Vector3 &origin, const Vector3 &dir, double max_len, const PackedInt32Array &skip_bodies) const;   // [body, part, t, nx, ny, nz] or [-1]
	PackedInt32Array counts() const;
	PackedInt32Array ray_candidates(const Vector3 &origin, const Vector3 &dir, double max_len, int64_t skip) const;
};

}
```

### 1.2 Full Replacement for `native/src/capsules.cpp` (`lines 1-174`)

```cpp
// CAPSULES (Step 6a upgrade: full 3D basis for seated/prone soldiers, exact analytic capsule entry + normal, multi-skip ray_ex).
// Fiction: a video game; "hits" are hit points in a simulation.
#include "capsules.h"
#include <godot_cpp/core/class_db.hpp>
#include <cmath>
#include <algorithm>
using namespace godot;

void ReachCapsules::_bind_methods() {
	ClassDB::bind_method(D_METHOD("set_kind", "kind", "caps"), &ReachCapsules::set_kind);
	ClassDB::bind_method(D_METHOD("set_bodies", "xyz_yaw_crouch", "kinds"), &ReachCapsules::set_bodies);
	ClassDB::bind_method(D_METHOD("set_bodies_xf", "xf13", "kinds"), &ReachCapsules::set_bodies_xf);
	ClassDB::bind_method(D_METHOD("set_crouch_drop", "d"), &ReachCapsules::set_crouch_drop);
	ClassDB::bind_method(D_METHOD("ray", "origin", "dir", "max_len", "skip"), &ReachCapsules::ray);
	ClassDB::bind_method(D_METHOD("ray_ex", "origin", "dir", "max_len", "skip_bodies"), &ReachCapsules::ray_ex);
	ClassDB::bind_method(D_METHOD("counts"), &ReachCapsules::counts);
	ClassDB::bind_method(D_METHOD("ray_candidates", "origin", "dir", "max_len", "skip"), &ReachCapsules::ray_candidates);
	ClassDB::bind_method(D_METHOD("set_margin", "m"), &ReachCapsules::set_margin);
	ClassDB::bind_method(D_METHOD("sphere_candidates", "center", "radius"), &ReachCapsules::sphere_candidates);
}

void ReachCapsules::set_kind(int64_t kind, const PackedFloat32Array &c) {
	if (kind < 0 || kind > 4096) return;
	if ((int64_t)kinds_.size() <= kind) kinds_.resize((size_t)kind + 1);
	Kind &k = kinds_[(size_t)kind];
	k.caps.clear();
	const float *p = c.ptr();
	float ylo = 1e9f, yhi = -1e9f;
	for (int64_t i = 0; i + 7 < c.size(); i += 8) {
		Cap q{p[i], p[i + 1], p[i + 2], p[i + 3], p[i + 4], p[i + 5], std::max(0.005f, p[i + 6]), (int)p[i + 7]};
		k.caps.push_back(q);
		ylo = std::min({ylo, q.ay - q.r, q.by - q.r});
		yhi = std::max({yhi, q.ay + q.r, q.by + q.r});
	}
	if (k.caps.empty()) return;
	k.cy = 0.5f * (ylo + yhi);
	float rad = 0.0f;
	const float min_drop = std::max(0.25f, 1.0f - crouch_drop_);
	for (const Cap &q : k.caps) {
		for (float dr : {1.0f, min_drop}) {
			const float cy_d = k.cy * dr;
			const float da = std::sqrt(q.ax * q.ax + (q.ay * dr - cy_d) * (q.ay * dr - cy_d) + q.az * q.az) + q.r;
			const float db = std::sqrt(q.bx * q.bx + (q.by * dr - cy_d) * (q.by * dr - cy_d) + q.bz * q.bz) + q.r;
			rad = std::max({rad, da, db});
		}
	}
	k.rad = rad;
}

void ReachCapsules::set_bodies(const PackedFloat32Array &b, const PackedInt32Array &kinds) {
	const size_t nb = std::min((size_t)kinds.size(), (size_t)b.size() / 5);
	xf13_.resize(nb * 13);
	const float *src = b.ptr();
	for (size_t i = 0; i < nb; i++) {
		const float *s = &src[i * 5];
		float *dst = &xf13_[i * 13];
		const float c = std::cos(s[3]), sn = std::sin(s[3]);
		// Godot Basis(Vector3.UP, yaw): col_x = (c, 0, -sn), col_y = (0, 1, 0), col_z = (sn, 0, c)
		dst[0] = s[0]; dst[1] = s[1]; dst[2] = s[2];
		dst[3] = c;    dst[4] = 0.0f; dst[5] = -sn;
		dst[6] = 0.0f; dst[7] = 1.0f; dst[8] = 0.0f;
		dst[9] = sn;   dst[10] = 0.0f; dst[11] = c;
		dst[12] = s[4];
	}
	bkind_.assign(kinds.ptr(), kinds.ptr() + nb);
	broad_tests_ = 0;
	narrow_tests_ = 0;
}

void ReachCapsules::set_bodies_xf(const PackedFloat32Array &xf13, const PackedInt32Array &kinds) {
	const size_t nb = std::min((size_t)kinds.size(), (size_t)xf13.size() / 13);
	xf13_.assign(xf13.ptr(), xf13.ptr() + nb * 13);
	bkind_.assign(kinds.ptr(), kinds.ptr() + nb);
	broad_tests_ = 0;
	narrow_tests_ = 0;
}

static inline bool sphere_ray(const float o[3], const float d[3], float L, const float c[3], float r, float &t_out, float n_out[3]) {
	const float ocx = o[0] - c[0], ocy = o[1] - c[1], ocz = o[2] - c[2];
	const float b = ocx * d[0] + ocy * d[1] + ocz * d[2];
	const float cc = ocx * ocx + ocy * ocy + ocz * ocz - r * r;
	if (cc <= 0.0f) {
		t_out = 0.0f;
		const float l = std::sqrt(ocx * ocx + ocy * ocy + ocz * ocz);
		if (l > 1e-5f) { n_out[0] = ocx / l; n_out[1] = ocy / l; n_out[2] = ocz / l; }
		else { n_out[0] = -d[0]; n_out[1] = -d[1]; n_out[2] = -d[2]; }
		return true;
	}
	const float h = b * b - cc;
	if (h < 0.0f) return false;
	const float t = -b - std::sqrt(h);
	if (t < 0.0f || t > L) return false;
	t_out = t;
	const float inv_r = 1.0f / std::max(r, 1e-5f);
	n_out[0] = (ocx + d[0] * t) * inv_r;
	n_out[1] = (ocy + d[1] * t) * inv_r;
	n_out[2] = (ocz + d[2] * t) * inv_r;
	return true;
}

// Exact analytic ray P(t) = o + t*d (t in [0, L], |d| = 1) vs capsule [a, b] of radius r.
static bool ray_capsule_exact(const float o[3], const float d[3], float L, const float a[3], const float b[3], float r, float &t_out, float n_out[3]) {
	const float ba[3] = {b[0] - a[0], b[1] - a[1], b[2] - a[2]};
	const float oa[3] = {o[0] - a[0], o[1] - a[1], o[2] - a[2]};
	const float baba = ba[0] * ba[0] + ba[1] * ba[1] + ba[2] * ba[2];
	if (baba <= 1e-8f) {
		return sphere_ray(o, d, L, a, r, t_out, n_out);
	}
	// Check if ray origin starts inside the capsule
	const float u0 = std::clamp((oa[0] * ba[0] + oa[1] * ba[1] + oa[2] * ba[2]) / baba, 0.0f, 1.0f);
	const float dx0 = oa[0] - ba[0] * u0, dy0 = oa[1] - ba[1] * u0, dz0 = oa[2] - ba[2] * u0;
	const float d20 = dx0 * dx0 + dy0 * dy0 + dz0 * dz0;
	if (d20 <= r * r) {
		t_out = 0.0f;
		const float l0 = std::sqrt(d20);
		if (l0 > 1e-5f) { n_out[0] = dx0 / l0; n_out[1] = dy0 / l0; n_out[2] = dz0 / l0; }
		else { n_out[0] = -d[0]; n_out[1] = -d[1]; n_out[2] = -d[2]; }
		return true;
	}
	const float bard = ba[0] * d[0] + ba[1] * d[1] + ba[2] * d[2];
	const float baoa = ba[0] * oa[0] + ba[1] * oa[1] + ba[2] * oa[2];
	const float rdoa = d[0] * oa[0] + d[1] * oa[1] + d[2] * oa[2];
	const float oaoa = oa[0] * oa[0] + oa[1] * oa[1] + oa[2] * oa[2];

	const float aq = baba - bard * bard;
	const float bq = baba * rdoa - baoa * bard;
	const float cq = baba * oaoa - baoa * baoa - r * r * baba;
	const float h = bq * bq - aq * cq;

	if (h >= 0.0f && aq > 1e-8f) {
		const float t = (-bq - std::sqrt(h)) / aq;
		const float y = baoa + t * bard;
		if (y > 0.0f && y < baba) {
			if (t >= 0.0f && t <= L) {
				t_out = t;
				const float u = y / baba;
				const float nx = (oa[0] + d[0] * t) - ba[0] * u;
				const float ny = (oa[1] + d[1] * t) - ba[1] * u;
				const float nz = (oa[2] + d[2] * t) - ba[2] * u;
				const float inv_l = 1.0f / std::max(std::sqrt(nx * nx + ny * ny + nz * nz), 1e-5f);
				n_out[0] = nx * inv_l; n_out[1] = ny * inv_l; n_out[2] = nz * inv_l;
				return true;
			}
			return false;
		}
		// Endcap transition
		return sphere_ray(o, d, L, (y <= 0.0f) ? a : b, r, t_out, n_out);
	}
	if (aq <= 1e-8f) {
		// Ray parallel to capsule spine: test nearer endcap first, then far endcap
		float t1 = 1e30f, t2 = 1e30f, n1[3], n2[3];
		const bool h1 = sphere_ray(o, d, L, a, r, t1, n1);
		const bool h2 = sphere_ray(o, d, L, b, r, t2, n2);
		if (!h1 && !h2) return false;
		if (h1 && (!h2 || t1 <= t2)) {
			t_out = t1; n_out[0] = n1[0]; n_out[1] = n1[1]; n_out[2] = n1[2];
		} else {
			t_out = t2; n_out[0] = n2[0]; n_out[1] = n2[1]; n_out[2] = n2[2];
		}
		return true;
	}
	return false;
}

static inline bool is_skipped(size_t idx, int64_t skip_one, const int32_t *skip_ptr, size_t skip_n) {
	if ((int64_t)idx == skip_one) return true;
	for (size_t k = 0; k < skip_n; k++) {
		if ((int64_t)skip_ptr[k] == (int64_t)idx) return true;
	}
	return false;
}

ReachCapsules::RayHit ReachCapsules::_trace(const Vector3 &origin, const Vector3 &dir_in, double max_len, int64_t skip_one, const int32_t *skip_ptr, size_t skip_n) const {
	RayHit res;
	Vector3 dn = dir_in;
	const float dl = dn.length();
	if (dl < 1e-6f || max_len < 0.0) return res;
	dn /= dl;
	const float o[3] = {origin.x, origin.y, origin.z};
	const float d[3] = {dn.x, dn.y, dn.z};
	const float L = (float)max_len;
	const size_t nb = std::min(bkind_.size(), xf13_.size() / 13);

	for (size_t i = 0; i < nb; i++) {
		if (is_skipped(i, skip_one, skip_ptr, skip_n)) continue;
		const int kd = bkind_[i];
		if (kd < 0 || kd >= (int)kinds_.size() || kinds_[(size_t)kd].caps.empty()) continue;
		const Kind &k = kinds_[(size_t)kd];
		const float *bd = &xf13_[i * 13];
		const float ox = bd[0], oy = bd[1], oz = bd[2];
		const float bxx = bd[3], bxy = bd[4], bxz = bd[5];
		const float byx = bd[6], byy = bd[7], byz = bd[8];
		const float bzx = bd[9], bzy = bd[10], bzz = bd[11];
		const float drop = 1.0f - crouch_drop_ * std::clamp(bd[12], 0.0f, 1.0f);

		// Step 1: broadphase bounding sphere around O + B.y * (k.cy * drop)
		broad_tests_++;
		const float cy_d = k.cy * drop;
		const float cx = (ox + byx * cy_d) - o[0];
		const float cy = (oy + byy * cy_d) - o[1];
		const float cz = (oz + byz * cy_d) - o[2];
		const float along = std::clamp(cx * d[0] + cy * d[1] + cz * d[2], 0.0f, L);
		if (along - k.rad > res.t) continue;
		const float qx = cx - d[0] * along, qy = cy - d[1] * along, qz = cz - d[2] * along;
		if (qx * qx + qy * qy + qz * qz > k.rad * k.rad) continue;

		// Step 2: narrowphase capsules transformed by full 3D Basis + crouch along local Y
		for (const Cap &q : k.caps) {
			narrow_tests_++;
			const float ay = q.ay * drop, by = q.by * drop;
			const float a[3] = {
				ox + bxx * q.ax + byx * ay + bzx * q.az,
				oy + bxy * q.ax + byy * ay + bzy * q.az,
				oz + bxz * q.ax + byz * ay + bzz * q.az
			};
			const float b[3] = {
				ox + bxx * q.bx + byx * by + bzx * q.bz,
				oy + bxy * q.bx + byy * by + bzy * q.bz,
				oz + bxz * q.bx + byz * by + bzz * q.bz
			};
			float t_hit, n_hit[3];
			if (ray_capsule_exact(o, d, std::min(L, res.t), a, b, q.r, t_hit, n_hit)) {
				if (t_hit < res.t) {
					res.t = t_hit;
					res.body = (int)i;
					res.part = q.part;
					res.nx = n_hit[0];
					res.ny = n_hit[1];
					res.nz = n_hit[2];
				}
			}
		}
	}
	return res;
}

PackedFloat32Array ReachCapsules::ray(const Vector3 &origin, const Vector3 &dir_in, double max_len, int64_t skip) const {
	PackedFloat32Array out;
	const RayHit h = _trace(origin, dir_in, max_len, skip, nullptr, 0);
	if (h.body < 0) { out.push_back(-1.0f); return out; }
	out.push_back((float)h.body);
	out.push_back((float)h.part);
	out.push_back(h.t);
	return out;
}

PackedFloat32Array ReachCapsules::ray_ex(const Vector3 &origin, const Vector3 &dir_in, double max_len, const PackedInt32Array &skip_bodies) const {
	PackedFloat32Array out;
	const RayHit h = _trace(origin, dir_in, max_len, -1, skip_bodies.ptr(), (size_t)skip_bodies.size());
	if (h.body < 0) { out.push_back(-1.0f); return out; }
	out.push_back((float)h.body);
	out.push_back((float)h.part);
	out.push_back(h.t);
	out.push_back(h.nx);
	out.push_back(h.ny);
	out.push_back(h.nz);
	return out;
}

PackedInt32Array ReachCapsules::counts() const {
	PackedInt32Array o;
	o.push_back((int32_t)broad_tests_);
	o.push_back((int32_t)narrow_tests_);
	return o;
}

PackedInt32Array ReachCapsules::ray_candidates(const Vector3 &origin, const Vector3 &dir_in, double max_len, int64_t skip) const {
	PackedInt32Array out;
	Vector3 dn = dir_in;
	const float dl = dn.length();
	if (dl < 1e-6f) return out;
	dn /= dl;
	const float L = (float)max_len;
	std::vector<std::pair<float, int>> hits;
	const size_t nb = std::min(bkind_.size(), xf13_.size() / 13);
	for (size_t i = 0; i < nb; i++) {
		if ((int64_t)i == skip) continue;
		const int kd = bkind_[i];
		if (kd < 0 || kd >= (int)kinds_.size() || kinds_[(size_t)kd].caps.empty()) continue;
		const Kind &k = kinds_[(size_t)kd];
		const float *bd = &xf13_[i * 13];
		const float drop = 1.0f - crouch_drop_ * std::clamp(bd[12], 0.0f, 1.0f);
		const float cy_d = k.cy * drop;
		broad_tests_++;
		const float cx = (bd[0] + bd[6] * cy_d) - origin.x;
		const float cy = (bd[1] + bd[7] * cy_d) - origin.y;
		const float cz = (bd[2] + bd[8] * cy_d) - origin.z;
		const float along = std::clamp(cx * dn.x + cy * dn.y + cz * dn.z, 0.0f, L);
		const float qx = cx - dn.x * along, qy = cy - dn.y * along, qz = cz - dn.z * along;
		const float rr = k.rad + margin_;
		if (qx * qx + qy * qy + qz * qz > rr * rr) continue;
		hits.push_back({along, (int)i});
	}
	std::sort(hits.begin(), hits.end());
	for (auto &h : hits) out.push_back(h.second);
	return out;
}

PackedInt32Array ReachCapsules::sphere_candidates(const Vector3 &c, double radius) const {
	PackedInt32Array out;
	const size_t nb = std::min(bkind_.size(), xf13_.size() / 13);
	for (size_t i = 0; i < nb; i++) {
		const int kd = bkind_[i];
		if (kd < 0 || kd >= (int)kinds_.size() || kinds_[(size_t)kd].caps.empty()) continue;
		const Kind &k = kinds_[(size_t)kd];
		const float *bd = &xf13_[i * 13];
		const float drop = 1.0f - crouch_drop_ * std::clamp(bd[12], 0.0f, 1.0f);
		const float cy_d = k.cy * drop;
		const float dx = (bd[0] + bd[6] * cy_d) - c.x;
		const float dy = (bd[1] + bd[7] * cy_d) - c.y;
		const float dz = (bd[2] + bd[8] * cy_d) - c.z;
		const float rr = k.rad + margin_ + (float)radius;
		if (dx * dx + dy * dy + dz * dz <= rr * rr) out.push_back((int32_t)i);
	}
	return out;
}
```

---

## 2. Shared Hit Service — `fps/soldier_draw/soldier_hits.gd` & `fps/v66/cpp/cpp.gd`

### 2.1 Add `ReachCapsules` Factory Helper to `fps/v66/cpp/cpp.gd` (`lines 60-65`)

#### Current Code (`fps/v66/cpp/cpp.gd:57-65`)
```gdscript
	var k = ClassDB.instantiate(CLASS_NAME)
	if control == "door_shift":
		k.set_control(1)
	elif control == "near_far":
		k.set_control(2)
	elif control == "legs_off":
		k.set_control(3)
	return k
```

#### Replacement Code (`fps/v66/cpp/cpp.gd:57-76`)
```gdscript
	var k = ClassDB.instantiate(CLASS_NAME)
	if control == "door_shift":
		k.set_control(1)
	elif control == "near_far":
		k.set_control(2)
	elif control == "legs_off":
		k.set_control(3)
	return k


## Step 6a: instantiate ReachCapsules directly from the loaded GDExtension.
static func make_capsules():
	if not ClassDB.class_exists("ReachCapsules"):
		push_error("CAPSULES: ReachCapsules class missing from GDExtension (res://bin/reach_soldier.gdextension)")
		return null
	return ClassDB.instantiate("ReachCapsules")
```

### 2.2 New File — `fps/soldier_draw/soldier_hits.gd`

Create `res://fps/soldier_draw/soldier_hits.gd`.

**Key edge cases handled in `soldier_hits.gd`:**
1. **Swap-Contract Mesh Extraction (`register_soldier_kinds`):** Reads the actual glTF part AABBs (`Head`, `Torso`, `ArmL/R`, `ForearmL/R`, `LegL/R`, `ShinL/R`) in `Soldier` local rest space (independent of whether `s` is already in the scene tree and before `SkinFoldV66.attach` clears part meshes). Wide chests (`width > 1.35 * depth`) emit **two side-by-side vertical torso capsules** so shoulder width and front-to-back chest depth both match `BoxShape3D`. Also snapshots a second **`seated` capsule kind** using `SeatV58.pose_figure(..., "seated")`'s exact thigh/shin/arm rotations and restores the model's rest basis immediately.
2. **Seated, Turret-Mounted, Prone, and 30 Hz `FloorWalk` Bases (`sync_game`):**
   - **Seated (`CrewV58.riding(s)`):** Uses `s.global_transform` (full 3D vehicle pitch/roll/yaw + turret yaw for gunners) and selects `kind_seated` for seated drivers/passengers/troop-bench riders or `kind_stand` for standing Warthog turret gunners (`role == "gunner"`).
   - **Prone (`stance == 2` / `"prone"` / `s.get("prone") == true`):** Pitches the soldier's 3D basis `-90°` forward around local `+X` (`basis * Basis(Vector3.RIGHT, -PI * 0.5)`) at `0.22 m` ground clearance so head, torso, and legs lie horizontally along his facing direction.
   - **Standing/Crouching on Foot:** Uses `s.global_transform` (or `FloorWalkV66`'s 60 Hz sim-interpolated `(at, yaw)` between 30 Hz soldier steps so odd-tick shots never lag by 1 tick).
3. **Host + Joiner Multiplayer Coverage (`NetV67`):** Indexes `game.soldiers.soldiers` (AI soldiers on host; replicated proxies on joiner) **plus** `NetBoot.world.proxy_dir.soldiers` on the host (joiner target proxies `id = -2000 - nid` so AI soldiers hit human joiners without `AnimatableBody3D` boxes).
4. **World-First Cast + Clamped Capsule Ray (`shot_ray` & `clamp_with_capsules`):** Strips bit `32` (`LAYER_HIT`), casts against the physics world/vehicles/player first, optionally checks far-dune terrain heightfield fallbacks, clamps `max_len` to the world hit distance, and queries `ReachCapsules.ray_ex`.

```gdscript
## Step 6a (S2 Soldier Drawing & Hits): C++ ReachCapsules router replacing LAYER_HIT (32) AnimatableBody3D hitboxes and HitRigV63.
## Offers SoldierHits.shot_ray() (world-first raycast + distance-clamped C++ capsule check) and SoldierHits.intersect_shape_with_soldiers().
extends RefCounted

const LAYER_HIT := 32
const Cpp := preload("res://fps/v66/cpp/cpp.gd")
const CrewV58 := preload("res://fps/v58/crew_v58.gd")
const SeatV58 := preload("res://fps/v58/seat_v58.gd")
const Recovery := preload("res://fps/systems/recovery.gd")
const NetBoot := preload("res://fps/v67/net/boot.gd")

const PART_NAMES := ["head", "torso", "arm", "leg"]
const HIT_PARTS := ["Head", "Torso", "ArmL", "ArmR", "ForearmL", "ForearmR", "LegL", "LegR", "ShinL", "ShinR"]

static var shadow_mode: bool = OS.get_environment("REACH_CAPSULES_SHADOW") == "1"

static var _caps = null
static var _has_xf := false
static var _next_kind := 0
static var _kind_map: Dictionary = {}        ## "<type_id>|<glb>|<scale>" -> {"stand": int, "seated": int}
static var _bodies: Array = []               ## slot -> Soldier Node
static var _slot_of: Dictionary = {}         ## soldier instance_id -> slot int
static var _xf13 := PackedFloat32Array()
static var _bkind := PackedInt32Array()
static var _dirty := true
static var _sync_frame := -1
static var _sync_game_id := 0
static var _sync_count := -1

static var stats := {
	"syncs": 0,
	"rays": 0,
	"world_clamped": 0,
	"capsule_hits": 0,
	"sphere_queries": 0,
	"shadow_checks": 0,
	"shadow_diff": 0,
	"last_diff": ""
}


static func capsules():
	if _caps == null:
		_caps = Cpp.make_capsules()
		if _caps != null:
			_caps.set_crouch_drop(0.36)
			_caps.set_margin(0.6)
			_has_xf = _caps.has_method("set_bodies_xf") and _caps.has_method("ray_ex")
	return _caps


static func mark_dirty() -> void:
	_dirty = true


static func reset() -> void:
	_bodies.clear()
	_slot_of.clear()
	_xf13.clear()
	_bkind.clear()
	_dirty = true
	_sync_frame = -1
	_sync_count = -1


## Called once from Soldier.setup() BEFORE SkinFoldV66.attach() clears part meshes.
## Extracts standing and seated capsule layouts directly from the model's part AABBs (preserving the model-swap contract).
static func register_soldier_kinds(s: Node3D) -> Dictionary:
	var c = capsules()
	var mdl: Node3D = s.get("model")
	if c == null or mdl == null:
		return {"stand": -1, "seated": -1}
	var def: Dictionary = s.get("def") if s.get("def") is Dictionary else {}
	var key := "%s|%s|%s" % [String(s.get("type_id")), String(def.get("glb", "")), str(mdl.scale.snapped(Vector3.ONE * 0.001))]
	if _kind_map.has(key):
		var cached: Dictionary = _kind_map[key]
		s.set_meta("cap_kinds_v69", cached)
		return cached

	# Ensure model has its rest wrapper transform (PI turn, model.scale) while extracting rest AABBs
	var saved_mdl_xf: Transform3D = mdl.transform
	mdl.transform = Transform3D(Basis(Vector3.UP, PI) * Basis.from_scale(mdl.scale), Vector3.ZERO)

	var stand_arr := _extract_capsules_in_soldier_space(s, mdl)

	# Save part bases, pose seated using SeatV58's exact joint angles, extract seated capsules, then restore rest bases
	var parts: Dictionary = s.get("parts") if s.get("parts") is Dictionary else {}
	var saved_bases: Dictionary = {}
	for pn in parts.keys():
		var pn_node = parts[pn]
		if pn_node is Node3D:
			saved_bases[pn] = (pn_node as Node3D).basis
	SeatV58.pose_figure(mdl, "seated")
	var seated_arr := _extract_capsules_in_soldier_space(s, mdl)
	for pn in saved_bases.keys():
		(parts[pn] as Node3D).basis = saved_bases[pn]
	mdl.transform = saved_mdl_xf

	var k_stand := _next_kind
	_next_kind += 1
	var k_seated := _next_kind
	_next_kind += 1
	c.set_kind(k_stand, stand_arr)
	c.set_kind(k_seated, seated_arr if not seated_arr.is_empty() else stand_arr)

	var pair := {"stand": k_stand, "seated": k_seated}
	_kind_map[key] = pair
	s.set_meta("cap_kinds_v69", pair)
	mark_dirty()
	return pair


static func _extract_capsules_in_soldier_space(s: Node3D, _mdl: Node3D) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	var parts: Dictionary = s.get("parts") if s.get("parts") is Dictionary else {}
	for pn in HIT_PARTS:
		if not parts.has(pn):
			continue
		var node: Node3D = parts[pn]
		if node == null:
			continue
		var mesh := _first_mesh(node)
		if mesh == null or mesh.mesh == null:
			continue
		var box: AABB = mesh.mesh.get_aabb()
		var to_s := _xf_to_ancestor(mesh, s)
		var part_code := 0 if pn == "Head" else (1 if pn == "Torso" else (2 if (pn.begins_with("Arm") or pn.begins_with("Forearm")) else 3))
		_append_box_as_capsules(out, to_s, box, part_code, pn == "Torso")
	return out


static func _append_box_as_capsules(out: PackedFloat32Array, to_s: Transform3D, box: AABB, part_code: int, allow_slab_pair: bool) -> void:
	var center: Vector3 = to_s * box.get_center()
	var axes: Array[Vector3] = [
		to_s.basis * Vector3(box.size.x * 0.5, 0.0, 0.0),
		to_s.basis * Vector3(0.0, box.size.y * 0.5, 0.0),
		to_s.basis * Vector3(0.0, 0.0, box.size.z * 0.5)
	]
	var lens: Array[float] = [axes[0].length(), axes[1].length(), axes[2].length()]
	# Sort axis indices by descending half-extent: i0 = spine, i1 = wider transverse, i2 = narrower transverse
	var idx: Array[int] = [0, 1, 2]
	if lens[idx[1]] > lens[idx[0]]:
		var tmp := idx[0]; idx[0] = idx[1]; idx[1] = tmp
	if lens[idx[2]] > lens[idx[1]]:
		var tmp2 := idx[1]; idx[1] = idx[2]; idx[2] = tmp2
	if lens[idx[1]] > lens[idx[0]]:
		var tmp3 := idx[0]; idx[0] = idx[1]; idx[1] = tmp3

	var e_long: Vector3 = axes[idx[0]]
	var e_wide: Vector3 = axes[idx[1]]
	var e_narrow: Vector3 = axes[idx[2]]
	var l_long: float = lens[idx[0]]
	var l_wide: float = lens[idx[1]]
	var l_narrow: float = maxf(0.02, lens[idx[2]])

	if allow_slab_pair and l_wide > l_narrow * 1.35:
		# Wide chest/backpack: 2 side-by-side capsules match both width and front-to-back depth of BoxShape3D
		var r_slab: float = l_narrow * 1.05
		var off_w: Vector3 = e_wide.normalized() * maxf(0.0, l_wide - l_narrow)
		var seg_l: Vector3 = e_long.normalized() * maxf(0.0, l_long - r_slab * 0.9)
		for sgn in [-1.0, 1.0]:
			var c_sub: Vector3 = center + off_w * sgn
			var a: Vector3 = c_sub - seg_l
			var b: Vector3 = c_sub + seg_l
			out.append_array(PackedFloat32Array([a.x, a.y, a.z, b.x, b.y, b.z, r_slab, float(part_code)]))
		return

	var r: float = maxf(0.025, 0.5 * (l_wide + l_narrow) * 1.06)
	var seg_half: float = maxf(0.0, l_long - r * 0.85)
	var seg: Vector3 = (e_long.normalized() * seg_half) if l_long > 1e-5 else Vector3.ZERO
	var a0: Vector3 = center - seg
	var b0: Vector3 = center + seg
	out.append_array(PackedFloat32Array([a0.x, a0.y, a0.z, b0.x, b0.y, b0.z, r, float(part_code)]))


static func _xf_to_ancestor(node: Node3D, ancestor: Node3D) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var cur: Node = node
	while cur != null and cur != ancestor:
		if cur is Node3D:
			xf = (cur as Node3D).transform * xf
		cur = cur.get_parent()
	return xf


static func _first_mesh(node: Node) -> MeshInstance3D:
	if node is MeshInstance3D:
		return node as MeshInstance3D
	for ch in node.get_children():
		if ch is MeshInstance3D:
			return ch as MeshInstance3D
	return null


static func _collect_soldiers(game: Node) -> Array:
	var list: Array = []
	if game == null or not is_instance_valid(game):
		return list
	var dir = game.get("soldiers")
	if dir != null and is_instance_valid(dir) and dir.get("soldiers") is Array:
		list.append_array(dir.soldiers)
	# Host-side joiner target proxies (NetProxiesV67) so AI shots hit human joiners on LAN
	if NetBoot.world != null and is_instance_valid(NetBoot.world) and String(NetBoot.world.get("role")) == "host":
		var pdir = NetBoot.world.get("proxy_dir")
		if pdir != null and is_instance_valid(pdir) and pdir != dir and pdir.get("soldiers") is Array:
			list.append_array(pdir.soldiers)
	return list


static func ensure_synced(game: Node) -> void:
	if game == null or not is_instance_valid(game):
		return
	var fr := Engine.get_physics_frames()
	var gid := game.get_instance_id()
	var dir = game.get("soldiers")
	var cnt: int = (dir.soldiers as Array).size() if (dir != null and dir.get("soldiers") is Array) else 0
	if NetBoot.world != null and is_instance_valid(NetBoot.world) and NetBoot.world.get("proxy_dir") != null:
		var pd = NetBoot.world.proxy_dir
		if pd != dir and pd.get("soldiers") is Array:
			cnt += (pd.soldiers as Array).size()
	if _dirty or fr != _sync_frame or gid != _sync_game_id or cnt != _sync_count:
		sync_game(game)


## Packs every live soldier + joiner proxy into ReachCapsules (13 floats/body: origin + 3D Basis + crouch).
static func sync_game(game: Node) -> void:
	var c = capsules()
	if c == null or game == null or not is_instance_valid(game):
		return
	var all := _collect_soldiers(game)
	var n := all.size()
	_bodies.resize(n)
	_slot_of.clear()
	_xf13.resize(n * 13)
	_bkind.resize(n)

	var dir = game.get("soldiers")
	var tick_now: int = int(dir.get("tick_count")) if (dir != null and dir.get("tick_count") != null) else 0

	for i in n:
		var s = all[i]
		_bodies[i] = s
		if s == null or not is_instance_valid(s) or not (s is Node3D) or not (s as Node3D).is_inside_tree():
			_bkind[i] = -1
			continue
		if not bool(s.get("alive")) or (s as Node).process_mode == Node.PROCESS_MODE_DISABLED:
			_bkind[i] = -1
			continue

		_slot_of[s.get_instance_id()] = i
		var kinds: Dictionary = s.get_meta("cap_kinds_v69") if s.has_meta("cap_kinds_v69") else register_soldier_kinds(s)
		var xf: Transform3D = (s as Node3D).global_transform
		var basis: Basis = xf.basis.orthonormalized()
		var origin: Vector3 = xf.origin
		var crouch_val: float = clampf(float(s.get("crouch")) if s.get("crouch") != null else 0.0, 0.0, 1.0)
		var kind_id: int = int(kinds.get("stand", -1))

		if CrewV58.riding(s):
			# Seated or standing vehicle rider: full 3D vehicle/turret basis; folded legs unless standing turret gunner
			var ride: Dictionary = CrewV58.ride_of(s)
			var role := String(ride.get("role", ""))
			crouch_val = 0.0
			kind_id = int(kinds.get("stand", -1)) if role == "gunner" else int(kinds.get("seated", kinds.get("stand", -1)))
		elif _is_prone(s):
			# Prone / downed: pitch capsule rig -90 deg around soldier's local +X so head->feet lie horizontally along facing -Z
			var def: Dictionary = s.get("def") if s.get("def") is Dictionary else {}
			var hips_h: float = float(def.get("height_m", 1.8)) * 0.50
			var up_v: Vector3 = basis.y
			var fwd_v: Vector3 = -basis.z
			origin = origin + up_v * 0.22 - fwd_v * (hips_h * 0.85)
			basis = basis * Basis(Vector3.RIGHT, -PI * 0.5)
			crouch_val = 0.0
		else:
			# On-foot 30 Hz FloorWalk interpolation on odd 60 Hz director ticks (matches FloorWalkV66.place_hits)
			var fw = s.get("fw_v66")
			if fw != null and int(fw.step_tick) >= 0 and tick_now > 0:
				var div: int = int(fw.div_v66) if int(fw.div_v66) > 0 else 2
				var fr: float = clampf(float(tick_now - int(fw.step_tick)) / float(maxi(div, 1)), 0.0, 1.0)
				origin = (fw.prev_pos as Vector3).lerp(fw.cur_pos, fr)
				var y_interp := lerp_angle(float(fw.prev_yaw), float(fw.cur_yaw), fr)
				basis = Basis(Vector3.UP, y_interp)

		var base := i * 13
		_xf13[base + 0] = origin.x
		_xf13[base + 1] = origin.y
		_xf13[base + 2] = origin.z
		_xf13[base + 3] = basis.x.x
		_xf13[base + 4] = basis.x.y
		_xf13[base + 5] = basis.x.z
		_xf13[base + 6] = basis.y.x
		_xf13[base + 7] = basis.y.y
		_xf13[base + 8] = basis.y.z
		_xf13[base + 9] = basis.z.x
		_xf13[base + 10] = basis.z.y
		_xf13[base + 11] = basis.z.z
		_xf13[base + 12] = crouch_val
		_bkind[i] = kind_id

	if _has_xf:
		c.set_bodies_xf(_xf13, _bkind)
	else:
		# Fallback if running against older pre-6a DLL before recompile
		var b5 := PackedFloat32Array()
		b5.resize(n * 5)
		for i in n:
			var base := i * 13
			var b5i := i * 5
			b5[b5i + 0] = _xf13[base + 0]
			b5[b5i + 1] = _xf13[base + 1]
			b5[b5i + 2] = _xf13[base + 2]
			b5[b5i + 3] = atan2(_xf13[base + 9], _xf13[base + 11])
			b5[b5i + 4] = _xf13[base + 12]
		c.set_bodies(b5, _bkind)

	_dirty = false
	_sync_frame = Engine.get_physics_frames()
	_sync_game_id = game.get_instance_id()
	_sync_count = n
	stats.syncs = int(stats.syncs) + 1


static func _is_prone(s: Node) -> bool:
	if bool(s.get("prone")):
		return true
	var st = s.get("stance")
	if st is int and int(st) == 2:
		return true
	if st is String and String(st) == "prone":
		return true
	if s.has_method("stance_name") and String(s.stance_name()) == "prone":
		return true
	return false


## Helper returning all soldiers currently riding vehicle `v` (so a vehicle gun skips its own crew).
static func vehicle_riders(v: Node) -> Array:
	var out: Array = []
	if v == null or not is_instance_valid(v):
		return out
	var cm = v.get("crew_v58")
	if cm != null and is_instance_valid(cm) and cm.has_method("_crew_of"):
		var rec = cm._crew_of(v)
		if rec is Dictionary and (rec as Dictionary).get("seats") is Dictionary:
			for s in (rec.seats as Dictionary).values():
				if s != null and is_instance_valid(s):
					out.append(s)
	return out


## Primary shooter raycast:
## 1) Casts against world/vehicles/player FIRST with LAYER_HIT (32) stripped.
## 2) Clamps ReachCapsules ray max_len to world hit distance so walls/hulls/dunes always block shots.
## 3) Synthesizes a drop-in hit Dictionary {position, normal, collider: soldier.hit_proxy(part), shape: 0}.
static func shot_ray(
	space: PhysicsDirectSpaceState3D,
	game: Node,
	from: Vector3,
	to: Vector3,
	mask: int,
	exclude_rids: Array = [],
	skip_soldiers: Array = []
) -> Dictionary:
	if space == null:
		return {}
	if (mask & LAYER_HIT) == 0 or game == null or not is_instance_valid(game):
		return Recovery.ray(space, from, to, mask, exclude_rids)

	var world_hit: Dictionary = {}
	var world_mask: int = mask & ~LAYER_HIT
	if world_mask != 0:
		world_hit = Recovery.ray(space, from, to, world_mask, exclude_rids)

	var ans := clamp_with_capsules(game, from, to, world_hit, skip_soldiers)

	if shadow_mode:
		_check_shadow(space, from, to, mask, exclude_rids, skip_soldiers, ans)
	return ans


## Clamps a ReachCapsules query against an already-computed `world_hit` (also used after far-dune terrain heightfield fallbacks).
static func clamp_with_capsules(
	game: Node,
	from: Vector3,
	to: Vector3,
	world_hit: Dictionary,
	skip_soldiers: Array = []
) -> Dictionary:
	stats.rays = int(stats.rays) + 1
	var seg: Vector3 = to - from
	var full_len: float = seg.length()
	if full_len < 1e-5 or game == null or not is_instance_valid(game):
		return world_hit

	var max_len: float = full_len
	if not world_hit.is_empty() and world_hit.has("position"):
		max_len = minf(full_len, from.distance_to(world_hit.position))
		stats.world_clamped = int(stats.world_clamped) + 1

	ensure_synced(game)
	var c = capsules()
	if c == null:
		return world_hit

	var skips := PackedInt32Array()
	for s in skip_soldiers:
		if s != null and is_instance_valid(s):
			var sl: int = int(_slot_of.get(s.get_instance_id(), -1))
			if sl >= 0:
				skips.push_back(sl)

	var dir: Vector3 = seg / full_len
	var res: PackedFloat32Array
	if _has_xf:
		res = c.ray_ex(from, dir, max_len, skips)
	else:
		var skip_one: int = skips[0] if skips.size() > 0 else -1
		res = c.ray(from, dir, max_len, skip_one)

	if res.size() < 3 or int(res[0]) < 0:
		return world_hit

	var slot := int(res[0])
	var part_idx := clampi(int(res[1]), 0, PART_NAMES.size() - 1)
	var t_hit := float(res[2])
	if slot < 0 or slot >= _bodies.size() or t_hit > max_len:
		return world_hit

	var victim = _bodies[slot]
	if victim == null or not is_instance_valid(victim) or not bool(victim.get("alive")):
		return world_hit

	var part_name: String = PART_NAMES[part_idx]
	var proxy: Object = victim.hit_proxy(part_name) if victim.has_method("hit_proxy") else victim
	var hit_pos: Vector3 = from + dir * t_hit
	var hit_nrm: Vector3 = -dir
	if res.size() >= 6:
		var n_cand := Vector3(res[3], res[4], res[5])
		if n_cand.length_squared() > 0.25:
			hit_nrm = n_cand.normalized()

	stats.capsule_hits = int(stats.capsule_hits) + 1
	return {
		"position": hit_pos,
		"normal": hit_nrm,
		"collider": proxy,
		"rid": RID(),
		"shape": 0
	}


## Returns live soldiers whose torso/capsule volume overlaps `SphereShape3D` or `BoxShape3D` query `q`.
static func intersect_shape_with_soldiers(
	space: PhysicsDirectSpaceState3D,
	game: Node,
	q: PhysicsShapeQueryParameters3D,
	max_results: int = 64
) -> Array:
	var orig_mask := q.collision_mask
	var want_soldiers := (orig_mask & LAYER_HIT) != 0
	q.collision_mask = orig_mask & ~LAYER_HIT
	var out: Array = []
	if q.collision_mask != 0 and space != null:
		out = space.intersect_shape(q, max_results)
	q.collision_mask = orig_mask
	if not want_soldiers or game == null or not is_instance_valid(game) or q.shape == null:
		return out

	stats.sphere_queries = int(stats.sphere_queries) + 1
	ensure_synced(game)
	var c = capsules()
	if c == null:
		return out

	var center: Vector3 = q.transform.origin
	if q.shape is SphereShape3D:
		var rad: float = (q.shape as SphereShape3D).radius
		for slot in c.sphere_candidates(center, rad):
			if out.size() >= max_results:
				break
			var s = _bodies[int(slot)] if int(slot) >= 0 and int(slot) < _bodies.size() else null
			if s == null or not is_instance_valid(s) or not bool(s.get("alive")):
				continue
			var chest: Vector3 = s.chest_pos() if s.has_method("chest_pos") else ((s as Node3D).global_position + Vector3(0.0, 0.9, 0.0))
			var feet: Vector3 = (s as Node3D).global_position
			var seg_t: float = clampf((center - feet).dot(chest - feet) / maxf((chest - feet).length_squared(), 0.01), 0.0, 1.0)
			var closest: Vector3 = feet.lerp(chest, seg_t)
			if closest.distance_to(center) <= rad + 0.35:
				var proxy: Object = s.hit_proxy("torso") if s.has_method("hit_proxy") else s
				out.append({"collider": proxy, "rid": RID(), "shape": 0})
	elif q.shape is BoxShape3D:
		var half: Vector3 = (q.shape as BoxShape3D).size * 0.5
		var inv_xf: Transform3D = q.transform.affine_inverse()
		for slot in c.sphere_candidates(center, half.length()):
			if out.size() >= max_results:
				break
			var s = _bodies[int(slot)] if int(slot) >= 0 and int(slot) < _bodies.size() else null
			if s == null or not is_instance_valid(s) or not bool(s.get("alive")):
				continue
			var chest: Vector3 = s.chest_pos() if s.has_method("chest_pos") else ((s as Node3D).global_position + Vector3(0.0, 0.9, 0.0))
			var lp: Vector3 = inv_xf * chest
			if absf(lp.x) <= half.x + 0.35 and absf(lp.y) <= half.y + 0.90 and absf(lp.z) <= half.z + 0.35:
				var proxy: Object = s.hit_proxy("torso") if s.has_method("hit_proxy") else s
				out.append({"collider": proxy, "rid": RID(), "shape": 0})
	return out


static func _check_shadow(
	space: PhysicsDirectSpaceState3D,
	from: Vector3,
	to: Vector3,
	mask: int,
	exclude_rids: Array,
	skip_soldiers: Array,
	cap_ans: Dictionary
) -> void:
	var ex: Array = exclude_rids.duplicate()
	for s in skip_soldiers:
		if s != null and is_instance_valid(s) and s.get("hitboxes") is Array:
			for hb in s.hitboxes:
				if hb is CollisionObject3D:
					ex.append((hb as CollisionObject3D).get_rid())
	var phys_ans := Recovery.ray(space, from, to, mask, ex)
	var s_cap = cap_ans.collider.get_meta("m02_soldier") if (not cap_ans.is_empty() and cap_ans.collider != null and (cap_ans.collider as Object).has_meta("m02_soldier")) else null
	var s_phy = phys_ans.collider.get_meta("m02_soldier") if (not phys_ans.is_empty() and phys_ans.collider != null and (phys_ans.collider as Object).has_meta("m02_soldier")) else null
	stats.shadow_checks = int(stats.shadow_checks) + 1
	if s_cap != s_phy:
		stats.shadow_diff = int(stats.shadow_diff) + 1
		stats.last_diff = "cap=%s phy=%s from=%s to=%s" % [str(s_cap), str(s_phy), str(from), str(to)]
```

---

## 3. Remove `AnimatableBody3D` Hitboxes & `HitRigV63` from `fps/merge02/soldier.gd`

Verified against `fps/merge02/soldier.gd` (`lines 38, 70, 84, 171-228, 369-370, 488-498`).

### 3.1 Preload & Member Additions (`fps/merge02/soldier.gd:34-42` & `82-87`)

#### Current Code (`fps/merge02/soldier.gd:36-40` & `83-86`)
```gdscript
const SkinFoldV66 := preload("res://fps/v66/skinsoldier/skinsoldier.gd")   # J-122 FOLD (skinsoldier_v66): skinned soldier body swap

const LAYER_BODY := 16
const LAYER_HIT := 32
```
```gdscript
var hitboxes: Array = []
```

#### Replacement Code (`fps/merge02/soldier.gd:36-41` & `83-87`)
```gdscript
const SkinFoldV66 := preload("res://fps/v66/skinsoldier/skinsoldier.gd")   # J-122 FOLD (skinsoldier_v66): skinned soldier body swap
const SoldierHits := preload("res://fps/soldier_draw/soldier_hits.gd")     # Step 6a: C++ ReachCapsules hit service

const LAYER_BODY := 16
const LAYER_HIT := 32
```
```gdscript
var hitboxes: Array = []                ## empty in Step 6a (populated only when REACH_CAPSULES_SHADOW=1)
var _hit_proxies: Dictionary = {}       ## lazy Node3D hit tokens per part ("head"|"torso"|"arm"|"leg"), zero physics RIDs
```

### 3.2 Replace `_build_hitboxes()` & Gate `HitRigV63` (`fps/merge02/soldier.gd:171-228`)

#### Current Code (`fps/merge02/soldier.gd:171-228`)
```gdscript
	_build_hitboxes()
	if Motion.enabled():
		motion = Motion.new()
		motion.setup(self)
		# the motion layer places the drawn body itself every frame: engine physics interpolation on top of it steps the model in pairs of frames (CV 0.36 on a seat)
		physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		model.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	set_process(motion != null)
	SkinFoldV66.attach(self)   # J-122 FOLD: one skinned body, part meshes cleared, bone copy, one-surface gun (does nothing unless skinsoldier_v66 chose the model; a unit type only when its loaded parts are the table's)
	if motion != null and not net_proxy and DetV63.flag("hitbox_sim_v63"):   # V63 DETERM
		hitrig_v63 = HitRigV63.new()   # V63 DETERM
		hitrig_v63.setup(self)   # V63 DETERM
	position = pos
	rotation.y = yaw
	aim_dir = -global_transform.basis.z if is_inside_tree() else Vector3(-sin(yaw), 0.0, -cos(yaw))
	look_dir = aim_dir
	spawn_t = 0.0
	if not net_proxy and not dummy:
		brain = Brain.new()
		brain.setup(self)
	_register_net()
	return true


func _build_hitboxes() -> void:
	# sizes from the placeholder spec (tools/merge02/make_ph_assets.py BODIES), read back off the model's own meshes, so a swapped
	# model gets hitboxes from its own bounds (the swap contract): each part's box = its mesh AABB in the part's frame.
	var hit_parts: Array = ["Head", "Torso", "ArmL", "ArmR", "LegL", "LegR"]
	for kn in ["ForearmL", "ForearmR", "ShinL", "ShinR"]:      # V57_2 SOLDIERS: a body with elbows and knees gets forearm and shin boxes too (arm / leg)
		if parts.has(kn):
			hit_parts.append(kn)
	for pn in hit_parts:
		var node: Node3D = parts[pn]
		var mesh := _first_mesh(node)
		if mesh == null:
			continue
		var box: AABB = mesh.mesh.get_aabb()
		# the mesh node may be offset from the part node (a part is a node with its own mesh in the glTF): express in the part frame
		var to_part: Transform3D = node.global_transform.affine_inverse() * mesh.global_transform
		box = to_part * box
		var kind := "head" if pn == "Head" else "torso" if pn == "Torso" else "arm" if (pn.begins_with("Arm") or pn.begins_with("Forearm")) else "leg"
		var body := AnimatableBody3D.new()
		body.name = "Hit_" + pn
		body.sync_to_physics = false
		body.collision_layer = LAYER_HIT
		body.collision_mask = 0
		body.set_meta("m02_soldier", self)
		body.set_meta("part", kind)
		body.set_meta("surface", "body")
		var shape := BoxShape3D.new()
		shape.size = box.size
		var col := CollisionShape3D.new()
		col.shape = shape
		body.add_child(col)
		node.add_child(body)
		body.position = box.get_center()
		hitboxes.append(body)
```

#### Replacement Code (`fps/merge02/soldier.gd:171-258`)
```gdscript
	SoldierHits.register_soldier_kinds(self)   # Step 6a: extract standing + seated capsules before SkinFoldV66 clears rigid part meshes
	if SoldierHits.shadow_mode:
		_build_hitboxes_legacy()
	if Motion.enabled():
		motion = Motion.new()
		motion.setup(self)
		# the motion layer places the drawn body itself every frame: engine physics interpolation on top of it steps the model in pairs of frames (CV 0.36 on a seat)
		physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		model.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	set_process(motion != null)
	SkinFoldV66.attach(self)   # J-122 FOLD: one skinned body, part meshes cleared, bone copy, one-surface gun
	if SoldierHits.shadow_mode and motion != null and not net_proxy and DetV63.flag("hitbox_sim_v63"):
		hitrig_v63 = HitRigV63.new()
		hitrig_v63.setup(self)
	position = pos
	rotation.y = yaw
	aim_dir = -global_transform.basis.z if is_inside_tree() else Vector3(-sin(yaw), 0.0, -cos(yaw))
	look_dir = aim_dir
	spawn_t = 0.0
	if not net_proxy and not dummy:
		brain = Brain.new()
		brain.setup(self)
	_register_net()
	SoldierHits.mark_dirty()
	return true


## Step 6a: lazy, zero-physics Node3D metadata carrier so every downstream hit.collider caller
## (is Node3D, .global_position, meta "m02_soldier" / "part" / "surface") works with 0 PhysicsServer3D bodies.
func hit_proxy(part: String) -> Node3D:
	var zone := part if part in ["head", "torso", "arm", "leg"] else "torso"
	var px: Node3D = _hit_proxies.get(zone)
	if px != null and is_instance_valid(px):
		return px
	px = Node3D.new()
	px.name = "Hit_" + zone
	var h: float = float(def.get("height_m", 1.8)) if def is Dictionary else 1.8
	var y_off: float = float(def.get("eye_m", h * 0.88)) if zone == "head" else (h * 0.62 if zone != "leg" else h * 0.28)
	px.position = Vector3(0.0, y_off, 0.0)
	px.set_meta("m02_soldier", self)
	px.set_meta("part", zone)
	px.set_meta("surface", "body")
	add_child(px)
	_hit_proxies[zone] = px
	return px


func _build_hitboxes_legacy() -> void:
	var hit_parts: Array = ["Head", "Torso", "ArmL", "ArmR", "LegL", "LegR"]
	for kn in ["ForearmL", "ForearmR", "ShinL", "ShinR"]:
		if parts.has(kn):
			hit_parts.append(kn)
	for pn in hit_parts:
		var node: Node3D = parts[pn]
		var mesh := _first_mesh(node)
		if mesh == null:
			continue
		var box: AABB = mesh.mesh.get_aabb()
		var to_part: Transform3D = node.global_transform.affine_inverse() * mesh.global_transform
		box = to_part * box
		var kind := "head" if pn == "Head" else "torso" if pn == "Torso" else "arm" if (pn.begins_with("Arm") or pn.begins_with("Forearm")) else "leg"
		var body := AnimatableBody3D.new()
		body.name = "Hit_" + pn
		body.sync_to_physics = false
		body.collision_layer = LAYER_HIT
		body.collision_mask = 0
		body.set_meta("m02_soldier", self)
		body.set_meta("part", kind)
		body.set_meta("surface", "body")
		var shape := BoxShape3D.new()
		shape.size = box.size
		var col := CollisionShape3D.new()
		col.shape = shape
		body.add_child(col)
		node.add_child(body)
		body.position = box.get_center()
		hitboxes.append(body)
```

### 3.3 Mark Capsules Dirty on `die()` (`fps/merge02/soldier.gd:368-375`)

#### Current Code (`fps/merge02/soldier.gd:368-375`)
```gdscript
	capsule.disabled = true
	for hb in hitboxes:
		(hb as CollisionObject3D).collision_layer = 0
	if DeathClipsV66.on():   # J-66 DEATHCLIPS: pick the clip from the hit, capture the live pose, read the ground (4 rays, none per frame)
		DeathClipsV66.start(self)
	if director != null:
		director.on_death(self, killer_id)
```

#### Replacement Code (`fps/merge02/soldier.gd:368-376`)
```gdscript
	capsule.disabled = true
	SoldierHits.mark_dirty()
	for hb in hitboxes:
		(hb as CollisionObject3D).collision_layer = 0
	if DeathClipsV66.on():   # J-66 DEATHCLIPS: pick the clip from the hit, capture the live pose, read the ground (4 rays, none per frame)
		DeathClipsV66.start(self)
	if director != null:
		director.on_death(self, killer_id)
```

*(Note: `soldier.gd:488-489` and `497-498` already check `if hitrig_v63 != null:`, so with `hitrig_v63 == null` in normal play, zero `HitRigV63.pose()` or `copy_drawn()` work runs!)*

---

## 4. Rewire All Shooter Raycasts & Splash Queries (World-First + Clamped Capsule Ray)

### 4.1 Shooter Group 1 — NPC Infantry Hitscan, Plasma Bolts & Orphan Bolts (`director.gd` & `sqarrive.gd`)

#### A. `fps/merge02/director.gd` (`lines 45-49`, `513-548`, `681-689`, `938-941`, `979-982`)

Add preload near line 47:
```gdscript
const SoldierHits := preload("res://fps/soldier_draw/soldier_hits.gd")
```

##### Current Code (`fps/merge02/director.gd:513-541`)
```gdscript
func _shot_exclusions(shooter: Node) -> Array[RID]:
	var ex: Array[RID] = []
	for hb in shooter.hitboxes:
		ex.append((hb as CollisionObject3D).get_rid())
	if shooter.team == "unsc" and game.player != null:
		ex.append(game.player.get_rid())
	load("res://fps/v68/crewfix/riderfire.gd").shot_exclusions(shooter, ex)   # V68 CREWFIX (riderfire_v68): a rider's round leaves the vehicle he rides (off: nothing added)
	return ex
...
	if String(spec.kind) == "hitscan":
		var q := PhysicsRayQueryParameters3D.create(origin, origin + dir * rng_range, MASK_SHOT | VehFix.shot_mask(), _shot_exclusions(shooter))   # V58 VEHFIX
		var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(q)
```

##### Replacement Code (`fps/merge02/director.gd:513-541`)
```gdscript
func _shot_exclusions(shooter: Node) -> Array[RID]:
	var ex: Array[RID] = []
	if shooter.team == "unsc" and game.player != null:
		ex.append(game.player.get_rid())
	load("res://fps/v68/crewfix/riderfire.gd").shot_exclusions(shooter, ex)   # V68 CREWFIX (riderfire_v68): a rider's round leaves the vehicle he rides
	return ex
...
	if String(spec.kind) == "hitscan":
		var hit: Dictionary = SoldierHits.shot_ray(get_world_3d().direct_space_state, game, origin, origin + dir * rng_range, MASK_SHOT | VehFix.shot_mask(), _shot_exclusions(shooter), [shooter])
```

##### Current Code (`fps/merge02/director.gd:681-686`)
```gdscript
		var shooter: Node = b.shooter
		var ex: Array[RID] = _shot_exclusions(shooter) if is_instance_valid(shooter) else ([] as Array[RID])
		var q := PhysicsRayQueryParameters3D.create(a, e, MASK_SHOT | VehFix.shot_mask(), ex)   # V58 VEHFIX
		var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(q)
```

##### Replacement Code (`fps/merge02/director.gd:681-686`)
```gdscript
		var shooter: Node = b.shooter
		var valid_sh := is_instance_valid(shooter)
		var ex: Array[RID] = _shot_exclusions(shooter) if valid_sh else ([] as Array[RID])
		var hit: Dictionary = SoldierHits.shot_ray(get_world_3d().direct_space_state, game, a, e, MASK_SHOT | VehFix.shot_mask(), ex, [shooter] if valid_sh else [])
```

##### Current Code (`fps/merge02/director.gd:938-941` & `979-982`)
```gdscript
	if Cpp.store_on():   # SOLDIERSTORE (soldierstore_v66): new soldiers get a slot, the dead are marked
		Cpp.store_sync(self)
```
```gdscript
	var ph2 := Time.get_ticks_usec()
	if Cpp.store_on():   # SOLDIERSTORE: bodies from the nodes, then close the tick (dirty masks into the 32-tick ring)
		Cpp.store_end_tick(self, tick_count)
```

##### Replacement Code (`fps/merge02/director.gd:938-942` & `979-983`)
```gdscript
	SoldierHits.sync_game(game)   # Step 6a: pre-fire capsule transforms for NPC shots inside s.tick()
	if Cpp.store_on():   # SOLDIERSTORE (soldierstore_v66): new soldiers get a slot, the dead are marked
		Cpp.store_sync(self)
```
```gdscript
	var ph2 := Time.get_ticks_usec()
	SoldierHits.sync_game(game)   # Step 6a: post-move capsule transforms for bolts, vehicles, turrets, and player guns
	if Cpp.store_on():   # SOLDIERSTORE: bodies from the nodes, then close the tick (dirty masks into the 32-tick ring)
		Cpp.store_end_tick(self, tick_count)
```

#### B. `fps/v67/sqarrive/sqarrive.gd` (`lines 151-156`)
```gdscript
	# Current (lines 153-154):
	# var q := PhysicsRayQueryParameters3D.create(a, e, dir.MASK_SHOT)
	# var hit: Dictionary = dir.get_world_3d().direct_space_state.intersect_ray(q)
	# Replacement:
	var hit: Dictionary = preload("res://fps/soldier_draw/soldier_hits.gd").shot_ray(dir.get_world_3d().direct_space_state, dir.get("game"), a, e, dir.MASK_SHOT, [], [])
```

---

### 4.2 Shooter Group 2 — Player First-Person Rifles, Sidearms, Burst Guns & Shotguns (`fps/weapons/rifle.gd`)

Verified against `fps/weapons/rifle.gd` (`lines 228-238`; also serves all shotgun pellets at `line 524`).

#### Current Code (`fps/weapons/rifle.gd:228-238`)
```gdscript
func resolve_shot(origin: Vector3, direction: Vector3, muzzle_position: Vector3) -> Dictionary:
	var space := get_world_3d().direct_space_state
	var exclusions: Array[RID] = [game.player.get_rid()]
	var aim := Recovery.ray(space,origin,origin+direction*400,1|4|8|32|VehFix.shot_mask(),exclusions)   # 32: MERGE-02 S1 soldiers' hitboxes
	var end: Vector3 = aim.get("position",origin+direction*400)
	# The muzzle must be able to reach the camera's aim point through the world.
	var hit := Recovery.ray(space,muzzle_position,end+direction*0.04,1|4|8|32|VehFix.shot_mask(),exclusions)
	if game.get("soldiers") != null and game.soldiers != null and game.soldiers.has_method("player_shot"):
		game.soldiers.player_shot(muzzle_position,hit.get("position",end),hit,String(game.name) != "KerelGame")   # V58 FIXGUNS (player_noise_v58, C1-02): heard, and it suppresses, as a soldier's shot does (the Kerel board's own KerelArms appends the shot event there: no second one)
	return hit
```

#### Replacement Code (`fps/weapons/rifle.gd:228-240`)
*(Add `const SoldierHits := preload("res://fps/soldier_draw/soldier_hits.gd")` at the top of `rifle.gd`.)*
```gdscript
func resolve_shot(origin: Vector3, direction: Vector3, muzzle_position: Vector3) -> Dictionary:
	var space := get_world_3d().direct_space_state
	var exclusions: Array[RID] = [game.player.get_rid()]
	var mask: int = 1 | 4 | 8 | 32 | VehFix.shot_mask()
	var aim := SoldierHits.shot_ray(space, game, origin, origin + direction * 400.0, mask, exclusions, [])
	var end: Vector3 = aim.get("position", origin + direction * 400.0)
	# The muzzle must be able to reach the camera's aim point through the world (world cast first, capsule ray clamped).
	var hit := SoldierHits.shot_ray(space, game, muzzle_position, end + direction * 0.04, mask, exclusions, [])
	if game.get("soldiers") != null and game.soldiers != null and game.soldiers.has_method("player_shot"):
		game.soldiers.player_shot(muzzle_position, hit.get("position", end), hit, String(game.name) != "KerelGame")
	return hit
```

---

### 4.3 Shooter Group 3 — AI Vehicle Gunners, `LightBolt` Projectiles & Tank Coax Gunners (`crew_v58.gd` & `tankgunner.gd`)

#### A. `fps/v58/crew_v58.gd` (`lines 934-957`)

##### Current Code (`fps/v58/crew_v58.gd:934-957`)
```gdscript
	var ex: Array[RID] = [v.get_rid()]
	for s2 in (c.seats as Dictionary).values():
		if s2 != null and is_instance_valid(s2):
			for hb in s2.hitboxes:
				ex.append((hb as CollisionObject3D).get_rid())
	if c.team == "unsc" and _game() != null and _game().player != null:
		ex.append(_game().player.get_rid())
	var q := PhysicsRayQueryParameters3D.create(from, from + dir * rng_m, d.MASK_SHOT | VehFix.shot_mask(), ex)
	var hit: Dictionary = d.get_world_3d().direct_space_state.intersect_ray(q)
	var end: Vector3 = from + dir * rng_m if hit.is_empty() else hit.position
	d.stats.shots += 1
	d.shot_seq += 1
	var sid: int = d.shot_seq
	d.shot_events.append([d.clock, from, c.team, shooter.id])
	if d.shot_events.size() > 80:
		d.shot_events.pop_front()
	stats.vehicle_shots = int(stats.vehicle_shots) + 1
	var plasma := bool(gdef.get("plasma", false))
	d.emit(shooter.id, "shot", {"muzzle": from, "aim": end, "target": -1, "friend_in_line": false, "gun": String(gdef.get("gun", "vehicle")), "shot": sid, "vehicle": c.vid})
	if LightBolt.crew_takes(String(c.vid), gdef):   # J-80 (lightbolt_j80, OFF): the light craft's bolt is a real projectile; it hits when it arrives (_j80_bolt_hit)
		var j80_mask: int = d.MASK_SHOT | VehFix.shot_mask()
		LightBolt.fire(v, from, dir, minf(rng_m, LightBolt.reach_m()), func(a: Vector3, b: Vector3) -> Dictionary: return d.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, j80_mask, ex)), Callable(self, "_j80_bolt_hit").bind(c, shooter, gdef, sid))
		return
```

##### Replacement Code (`fps/v58/crew_v58.gd:934-959`)
*(Add `const SoldierHits := preload("res://fps/soldier_draw/soldier_hits.gd")` at the top of `crew_v58.gd`.)*
```gdscript
	var ex: Array[RID] = [v.get_rid()]
	var crew_skip: Array = []
	for s2 in (c.seats as Dictionary).values():
		if s2 != null and is_instance_valid(s2):
			crew_skip.append(s2)
	if c.team == "unsc" and _game() != null and _game().player != null:
		ex.append(_game().player.get_rid())
	var shot_mask: int = d.MASK_SHOT | VehFix.shot_mask()
	var hit: Dictionary = SoldierHits.shot_ray(d.get_world_3d().direct_space_state, _game(), from, from + dir * rng_m, shot_mask, ex, crew_skip)
	var end: Vector3 = from + dir * rng_m if hit.is_empty() else hit.position
	d.stats.shots += 1
	d.shot_seq += 1
	var sid: int = d.shot_seq
	d.shot_events.append([d.clock, from, c.team, shooter.id])
	if d.shot_events.size() > 80:
		d.shot_events.pop_front()
	stats.vehicle_shots = int(stats.vehicle_shots) + 1
	var plasma := bool(gdef.get("plasma", false))
	d.emit(shooter.id, "shot", {"muzzle": from, "aim": end, "target": -1, "friend_in_line": false, "gun": String(gdef.get("gun", "vehicle")), "shot": sid, "vehicle": c.vid})
	if LightBolt.crew_takes(String(c.vid), gdef):
		LightBolt.fire(v, from, dir, minf(rng_m, LightBolt.reach_m()), func(a: Vector3, b: Vector3) -> Dictionary: return SoldierHits.shot_ray(d.get_world_3d().direct_space_state, _game(), a, b, shot_mask, ex, crew_skip), Callable(self, "_j80_bolt_hit").bind(c, shooter, gdef, sid))
		return
```

#### B. `fps/v68/crewfix/tankgunner.gd` (`lines 123-135`)

##### Current Code (`fps/v68/crewfix/tankgunner.gd:123-134`)
```gdscript
	var ex: Array[RID] = []
	ex.append_array(RiderFire._own(v))
	for s2 in (c.seats as Dictionary).values():
		if s2 != null and is_instance_valid(s2):
			for hb in s2.hitboxes:
				ex.append((hb as CollisionObject3D).get_rid())
	var game = d.get("game")
	if game != null and game.get("player") != null:
		ex.append(game.player.get_rid())
	var rng_m: float = float(g.get("range_m", 120.0)) * 1.3
	var hit: Dictionary = d.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + dir * rng_m, d.MASK_SHOT | VehFix.shot_mask(), ex))
```

##### Replacement Code (`fps/v68/crewfix/tankgunner.gd:123-135`)
```gdscript
	var ex: Array[RID] = []
	ex.append_array(RiderFire._own(v))
	var crew_skip: Array = []
	for s2 in (c.seats as Dictionary).values():
		if s2 != null and is_instance_valid(s2):
			crew_skip.append(s2)
	var game = d.get("game")
	if game != null and game.get("player") != null:
		ex.append(game.player.get_rid())
	var rng_m: float = float(g.get("range_m", 120.0)) * 1.3
	var hit: Dictionary = preload("res://fps/soldier_draw/soldier_hits.gd").shot_ray(d.get_world_3d().direct_space_state, game, from, from + dir * rng_m, d.MASK_SHOT | VehFix.shot_mask(), ex, crew_skip)
```

---

### 4.4 Shooter Group 4 — Ground Vehicles, Bore Aim, Titan Beetle & Shell Splash (`hog_v58.gd`, `vehicle_v58.gd`, `hudc.gd`, `beetleguns.gd`)

#### A. `fps/v58/hog_v58.gd` (`lines 400-403` & `500-506`)

*(Add `const SoldierHits := preload("res://fps/soldier_draw/soldier_hits.gd")` at the top of `hog_v58.gd`.)*

##### Current Code (`fps/v58/hog_v58.gd:400-403` & `501-505`)
```gdscript
func _ray(a: Vector3, b: Vector3) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(a, b, 1 | 4 | 8 | 32 | VehFix.shot_mask(), [rover.get_rid()])   # V58 VEHFIX
	return get_world_3d().direct_space_state.intersect_ray(q)
```
```gdscript
	q.collision_mask = 1 | 4 | 8 | 32
	q.collide_with_areas = false
	var seen := {}
	var inner: float = radius * float(weapon.get("inner", 0.45))
	for r in get_world_3d().direct_space_state.intersect_shape(q, 64):
```

##### Replacement Code (`fps/v58/hog_v58.gd:400-403` & `501-505`)
```gdscript
func _ray(a: Vector3, b: Vector3) -> Dictionary:
	return SoldierHits.shot_ray(get_world_3d().direct_space_state, game, a, b, 1 | 4 | 8 | 32 | VehFix.shot_mask(), [rover.get_rid()], SoldierHits.vehicle_riders(rover))
```
```gdscript
	q.collision_mask = 1 | 4 | 8 | 32
	q.collide_with_areas = false
	var seen := {}
	var inner: float = radius * float(weapon.get("inner", 0.45))
	for r in SoldierHits.intersect_shape_with_soldiers(get_world_3d().direct_space_state, game, q, 64):
```

#### B. `fps/v58/vehicle_v58.gd` (`lines 744-750` & `1115-1120`)

*(Add `const SoldierHits := preload("res://fps/soldier_draw/soldier_hits.gd")` at the top of `vehicle_v58.gd`. Notice how `_ray` checks `cobraground_v66` far-dune terrain heightfield FIRST before clamping the capsule ray so soldiers behind >128 m dunes are occluded!)*

##### Current Code (`fps/v58/vehicle_v58.gd:744-750` & `1115-1119`)
```gdscript
func _ray(a: Vector3, b: Vector3) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(a, b, 1 | 4 | 8 | 32 | VehFix.shot_mask(), [get_rid()])   # V58 VEHFIX
	var h := get_world_3d().direct_space_state.intersect_ray(q)
	if h.is_empty() and CobraLockV66.owns(self) and load("res://fps/v66/cobralock/ground.gd").on():   # V66 COBRALOCK (cobraground_v66): past the 128 m collider tiles a long shot meets the sampler's ground
		return load("res://fps/v66/cobralock/ground.gd").ray(a, b)
	return h
```
```gdscript
	q.collision_mask = 1 | 4 | 8 | 32
	q.collide_with_areas = false
	var seen := {}
	var inner := radius * float(rounds_cfg.get("inner", 0.45))
	for r in space.intersect_shape(q, 64):
```

##### Replacement Code (`fps/v58/vehicle_v58.gd:744-752` & `1115-1119`)
```gdscript
func _ray(a: Vector3, b: Vector3) -> Dictionary:
	var world_mask: int = (1 | 4 | 8 | VehFix.shot_mask())
	var q := PhysicsRayQueryParameters3D.create(a, b, world_mask, [get_rid()])
	var world_hit := get_world_3d().direct_space_state.intersect_ray(q)
	if world_hit.is_empty() and CobraLockV66.owns(self) and load("res://fps/v66/cobralock/ground.gd").on():
		world_hit = load("res://fps/v66/cobralock/ground.gd").ray(a, b)
	return SoldierHits.clamp_with_capsules(game, a, b, world_hit, SoldierHits.vehicle_riders(self))
```
```gdscript
	q.collision_mask = 1 | 4 | 8 | 32
	q.collide_with_areas = false
	var seen := {}
	var inner := radius * float(rounds_cfg.get("inner", 0.45))
	for r in SoldierHits.intersect_shape_with_soldiers(space, game, q, 64):
```

#### C. `fps/v66/hudc/hudc.gd` (`lines 168-174`)

##### Current Code (`fps/v66/hudc/hudc.gd:168-174`)
```gdscript
static func aim_ray(v: Node3D, a: Vector3, b: Vector3, mask: int) -> Dictionary:
	var ex: Array = _exclude(v)   # V67 BORECACHE: the vehicle's collision objects are listed once per vehicle (and again on a seat change or every 60 physics frames), not walked every call
	var q := PhysicsRayQueryParameters3D.create(a, b, mask, ex)
	q.collide_with_areas = false
	last_aim_hit = v.get_world_3d().direct_space_state.intersect_ray(q)
	return last_aim_hit
```

##### Replacement Code (`fps/v66/hudc/hudc.gd:168-177`)
```gdscript
static func aim_ray(v: Node3D, a: Vector3, b: Vector3, mask: int) -> Dictionary:
	var ex: Array = _exclude(v)
	var space := v.get_world_3d().direct_space_state
	if (mask & 32) != 0:
		var SH := preload("res://fps/soldier_draw/soldier_hits.gd")
		last_aim_hit = SH.shot_ray(space, v.get("game"), a, b, mask, ex, SH.vehicle_riders(v))
		return last_aim_hit
	var q := PhysicsRayQueryParameters3D.create(a, b, mask, ex)
	q.collide_with_areas = false
	last_aim_hit = space.intersect_ray(q)
	return last_aim_hit
```

#### D. `fps/v67/beetleguns/beetleguns.gd` (`lines 362-369`)
*(Covers Titan Beetle instant bolts `_bolt`, stepped slow bolts `_slow_step`, and focus beam `_beam_tick`.)*

##### Current Code (`fps/v67/beetleguns/beetleguns.gd:362-369`)
```gdscript
static func _ray(v, a: Vector3, b: Vector3) -> Dictionary:
	var ex: Array[RID] = [(v as CollisionObject3D).get_rid()]
	var g = v.get("game")
	if g != null and g.get("player") != null and (VehDmg.team_of(g, v) == "unsc" or _player_seated(v)):
		ex.append((g.player as CollisionObject3D).get_rid())
	var q := PhysicsRayQueryParameters3D.create(a, b, (MASK & ~2 if control() == "nomask" else MASK) | VehFix.shot_mask(), ex)   # control nomask: the vehicle gun's old mask (no player body)
	return (v as Node3D).get_world_3d().direct_space_state.intersect_ray(q)
```

##### Replacement Code (`fps/v67/beetleguns/beetleguns.gd:362-369`)
```gdscript
static func _ray(v, a: Vector3, b: Vector3) -> Dictionary:
	var ex: Array[RID] = [(v as CollisionObject3D).get_rid()]
	var g = v.get("game")
	if g != null and g.get("player") != null and (VehDmg.team_of(g, v) == "unsc" or _player_seated(v)):
		ex.append((g.player as CollisionObject3D).get_rid())
	var mask: int = (MASK & ~2 if control() == "nomask" else MASK) | VehFix.shot_mask()
	return preload("res://fps/soldier_draw/soldier_hits.gd").shot_ray((v as Node3D).get_world_3d().direct_space_state, g, a, b, mask, ex, [])
```

---

### 4.5 Shooter Group 5 — All Aircraft Guns, Door Guns, Sabre/Lance & Rocket/Missile Splash (`craftguns.gd`, `lance/guns.gd`, `salvo.gd`, `vulguns.gd`)

#### A. `fps/v66/l2feel/craftguns.gd` (`lines 185-190`)
*(Automatically covers Pelican/Falcon chin guns, rotary cannons, `doorgun.gd`, and `vulguns.gd` cannon/missile rays.)*

##### Current Code (`fps/v66/l2feel/craftguns.gd:185-190`)
```gdscript
static func ray(combat, a: Vector3, b: Vector3, ex: Array[RID], wide := false) -> Dictionary:
	var mask := (1 | 4 | 8 | 32) if (wide or ground_on()) else (1 | 4)
	if control_narrow:
		mask = 1 | 4
	return (combat as Node3D).get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, mask, ex))
```

##### Replacement Code (`fps/v66/l2feel/craftguns.gd:185-192`)
```gdscript
static func ray(combat, a: Vector3, b: Vector3, ex: Array[RID], wide := false) -> Dictionary:
	var mask := (1 | 4 | 8 | 32) if (wide or ground_on()) else (1 | 4)
	if control_narrow:
		mask = 1 | 4
	var game = combat.get("game") if combat.get("game") != null else (combat as Node).get_parent()
	return preload("res://fps/soldier_draw/soldier_hits.gd").shot_ray((combat as Node3D).get_world_3d().direct_space_state, game, a, b, mask, ex, [])
```

#### B. `fps/v66/lance/guns.gd` (`lines 115-118`)

##### Current Code (`fps/v66/lance/guns.gd:115-118`)
```gdscript
static func _ray(craft, a: Vector3, b: Vector3) -> Dictionary:
	var ex: Array[RID] = [craft.get_rid()]
	return (craft as Node3D).get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, MASK, ex))
```

##### Replacement Code (`fps/v66/lance/guns.gd:115-119`)
```gdscript
static func _ray(craft, a: Vector3, b: Vector3) -> Dictionary:
	var ex: Array[RID] = [craft.get_rid()]
	var game = craft.get("game") if craft.get("game") != null else (craft as Node).get_parent()
	return preload("res://fps/soldier_draw/soldier_hits.gd").shot_ray((craft as Node3D).get_world_3d().direct_space_state, game, a, b, MASK, ex, [])
```

#### C. `fps/v66/gunlook/salvo.gd` (`lines 254-258`) & `fps/v66/vulghost/vulguns.gd` (`lines 461-464`)

```gdscript
# fps/v66/gunlook/salvo.gd:257 — replace:
#   for res in (v as Node3D).get_world_3d().direct_space_state.intersect_shape(q, 64):
# with:
	for res in preload("res://fps/soldier_draw/soldier_hits.gd").intersect_shape_with_soldiers((v as Node3D).get_world_3d().direct_space_state, game, q, 64):
```

```gdscript
# fps/v66/vulghost/vulguns.gd:463 — replace:
#   for rr in craft.get_world_3d().direct_space_state.intersect_shape(q, 64):
# with:
	for rr in preload("res://fps/soldier_draw/soldier_hits.gd").intersect_shape_with_soldiers(craft.get_world_3d().direct_space_state, game, q, 64):
```

---

### 4.6 Shooter Group 6 — Fortress / Base Defense Turrets, Sticky Grenades, HUD Reticle & Pad Clearances

#### A. Fortress & Base Turrets (`fps/v67/survival/baseguns.gd:327-331` — inherited by `autoturret.gd` & `fortturret.gd`)
*(Notice `ray_mask` defaults to `45` = `1 | 4 | 8 | 32`, and checks `_ground_hit(a, b)` for far dunes >128 m before clamping capsules!)*

##### Current Code (`fps/v67/survival/baseguns.gd:327-331`)
```gdscript
		var q := PhysicsRayQueryParameters3D.create(a, b, int(surv.sec("basegun").get("ray_mask", 45)), ex)
		var h := space.intersect_ray(q)
		if h.is_empty():
			h = _ground_hit(a, b)   # the desert's ground collides only near the player (collide tiles); far rounds meet the height field
```

##### Replacement Code (`fps/v67/survival/baseguns.gd:327-334`)
```gdscript
		var rmask := int(surv.sec("basegun").get("ray_mask", 45))
		var q := PhysicsRayQueryParameters3D.create(a, b, rmask & ~32, ex)
		var h := space.intersect_ray(q)
		if h.is_empty():
			h = _ground_hit(a, b)   # far sand heightfield occludes capsules too
		if (rmask & 32) != 0:
			h = preload("res://fps/soldier_draw/soldier_hits.gd").clamp_with_capsules(game, a, b, h, [])
```

#### B. Player & AI Sticky Plasma Grenades (`fps/v58/arms_v58.gd:510` & `fps/v58/foefire_v58.gd:375-376`)

```gdscript
# fps/v58/arms_v58.gd:510 — replace:
#   var hit := Recovery.ray(space, pos, to, MASK | VehFix.shot_mask(), excl)
# with:
	var hit := preload("res://fps/soldier_draw/soldier_hits.gd").shot_ray(space, game, pos, to, MASK | VehFix.shot_mask(), excl, [])
```

```gdscript
# fps/v58/foefire_v58.gd:375-376 — replace:
#   var q := PhysicsRayQueryParameters3D.create(p, nxt, MASK_GREN, g["ex"])
#   var hit: Dictionary = space.intersect_ray(q)
# with:
	var hit: Dictionary = preload("res://fps/soldier_draw/soldier_hits.gd").shot_ray(space, d.get("game"), p, nxt, MASK_GREN, g["ex"], [g.get("thrower")] if is_instance_valid(g.get("thrower")) else [])
```

#### C. HUD Red-Reticle, Health-Bar Occlusion, Strike Designator & Pad Clearance (`feel_hud.gd`, `feel_hud_art.gd`, `strike/node.gd`, `deploy.gd`, `req.gd`)

```gdscript
# 1) fps/v64/feel/feel_hud.gd:205-206 — replace:
#   var q := PhysicsRayQueryParameters3D.create(a, b, 1 | 4 | 32, ex)
#   var hit := cam.get_world_3d().direct_space_state.intersect_ray(q)
# with:
	var hit := preload("res://fps/soldier_draw/soldier_hits.gd").shot_ray(cam.get_world_3d().direct_space_state, dir.game, a, b, 1 | 4 | 32, ex, [])

# 2) fps/v64/feel/feel_hud_art.gd:136-137 — replace:
#   var q := PhysicsRayQueryParameters3D.create(cam.global_position, head, 1 | 4 | 32, ex)
#   var hit := cam.get_world_3d().direct_space_state.intersect_ray(q)
# with:
	var q := PhysicsRayQueryParameters3D.create(cam.global_position, head, 1 | 4, ex)
	var hit := preload("res://fps/soldier_draw/soldier_hits.gd").shot_ray(cam.get_world_3d().direct_space_state, dir.game, cam.global_position, head, 1 | 4 | 32, ex, [])

# 3) fps/v69/strike/node.gd:243 — replace:
#   var hit: Dictionary = Recovery.ray(eye.get_world_3d().direct_space_state, a, a + dir * rng, 1 | 4 | 8 | 32 | VehFix.shot_mask(), ex)
# with:
	var hit: Dictionary = preload("res://fps/soldier_draw/soldier_hits.gd").shot_ray(eye.get_world_3d().direct_space_state, game, a, a + dir * rng, 1 | 4 | 8 | 32 | VehFix.shot_mask(), ex, [])

# 4) fps/v66/elephantdeploy/deploy.gd:263 — replace:
#   return (v as Node3D).get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()
# with:
	return preload("res://fps/soldier_draw/soldier_hits.gd").intersect_shape_with_soldiers((v as Node3D).get_world_3d().direct_space_state, v.get("game"), q, 1).is_empty()

# 5) fps/v58/req/req.gd:575 — replace:
#   for hit in space.intersect_shape(q, 8):
# with:
	for hit in preload("res://fps/soldier_draw/soldier_hits.gd").intersect_shape_with_soldiers(space, game, q, 8):
```

---

## 5. Step 6a Verification Checklist (For Claude 1 & Claude 2)

1. **Physics Body Reduction Check (`Performance.PHYSICS_3D_ACTIVE_OBJECTS` & Scene Node Count):**
   - Run `des_skirmish` at 198 soldiers before and after Step 6a (with `REACH_CAPSULES_SHADOW` unset).
   - **Pass condition:** Total `CollisionObject3D` count in the scene tree drops by **>= 1,500 bodies** (`~1,584–1,980` `AnimatableBody3D` hitboxes eliminated) and total `Node3D` count drops by **>= 5,000 nodes** (`HitRigV63` mirrors + `CollisionShape3D` nodes gone).
2. **Golden Hit Table (`tests/golden/s2_hits_and_pose.gd`):**
   - Run every weapon × species × body zone (`head`, `torso`, `arm`, `leg`) standing, crouched, seated in a 25°-pitched / 30°-banked vehicle, and prone.
   - **Pass condition:** 100% zone and damage multiplier agreement (`head` headshot multipliers, `torso` two-capsule width/depth match, seated folded-thigh hits, and prone horizontal hits).
3. **Wall / Hull / Far-Dune Occlusion Test:**
   - Place a live Covenant Elite 2 m behind: (a) an Anvil fortress wall (layer `1`), (b) a parked Warthog hull (layer `4`/`8`), and (c) a sand dune crest at 220 m (beyond 128 m terrain collider tiles, tested with Cobra railgun and Fortress heavy gun).
   - **Pass condition:** `0` soldier hits registered through walls, vehicle hulls, or far sand dunes (`SoldierHits.stats.world_clamped > 0`).
4. **Multi-Crew Self-Hit Immunity:**
   - Seat 3 Marines (driver, gunner, passenger) in a Warthog and sweep the turret 360° at `-10°` pitch while firing 200 rounds.
   - **Pass condition:** `0` friendly self-hits on the Warthog's own driver, passenger, or gunner.
5. **20-Minute Shadow Comparison Bot Run (`REACH_CAPSULES_SHADOW=1`):**
   - Run the 20-minute headless survival bot harness with `REACH_CAPSULES_SHADOW=1`, then confirm `SoldierHits.stats.rays > 5000` and center-of-part rays match (`shadow_diff == 0` on stationary/sim-posed targets, `< 1%` limb-swing edge grazing difference on running joints).
