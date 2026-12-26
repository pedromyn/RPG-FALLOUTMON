// The pages: parchment with an invented writing, a wheel of ten lights on the left, and on the right a picture of this very town. Some signs shine, as if they had just been written.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
uniform float loose = 0.0;                // 1: a page that has come out, written all over; 2: one that hangs over a house
varying vec3 o;
varying flat float who;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float seg(vec2 p, vec2 a, vec2 b) { vec2 d = b - a; return length(p - a - d * clamp(dot(p - a, d) / dot(d, d), 0.0, 1.0)); }
float sign_(vec2 k, vec2 f, float e) {              // one sign of the writing, in a square from 0 to 1: more than 0 is ink. Rings, forks, steps and dots, each on its own
	float r = h(k), s = h(k + 3.1), t = h(k + 7.7); if (r < 0.16) return 0.0; vec2 p = f - 0.5; if (t > 0.5) p.x = -p.x; float d;
	if (s < 0.22) d = min(abs(length(p) - 0.25), length(p) - 0.03); else if (s < 0.42) d = min(seg(p, vec2(0.0, -0.32), vec2(0.0, 0.05)), min(seg(p, vec2(0.0, 0.05), vec2(-0.22, 0.32)), seg(p, vec2(0.0, 0.05), vec2(0.22, 0.32)))); else if (s < 0.62) d = min(abs(max(abs(p.x), abs(p.y)) - 0.24), t < 0.3 ? seg(p, vec2(-0.24), vec2(0.24)) : 9.0); else if (s < 0.80) d = min(seg(p, vec2(-0.24, -0.3), vec2(-0.24, 0.3)), min(seg(p, vec2(-0.24, 0.0), vec2(0.22, 0.0)), seg(p, vec2(0.22, 0.0), vec2(0.22, 0.3)))); else d = min(abs(abs(p.x) + abs(p.y) - 0.30), length(p) - 0.04);
	return mix(1.0 - smoothstep(0.065 - 0.4 * min(e, 0.1), 0.065 + 0.5 * e, d), 0.30, smoothstep(0.25, 0.7, e));
}
void vertex() { o = VERTEX; who = floor(MODEL_MATRIX[3].x * 0.7) + floor(MODEL_MATRIX[3].z); }
void fragment() {
	bool lone = loose > 0.5; vec2 p = lone ? vec2(o.x + 10.0, (loose > 1.5 ? sign(o.z) * (min(abs(o.z), 4.8) + max(0.0, 0.8 - o.y)) : o.z) + 14.0) : vec2(abs(o.x), o.y); if (lone) p.y = 28.0 - p.y; vec3 paper = vec3(0.97, 0.89, 0.70), inkc = vec3(0.13, 0.11, 0.26), gold = vec3(0.93, 0.62, 0.18), red = vec3(0.76, 0.22, 0.20), blue = vec3(0.12, 0.34, 0.60), c = paper; float shine = 0.0;
	vec2 size = lone ? vec2(20.0, 28.0) : vec2(132.0, 196.0); float line = lone ? 1.7 : 5.6; vec2 m = lone ? vec2(2.0) : vec2(13.0, 14.0);
	c = mix(c, vec3(0.90, 0.78, 0.56), step(min(min(p.x, size.x - p.x), min(p.y, size.y - p.y)), line * 0.45)); float side = lone ? 0.0 : sign(o.x);
	vec2 e = min(p - m * 0.72, size - m * 0.72 - p); float b = min(e.x, e.y); if (!lone) { c = mix(c, blue, step(abs(b - 1.0), 1.4)); c = mix(c, gold, step(abs(b - 1.0), 0.55)); }
	bool text = p.x > m.x && p.x < size.x - m.x && p.y > m.y && p.y < size.y - m.y; bool art = false;
	if (side < 0.0) {                      // the wheel
		vec2 v = p - vec2(67.0, 112.0); float r = length(v), a = atan(v.x, v.y); if (r < 50.0) {
			art = true; c = paper; c = mix(c, blue, step(abs(r - 46.5), 1.6)); c = mix(c, gold, step(abs(r - 44.0), 0.5) + step(abs(r - 49.0), 0.4)); if (r < 43.5) { float ray = abs(fract(a * 20.0 / 6.2832) - 0.5); c = mix(vec3(0.16, 0.24, 0.48), vec3(0.20, 0.32, 0.58), step(0.25, ray)); c = mix(c, gold, step(r, 13.0 + 9.0 * step(0.30, abs(fract(a * 10.0 / 6.2832) - 0.5)))); c = mix(c, paper, step(r, 11.5)); c = mix(c, inkc, step(length(v), 6.5)); c = mix(c, vec3(1.0, 0.86, 0.46), step(length(v), 3.0)); }
			float k = (floor(a * 10.0 / 6.2832) + 0.5) * 0.62832; vec2 u = v - 33.0 * vec2(sin(k), cos(k)); float q = length(u); c = mix(c, paper, step(q, 6.6)); c = mix(c, gold, step(q, 5.8)); if (q < 4.6) { c = vec3(1.0, 0.90, 0.56); shine = 0.55; } if (r < 11.5) shine = r < 3.0 ? 0.6 : 0.0;
		}
	} else if (side > 0.0) {                // the town
		vec2 v = p - vec2(15.0, 20.0); if (v.x > 0.0 && v.x < 104.0 && v.y > 0.0 && v.y < 74.0) {
			art = true; c = mix(vec3(0.94, 0.60, 0.34), vec3(0.18, 0.24, 0.50), smoothstep(16.0, 46.0, v.y)); c = mix(c, vec3(1.0, 0.92, 0.66), step(0.93, h(floor(v / 2.2))) * step(40.0, v.y) * step(length(fract(v / 2.2) - 0.5), 0.3)); vec2 w = vec2(abs(v.x - 52.0), v.y);
			if (w.x < 24.0 && w.y < 58.0 - 4.0 * sin(w.x * 0.13)) { c = paper; c = mix(c, inkc, step(0.55, fract(w.y * 0.33)) * step(2.5, w.x) * step(w.x, 21.0) * step(0.2, h(floor(w * vec2(0.7, 0.33))))); c = mix(c, inkc, step(w.x, 1.2)); shine = 0.25; }
			float i = floor(v.x / 6.5), x = fract(v.x / 6.5) - 0.5, t = 9.0 + 13.0 * h(vec2(i, 4.0)); bool dome = h(vec2(i, 9.0)) > 0.55; float top = t + (dome ? 6.0 * sqrt(max(0.0, 0.18 - x * x)) * 2.2 : 0.0); if (h(vec2(i, 2.0)) > 0.8) { top = abs(x) < 0.18 ? 40.0 : t; } if (v.y < top) { c = mix(vec3(0.66, 0.38, 0.30), vec3(0.84, 0.56, 0.36), h(vec2(i, 1.0))); if (dome && v.y > t) c = vec3(0.14, 0.52, 0.54); vec2 g = vec2(x * 3.0, v.y / 3.4); c = mix(c, vec3(1.0, 0.86, 0.48), step(length(fract(g) - 0.5), 0.26) * step(0.5, h(floor(g) + i)) * step(v.y, t)); } if (abs(v.x - 52.0) < 4.0 * (1.0 - v.y / 30.0) && v.y < 24.0) c = inkc;
			float f = min(min(v.x, 104.0 - v.x), min(v.y, 74.0 - v.y)); c = mix(c, gold, step(f, 1.6));
		}
		vec2 u = p - vec2(14.0, 152.0); if (u.x > 0.0 && u.x < 28.0 && u.y > 0.0 && u.y < 28.0) { art = true; float f = min(min(u.x, 28.0 - u.x), min(u.y, 28.0 - u.y)); c = mix(red, gold, step(f, 1.8)); float g = sign_(vec2(6.0, 14.0), (u - 3.0) / 22.0, 0.02); if (f > 2.6) c = mix(c, vec3(1.0, 0.92, 0.70), g); }
	}
	if (text && !art) { vec2 q = p / vec2(line * 0.78, line), k = floor(q) + side * 40.0 + who; float s = sign_(k, fract(q), fwidth(q.x) + fwidth(q.y)); vec3 t = mix(inkc, red, step(0.94, h(vec2(k.y, 2.0)))); float on = step(0.82, h(floor(k / vec2(5.0, 1.0)) + floor(TIME * 0.25 + 9.0 * h(k.yy)))) * (lone ? 0.6 : 1.0); t = mix(t, gold, step(0.1, on)); c = mix(c, t, s); shine = max(shine, s * on * 0.8); }
	ALBEDO = c; EMISSION = c * mix(vec3(0.60, 0.55, 0.72), vec3(1.25, 1.05, 0.75), shine);
}
void light() { if (LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT += vec3(0.50, 0.42, 0.26) * smoothstep(0.35, 0.65, ATTENUATION) * smoothstep(-0.02, 0.06, dot(NORMAL, LIGHT)) * LIGHT_COLOR / PI; else DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.6; }
