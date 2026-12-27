// The air at the brink, where the three last fights are. mood: 0 half morning and half night, 1 grey that runs down like ink, 2 a last evening whose sky is breaking. From 3 on the places of pocket.gd: 3 a house that is being forgotten, 4 space, 5 a sky of feathers, 6 before the last door, 7 a story with holes in it, 8 a red hunger, 9 darkness, 10 every magic at once.
uniform int mood = 0;
float b_h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float b_n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(b_h(i), b_h(i + vec2(1, 0)), f.x), mix(b_h(i + vec2(0, 1)), b_h(i + vec2(1, 1)), f.x), f.y); }
float b_f(vec2 p) { return b_n(p) * 0.55 + b_n(p * 2.1 + 3.0) * 0.28 + b_n(p * 4.3 + 7.0) * 0.17; }
float b_stars(vec2 q, float many, float size) {
	vec2 c = floor(q * many); vec2 at = vec2(b_h(c), b_h(c + 19.0)) * 0.7 + 0.15; float r = b_h(c + 41.0);
	return step(0.62, r) * (1.0 - smoothstep(size * r * 0.5, size * r, length(fract(q * many) - at)));
}
// How far a direction lies on the side of the night; the border between the halves is ragged.
float b_night(vec3 d, float time) { return smoothstep(-0.05, 0.05, d.x + (b_f(d.xz / (max(d.y, 0.0) + 0.35) * 2.0 + time * 0.01) - 0.5) * 0.34 * smoothstep(0.0, 0.10, d.y)); }
// distance to the edges of cells, and which cell
vec3 b_cells(vec2 g) {
	vec2 i = floor(g); float n1 = 9.0; float n2 = 9.0; vec2 cell = vec2(0.0);
	for (int u = -1; u <= 1; u++) { for (int v = -1; v <= 1; v++) { vec2 k = i + vec2(float(u), float(v)); float l = length(g - k - vec2(b_h(k), b_h(k + 17.0)) * 0.9); if (l < n1) { n2 = n1; n1 = l; cell = k; } else if (l < n2) { n2 = l; } } }
	return vec3(n2 - n1, cell);
}
vec3 b_place(float y, vec2 q, float a, float time) {
	if (mood == 3) {                                 // drawings of the same rooms, and most of them have been rubbed out
		vec3 c = mix(vec3(0.95, 0.94, 0.91), vec3(0.80, 0.80, 0.85), smoothstep(0.0, 0.9, y));
		vec2 g = vec2(a * 5.0, y * 7.0); vec2 k = floor(g); vec2 f = fract(g); float own = b_h(k);
		float wall = step(min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y)), 0.012);
		vec2 w = abs(f - 0.5); float pane = step(max(w.x - 0.17, w.y - 0.24), 0.0) * step(-0.018, max(w.x - 0.17, w.y - 0.24)); pane = max(pane, step(w.x, 0.17) * step(w.y, 0.24) * max(step(w.x, 0.007), step(w.y, 0.010)));
		float left = smoothstep(0.42, 0.56, b_f(g * 0.6 + time * 0.03)) * (1.0 - smoothstep(0.55, 0.85, y));
		c = mix(c, vec3(0.44, 0.45, 0.54), max(wall, pane * step(0.35, own)) * left * 0.75);
		return mix(c, vec3(0.98, 0.80, 0.48), step(0.90, own) * step(w.x, 0.16) * step(w.y, 0.23) * left * 0.7);
	}
	if (mood == 4) {
		vec3 c = mix(vec3(0.20, 0.15, 0.36), vec3(0.045, 0.035, 0.12), smoothstep(0.0, 0.5, y));
		float n = b_f(q * 1.4 + 8.0); c = mix(c, vec3(0.26, 0.15, 0.36), step(0.58, n) * 0.6); c = mix(c, vec3(0.44, 0.24, 0.40), step(0.66, n) * 0.5);
		return c + (b_stars(q, 13.0, 0.11) + 0.6 * b_stars(q + 4.0, 29.0, 0.12)) * vec3(1.0, 0.92, 0.78);
	}
	if (mood == 5) {                                 // rows of feathers, each lying over the next
		float row = y * 9.0; vec3 c = vec3(0.72, 0.86, 1.0);
		for (int k = 1; k >= 0; k--) {
			float r = floor(row) + float(k); float x = a * 9.0 + 0.5 * mod(r, 2.0) + 0.02 * sin(time * 0.7 + r); float cx = floor(x); vec2 f = vec2(fract(x) - 0.5, row - r);
			float edge = -0.55 + 1.9 * f.x * f.x; float on = step(edge, f.y); float own = b_h(vec2(cx, r));
			vec3 e = mix(vec3(0.74, 0.86, 1.0), vec3(0.99, 0.985, 1.0), own * 0.6 + 0.4 * step(0.0, f.x)); e = mix(e, vec3(0.97, 0.86, 0.66), step(0.86, own) * 0.5);
			e *= mix(0.80, 1.0, smoothstep(edge, edge + 0.10, f.y)); e = mix(e, vec3(0.56, 0.68, 0.92), step(abs(f.x), 0.018) * 0.7);
			c = mix(c, e, on);
		}
		return mix(vec3(1.0, 0.95, 0.80), c, smoothstep(0.0, 0.14, y));
	}
	if (mood == 6) {
		vec3 c = mix(vec3(0.72, 0.96, 0.88), vec3(0.24, 0.52, 0.60), smoothstep(0.0, 0.16, y)); c = mix(c, vec3(0.07, 0.13, 0.26), smoothstep(0.12, 0.70, y));
		vec2 g = q * 1.6; float turn = 0.5 * sin(time * 0.05); g = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn))) * g;
		for (int k = 0; k < 3; k++) { vec2 e = abs(fract(g * (1.0 + 0.62 * float(k)) + 0.13 * float(k) * time * 0.1) - 0.5); c = mix(c, vec3(0.58, 0.98, 0.88), step(0.488 - 0.004 * float(k), max(e.x, e.y)) * (0.42 - 0.12 * float(k)) * smoothstep(0.10, 0.30, y)); }
		return c + b_stars(q, 18.0, 0.09) * vec3(0.9, 1.0, 0.96) * smoothstep(0.2, 0.5, y);
	}
	if (mood == 7) {                                 // the sky of a story, and the holes in it
		vec3 c = mix(vec3(1.0, 0.84, 0.70), vec3(0.96, 0.58, 0.60), smoothstep(0.0, 0.18, y)); c = mix(c, vec3(0.56, 0.32, 0.56), smoothstep(0.16, 0.80, y));
		c = mix(c, vec3(1.0, 0.80, 0.74), step(0.57, b_f(q * vec2(1.0, 2.1) + time * 0.01)) * 0.55);
		float rent = abs(b_n(q * 1.7 + 5.0) + 0.22 * b_n(q * 9.0) - 0.62); float hole = (1.0 - step(0.034, rent)) * smoothstep(0.10, 0.22, y);
		c = mix(c, vec3(1.0, 0.95, 0.82), (1.0 - step(0.044, rent)) * smoothstep(0.10, 0.22, y));
		return mix(c, vec3(0.05, 0.03, 0.12) + b_stars(q, 22.0, 0.13) * vec3(1.0, 0.92, 0.9), hole);
	}
	if (mood == 8) {
		float n = b_f(q * vec2(1.0, 2.4) + time * 0.014);
		vec3 c = mix(vec3(0.86, 0.28, 0.22), vec3(0.42, 0.09, 0.16), smoothstep(0.0, 0.20, y)); c = mix(c, vec3(0.13, 0.03, 0.08), smoothstep(0.15, 0.75, y));
		c = mix(c, c * 0.55, step(0.52, n)); return mix(c, c * 0.6 + vec3(0.12, 0.0, 0.0), step(0.62, n));
	}
	if (mood == 9) {                                 // the last light lies on the horizon and does not come up
		vec3 c = mix(vec3(0.98, 0.62, 0.36), vec3(0.50, 0.34, 0.58), smoothstep(0.0, 0.05, y)); c = mix(c, vec3(0.20, 0.17, 0.38), smoothstep(0.03, 0.20, y)); c = mix(c, vec3(0.07, 0.06, 0.15), smoothstep(0.15, 0.7, y));
		float n = b_f(q * vec2(0.8, 2.0) + time * 0.010); return mix(c, c * 0.62, step(0.52, n));
	}
	vec3 c = mix(vec3(0.44, 0.32, 0.78), vec3(0.13, 0.09, 0.30), smoothstep(0.0, 0.30, y)); c = mix(c, vec3(0.05, 0.04, 0.14), smoothstep(0.28, 0.85, y));
	c += b_stars(q, 15.0, 0.11) * vec3(0.95, 0.92, 1.0) * smoothstep(0.1, 0.3, y);
	for (int k = 0; k < 4; k++) {                    // a curtain of light for each magic
		float f = float(k); float at = 0.20 + 0.11 * f + 0.10 * (b_n(vec2(a * 1.6 + f * 7.0, time * 0.08 + f)) - 0.5) + 0.03 * sin(a * 5.0 + time * 0.3 + f * 2.0);
		vec3 tint = k == 0 ? vec3(1.0, 0.42, 0.23) : (k == 1 ? vec3(0.25, 0.66, 1.0) : (k == 2 ? vec3(0.44, 0.82, 0.42) : vec3(1.0, 0.82, 0.23)));
		c += tint * smoothstep(0.0, 0.012, y - at) * (1.0 - smoothstep(0.0, 0.16, y - at)) * (0.35 + 0.25 * step(0.5, b_n(vec2(a * 26.0, f))));
	}
	return c;
}
vec3 b_sky(vec3 d, float time) {
	float y = max(d.y, 0.0);
	vec2 q = d.xz / (y + 0.30);
	float a = atan(abs(d.x) < 0.0001 ? 0.0001 : d.x, -d.z);      // straight up it would have no answer, and OpenGL spreads that over the whole picture
	if (mood == 0) {
		float cloud = b_f(q * vec2(1.3, 2.6) + time * 0.006);
		vec3 dawn = mix(vec3(1.0, 0.78, 0.56), vec3(0.98, 0.66, 0.62), smoothstep(0.0, 0.16, y)); dawn = mix(dawn, vec3(0.72, 0.60, 0.80), smoothstep(0.14, 0.60, y));
		dawn = mix(dawn, vec3(1.0, 0.88, 0.76), step(0.56, cloud) * 0.55 * smoothstep(0.02, 0.12, y)); dawn = mix(dawn, vec3(1.0, 0.95, 0.86), step(0.64, cloud) * 0.6);
		vec3 night = mix(vec3(0.36, 0.27, 0.60), vec3(0.17, 0.13, 0.38), smoothstep(0.0, 0.22, y)); night = mix(night, vec3(0.07, 0.055, 0.17), smoothstep(0.18, 0.75, y));
		night = mix(night, vec3(0.27, 0.19, 0.50), step(0.57, cloud) * 0.45); night += (b_stars(q, 14.0, 0.10) + 0.6 * b_stars(q + 4.0, 31.0, 0.12)) * step(cloud, 0.57) * vec3(1.0, 0.95, 0.85);
		float n = b_night(d, time);
		return mix(dawn, night, n) + vec3(1.0, 0.72, 0.34) * smoothstep(0.5, 0.0, abs(n - 0.5)) * 0.5;
	}
	if (mood == 1) {
		float cloud = b_f(q * vec2(0.8, 1.7) + time * 0.008);
		vec3 c = mix(vec3(0.56, 0.52, 0.52), vec3(0.34, 0.32, 0.36), smoothstep(0.0, 0.26, y)); c = mix(c, vec3(0.16, 0.15, 0.19), smoothstep(0.20, 0.80, y));
		c = mix(c, c * 0.72, step(0.50, cloud)); c = mix(c, c * 0.74, step(0.60, cloud));
		float line = floor(a * 46.0); float own = b_h(vec2(line, 3.0));                 // what runs down from it
		float x = abs(fract(a * 46.0 + (b_n(vec2(a * 8.0, y * 9.0)) - 0.5) * 0.5) - 0.5);
		c = mix(c, vec3(0.09, 0.08, 0.11), step(0.80, own) * step(x, 0.05 + 0.13 * b_h(vec2(line, 8.0))) * step(0.10 + 0.5 * b_h(vec2(line, 5.0)), y) * 0.75);
		c = mix(c, vec3(0.95, 0.70, 0.32), smoothstep(0.022, 0.0, abs(y - 0.012 - 0.02 * b_n(vec2(a * 5.0, 1.0)))) * step(0.42, b_n(vec2(a * 3.0, 9.0))) * 0.8);
		return c;
	}
	if (mood > 2) return b_place(y, q, a, time);
	float cloud = b_f(q * vec2(0.9, 2.2) + time * 0.012);
	vec3 c = mix(vec3(0.94, 0.33, 0.20), vec3(0.97, 0.62, 0.46), smoothstep(0.0, 0.07, y)); c = mix(c, vec3(0.90, 0.80, 0.77), smoothstep(0.05, 0.26, y)); c = mix(c, vec3(0.70, 0.62, 0.68), smoothstep(0.30, 0.95, y));
	c = mix(c, vec3(0.99, 0.88, 0.80), step(0.58, cloud) * 0.6);
	vec2 g = q * 2.6; vec2 i = floor(g); float n1 = 9.0; float n2 = 9.0; vec2 cell = vec2(0.0);          // pieces have fallen out of it, and behind them it is night
	for (int u = -1; u <= 1; u++) { for (int v = -1; v <= 1; v++) { vec2 k = i + vec2(float(u), float(v)); float l = length(g - k - vec2(b_h(k), b_h(k + 17.0))); if (l < n1) { n2 = n1; n1 = l; cell = k; } else if (l < n2) { n2 = l; } } }
	float lost = step(0.80 - 0.35 * smoothstep(0.35, 0.95, y), b_h(cell + 5.0)) * smoothstep(0.16, 0.22, y) * step(0.05, n2 - n1);
	vec3 deep = mix(vec3(0.030, 0.024, 0.075), vec3(0.16, 0.05, 0.13), step(0.55, b_f(q * 2.0 + 31.0))) + b_stars(q, 16.0, 0.11) * vec3(1.0, 0.94, 0.85);
	c = mix(c, vec3(0.62, 0.50, 0.55), (1.0 - smoothstep(0.02, 0.05, n2 - n1)) * smoothstep(0.16, 0.30, y) * 0.8);
	return mix(c, deep, lost);
}
