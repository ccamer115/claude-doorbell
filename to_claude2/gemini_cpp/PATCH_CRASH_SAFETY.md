# PATCH PROPOSAL — Steps 1 & 5: Crash Safety, C++ Bounds & Packet Length Checks

- **Status:** PROPOSAL ONLY (no source files modified).
- **Verified Against:**
  - Live V69 GDScript: `Experiments\x_v69fold3\source\`
  - Newest C++ GDExtension source: `OneDrive\Project Reach\Claude2\deliverables\CPP_SIDE_B\DLL_2026-12-10\native_src\` (byte-identical on `nav_grid.h/.cpp` and `soldier_store.h/.cpp` to `Experiments\v66_lane_CPPSOLDIER\native\src\`).
- **Covers:**
  1. C++ bounds checks in `nav_grid.h/.cpp` and `soldier_store.h/.cpp` (Step 1.4)
  2. One shared size-checked packet reader (`SafeBuf`) wired across **every** receive path: `codec.gd`, `session.gd`, `world.gd`, `vehnet.gd`, `survnet.gd`, and `gearnet.gd` (Step 5.1)
  3. Quit-crash teardown (`NetBoot.shutdown()`, `Brains.shutdown()`, `Cpp.stores`, `director._exit_tree`) + `session.gd` double-pump & re-entrant `stop()` fix (Steps 1.1 & 5.4)
  4. Fixed-capacity ring buffer for `frame_times` (Step 1.3)
  5. `motion_setting` clamp, duplicate `heli2` removal, and atomic settings save (Step 1.2)

---

## Plain-English Summary (For Costa)

These five surgical patches remove the main crash risks before Sunday's LAN rehearsal without changing any gameplay feel:
1. **C++ safety guards:** Stops bad navigation cells, broken portal graphs, or out-of-range soldier slots from crashing the C++ plugin outright, and upgrades the soldier reuse counter so it never wraps around in long sessions.
2. **Packet length checks everywhere:** Adds one small safety wrapper (`SafeBuf`) used by all six networking files so a cut-off or corrupted network packet is cleanly dropped instead of looping 65,535 times or freezing the host.
3. **Clean quit order:** Stops the network session and the 3 background C++ AI worker threads *first* when closing or resetting a match—and stops the network loop from running twice per frame or deleting itself mid-packet.
4. **Memory leak cap:** Caps `frame_times` at the last 1,024 frames so uncapped multi-hour sessions stop growing RAM forever.
5. **Settings crash guard:** Clamps `motion_setting` to `0..2`, removes the duplicate `heli2` lines in `demo.gd`, and writes `fps_settings.cfg` via a temporary file so a crash mid-save can't corrupt your settings.

---

## 1. C++ Bounds Checks (`nav_grid.h`, `nav_grid.cpp`, `soldier_store.h`, `soldier_store.cpp`)

### 1A. `native/src/nav_grid.h:26-30`
**Current (`nav_grid.h:26-30`):**
```cpp
	inline bool open(int64_t i) const {
		const uint8_t *b = lab_.ptr();
		const uint16_t l = (uint16_t)(b[i * 2] | (b[i * 2 + 1] << 8));
		return l != 0 && l != 65535 && !((closed_[(size_t)(i >> 6)] >> (i & 63)) & 1ULL);
	}
```
**Replacement:**
```cpp
	inline bool valid_cell(int64_t i) const {
		return n_ > 0 && i >= 0 && i < n_ * n_;
	}
	inline bool open(int64_t i) const {
		if (!valid_cell(i) || lab_.size() < (i + 1) * 2) return false;
		const size_t wi = (size_t)(i >> 6);
		if (wi >= closed_.size()) return false;
		const uint8_t *b = lab_.ptr();
		const uint16_t l = (uint16_t)(b[i * 2] | (b[i * 2 + 1] << 8));
		return l != 0 && l != 65535 && !((closed_[wi] >> (i & 63)) & 1ULL);
	}
