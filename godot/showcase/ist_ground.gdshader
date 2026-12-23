// The ground of both ages: cobbles, earth and grass in the medieval town (-X); wet asphalt that mirrors the signs in the town of steel.
// COLOR says how far inside each kind a place is: r streets, b the open quays, a bare earth. 0.5 is the edge, and 0.1 is a metre.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
varying vec3 w;
varying vec3 wn;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { w = VERTEX; wn = NORMAL; }
void fragment() {
	float n = n2(w.xz * 0.30) * 0.6 + n2(w.xz * 1.5) * 0.4, rag = (n2(w.xz * 0.9) - 0.5) * 0.16, paved = step(0.5, max(COLOR.r, COLOR.b) + rag), far = smoothstep(70.0, 40.0, length(VERTEX)), steep = smoothstep(0.80, 0.70, normalize(wn).y); vec3 c;
	if (w.x < 0.0) {
		c = mix(vec3(0.60, 0.56, 0.28), vec3(0.70, 0.64, 0.33), step(0.48, n)); c = mix(c, vec3(0.66, 0.50, 0.36), step(0.62, n2(w.xz * 0.14 + 5.0)));
		vec2 p = w.xz * vec2(0.95, 1.25); p.x += 0.5 * mod(floor(p.y), 2.0) + 0.14 * n; vec2 f = fract(p), id = floor(p); float seam = min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y)); vec3 flag = mix(vec3(0.62, 0.54, 0.48), vec3(0.78, 0.69, 0.59), h(id)); flag = mix(flag, vec3(0.44, 0.37, 0.36), smoothstep(0.10, 0.06, seam) * far); flag = mix(flag, vec3(0.54, 0.56, 0.28), step(0.62, n2(w.xz * 0.4 + 2.0)) * step(0.50, n2(w.xz * 2.2))); c = mix(c, flag, paved);
		float layer = w.y * 0.26 + 0.9 * n2(w.xz * 0.10) + 0.25 * n; vec3 cliff = mix(vec3(0.46, 0.36, 0.36), vec3(0.64, 0.51, 0.44), h(vec2(floor(layer), 3.0))); cliff = mix(cliff, vec3(0.34, 0.26, 0.30), smoothstep(0.09, 0.05, fract(layer))); c = mix(c, cliff, steep);
	} else {
		c = mix(vec3(0.09, 0.09, 0.17), vec3(0.12, 0.12, 0.21), step(0.48, n)); vec2 f = fract(w.xz / 7.0); c = mix(c, vec3(0.05, 0.05, 0.11), step(min(f.x, f.y), 0.018) * paved);
		float pool = smoothstep(0.545, 0.56, n2(w.xz * 0.13 + 3.0) * 0.7 + n * 0.3) * (1.0 - steep), wave = n2(w.xz * vec2(0.10, 0.10) + 11.0), line = n2(vec2(w.x * 0.25 + 40.0, w.z * 1.8)); vec3 mirror = mix(vec3(0.10, 0.07, 0.24), mix(vec3(0.90, 0.16, 0.50), vec3(0.14, 0.66, 0.78), step(0.5, wave)), step(0.56, line) * 0.75); c = mix(c, mirror, pool);
		vec2 v = vec2((w.z + w.x * 0.4) * 0.12, w.y * 0.20); vec2 id = floor(v); v.x += h(vec2(id.y, 1.0)) * 0.8; id = floor(v); f = fract(v); vec3 cliff = mix(vec3(0.08, 0.08, 0.16), vec3(0.13, 0.12, 0.23), h(id)); cliff = mix(cliff, vec3(0.05, 0.04, 0.10), step(min(f.x / 0.12, f.y / 0.20), 0.25)); c = mix(c, cliff, steep);
	}
	c = mix(c, vec3(0.10, 0.07, 0.17), smoothstep(-8.0, -62.0, w.y) * 0.85);
	ALBEDO = c; EMISSION = c * (w.x < 0.0 ? vec3(0.56, 0.44, 0.52) : vec3(0.92, 0.88, 1.10));
}
void light() { if (LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT += (w.x < 0.0 ? step(LIGHT_COLOR.b, LIGHT_COLOR.r) : step(LIGHT_COLOR.r, LIGHT_COLOR.b)) * vec3(0.62) * smoothstep(0.35, 0.65, ATTENUATION) * smoothstep(-0.02, 0.12, dot(NORMAL, LIGHT)) * LIGHT_COLOR / PI; else DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.6; }
