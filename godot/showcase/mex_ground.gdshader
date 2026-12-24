// The causeway and the square: warm slabs with a pattern laid in the middle, and orange petals blown over them.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
varying vec3 w;
varying vec3 wn;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = NORMAL; }
void fragment() {
	bool up = wn.y > 0.5; float near = smoothstep(90.0, 40.0, length(VERTEX)); vec2 p = up ? w.xz * vec2(0.62, 0.62) : vec2(w.x + w.z, w.y) * vec2(0.5, 1.1); p.x += 0.5 * mod(floor(p.y), 2.0); vec2 f = fract(p); vec3 c = mix(vec3(0.88, 0.68, 0.54), vec3(0.96, 0.78, 0.62), h(floor(p)));
	if (up) {
		vec2 q = w.xz - vec2(0.0, -51.0); float r = max(abs(q.x), abs(q.y)), a = abs(q.x) + abs(q.y); if (w.z < -24.0) { c = mix(c, vec3(0.78, 0.34, 0.30), step(abs(r - 21.0), 0.8)); c = mix(c, vec3(0.20, 0.62, 0.62), step(abs(a - 17.0), 0.7)); c = mix(c, vec3(0.78, 0.34, 0.30), step(abs(length(q) - 7.5), 0.6)); c = mix(c, vec3(0.96, 0.70, 0.22), step(length(q), 3.0)); }
		else c = mix(c, vec3(0.78, 0.34, 0.30), step(abs(abs(w.x) - 2.6), 0.22));
	}
	c = mix(c, vec3(0.58, 0.40, 0.42), smoothstep(0.045, 0.025, min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y))) * near);
	if (up) c = mix(c, mix(vec3(1.0, 0.50, 0.06), vec3(1.0, 0.72, 0.14), h(floor(w.xz * 6.0))), step(0.60, n2(w.xz * 0.21 + 2.0)) * step(0.60, n2(w.xz * 4.3)));
	ALBEDO = c; EMISSION = c * vec3(0.64, 0.55, 0.76);
}
void light() { if (LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT += vec3(0.40, 0.44, 0.30) * smoothstep(0.35, 0.65, ATTENUATION) * step(0.05, dot(NORMAL, LIGHT)) * LIGHT_COLOR / PI; else DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.6; }
