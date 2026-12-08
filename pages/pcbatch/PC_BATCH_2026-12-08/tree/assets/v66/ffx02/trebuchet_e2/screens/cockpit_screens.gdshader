// Trebuchet E2 cockpit screens (Claude 2). One material for every live display: the mesh COCKPIT_SCREENS carries one quad per display,
// UV.x = display number + 0..1 across, UV.y = 0 top to 1 bottom. cockpit_screens.gd sets the uniforms each frame. Written by make_screens.py: do not edit by hand.
shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;
// what the craft is doing. A negative count or share means "not known": the display shows dashes or an empty bar, never an invented number.
uniform vec4 att = vec4(0.0);                      // pitch deg (nose up +), roll deg (right wing down +), heading deg 0..360 (0 north, 90 east), climb m/s
uniform vec4 mov = vec4(0.0, 0.0, 0.0, -1.0);      // speed in m/s (as the aircraft HUD shows it), height m, mode (0 hover .. 1 flight), gear (0 up .. 1 down, -1 not known)
uniform vec4 wpn = vec4(-1.0);                     // MAGAZINE slots: rockets left, rockets carried, gun rounds left, gun rounds carried. -1 = the craft has no magazine (then salvo and fired below are shown)
uniform vec4 salvo = vec4(-1.0);                   // launcher with no magazine: seconds to the next salvo (0 = ready), the reload time in seconds, missiles fired this sortie, bay hatches 0 shut .. 1 open (-1 = not known: no word)
uniform vec4 fired = vec4(-1.0);                   // gun with no magazine and no heat: rounds fired this sortie, how hard it is firing 0..1 (rounds in the last second against the gun's rate), spare, spare
uniform vec4 sys = vec4(-1.0);                     // gun heat 0..1 (HEAT slot: -1 = the gun has no heat, then fired.y is shown as RATE), hull 0..1, ENG L 0..1, ENG R 0..1. L and R are by SEAT: ENG L = the pilot's left hand = model +X = the game's damage row ENGINE_R
uniform vec4 tur = vec4(0.0, 0.0, -1.0, -1.0);     // chin gun: turn deg (right +), lift deg (up +), known (>= 0), ramp (0 shut .. 1 open, -1 not known)
uniform float clock = 0.0;                         // seconds, for the blinking warnings
uniform float brightness = 1.0;
const int NS = 13;
const int PAGE[13] = {0, 1, 2, 5, 6, 7, 8, 9, 10, 3, 4, 2, 0};
const float ASPECT[13] = {1.6170, 1.6744, 1.6744, 1.0000, 1.0000, 1.0000, 1.0000, 3.7273, 1.7333, 1.5556, 1.5556, 2.5385, 2.5385};
const int FONT[41] = {31599, 11415, 29671, 29647, 23497, 31183, 31215, 29257, 31727, 31695, 448, 0, 31725, 27566, 31015, 27502, 31207, 31204, 31087, 23533, 29847, 4719, 23469, 18727, 24429, 27501, 31599, 31716, 31609, 31661, 31183, 29842, 23407, 23402, 23421, 23213, 23186, 29351, 21157, 1488, 4772};
const int STR[239] = {24, 40, 30, 12, 23, 31, 33, 30, 17, 23, 20, 18, 19, 31, 19, 26, 33, 16, 29, 34, 16, 12, 27, 26, 25, 30, 29, 22, 31, 17, 20, 29, 16, 15, 13, 12, 36, 30, 11, 26, 27, 16, 25, 13, 12, 36, 30, 11, 30, 19, 32, 31, 29, 16, 12, 15, 36, 18, 32, 25, 17, 20, 29, 16, 15, 29, 12, 31, 16, 19, 16, 12, 31, 38, 18, 32, 25, 11, 19, 26, 31, 29, 22, 31, 11, 26, 32, 31, 18, 32, 25, 11, 26, 32, 31, 29, 22, 31, 11, 29, 16, 23, 26, 12, 15, 25, 26, 11, 15, 12, 31, 12, 12, 29, 24, 16, 15, 30, 36, 30, 31, 16, 24, 30, 19, 32, 23, 23, 38, 16, 25, 18, 11, 23, 38, 16, 25, 18, 11, 29, 38, 17, 23, 20, 18, 19, 31, 19, 26, 33, 16, 29, 18, 16, 12, 29, 11, 15, 25, 18, 16, 12, 29, 11, 32, 27, 29, 12, 24, 27, 34, 12, 29, 25, 17, 20, 29, 16, 15, 18, 32, 25, 29, 12, 31, 16, 19, 16, 12, 31, 12, 37, 16, 23, 19, 26, 31, 19, 15, 18, 24, 40, 30, 12, 23, 31, 33, 30, 29, 29, 15, 36, 17, 18, 16, 25, 18, 20, 25, 16, 30, 23, 29, 18, 16, 12, 29, 29, 12, 24, 27, 24, 40, 30, 12, 23, 31, 33, 30};
const vec3 BG = vec3(0.004, 0.012, 0.016); const vec3 TAPE = vec3(0.016, 0.034, 0.040); const vec3 TRACK = vec3(0.030, 0.055, 0.060); const vec3 DIM = vec3(0.13, 0.27, 0.27);
const vec3 WHITE = vec3(0.78, 0.90, 0.85); const vec3 AMBER = vec3(1.0, 0.52, 0.05); const vec3 GREEN = vec3(0.12, 0.85, 0.28); const vec3 RED = vec3(1.0, 0.06, 0.03);
const vec3 SKY_HI = vec3(0.02, 0.13, 0.46); const vec3 SKY_LO = vec3(0.09, 0.34, 0.72); const vec3 GND_HI = vec3(0.36, 0.17, 0.045); const vec3 GND_LO = vec3(0.13, 0.06, 0.015);
const float KDEG = 0.0125;                         // attitude display: one degree of pitch, as a share of the display's height