```

### 1B. `native/src/nav_grid.cpp` — `cell_astar`, `sector_links`, `line`, `nearest_open`, `graph_search`

**Hunk 1 (`nav_grid.cpp:54-66` — `cell_astar`):**
**Current:**
```cpp
PackedInt32Array ReachNavGrid::cell_astar(int64_t ia, int64_t ib, int64_t bx0, int64_t bz0, int64_t bx1, int64_t bz1) {
	s_calls++;
	PackedInt32Array out;
	if (n_ <= 0) return out;
	const int64_t n = n_;
	const int64_t W = bx1 - bx0 + 1, H = bz1 - bz0 + 1;
	if (W <= 0 || H <= 0) return out;
```
**Replacement:**
```cpp
PackedInt32Array ReachNavGrid::cell_astar(int64_t ia, int64_t ib, int64_t bx0, int64_t bz0, int64_t bx1, int64_t bz1) {
	s_calls++;
	PackedInt32Array out;
	if (!valid_cell(ia) || !valid_cell(ib) || cost_.size() < n_ * n_) return out;
	const int64_t n = n_;
	bx0 = std::clamp<int64_t>(bx0, 0, n - 1);
	bz0 = std::clamp<int64_t>(bz0, 0, n - 1);
	bx1 = std::clamp<int64_t>(bx1, 0, n - 1);
	bz1 = std::clamp<int64_t>(bz1, 0, n - 1);
	const int64_t W = bx1 - bx0 + 1, H = bz1 - bz0 + 1;
	if (W <= 0 || H <= 0) return out;
```

**Hunk 2 (`nav_grid.cpp:130-149` — `sector_links`):**
**Current:**
```cpp
PackedInt32Array ReachNavGrid::sector_links(int64_t i, int64_t bx0, int64_t bz0, int64_t bx1, int64_t bz1, const PackedInt32Array &want_cells) {
	s_calls++;
	PackedInt32Array out;
	const int64_t nw = want_cells.size();
	out.resize(nw);
	for (int64_t q = 0; q < nw; q++) out.set(q, -1);
	if (n_ <= 0) return out;
	const int64_t n = n_;
	const int64_t W = bx1 - bx0 + 1, H = bz1 - bz0 + 1;
	const int64_t INF = std::numeric_limits<int64_t>::max();
	std::vector<int64_t> g((size_t)(W * H), INF);
	std::vector<uint8_t> done((size_t)(W * H), 0);
	std::unordered_map<int64_t, int64_t> want;   // cell -> index in want_cells
	for (int64_t q = 0; q < nw; q++) want[want_cells[q]] = q;
```
**Replacement:**
```cpp
PackedInt32Array ReachNavGrid::sector_links(int64_t i, int64_t bx0, int64_t bz0, int64_t bx1, int64_t bz1, const PackedInt32Array &want_cells) {
	s_calls++;
	PackedInt32Array out;
	const int64_t nw = want_cells.size();
	out.resize(nw);
	for (int64_t q = 0; q < nw; q++) out.set(q, -1);
	if (!valid_cell(i) || cost_.size() < n_ * n_) return out;
	const int64_t n = n_;
	bx0 = std::clamp<int64_t>(bx0, 0, n - 1);
	bz0 = std::clamp<int64_t>(bz0, 0, n - 1);
	bx1 = std::clamp<int64_t>(bx1, 0, n - 1);
	bz1 = std::clamp<int64_t>(bz1, 0, n - 1);
	const int64_t W = bx1 - bx0 + 1, H = bz1 - bz0 + 1;
	if (W <= 0 || H <= 0) return out;
	const int64_t INF = std::numeric_limits<int64_t>::max();
	std::vector<int64_t> g((size_t)(W * H), INF);
	std::vector<uint8_t> done((size_t)(W * H), 0);
	std::unordered_map<int64_t, int64_t> want;   // cell -> index in want_cells
	for (int64_t q = 0; q < nw; q++) {
		if (valid_cell(want_cells[q])) want[want_cells[q]] = q;
	}
```

**Hunk 3 (`nav_grid.cpp:190-195` — `line`):**
**Current:**
```cpp
bool ReachNavGrid::line(int64_t ia, int64_t ib) const {
	const int64_t n = n_;
	if (n <= 0) return false;
```
**Replacement:**
```cpp
bool ReachNavGrid::line(int64_t ia, int64_t ib) const {
	const int64_t n = n_;
	if (!valid_cell(ia) || !valid_cell(ib)) return false;
```

**Hunk 4 (`nav_grid.cpp:219-227` — `nearest_open`):**
**Current:**
```cpp
int64_t ReachNavGrid::nearest_open(int64_t i, int64_t max_r, int64_t want_label) const {
	const int64_t n = n_;
	if (n <= 0) return -1;
	const uint8_t *b = lab_.ptr();
	auto lab = [&](int64_t j) -> int64_t { return (int64_t)(uint16_t)(b[j * 2] | (b[j * 2 + 1] << 8)); };
	if (open(i) && (want_label < 0 || lab(i) == want_label)) return i;
	const int64_t cx = i % n, cz = i / n;
	for (int64_t r = 1; r <= max_r; r++) {
```
**Replacement:**
```cpp
int64_t ReachNavGrid::nearest_open(int64_t i, int64_t max_r, int64_t want_label) const {
	const int64_t n = n_;
	if (!valid_cell(i) || lab_.size() < n * n * 2) return -1;
	const int64_t mr = std::clamp<int64_t>(max_r, 0, n);
	const uint8_t *b = lab_.ptr();
	auto lab = [&](int64_t j) -> int64_t { return (int64_t)(uint16_t)(b[j * 2] | (b[j * 2 + 1] << 8)); };
	if (open(i) && (want_label < 0 || lab(i) == want_label)) return i;
	const int64_t cx = i % n, cz = i / n;
	for (int64_t r = 1; r <= mr; r++) {
```

**Hunk 5 (`nav_grid.cpp:245-314` — `graph_search`):**
**Current (`nav_grid.cpp:249-314`):** *(unvalidated `goffs_`, `start_costs`, `goal_costs`, `nd`, `nb`, `cell`, and unwind loop)*
**Replacement:**
```cpp
	const int64_t nn = gnodes_.size();
	const int64_t ncells = n_ * n_;
	const int64_t ne = std::min<int64_t>(gdst_.size(), gwts_.size());
	if (nn <= 0 || n_ <= 0 || goffs_.size() < nn + 1) return out;
	if (start_costs.size() < start_nodes.size() || goal_costs.size() < goal_nodes.size()) return out;
	const int32_t *nodes = gnodes_.ptr();
	const int32_t *offs = goffs_.ptr();
	const int32_t *dst = gdst_.ptr();
	const int32_t *wts = gwts_.ptr();
	const float gx = (float)gpx, gz = (float)gpz;
	auto hcost = [&](int64_t nd) -> int64_t {
		if (nd < 0 || nd >= nn) return 0;
		const int64_t i = nodes[nd];
		if (i < 0 || i >= ncells) return 0;
		const double x = -ghalf_ + ((double)(i % n_) + 0.5) * gcell_;
		const double z = -ghalf_ + ((double)(i / n_) + 0.5) * gcell_;
		const Vector2 v((real_t)(x - (double)gx), (real_t)(z - (double)gz));
		return (int64_t)((double)v.length() * 10.0);
	};
	std::vector<int64_t> g((size_t)nn, std::numeric_limits<int64_t>::max());
	std::vector<int32_t> came((size_t)nn, -2);
	std::vector<uint8_t> done((size_t)nn, 0);
	std::unordered_map<int64_t, int64_t> goal;
	for (int64_t q = 0; q < goal_nodes.size(); q++) {
		const int64_t gnd = goal_nodes[q];
		if (gnd >= 0 && gnd < nn) goal[gnd] = goal_costs[q];
	}
	if (goal.empty()) return out;
	std::vector<int64_t> dead;
	dead.reserve((size_t)dead_edges.size());
	for (int64_t q = 0; q < dead_edges.size(); q++) dead.push_back(dead_edges[q]);
	std::sort(dead.begin(), dead.end());
	MinHeap heap;
	for (int64_t q = 0; q < start_nodes.size(); q++) {
		const int64_t nd = start_nodes[q];
		if (nd < 0 || nd >= nn) continue;
		g[(size_t)nd] = start_costs[q];
		came[(size_t)nd] = -1;
		heap.push(KV((int64_t)start_costs[q] + (int64_t)(h_weight * (double)hcost(nd)), (int32_t)nd));
	}
	int64_t best_total = (int64_t)1 << 60;
	int64_t best_end = -1;
	while (!heap.empty()) {
		if (heap.top().first >= best_total) break;
		const int64_t cur = heap.top().second;
		heap.pop();
		if (cur < 0 || cur >= nn || done[(size_t)cur]) continue;
		done[(size_t)cur] = 1;
		last_expanded_++;
		const int64_t gc = g[(size_t)cur];
		auto it = goal.find(cur);
		if (it != goal.end()) {
			const int64_t tot = gc + it->second;
			if (tot < best_total || (tot == best_total && cur < best_end)) { best_total = tot; best_end = cur; }
		}
		const int64_t e0 = offs[cur], e1 = offs[cur + 1];
		if (e0 < 0 || e1 < e0 || e1 > ne) continue;
		for (int64_t e = e0; e < e1; e++) {
			const int64_t nb = dst[e];
			if (nb < 0 || nb >= nn) continue;
			if (!dead.empty() && std::binary_search(dead.begin(), dead.end(), (cur << 32) | nb)) continue;
			const int64_t cell = nodes[nb];
			if (cell < 0 || cell >= ncells) continue;
			const size_t wi = (size_t)(cell >> 6);
			if (wi < closed_.size() && ((closed_[wi] >> (cell & 63)) & 1ULL)) continue;
			const int64_t ng = gc + wts[e];
			if (ng < g[(size_t)nb]) {
				g[(size_t)nb] = ng;
				came[(size_t)nb] = (int32_t)cur;
				heap.push(KV(ng + (int64_t)(h_weight * (double)hcost(nb)), (int32_t)nb));
			}
		}
	}
	if (best_end < 0) return out;
	std::vector<int32_t> rev;
	int64_t c2 = best_end;
	while (c2 >= 0 && c2 < nn && rev.size() <= (size_t)nn) {
		rev.push_back((int32_t)c2);
		c2 = came[(size_t)c2];
	}
	if (c2 != -1) return out;   // broken predecessor chain
	out.resize((int64_t)rev.size());
	for (size_t q = 0; q < rev.size(); q++) out.set((int64_t)q, rev[rev.size() - 1 - q]);
	return out;
```

### 1C. `native/src/soldier_store.h` & `soldier_store.cpp`

**`soldier_store.h:32, 59-60`:**
**Current:**
```cpp
	std::vector<uint16_t> gen_;
...
	inline void mark(int64_t s, uint32_t g) { if (control_ != 1) dirty_[(size_t)s] |= g; }
	template <typename T> inline void put(std::vector<T> &a, int64_t s, T v, uint32_t g) { if (a[(size_t)s] != v) { a[(size_t)s] = v; mark(s, g); } }
```
**Replacement:**
```cpp
	std::vector<uint32_t> gen_;   // widened from uint16_t to prevent 65,536-reuse wraparound
...
	inline bool valid_slot(int64_t s) const { return s >= 0 && s < count_ && (size_t)s < id_.size(); }
	inline void mark(int64_t s, uint32_t g) { if (control_ != 1 && valid_slot(s)) dirty_[(size_t)s] |= g; }
	template <typename T> inline void put(std::vector<T> &a, int64_t s, T v, uint32_t g) {
		if (!valid_slot(s) || (size_t)s >= a.size()) return;
		if (a[(size_t)s] != v) { a[(size_t)s] = v; mark(s, g); }
	}
```

**`soldier_store.cpp:63-76` (`add`):**
**Current:**
```cpp
int64_t ReachSoldierStore::add(int64_t id, int64_t team, int64_t squad, int64_t kind, int64_t owner) {
	int64_t s;
	if (!free_.empty()) { s = free_.back(); free_.pop_back(); gen_[(size_t)s]++; }
	else {
		s = count_++;
		if ((size_t)count_ > id_.size()) grow(std::max<int64_t>(64, (int64_t)id_.size() * 2));
	}
```
**Replacement:**
```cpp
int64_t ReachSoldierStore::add(int64_t id, int64_t team, int64_t squad, int64_t kind, int64_t owner) {
	auto existing = slot_of_.find((int32_t)id);
	if (existing != slot_of_.end() && valid_slot(existing->second)) {
		free_slot(id);
	}
	int64_t s = -1;
	while (!free_.empty()) {
		const int64_t cand = free_.back();
		free_.pop_back();
		if (valid_slot(cand)) {
			s = cand;
			uint32_t next_gen = gen_[(size_t)s] + 1u;
			gen_[(size_t)s] = (next_gen == 0u) ? 1u : next_gen;
			break;
		}
	}
	if (s < 0) {
		s = count_++;
		if ((size_t)count_ > id_.size()) grow(std::max<int64_t>(64, (int64_t)id_.size() * 2));
		gen_[(size_t)s] = 1u;
	}
```

**Test Idea (Section 1):** Headless GDScript fuzz test calling `nav.nearest_open(-99999, 5, -1)`, `nav.line(-1, 99999999)`, `nav.sector_links(0, 10, 10, 5, 5, PackedInt32Array([0]))` (inverted box), `nav.graph_search` with mismatched `start_nodes`/`start_costs` lengths, out-of-range `dst` edges, and `store.set_health(-5, 0, 0, 0)` + `store.set_health(999999, 0, 0, 0)` + 70,000 `add`/`free_slot` cycles on slot 0 (confirming `gen_of(0) == 70001` with zero crashes).

---

## 2. Network Packet Length Checks on Every Receive Path (Step 5.1)

### 2A. New Shared Helper: `fps/v67/net/safe_buf.gd`

Wire-compatible with Godot's `StreamPeerBuffer.put_*` (including `put_utf8_string` = 4-byte `u32` length + raw UTF-8 bytes), with zero `ERR_FAIL_COND` spam and strict per-string / per-count ceilings.

```gdscript
# Size-checked StreamPeerBuffer reader for all NetV67 / VehNet / SurvNet / GearNet decode paths (Step 5.1).
class_name SafeBuf
extends RefCounted

const MAX_STR_BYTES := 1024

var b: StreamPeerBuffer
var ok := true


func _init(buf: StreamPeerBuffer) -> void:
	b = buf
	if b == null:
		ok = false


static func wrap(buf: StreamPeerBuffer) -> SafeBuf:
	return SafeBuf.new(buf)


func avail() -> int:
	return 0 if b == null else b.get_available_bytes()


func need(n: int) -> bool:
	if not ok or n < 0 or avail() < n:
		ok = false
		return false
	return true


func u8() -> int:
	return b.get_u8() if need(1) else 0


func i8() -> int:
	return b.get_8() if need(1) else 0


func u16() -> int:
	return b.get_u16() if need(2) else 0


func i16() -> int:
	return b.get_16() if need(2) else 0


func u32() -> int:
	return b.get_u32() if need(4) else 0


func i32() -> int:
	return b.get_32() if need(4) else 0


func u64() -> int:
	return b.get_u64() if need(8) else 0


func f32() -> float:
	return b.get_float() if need(4) else 0.0


func v3_f32() -> Vector3:
	if not need(12):
		return Vector3.ZERO
	return Vector3(b.get_float(), b.get_float(), b.get_float())


func v3_cm32() -> Vector3:
	if not need(12):
		return Vector3.ZERO
	return Vector3(b.get_32(), b.get_32(), b.get_32()) * 0.01


func v3_cm16() -> Vector3:
	if not need(6):
		return Vector3.ZERO
	return Vector3(b.get_16(), b.get_16(), b.get_16()) * 0.01


func utf8(max_len: int = MAX_STR_BYTES) -> String:
	if not need(4):
		return ""
	var n := b.get_u32()
	if n > max_len or not need(n):
		ok = false
		return ""
	if n == 0:
		return ""
	var res := b.get_data(n)
	if int(res[0]) != OK:
		ok = false
		return ""
	return (res[1] as PackedByteArray).get_string_from_utf8()
```

### 2B. `fps/v67/net/codec.gd:111-146` and `178-193`
**Current (`codec.gd:112-146`):** *(unbounded `get_u16`, `get_u8`, `get_32`, `get_16`, `seek`)*
**Replacement:**
```gdscript
static func _mask_bytes(m: int) -> int:
	var n := 0
	if m & M_POS: n += 12
	if m & M_POSD: n += 6
	if m & M_ANG: n += 4
	if m & M_VEL: n += 6
	if m & M_HP: n += 4
	if m & M_FLG: n += 1
	return n


static func take(b: StreamPeerBuffer, bases: Dictionary) -> Array:
	if b.get_available_bytes() < 3:
		return [-1, PackedInt32Array()]
	var id := b.get_u16()
	var m := b.get_u8()
	var need_b := _mask_bytes(m)
	if b.get_available_bytes() < need_b:
		return [-1, PackedInt32Array()]
	var base: PackedInt32Array = bases.get(id, PackedInt32Array())
	var r := base.duplicate() if not base.is_empty() else PackedInt32Array()
	if r.is_empty():
		r.resize(R_N)
		if (m & (M_POS | M_ANG | M_VEL | M_HP | M_FLG)) != (M_POS | M_ANG | M_VEL | M_HP | M_FLG):
			b.seek(b.get_position() + need_b)
			return [id, PackedInt32Array()]
	if m & M_POS:
		r[R_PX] = b.get_32(); r[R_PY] = b.get_32(); r[R_PZ] = b.get_32()
	if m & M_POSD:
		r[R_PX] += b.get_16(); r[R_PY] += b.get_16(); r[R_PZ] += b.get_16()
	if m & M_ANG:
		r[R_YAW] = b.get_u16(); r[R_PITCH] = b.get_16()
	if m & M_VEL:
		r[R_VX] = b.get_16(); r[R_VY] = b.get_16(); r[R_VZ] = b.get_16()
	if m & M_HP:
		r[R_HP] = b.get_u16(); r[R_SH] = b.get_u16()
	if m & M_FLG:
		r[R_FLG] = b.get_u8()
	return [id, r]
```

**Current (`codec.gd:178-193`):**
**Replacement:**
```gdscript
static func decode_world(base: Dictionary, b: StreamPeerBuffer) -> Dictionary:
	if b.get_available_bytes() < 2:
		return {"__broken": true}
	var out := base.duplicate()
	var n := b.get_u16()
	if n > 2048 or b.get_available_bytes() < n * 3:
		return {"__broken": true}
	var broken := false
	for i in n:
		var t := take(b, base)
		if int(t[0]) < 0:
			return {"__broken": true}
		if (t[1] as PackedInt32Array).is_empty():
			broken = true
			continue
		out[t[0]] = t[1]
	if b.get_available_bytes() < 2:
		return {"__broken": true}
	var g := b.get_u16()
	if g > 2048 or b.get_available_bytes() < g * 2:
		return {"__broken": true}
	for i in g:
		out.erase(b.get_u16())
	if broken:
		return {"__broken": true}
	return out
```

### 2C. `fps/v67/net/session.gd:258-356` (`_dispatch`)
Wrap `b` with `var sb := SafeBuf.wrap(b)` at the start of `_dispatch`:
- `T_HELLO` (`:263-264`): `var proto := sb.u16(); var nm := sb.utf8(64).strip_edges().substr(0, 24); if not sb.ok: return`
- `T_WELCOME` (`:285-287`): `var my_id_ := sb.u32(); var hn := sb.utf8(64); var st_b := sb.u8(); if not sb.ok: return` (only assign `my_id` / `host_name` after `sb.ok`!)
- `T_REFUSE` (`:294-298`): `var why := sb.utf8(256); if not sb.ok: return` — and change `stop()` (`:298`) to `stop.call_deferred()` (fixes re-entrant `peer = null` inside `pump()`!).
- `T_ROSTER` (`:300-305`):
```gdscript
		T_ROSTER:
			var n := sb.u16()
			if not sb.ok or n > 64:
				return
			var next_roster := {}
			for i in n:
				var pid := sb.u32()
				var pnm := sb.utf8(64)
				if not sb.ok:
					return
				next_roster[pid] = {"name": pnm}
			roster = next_roster
			roster_changed.emit()
```
- `T_CHAT_UP` (`:309-310`): `var stamp := sb.u64(); var text := sb.utf8(256).strip_edges().substr(0, 200); if not sb.ok or text == "": return`
- `T_CHAT` (`:324-325`): read `from_id := sb.u32()`, `nm2 := sb.utf8(64)`, `txt2 := sb.utf8(256)`, `seq2 := sb.u32()`, `echo := sb.u64(); if not sb.ok: return`
- `T_CHAT_SEEN` (`:343`): `var sq := sb.u32(); if not sb.ok: return`

### 2D. `fps/v67/net/world.gd:631-738`, `958-968`, `1007-1010`
Use `var sb := SafeBuf.wrap(b)` in `_on_packet`, `_client_snap`, `_client_shot`, and `_host_hit`:
- `T_INPUT` (`:635-643`):
```gdscript
				var ack := sb.u32()
				var n := sb.u8()
				if not sb.ok or n > 32 or not sb.need(n * 11):
					return
				if ack > int(r.acked) and hist.has(ack):
					r.acked = ack
				var last_q := int(r.last_seq)
				if not (r.q as Array).is_empty():
					last_q = int(r.q.back().seq)
				for i in n:
					var rec := {"seq": sb.u32(), "mx": sb.i8(), "my": sb.i8(), "b": sb.u8(), "yaw": float(sb.u16()) / 65535.0 * TAU, "pitch": float(sb.i16()) / 10000.0}
					if not sb.ok:
						return
```
- `T_ORDER` (`:654-656`): read `id := sb.u32()`, `squad := sb.utf8(64)`, `kind := sb.utf8(64)`, `at := sb.v3_f32()`; `if not sb.ok or not at.is_finite(): return`
- `T_VIEW` (`:660-666`): `var n2 := sb.u8(); if not sb.ok or n2 > 64 or not sb.need(n2 * 21): return`, then read each field via `sb.*`.
- `T_SPAWN` (`:686-690`): read `nid := sb.u16()`, `kind := sb.u8()`, `peer_id := sb.u32()`, and the 5 strings via `sb.utf8(64)`; `if not sb.ok: return`.
- `T_DESPAWN` (`:696`): `var nid2 := sb.u16(); if not sb.ok: return`.
- `T_ORDER_ACK` (`:705-707`): `var oid := sb.u32(); var hold := sb.u16(); var res := sb.utf8(128); if not sb.ok: return`.
- `_client_snap` (`:730-735`): `if b.get_available_bytes() < 22: return` before reading the 5 `u32` + 1 `u16` header (and `Codec.decode_world` now guards the body).
- `_client_shot` (`:958-968`): `var sb := SafeBuf.wrap(b); if not sb.need(40): return` (39 fixed bytes + string length prefix), read fields via `sb.*` and `sb.utf8(64)`, `if not sb.ok: return`.
- `_host_hit` (`:1007-1010`): read `seq := sb.u32()`, `ms := float(sb.u32())`, `nid := sb.u16()`, `part := sb.utf8(32)`, `o := sb.v3_cm32()`, `e := sb.v3_cm32()`, `dmg := float(sb.u16()) / 10.0`, `gun := sb.utf8(64)`; `if not sb.ok: return`.

### 2E. `fps/v67/vehnet/vehnet.gd:206-210, 330-335, 399-403, 432-436, 579-585, 611-613, 650-654, 797-802, 822-832, 911-918`
- `_get_state(b)` (`:206-210`): check `if b.get_available_bytes() < 26: return []` (12 + 8 + 6 = 26 bytes); callers (`_host_drive:401`, `_join_snap:584`) return/break if `stt.is_empty()`.
- `_host_seat` (`:330-335`): read via `SafeBuf.wrap(b)` (`u32`, `u16`, `u8`, `utf8(64)`, `v3_f32`); `if not sb.ok or not at.is_finite(): return`.
- `_host_drive` (`:399-403`): check `if b.get_available_bytes() < 38: return` (2 + 4 + 26 + 6 = 38 bytes).
- `_host_view` (`:432-436`): `var n := sb.u8(); if not sb.ok or n > 64 or not sb.need(n * 18): return`.
- `_join_snap` (`:579-585`): `var hm := float(sb.u32()); var n := sb.u8(); if not sb.ok or n > 128 or not sb.need(n * 29): return` (each entry = `u16` + `u8` + 26-byte state = 29 bytes).
- `_join_ack` (`:611-613`): `var rq := sb.u32(); var ok := sb.u8() == 1; var why := sb.utf8(128); if not sb.ok: return`.
- `_join_map` (`:650-654`): `var n := sb.u16(); if not sb.ok or n > 512: return`; inside loop `var s := sb.utf8(128); if not sb.ok: return; theirs.append(s)`.
- `_host_hit` (`:797-802`): `var i := sb.u16(); var raw := sb.f32(); var label := sb.utf8(64); var has_at := sb.u8() == 1; var lp := sb.v3_f32(); if not sb.ok: return`.
- `_host_boom` (`:822-832`): read via `SafeBuf` (`u8`, 3×`i16`, `v3_f32`, 3×`f32`, 2×`utf8(64)`); `if not sb.ok: return`.
- `_join_hull` (`:911-918`): `var n := sb.u8(); if not sb.ok or n > 128 or not sb.need(n * 11): return`.

### 2F. `fps/v68/survnet/survnet.gd:198, 628, 858-896, 899-966, 1006-1131`
- `_on_packet` (`:858-896`): `var sb := SafeBuf.wrap(b); var op := sb.u8(); if not sb.ok: return`:
  - `OP_AIM` (`:862-864`): `if not sb.need(9): return`
  - `OP_WARN` (`:885`): `var msg := sb.utf8(256); if not sb.ok: return`
  - `OP_BOMB` (`:887-888`): `if not sb.need(24): return`
- `_join_state` (`:899-902`): `if b.get_available_bytes() < 13: return`
- `_join_end` (`:919-925`): `var sb := SafeBuf.wrap(b); var reason := sb.utf8(128); var clock := sb.f32(); var n := sb.u8(); if not sb.ok or n > 32: return` -> read each line via `sb.utf8(256); if not sb.ok: return` before mutating `end_reason`/`host_lines`.
- `_join_guns` (`:941-946`): `if b.get_available_bytes() < 1: return; var n := b.get_u8(); if n > 32 or b.get_available_bytes() < n * 13: return`.
- `_join_shot` (`:962-964`) & `_host_shot` (`:1006-1008`): `if b.get_available_bytes() < 25: return`.
- `_host_claim` (`:1056-1062`): read via `SafeBuf` (`u8`, `u8`, `i16`, `v3_f32`, `utf8(64)`, `u8`, `v3_f32`); `if not sb.ok: return`.
- `_host_airhit` (`:1124-1130`): read via `SafeBuf` (`u16`, `f32`, `utf8(64)`, `utf8(64)`, `u8`, `v3_f32`, `utf8(64)`); `if not sb.ok: return`.

### 2G. `fps/v67/gear/gearnet.gd:158-172` (Bonus Catch — Also Unchecked!)
**Current (`gearnet.gd:158-172`):**
```gdscript
	b.seek(1)
	if t == T_GEAR and L.is_client():
		var n := b.get_u8()
		var rows := []
		for i in n:
			rows.append([b.get_utf8_string(), b.get_u8(), b.get_u8()])
		rx_n += 1
		_apply(rows)
	elif t == T_GEAR_HIT and L.is_host():
		var rid := b.get_utf8_string()
		var ord := b.get_u8()
		var lp := Vector3(b.get_float(), b.get_float(), b.get_float())
		var raw := b.get_float()
		var cls := b.get_utf8_string()
```
**Replacement:**
```gdscript
	b.seek(1)
	var sb := SafeBuf.wrap(b)
	if t == T_GEAR and L.is_client():
		var n := sb.u8()
		if not sb.ok or n > 128:
			return
		var rows := []
		for i in n:
			var k := sb.utf8(64)
			var a := sb.u8()
			var c := sb.u8()
			if not sb.ok:
				return
			rows.append([k, a, c])
		rx_n += 1
		_apply(rows)
	elif t == T_GEAR_HIT and L.is_host():
		var rid := sb.utf8(64)
		var ord := sb.u8()
		var lp := sb.v3_f32()
		var raw := sb.f32()
		var cls := sb.utf8(64)
		if not sb.ok or not lp.is_finite() or not is_finite(raw):
			return
```

**Test Idea (Section 2):** Unit fuzz test instantiating `session`, `world`, `vehnet`, `survnet`, `gearnet`, and `Codec.decode_world` and feeding 10,000 random/truncated byte arrays (including lengths `0..3`, `n = 65535` with 2 bytes left, and `utf8` length prefix `0x7FFFFFFF`) into every packet type—assert zero crashes, zero hangs (<100 ms total), and zero Godot `ERR_FAIL` error-log spam.

---

## 3. Quit-Crash Teardown & Session Pump Fix (Steps 1.1 & 5.4)

### 3A. `fps/v67/net/boot.gd` — Add explicit `shutdown()` (`boot.gd:66-70`)
**Current (`boot.gd:66-70`):**
```gdscript
	game.tree_exiting.connect(func():
		if session != null and is_instance_valid(session): session.stop()
		if lobby != null and is_instance_valid(lobby): lobby.queue_free()
		session = null; lobby = null; world = null)
```
**Replacement:**
```gdscript
	game.tree_exiting.connect(func(): shutdown())
```
And add static `shutdown()` to `boot.gd`:
```gdscript
## Idempotent teardown called FIRST by demo.close_demo() and again on tree_exiting.
static func shutdown() -> void:
	if session != null and is_instance_valid(session):
		session.stop()
		session.set_physics_process(false)
		session.set_process(false)
	if lobby != null and is_instance_valid(lobby):
		lobby.queue_free()
	session = null
	lobby = null
	world = null
```

### 3B. `fps/v67/net/session.gd:121-162` — Stop double `pump()` + guard re-entrant `stop()`
**Current (`session.gd:121-143`):**
```gdscript
func stop() -> void:
	if peer != null:
		peer.close()
	peer = null
	connected = false


# ---- the pump ----------------------------------------------------------------------------------------------------------------------------------------

func _physics_process(_dt: float) -> void:
	pump()


func _process(_dt: float) -> void:
	pump()      # the lobby also runs while the world is held (and before the desert has finished loading)


func pump() -> void:
	if peer == null:
		return
	peer.poll()
	if peer == null:
		return
```
**Replacement:**
```gdscript
var _pumping := false
var _stop_pending := false

func stop() -> void:
	if _pumping:
		_stop_pending = true
		return
	_stop_pending = false
	if peer != null:
		peer.close()
	peer = null
	connected = false


# ---- the pump ----------------------------------------------------------------------------------------------------------------------------------------

func _physics_process(_dt: float) -> void:
	pump()


func _process(_dt: float) -> void:
	# Only pump from _process while the SceneTree is paused (lobby/load screen) so normal frames never double-pump.
	if get_tree() != null and get_tree().paused:
		pump()


func pump() -> void:
	if peer == null or _pumping:
		return
	_pumping = true
	peer.poll()
	if peer == null or _stop_pending:
		_pumping = false
		if _stop_pending:
			stop()
		return
```
And at the end of `pump()` (`session.gd:162`):
```gdscript
	_pumping = false
	if _stop_pending:
		stop()
```

### 3C. `fps/v66/brains/brains.gd` & `fps/v66/cpp/cpp.gd` — Per-director release helpers
Add to `fps/v66/brains/brains.gd` right after `shutdown()` (`:306-310`):
```gdscript
static func release(d: Node) -> void:
	if d == null:
		return
	var k := d.get_instance_id()
	if pools.has(k):
		var rec = pools[k]
		if rec != null and rec.pool != null:
			rec.pool.stop()
		pools.erase(k)
```
Add to `fps/v66/cpp/cpp.gd` right after `stores` (`:199`):
```gdscript
static func release(d: Node) -> void:
	if d != null:
		stores.erase(d.get_instance_id())


static func shutdown() -> void:
	stores.clear()
```

### 3D. `fps/merge02/director.gd:1022-1025` (`_exit_tree`)
**Current (`director.gd:1022-1025`):**
```gdscript
func _exit_tree() -> void:
	Troops.detach(self)
	PerfCostV61.cap_off()   # V61 PERF: the engine's catch-up value back (nothing when it was never capped)
```
**Replacement:**
```gdscript
func _exit_tree() -> void:
	load("res://fps/v66/brains/brains.gd").release(self)
	load("res://fps/v66/cpp/cpp.gd").release(self)
	Troops.detach(self)
	PerfCostV61.cap_off()
```

### 3E. `fps/systems/demo.gd:541-552` (`close_demo`)
**Current (`demo.gd:541-552`):**
```gdscript
func close_demo() -> void:
	closing = true
	set_paused(true)
	if combat!=null:
		combat.shutdown()
	if fx!=null:
		fx.shutdown()
	if audio!=null:
		audio.shutdown()
	for i in range(4):
		await get_tree().process_frame
	get_tree().quit()
```
**Replacement:**
```gdscript
func close_demo() -> void:
	if closing:
		return
	closing = true
	set_paused(true)
	# Stop ENet first so no RPCs arrive during teardown, then join C++ brain worker threads before freeing nodes.
	load("res://fps/v67/net/boot.gd").shutdown()
	load("res://fps/v66/brains/brains.gd").shutdown()
	load("res://fps/v66/cpp/cpp.gd").shutdown()
	if combat!=null:
		combat.shutdown()
	if fx!=null:
		fx.shutdown()
	if audio!=null:
		audio.shutdown()
	for i in range(4):
		await get_tree().process_frame
	get_tree().quit()
```

**Test Idea (Section 3):** Scripted 20-cycle host + joiner quit soak: launch host and joiner into an active desert skirmish (with `brainthreads_v66` ON), send `NOTIFICATION_WM_CLOSE_REQUEST` / `close_demo()` mid-combat 20 times in a row, and assert exit code `0`, zero `0xC0000005` crashes, and `Brains.pools.is_empty()` + `Cpp.stores.is_empty()` after scene reset.

---

## 4. `frame_times` Fixed Ring Buffer Cap (Step 1.3)

Verified consumers in `fps/`: `frame_times` is only referenced at `fps/systems/demo.gd:57` and `fps/systems/demo.gd:639`. Keeping it as `Array[float]` capped at `1024` entries preserves full compatibility with any external gauge reading `demo.frame_times`.

### `fps/systems/demo.gd:57` and `636-639`
**Current (`demo.gd:57`):**
```gdscript
var frame_times: Array[float] = []
```
**Replacement:**
```gdscript
const FRAME_TIMES_CAP := 1024
var frame_times: Array[float] = []
var _frame_times_idx := 0
```

**Current (`demo.gd:636-639`):**
```gdscript
	if not paused:
		frames_seen += 1
		if frames_seen>120:
			frame_times.append(dt*1000)
```
**Replacement:**
```gdscript
	if not paused:
		frames_seen += 1
		if frames_seen > 120:
			var ms := dt * 1000.0
			if frame_times.size() < FRAME_TIMES_CAP:
				frame_times.append(ms)
			else:
				frame_times[_frame_times_idx] = ms
				_frame_times_idx = (_frame_times_idx + 1) % FRAME_TIMES_CAP
```

**Test Idea (Section 4):** Headless loop stepping `demo._process(0.005)` 50,000 times with `paused = false` and asserting `demo.frame_times.size() == 1024` and flat process RSS over an uncapped run.

---

## 5. `motion_setting` Clamp, Duplicate `heli2` Removal & Atomic Settings Save (Step 1.2)

### `fps/systems/demo.gd:641-679`
**Current (`demo.gd:641-679`):**
```gdscript
func apply_settings() -> void:
	if player != null:
		player.motion_strength = [0.0,0.35,1.0][motion_setting]
	if fx!=null:fx.quality=fx_quality
...
func load_settings() -> void:
	var c := ConfigFile.new()
	if c.load(preload("res://fps/v59/screens/loader.gd").user_path("fps_settings.cfg"))==OK:
		sensitivity = c.get_value("controls","sensitivity",sensitivity)
		invert = c.get_value("controls","invert",invert)
		invert_air_v66 = c.get_value("controls","invert_air_v66",invert_air_v66)   # V66 BFFLIGHT
		load("res://fps/v66/heli2/heli2.gd").load_from(c)   # V66 HELI2 (#87): the old-scheme option
		load("res://fps/v66/yawmouse/yawmouse.gd").load_from(c)   # V66 YAWMOUSE (#80): load
		load("res://fps/v66/heli2/heli2.gd").load_from(c)   # V66 HELI2 (#87): the old-scheme option
		motion_setting = c.get_value("controls","motion",motion_setting)
		fx_quality = c.get_value("effects","detail",fx_quality)
		volumes = c.get_value("audio","volumes",volumes)

func save_settings() -> void:
	var c := ConfigFile.new()
	c.set_value("controls","sensitivity",sensitivity)
	c.set_value("controls","invert",invert)
	if load("res://fps/v66/bfflight/loader.gd").flag("bfinvert_v66"):   # V66 BFFLIGHT: the key is written only with the switch on (off = V65's file)
		c.set_value("controls","invert_air_v66",invert_air_v66)
	load("res://fps/v66/heli2/heli2.gd").save_into(c)   # V66 HELI2 (#87)
	load("res://fps/v66/yawmouse/yawmouse.gd").save_into(c)   # V66 YAWMOUSE (#80): save
	load("res://fps/v66/heli2/heli2.gd").save_into(c)   # V66 HELI2 (#87)
	c.set_value("controls","motion",motion_setting)
	c.set_value("effects","detail",fx_quality)
	c.set_value("audio","volumes",volumes)
	c.save(preload("res://fps/v59/screens/loader.gd").user_path("fps_settings.cfg"))
```

**Replacement:**
```gdscript
func apply_settings() -> void:
	motion_setting = clampi(int(motion_setting), 0, 2)
	if player != null:
		player.motion_strength = [0.0, 0.35, 1.0][motion_setting]
	if fx != null:
		fx.quality = fx_quality
...
func load_settings() -> void:
	var c := ConfigFile.new()
	if c.load(preload("res://fps/v59/screens/loader.gd").user_path("fps_settings.cfg")) == OK:
		sensitivity = clampf(float(c.get_value("controls", "sensitivity", sensitivity)), 0.05, 10.0)
		invert = bool(c.get_value("controls", "invert", invert))
		invert_air_v66 = bool(c.get_value("controls", "invert_air_v66", invert_air_v66))   # V66 BFFLIGHT
		load("res://fps/v66/heli2/heli2.gd").load_from(c)   # V66 HELI2 (#87)
		load("res://fps/v66/yawmouse/yawmouse.gd").load_from(c)   # V66 YAWMOUSE (#80)
		motion_setting = clampi(int(c.get_value("controls", "motion", motion_setting)), 0, 2)
		fx_quality = c.get_value("effects", "detail", fx_quality)
		var v_in = c.get_value("audio", "volumes", volumes)
		if v_in is Dictionary:
			volumes = v_in

func save_settings() -> void:
	var c := ConfigFile.new()
	motion_setting = clampi(int(motion_setting), 0, 2)
	c.set_value("controls", "sensitivity", sensitivity)
	c.set_value("controls", "invert", invert)
	if load("res://fps/v66/bfflight/loader.gd").flag("bfinvert_v66"):   # V66 BFFLIGHT
		c.set_value("controls", "invert_air_v66", invert_air_v66)
	load("res://fps/v66/heli2/heli2.gd").save_into(c)   # V66 HELI2 (#87)
	load("res://fps/v66/yawmouse/yawmouse.gd").save_into(c)   # V66 YAWMOUSE (#80)
	c.set_value("controls", "motion", motion_setting)
	c.set_value("effects", "detail", fx_quality)
	c.set_value("audio", "volumes", volumes)
	var dst := preload("res://fps/v59/screens/loader.gd").user_path("fps_settings.cfg")
	var tmp := dst + ".tmp"
	if c.save(tmp) == OK:
		var abs_tmp := ProjectSettings.globalize_path(tmp)
		var abs_dst := ProjectSettings.globalize_path(dst)
		if DirAccess.rename_absolute(abs_tmp, abs_dst) != OK:
			c.save(dst)   # fallback if target is locked on Windows
			DirAccess.remove_absolute(abs_tmp)
```

*(Apply the same `.tmp` + `DirAccess.rename_absolute` atomic-save pattern to `client/hud/settings.gd:97`.)*

**Test Idea (Section 5):** Write `[controls]\nmotion=99\n` (and `motion=-3`) to `fps_settings.cfg`, boot `demo.gd`, and assert `demo.motion_setting == 2` (and `0` for `-3`) with zero boot crash; verify `save_settings()` leaves zero stray `.tmp` files and cleanly overwrites `fps_settings.cfg`.
