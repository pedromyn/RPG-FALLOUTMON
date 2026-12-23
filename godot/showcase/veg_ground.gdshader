// The ground of Las Vegas at night: a wet road that mirrors the neon, pavements of pink stone, drifts of coins, tiles round the pools and desert behind.
// COLOR says how far inside each kind a place is: r road, g pavement, b coins, a tiles. 0.5 is the edge, and 0.1 is a metre.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
varying vec3 w;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
vec3 hue(float k) { k = fract(k); if (k < 0.25) { return vec3(1.0, 0.10, 0.50); } if (k < 0.5) { return vec3(0.08, 0.72, 1.0); } if (k < 0.75) { return vec3(1.0, 0.55, 0.10); } return vec3(0.55, 0.16, 1.0); }
void vertex() { w = VERTEX; }
void fragment() {
	float n = n2(w.xz * 0.12), rag = (n2(w.xz * 1.3) - 0.5) * 0.08; vec3 c = mix(vec3(0.24, 0.12, 0.26), vec3(0.34, 0.17, 0.28), step(0.5, n2(w.xz * vec2(0.05, 0.3) + n * 2.0))), glow = vec3(0.0);
	vec2 g = w.xz / 2.2, f = fract(g); float gap = step(min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y)), 0.02); float paved = step(0.5, COLOR.g); c = mix(c, mix(mix(vec3(0.42, 0.24, 0.42), vec3(0.50, 0.28, 0.44), step(0.5, h(floor(g)))), vec3(0.22, 0.12, 0.28), gap), paved);
	vec2 t = floor(w.xz * 1.4), q = fract(w.xz * 1.4); float tiled = step(0.5, COLOR.a); c = mix(c, mix(mix(vec3(0.20, 0.42, 0.58), vec3(0.74, 0.66, 0.78), step(0.5, mod(t.x + t.y, 2.0))), vec3(0.16, 0.16, 0.34), step(min(min(q.x, 1.0 - q.x), min(q.y, 1.0 - q.y)), 0.03)), tiled);
	float road = step(0.5, COLOR.r); vec3 tar = mix(vec3(0.075, 0.06, 0.15), vec3(0.10, 0.08, 0.19), step(0.5, n2(w.xz * 0.6))); float line = step(abs(w.x), 0.14) + step(abs(abs(w.x) - 6.2), 0.12) * step(0.45, fract(w.z / 7.0)) + step(abs(abs(w.x) - 12.0), 0.10); tar = mix(tar, vec3(0.95, 0.72, 0.30), clamp(line, 0.0, 1.0) * step(0.25, n2(w.xz * 2.0)));
	c = mix(c, tar, road); float wet = step(0.40, n2(w.xz * vec2(0.22, 0.10) + 3.0)) * max(road, paved * 0.45);      // puddles hold long streaks of the signs
	float across = w.x * 0.10 + 0.6 * n2(vec2(w.x * 0.7, w.z * 0.05)), streak = smoothstep(0.42, 0.72, n2(vec2(w.x * 1.7, w.z * 0.10 + 0.3 * sin(w.z * 1.8 + TIME)))); glow += hue(across + floor(w.z / 26.0) * 0.25) * streak * wet * 0.62;
	vec2 cg = w.xz * 1.15; vec2 ci = floor(cg); float best = 9.0, own = 0.0; for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) { vec2 k = ci + vec2(float(x), float(y)); float r = length(cg - k - 0.25 - 0.5 * vec2(h(k), h(k + 7.0))) + 0.05 * h(k + 2.0); if (r < best) { best = r; own = h(k + 11.0); } }
	float coins = step(0.5, COLOR.b + rag); vec3 gold = mix(vec3(0.78, 0.42, 0.08), vec3(1.0, 0.74, 0.18), step(best, 0.46) * (0.55 + 0.45 * own)); gold = mix(gold, vec3(1.0, 0.92, 0.55), step(abs(best - 0.36), 0.035)); c = mix(c, gold, coins); glow = mix(glow, gold * (0.20 + 0.9 * step(0.985, fract(own + TIME * 0.07))), coins);
	ALBEDO = c; EMISSION = c * vec3(0.72, 0.62, 1.05) * 0.8 + glow;
}
void light() { if (LIGHT_IS_DIRECTIONAL) { DIFFUSE_LIGHT += vec3(0.8) * step(0.1, dot(NORMAL, LIGHT)) * smoothstep(0.35, 0.65, ATTENUATION) * LIGHT_COLOR / PI; } else { DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI; } }