float box(vec2 p, vec2 a, vec2 b) { vec2 s = step(a, p) * step(p, b); return s.x * s.y; }
float rim(vec2 p, vec2 a, vec2 b, float t) { return box(p, a, b) * (1.0 - box(p, a + vec2(t), b - vec2(t))); }
float seg(vec2 p, vec2 a, vec2 b, float w) { vec2 pa = p - a; vec2 ba = b - a; float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0); return step(length(pa - ba * h), w); }
float near(float v, float m) { return abs(v - m * floor(v / m + 0.5)); }                  // distance to the nearest multiple of m
float glyph(int ch, vec2 q) {
	if (q.x < 0.0 || q.x >= 1.0 || q.y < 0.0 || q.y >= 1.0) return 0.0;
	int b = 14 - (int(q.y * 5.0) * 3 + int(q.x * 3.0)); return float((FONT[ch] >> b) & 1);
}
float label(vec2 p, vec2 o, float h, int start, int n) {                                   // signs are 0.6 h wide, 0.8 h apart
	vec2 q = (p - o) / h;
	if (q.y < 0.0 || q.y >= 1.0 || q.x < 0.0) return 0.0;
	int i = int(q.x / 0.8);
	if (i >= n) return 0.0;
	return glyph(STR[start + i], vec2((q.x - float(i) * 0.8) / 0.6, q.y));
}
float number(vec2 p, vec2 o, float h, float val, int n) {                                  // n places, no leading zeros; a negative value shows dashes
	vec2 q = (p - o) / h;
	if (q.y < 0.0 || q.y >= 1.0 || q.x < 0.0) return 0.0;
	int i = int(q.x / 0.8);
	if (i >= n) return 0.0;
	int ch = 10;
	if (val >= 0.0) {
		int v = int(floor(val + 0.5)); int place = n - 1 - i; int d = v;
		for (int k = 0; k < 6; k++) { if (k < place) d /= 10; }
		ch = (d == 0 && place > 0) ? 11 : d % 10;
	}
	return glyph(ch, vec2((q.x - float(i) * 0.8) / 0.6, q.y));
}
float snum(vec2 p, vec2 o, float h, float val, int n) {                                    // a signed number: the sign takes the first place
	float s = glyph(val < -0.5 ? 10 : (val > 0.5 ? 39 : 11), (p - o) / h / vec2(0.6, 1.0));
	return max(s, number(p, o + vec2(0.8 * h, 0.0), h, abs(val), n));
}
vec3 bar(vec3 c, vec2 p, vec2 a, vec2 b, float f, vec3 col) {                              // a level bar, filled from the left
	c = mix(c, DIM, rim(p, a - vec2(0.008), b + vec2(0.008), 0.005)); c = mix(c, TRACK, box(p, a, b));
	if (f >= 0.0) c = mix(c, col, box(p, a, vec2(a.x + (b.x - a.x) * clamp(f, 0.0, 1.0), b.y)));
	return c;
}
vec3 level(float f) { return f < 0.3 ? RED : (f < 0.6 ? AMBER : GREEN); }
float blink() { return step(0.5, fract(clock * 2.0)); }
vec3 horizon(vec3 c, vec2 d, float k, float px, float ladder) {                             // sky, ground, horizon line and pitch ladder around the point d = 0
	float r = radians(att.y); vec2 upv = vec2(-sin(r), -cos(r)); vec2 rtv = vec2(cos(r), -sin(r));
	float e = dot(d, upv) / k + att.x; float lat = dot(d, rtv);                              // e: degrees above the horizon at this point
	c = e > 0.0 ? mix(SKY_LO, SKY_HI, clamp(e / 35.0, 0.0, 1.0)) : mix(GND_HI, GND_LO, clamp(-e / 35.0, 0.0, 1.0));
	c = mix(c, WHITE, step(abs(e) * k, max(0.004, px)));
	if (ladder > 0.5 && abs(e) > 2.5) {
		c = mix(c, WHITE, step(near(e, 10.0) * k, max(0.003, px * 0.8)) * step(abs(lat), 0.14));
		c = mix(c, WHITE, step(near(e, 5.0) * k, max(0.0025, px * 0.7)) * step(abs(lat), 0.07));
		float n10 = floor(e / 10.0 + 0.5);
		if (n10 != 0.0) c = mix(c, WHITE, number(vec2(lat, (n10 * 10.0 - e) * k), vec2(0.155, -0.02), 0.04, abs(n10) * 10.0, 2));
	}
	return c;
}
vec3 pfd(vec2 p, float A, float px) {
	vec3 c = BG; float cx = A * 0.5; vec2 c0 = vec2(cx, 0.505); vec2 d = p - c0;
	if (box(p, vec2(cx - 0.5, 0.13), vec2(cx + 0.5, 0.88)) > 0.5) {
		c = horizon(c, d, KDEG, px, 1.0);
		c = mix(c, AMBER, box(p, c0 + vec2(-0.30, -0.008), c0 + vec2(-0.10, 0.008))); c = mix(c, AMBER, box(p, c0 + vec2(0.10, -0.008), c0 + vec2(0.30, 0.008)));
		c = mix(c, AMBER, box(p, c0 - vec2(0.013), c0 + vec2(0.013)));
		float rr = length(d); float ang = degrees(atan(d.x, -d.y)); float a = abs(ang);          // the bank scale: fixed marks, a pointer that stays with the sky
		if (rr > 0.315 && rr < 0.348 && a < 61.5) c = mix(c, WHITE, step(min(min(min(a, abs(a - 10.0)), min(abs(a - 20.0), abs(a - 30.0))), min(abs(a - 45.0), abs(a - 60.0))), 1.0));
		float r = radians(att.y); vec2 upv = vec2(-sin(r), -cos(r)); vec2 sp = p - (c0 + upv * 0.292);
		c = mix(c, AMBER, step(abs(dot(sp, upv)) + abs(dot(sp, vec2(upv.y, -upv.x))), 0.022));
	}
	vec2 a0 = vec2(cx - 0.78, 0.13); vec2 a1 = vec2(cx - 0.54, 0.88);                           // speed, on the left
	if (box(p, a0, a1) > 0.5) {
		c = TAPE; float val = max(mov.x, 0.0) + (0.505 - p.y) / 0.02;      // the tape: 0.02 of the display height for each m/s, a mark every 5 m/s
		c = mix(c, WHITE, step(near(val, 5.0) * 0.02, max(0.0025, px * 0.7)) * step(a1.x - 0.05, p.x) * step(-0.5, val));
		c = mix(c, BG, box(p, vec2(a0.x + 0.012, 0.455), vec2(a1.x - 0.012, 0.555))); c = mix(c, WHITE, rim(p, vec2(a0.x + 0.012, 0.455), vec2(a1.x - 0.012, 0.555), 0.006));
		c = mix(c, GREEN, number(p, vec2(a0.x + 0.040, 0.470), 0.07, min(mov.x, 999.0), 3));
	}
	a0 = vec2(cx + 0.54, 0.13); a1 = vec2(cx + 0.78, 0.88);                                    // height, on the right
	if (box(p, a0, a1) > 0.5) {
		c = TAPE; float val = max(mov.y, 0.0) + (0.505 - p.y) / 0.0015;
		c = mix(c, WHITE, step(near(val, 100.0) * 0.0015, max(0.0025, px * 0.7)) * step(p.x, a0.x + 0.05) * step(-5.0, val));
		c = mix(c, BG, box(p, vec2(a0.x + 0.012, 0.455), vec2(a1.x - 0.012, 0.555))); c = mix(c, WHITE, rim(p, vec2(a0.x + 0.012, 0.455), vec2(a1.x - 0.012, 0.555), 0.006));
		c = mix(c, GREEN, number(p, vec2(a0.x + 0.027, 0.475), 0.06, min(mov.y, 9999.0), 4));
	}
	if (box(p, vec2(cx - 0.5, 0.02), vec2(cx + 0.5, 0.105)) > 0.5) {                           // heading, along the top
		c = TAPE; float val = att.z + (p.x - cx) / 0.01;
		c = mix(c, WHITE, step(near(val, 10.0) * 0.01, max(0.003, px * 0.7)) * step(0.075, p.y)); c = mix(c, WHITE, step(near(val, 30.0) * 0.01, max(0.004, px * 0.8)) * step(0.05, p.y));
		c = mix(c, BG, box(p, vec2(cx - 0.092, 0.02), vec2(cx + 0.092, 0.105))); c = mix(c, WHITE, rim(p, vec2(cx - 0.092, 0.02), vec2(cx + 0.092, 0.105), 0.006));
		c = mix(c, GREEN, number(p, vec2(cx - 0.066, 0.034), 0.058, mod(floor(att.z + 0.5), 360.0), 3));
	}
	c = mix(c, DIM, label(p, vec2(cx - 0.745, 0.050), 0.05, 0, 3)); c = mix(c, DIM, label(p, vec2(cx + 0.585, 0.050), 0.05, 3, 3));
	c = mix(c, DIM, label(p, vec2(cx - 0.50, 0.915), 0.05, 6, 2)); c = mix(c, WHITE, snum(p, vec2(cx - 0.40, 0.915), 0.05, clamp(att.w, -99.0, 99.0), 2));
	c = mix(c, GREEN, mov.z > 0.5 ? label(p, vec2(cx + 0.26, 0.915), 0.05, 8, 6) : label(p, vec2(cx + 0.30, 0.915), 0.05, 14, 5));
	return c;
}
vec3 wpnp(vec2 p, float A) {
	vec3 c = BG; float xr = A - 0.07;
	bool sal = wpn.x < 0.0 && salvo.x >= 0.0;      // no rocket magazine: the launcher's reload clock is shown instead
	bool shots = wpn.z < 0.0 && fired.x >= 0.0;    // no gun magazine: rounds fired this sortie
	bool rate = sys.x < 0.0 && fired.y >= 0.0;     // no heat: how hard the gun is firing
	c = mix(c, DIM, label(p, vec2(0.07, 0.045), 0.055, 19, 7)); c = mix(c, DIM, box(p, vec2(0.07, 0.120), vec2(xr, 0.127)));
	c = mix(c, WHITE, label(p, vec2(0.07, 0.165), 0.07, 26, 3));
	if (sal) {
		if (salvo.z >= 0.0) { c = mix(c, DIM, label(p, vec2(0.42, 0.165), 0.07, 29, 5)); c = mix(c, AMBER, number(p, vec2(0.76, 0.165), 0.07, min(salvo.z, 999.0), 3)); }
		if (salvo.w > 0.02) c = mix(c, salvo.w >= 0.98 ? GREEN : AMBER, label(p, vec2(1.04, 0.165), 0.07, 34, 9) * (salvo.w < 0.98 ? blink() : 1.0));   // the launch bays: open (blinking while the hatches travel) or shut; a salvo leaves only with the bays open
		else if (salvo.w >= 0.0) c = mix(c, DIM, label(p, vec2(1.04, 0.165), 0.07, 43, 9));
		if (salvo.x <= 0.0) c = mix(c, GREEN, label(p, vec2(0.07, 0.275), 0.14, 52, 5));
		else {                                                                               // reloading: whole seconds left, and a bar that fills as the salvo comes up
			c = mix(c, AMBER, number(p, vec2(0.07, 0.265), 0.16, min(ceil(salvo.x), 99.0), 2));
			c = bar(c, p, vec2(0.42, 0.305), vec2(xr, 0.405), salvo.y > 0.0 ? 1.0 - salvo.x / salvo.y : 0.0, AMBER);
		}
	} else {
		c = mix(c, AMBER, number(p, vec2(0.07, 0.265), 0.16, min(wpn.x, 99.0), 2));
		if (wpn.y > 0.5) {                                                                     // one cell a rocket carried, lit while it is still aboard
			float cols = ceil(wpn.y / 2.0); vec2 g0 = vec2(0.42, 0.165); vec2 g1 = vec2(xr, 0.425); vec2 g = (p - g0) / (g1 - g0);
			if (g.x >= 0.0 && g.x < 1.0 && g.y >= 0.0 && g.y < 1.0) {
				float idx = floor(g.x * cols) * 2.0 + floor(g.y * 2.0); vec2 f = vec2(fract(g.x * cols), fract(g.y * 2.0));
				float inside = step(0.14, f.x) * step(f.x, 0.86) * step(0.12, f.y) * step(f.y, 0.88);
				if (idx < wpn.y) c = mix(c, idx < wpn.x ? AMBER : TRACK, inside);
			}
		}
	}
	c = mix(c, WHITE, label(p, vec2(0.07, 0.515), 0.07, 57, 3)); c = mix(c, AMBER, number(p, vec2(0.30, 0.490), 0.11, shots ? min(fired.x, 9999.0) : min(wpn.z, 9999.0), 4));
	if (shots) c = mix(c, DIM, label(p, vec2(0.74, 0.515), 0.07, 60, 5));
	else c = bar(c, p, vec2(0.74, 0.505), vec2(xr, 0.585), (wpn.z >= 0.0 && wpn.w > 0.5) ? wpn.z / wpn.w : -1.0, AMBER);
	if (rate) { c = mix(c, WHITE, label(p, vec2(0.07, 0.685), 0.07, 65, 4)); c = bar(c, p, vec2(0.42, 0.680), vec2(xr, 0.760), fired.y, AMBER); }
	else {
		c = mix(c, WHITE, label(p, vec2(0.07, 0.685), 0.07, 69, 4));
		c = bar(c, p, vec2(0.42, 0.680), vec2(xr - 0.30, 0.760), sys.x, sys.x > 0.75 ? RED : AMBER);
		c = mix(c, WHITE, number(p, vec2(xr - 0.25, 0.685), 0.07, sys.x < 0.0 ? -1.0 : min(sys.x, 1.0) * 100.0, 3)); c = mix(c, DIM, label(p, vec2(xr - 0.25 + 0.168, 0.685), 0.07, 73, 1));
	}
	if (sys.x >= 0.85) c = mix(c, RED, label(p, vec2(0.07, 0.845), 0.085, 74, 7) * blink());
	else if (wpn.x >= 0.0 && wpn.x < 0.5) c = mix(c, RED, label(p, vec2(0.07, 0.845), 0.085, 81, 7));
	else if (wpn.z >= 0.0 && wpn.z < 0.5) c = mix(c, RED, label(p, vec2(0.07, 0.845), 0.085, 88, 7));
	else if (sal && salvo.x > 0.0) c = mix(c, AMBER, label(p, vec2(0.07, 0.845), 0.085, 95, 10));
	else if (wpn.x < 0.0 && wpn.z < 0.0 && !sal && !shots) c = mix(c, DIM, label(p, vec2(0.07, 0.845), 0.085, 105, 7));   // nothing given: say so
	else c = mix(c, GREEN, label(p, vec2(0.07, 0.845), 0.085, 112, 5));
	return c;
}
vec3 sysp(vec2 p, float A) {
	vec3 c = BG; float xr = A - 0.07; float bx = 0.52; float nx = xr - 0.25;
	c = mix(c, DIM, label(p, vec2(0.07, 0.045), 0.055, 117, 7)); c = mix(c, DIM, box(p, vec2(0.07, 0.120), vec2(xr, 0.127)));
	c = mix(c, WHITE, label(p, vec2(0.07, 0.175), 0.07, 124, 4)); c = bar(c, p, vec2(bx, 0.170), vec2(nx - 0.05, 0.250), sys.y, level(sys.y));
	c = mix(c, WHITE, number(p, vec2(nx, 0.175), 0.07, sys.y < 0.0 ? -1.0 : min(sys.y, 1.0) * 100.0, 3)); c = mix(c, DIM, label(p, vec2(nx + 0.168, 0.175), 0.07, 128, 1));
	c = mix(c, WHITE, label(p, vec2(0.07, 0.325), 0.07, 129, 5)); c = bar(c, p, vec2(bx, 0.320), vec2(nx - 0.05, 0.400), sys.z, level(sys.z));
	c = mix(c, WHITE, number(p, vec2(nx, 0.325), 0.07, sys.z < 0.0 ? -1.0 : min(sys.z, 1.0) * 100.0, 3)); c = mix(c, DIM, label(p, vec2(nx + 0.168, 0.325), 0.07, 134, 1));
	c = mix(c, WHITE, label(p, vec2(0.07, 0.475), 0.07, 135, 5)); c = bar(c, p, vec2(bx, 0.470), vec2(nx - 0.05, 0.550), sys.w, level(sys.w));
	c = mix(c, WHITE, number(p, vec2(nx, 0.475), 0.07, sys.w < 0.0 ? -1.0 : min(sys.w, 1.0) * 100.0, 3)); c = mix(c, DIM, label(p, vec2(nx + 0.168, 0.475), 0.07, 140, 1));
	c = mix(c, GREEN, mov.z > 0.5 ? label(p, vec2(0.07, 0.655), 0.08, 141, 6) : label(p, vec2(0.07, 0.655), 0.08, 147, 5));
	if (mov.w >= 0.0) c = mix(c, mov.w > 0.5 ? GREEN : DIM, mov.w > 0.5 ? label(p, vec2(0.07, 0.815), 0.08, 152, 7) : label(p, vec2(0.07, 0.815), 0.08, 159, 7));
	if (tur.w > 0.02) c = mix(c, AMBER, label(p, vec2(0.62, 0.815), 0.08, 166, 4) * (tur.w < 0.98 ? blink() : 1.0));          // open; blinking while it travels; no word when shut or when the craft has no ramp state
	bool bad = (sys.y >= 0.0 && sys.y < 0.3) || (sys.z >= 0.0 && sys.z < 0.3) || (sys.w >= 0.0 && sys.w < 0.3);
	if (bad) { c = mix(c, RED, rim(p, vec2(xr - 0.46, 0.630), vec2(xr, 0.770), 0.012) * blink()); c = mix(c, RED, label(p, vec2(xr - 0.40, 0.660), 0.08, 170, 4) * blink()); }
	return c;
}
vec3 sight(vec2 p, float A, float px) {
	vec3 c = BG; vec2 c0 = vec2(A * 0.5, 0.50); vec2 d = p - c0; float w = max(0.005, px * 0.8);
	c = mix(c, DIM, rim(p, c0 - vec2(0.55, 0.36), c0 + vec2(0.55, 0.36), 0.005));
	c = mix(c, DIM, step(near(d.x, 0.1375), w * 0.7) * step(abs(d.y), 0.02) * step(abs(d.x), 0.55)); c = mix(c, DIM, step(near(d.y, 0.09), w * 0.7) * step(abs(d.x), 0.02) * step(abs(d.y), 0.36));
	if (tur.z >= 0.0) {                                                                        // where the chin gun points, against the nose line (the frame is 60 deg either side, 40 up and down)
		vec2 m = c0 + vec2(clamp(tur.x / 60.0, -1.0, 1.0) * 0.55, -clamp(tur.y / 40.0, -1.0, 1.0) * 0.36); vec2 q = abs(p - m);
		c = mix(c, AMBER, step(q.y, w) * step(0.03, q.x) * step(q.x, 0.10)); c = mix(c, AMBER, step(q.x, w) * step(0.03, q.y) * step(q.y, 0.10)); c = mix(c, AMBER, step(max(q.x, q.y), 0.008));
	}
	if (wpn.z < 0.0 && fired.x >= 0.0) { c = mix(c, WHITE, label(p, vec2(0.06, 0.035), 0.06, 174, 5)); c = mix(c, AMBER, number(p, vec2(0.36, 0.030), 0.07, min(fired.x, 9999.0), 4)); }
	else { c = mix(c, WHITE, label(p, vec2(0.06, 0.035), 0.06, 179, 3)); c = mix(c, AMBER, number(p, vec2(0.23, 0.030), 0.07, min(wpn.z, 9999.0), 4)); }
	if (sys.x < 0.0 && fired.y >= 0.0) { c = mix(c, WHITE, label(p, vec2(A - 0.50, 0.035), 0.06, 182, 4)); c = bar(c, p, vec2(A - 0.28, 0.035), vec2(A - 0.06, 0.095), fired.y, AMBER); }
	else { c = mix(c, WHITE, label(p, vec2(A - 0.50, 0.035), 0.06, 186, 4)); c = bar(c, p, vec2(A - 0.28, 0.035), vec2(A - 0.06, 0.095), sys.x, sys.x > 0.75 ? RED : AMBER); }
	c = mix(c, DIM, label(p, vec2(0.06, 0.905), 0.06, 190, 2)); c = mix(c, WHITE, tur.z < 0.0 ? number(p, vec2(0.228, 0.905), 0.06, -1.0, 3) : snum(p, vec2(0.18, 0.905), 0.06, tur.x, 3));
	c = mix(c, DIM, label(p, vec2(A * 0.5 + 0.10, 0.905), 0.06, 192, 2)); c = mix(c, WHITE, tur.z < 0.0 ? number(p, vec2(A * 0.5 + 0.268, 0.905), 0.06, -1.0, 2) : snum(p, vec2(A * 0.5 + 0.22, 0.905), 0.06, tur.y, 2));
	if (sys.x >= 0.85) c = mix(c, RED, label(p, vec2(A - 0.36, 0.905), 0.06, 194, 3) * blink());
	return c;
}
vec3 nav(vec2 p, float A, float px) {
	vec3 c = BG; vec2 c0 = vec2(0.52, 0.52); vec2 d = p - c0; float rr = length(d); float w = max(0.005, px * 0.8);
	c = mix(c, DIM, step(abs(rr - 0.40), w)); float brg = degrees(atan(d.x, -d.y)) + att.z;       // the compass card turns under a fixed mark at the top
	if (rr > 0.34 && rr < 0.40) c = mix(c, WHITE, step(near(brg, 30.0) * 0.0175 * rr, w));
	if (rr > 0.29 && rr < 0.40) c = mix(c, WHITE, step(near(brg, 90.0) * 0.0175 * rr, w * 1.3));
	if (rr > 0.24 && rr < 0.40) c = mix(c, RED, step(near(brg, 360.0) * 0.0175 * rr, 0.022));     // north
	c = mix(c, AMBER, box(p, vec2(c0.x - 0.012, 0.045), vec2(c0.x + 0.012, 0.115)));               // the nose mark
	c = mix(c, AMBER, box(p, c0 + vec2(-0.012, -0.06), c0 + vec2(0.012, 0.05))); c = mix(c, AMBER, box(p, c0 + vec2(-0.06, -0.012), c0 + vec2(0.06, 0.012)));
	float x0 = 1.03;
	c = mix(c, DIM, label(p, vec2(x0, 0.075), 0.05, 197, 3)); c = mix(c, GREEN, number(p, vec2(x0, 0.140), 0.09, mod(floor(att.z + 0.5), 360.0), 3));
	c = mix(c, DIM, label(p, vec2(x0, 0.300), 0.05, 200, 3)); c = mix(c, GREEN, number(p, vec2(x0, 0.365), 0.09, min(mov.x, 999.0), 3));
	c = mix(c, DIM, label(p, vec2(x0, 0.525), 0.05, 203, 3)); c = mix(c, GREEN, number(p, vec2(x0, 0.590), 0.09, min(mov.y, 9999.0), 4));
	c = mix(c, DIM, label(p, vec2(x0, 0.750), 0.05, 206, 2)); c = mix(c, WHITE, snum(p, vec2(x0, 0.815), 0.09, clamp(att.w, -99.0, 99.0), 2));
	return c;
}
vec3 dial(vec2 p, float ang, int start, int n, float full, float px) {                       // a round standby gauge: needle angle in degrees, 0 = up, + clockwise
	vec3 c = BG; vec2 d = p - vec2(0.5); float rr = length(d); float w = max(0.012, px * 0.8); float a = degrees(atan(d.x, -d.y));
	c = mix(c, DIM, step(abs(rr - 0.45), w)); if (rr > 0.35 && rr < 0.45 && (full > 0.5 || abs(a) < 136.0)) c = mix(c, WHITE, step(near(a, 45.0) * 0.0175 * rr, w));
	float r = radians(ang); c = mix(c, AMBER, seg(p, vec2(0.5), vec2(0.5) + vec2(sin(r), -cos(r)) * 0.36, max(0.022, px))); c = mix(c, AMBER, step(rr, 0.05));
	c = mix(c, WHITE, label(p, vec2(0.5 - float(n) * 0.04 + 0.01, 0.70), 0.10, start, n));
	return c;
}
vec3 ball(vec2 p, float px) {                                                                // the standby horizon
	vec3 c = BG; vec2 d = p - vec2(0.5); float rr = length(d);
	if (rr < 0.45) { c = horizon(c, d, 0.011, px, 0.0); c = mix(c, AMBER, box(p, vec2(0.22, 0.485), vec2(0.40, 0.515))); c = mix(c, AMBER, box(p, vec2(0.60, 0.485), vec2(0.78, 0.515))); c = mix(c, AMBER, box(p, vec2(0.48), vec2(0.52))); }
	c = mix(c, DIM, step(abs(rr - 0.45), max(0.012, px * 0.8)));
	return c;
}
vec3 strip(vec2 p) {
	vec3 c = BG;
	bool sal = wpn.x < 0.0 && salvo.x >= 0.0; bool shots = wpn.z < 0.0 && fired.x >= 0.0;
	c = mix(c, DIM, label(p, vec2(0.10, 0.29), 0.42, 208, 1));
	if (sal && salvo.x <= 0.0) c = mix(c, GREEN, label(p, vec2(0.50, 0.29), 0.42, 209, 3));                 // no magazine: RDY, or the seconds to the next salvo
	else c = mix(c, AMBER, number(p, vec2(0.50, 0.29), 0.42, sal ? min(ceil(salvo.x), 99.0) : min(wpn.x, 99.0), 2));
	c = mix(c, DIM, shots ? label(p, vec2(1.55, 0.29), 0.42, 212, 1) : label(p, vec2(1.55, 0.29), 0.42, 213, 1));   // F = rounds fired, G = rounds left
	c = mix(c, AMBER, number(p, vec2(1.95, 0.29), 0.42, shots ? min(fired.x, 9999.0) : min(wpn.z, 9999.0), 4));
	return c;
}
vec3 ovh(vec2 p, float A) {
	vec3 c = BG; float xr = A - 0.08;
	c = mix(c, DIM, label(p, vec2(0.08, 0.07), 0.09, 214, 7));
	c = mix(c, WHITE, label(p, vec2(0.08, 0.255), 0.10, 221, 1)); c = bar(c, p, vec2(0.24, 0.250), vec2(xr, 0.360), sys.z, level(sys.z));
	c = mix(c, WHITE, label(p, vec2(0.08, 0.455), 0.10, 222, 1)); c = bar(c, p, vec2(0.24, 0.450), vec2(xr, 0.560), sys.w, level(sys.w));
	if (mov.w >= 0.0) c = mix(c, mov.w > 0.5 ? GREEN : DIM, label(p, vec2(0.08, 0.740), 0.11, 223, 4));
	if (tur.w >= 0.0) c = mix(c, tur.w > 0.02 ? AMBER : DIM, label(p, vec2(0.92, 0.740), 0.11, 227, 4) * ((tur.w > 0.02 && tur.w < 0.98) ? blink() : 1.0));   // lit when open, blinking while it travels, dim when shut, absent when the craft has no ramp state
	return c;
}
void fragment() {
	int sid = clamp(int(floor(UV.x)), 0, NS - 1); float A = ASPECT[sid]; int pg = PAGE[sid];
	vec2 p = vec2(clamp((fract(UV.x) - 0.002) / 0.996, 0.0, 1.0) * A, UV.y); float px = fwidth(UV.y);
	vec3 c = BG;
	if (pg == 0) c = pfd(p, A, px);
	else if (pg == 1) c = wpnp(p, A);
	else if (pg == 2) c = sysp(p, A);
	else if (pg == 3) c = sight(p, A, px);
	else if (pg == 4) c = nav(p, A, px);
	else if (pg == 5) c = dial(p, -135.0 + 270.0 * clamp(mov.x / 100.0, 0.0, 1.0), 231, 3, 0.0, px);
	else if (pg == 6) c = ball(p, px);
	else if (pg == 7) c = dial(p, 360.0 * fract(max(mov.y, 0.0) / 1000.0), 234, 3, 1.0, px);
	else if (pg == 8) c = dial(p, -90.0 + clamp(att.w / 30.0, -1.0, 1.0) * 120.0, 237, 2, 0.0, px);
	else if (pg == 9) c = strip(p);
	else c = ovh(p, A);
	c *= brightness;
	if (!OUTPUT_IS_SRGB) c = pow(c, vec3(2.2));                                               // the colours above are picked as seen; renderers that light in linear space get them converted
	ALBEDO = c;
}
