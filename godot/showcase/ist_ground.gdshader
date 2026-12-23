// The ground of both ages: worn flagstones, sand and grass on the side of the past (-X); plates, dust and seams on the side of what will be.
// COLOR says how far inside each kind a place is: r streets, b the open quays, a bare earth. 0.5 is the edge, and 0.1 is a metre.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
varying vec3 w;
varying vec3 wn;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
vec3 hexes(vec2 p) {                 // which plate, and how far to its seam
	vec2 s = vec2(1.0, 1.7320508), a = mod(p, s) - s * 0.5, b = mod(p - s * 0.5, s) - s * 0.5, g = dot(a, a) < dot(b, b) ? a : b; vec2 q = abs(g); return vec3(p - g, 0.5 - max(q.x, dot(q, vec2(0.5, 0.8660254))));
}
void vertex() { w = VERTEX; wn = NORMAL; }
void fragment() {
	float n = n2(w.xz * 0.30) * 0.6 + n2(w.xz * 1.5) * 0.4, rag = (n2(w.xz * 0.9) - 0.5) * 0.16, paved = step(0.5, max(COLOR.r, COLOR.b) + rag), far = smoothstep(70.0, 40.0, length(VERTEX)), steep = smoothstep(0.80, 0.70, normalize(wn).y); vec3 c;
	if (w.x < 0.0) {
		c = mix(vec3(0.80, 0.62, 0.40), vec3(0.88, 0.71, 0.48), step(0.46, n)); c = mix(c, vec3(0.50, 0.56, 0.26), step(0.56, n2(w.xz * 0.16 + 5.0) * 0.7 + n * 0.3));
		vec2 p = w.xz * vec2(0.55, 0.85); p.x += 0.5 * mod(floor(p.y), 2.0) + 0.10 * n; vec2 f = fract(p), id = floor(p); float seam = min(min(f.x, 1.0 - f.x) / 0.55, min(f.y, 1.0 - f.y) / 0.85); vec3 flag = mix(vec3(0.78, 0.60, 0.42), vec3(0.93, 0.77, 0.55), h(id)); flag = mix(flag, vec3(0.54, 0.40, 0.32), smoothstep(0.07, 0.04, seam) * far); flag = mix(flag, vec3(0.46, 0.54, 0.26), step(0.60, n2(w.xz * 0.5 + 2.0)) * step(0.62, n2(w.xz * 2.2))); c = mix(c, flag, paved * step(0.10, h(id + 3.0)));
		float layer = w.y * 0.30 + 0.5 * n2(w.xz * 0.12) + 0.12 * n; vec3 cliff = mix(vec3(0.60, 0.38, 0.30), vec3(0.82, 0.58, 0.40), h(vec2(floor(layer), 3.0))); cliff = mix(cliff, vec3(0.42, 0.25, 0.27), smoothstep(0.10, 0.06, fract(layer))); c = mix(c, cliff, steep);
	} else {
		c = mix(vec3(0.42, 0.50, 0.58), vec3(0.50, 0.58, 0.66), step(0.48, n));
		vec3 q = hexes(w.xz * 0.42); vec3 plate_ = mix(vec3(0.70, 0.78, 0.86), vec3(0.90, 0.94, 0.98), h(q.xy + 0.37)); plate_ = mix(plate_, vec3(0.24, 0.32, 0.44), smoothstep(0.055, 0.035, q.z) * far); plate_ = mix(plate_, vec3(0.20, 0.28, 0.40), step(0.90, h(floor(q.xy * 4.0 + 0.5) + 5.0))); c = mix(c, plate_, paved);
		vec2 v = vec2((w.z + w.x * 0.4) * 0.22, w.y * 0.34); vec2 id = floor(v); v.x += h(vec2(id.y, 1.0)) * 0.8; id = floor(v); vec2 f = fract(v); vec3 cliff = mix(vec3(0.20, 0.27, 0.40), vec3(0.36, 0.45, 0.58), h(id)); cliff = mix(cliff, vec3(0.78, 0.86, 0.93), step(0.90, h(id + 7.0))); cliff = mix(cliff, vec3(0.12, 0.16, 0.27), step(min(f.x / 0.22, f.y / 0.34), 0.14)); c = mix(c, cliff, steep);
	}
	c = mix(c, vec3(0.10, 0.07, 0.17), smoothstep(-8.0, -62.0, w.y) * 0.85);
	ALBEDO = c; EMISSION = c * (w.x < 0.0 ? vec3(0.58, 0.45, 0.50) : vec3(0.44, 0.51, 0.66));
}
void light() { if (LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT += vec3(0.52) * smoothstep(0.35, 0.65, ATTENUATION) * smoothstep(-0.02, 0.12, dot(NORMAL, LIGHT)) * LIGHT_COLOR / PI; else DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.6; }
