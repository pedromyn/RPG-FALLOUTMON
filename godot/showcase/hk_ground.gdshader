// The landing: grey slabs with a square laid in it, cut in smaller squares, one of them gold and out of its place.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
varying vec3 w;
varying vec3 wn;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = NORMAL; }
void fragment() {
	bool up = wn.y > 0.5; float near = smoothstep(90.0, 40.0, length(VERTEX)); vec2 p = up ? w.xz * 0.6 : vec2(w.x + w.z, w.y) * vec2(0.5, 1.1); p.x += 0.5 * mod(floor(p.y), 2.0); vec2 f = fract(p); vec3 c = mix(vec3(0.70, 0.72, 0.65), vec3(0.79, 0.80, 0.72), h(floor(p)));
	if (up) {
		vec2 q = w.xz - vec2(0.0, -21.0), k = floor(q / 6.0 + 2.5), e = abs(fract(q / 6.0 + 2.5) - 0.5); float r = max(abs(q.x), abs(q.y));
		if (r < 15.0) { c = mix(c, vec3(0.20, 0.50, 0.46), step(h(k + 3.0), 0.42)); c = mix(c, vec3(0.74, 0.28, 0.24), step(0.80, h(k + 3.0))); c = mix(c, vec3(0.94, 0.70, 0.28), step(0.44, max(e.x, e.y))); }
		c = mix(c, vec3(0.20, 0.50, 0.46), step(abs(r - 17.0), 0.7)); c = mix(c, vec3(0.94, 0.70, 0.28), step(max(abs(q.x - 21.0), abs(q.y - 3.0)), 2.6));
	}
	c = mix(c, vec3(0.42, 0.44, 0.44), smoothstep(0.045, 0.025, min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y))) * near);
	ALBEDO = c; EMISSION = c * vec3(0.55, 0.60, 0.72);
}
void light() { if (LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT += vec3(0.48, 0.44, 0.30) * smoothstep(0.35, 0.65, ATTENUATION) * step(0.05, dot(NORMAL, LIGHT)) * LIGHT_COLOR / PI; else DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.6; }
