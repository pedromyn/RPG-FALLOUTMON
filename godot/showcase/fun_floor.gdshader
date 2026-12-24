// The floor of the temple: a road of slabs down the middle, black still water on both sides, in which the windows of the walls stand upside down. Outside: ash.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
uniform vec4 inside = vec4(-84.0, -340.0, 84.0, 108.0);   // least x and z, greatest x and z
varying vec3 w;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float gothic(vec2 p, float wide, float foot, float top) { float q = abs(p.x) / wide; return step(q, 1.0) * step(foot, p.y) * step(p.y, top + wide * 1.3 * (1.0 - q * q)); }
void fragment() {
	float far = length(VERTEX), near = smoothstep(120.0, 35.0, far), n = n2(w.xz * 0.09) * 0.65 + n2(w.xz * 0.7) * 0.35; vec3 c;
	bool in_ = w.x > inside.x && w.x < inside.z && w.z > inside.y && w.z < inside.w;
	vec2 p = w.xz / vec2(4.4, 3.2); p.x += 0.5 * mod(floor(p.y), 2.0); vec2 f = fract(p); float joint = step(min(min(f.x, 1.0 - f.x) * 4.4, min(f.y, 1.0 - f.y) * 3.2), 0.09);
	c = mix(vec3(0.33, 0.34, 0.37), vec3(0.42, 0.43, 0.455), h(floor(p))); c = mix(c, vec3(0.23, 0.235, 0.265), joint * near); c = mix(c, vec3(0.58, 0.585, 0.60), step(0.66, n));
	if (!in_) { c = mix(vec3(0.50, 0.505, 0.525), vec3(0.60, 0.605, 0.62), step(0.5, n)); c = mix(c, vec3(0.42, 0.425, 0.45), step(0.74, n2(w.xz * vec2(0.05, 0.3)))); }
	else {
		float edge = min(abs(w.x) - 15.5 - 1.6 * step(0.55, h(vec2(floor(w.z / 3.2), sign(w.x)))), min(w.z + 176.0, 84.0 - w.z)); edge = min(edge, 39.0 - abs(w.x)); float wet = step(0.0, edge);
		vec3 v = normalize(w - CAMERA_POSITION_WORLD); vec2 rip = vec2(n2(w.xz * vec2(0.5, 1.3) + TIME * 0.12), n2(w.xz * vec2(0.6, 1.1) - TIME * 0.1)) - 0.5; vec3 r = normalize(vec3(v.x + rip.x * 0.022, -v.y, v.z + rip.y * 0.022));
		float t = (40.0 * sign(r.x) - w.x) / (abs(r.x) < 0.001 ? 0.001 : r.x); vec3 hit = w + r * t; vec3 m = vec3(0.085, 0.09, 0.115);
		float bay = (fract((hit.z) / 36.0) - 0.5) * 36.0; m = mix(m, vec3(0.17, 0.175, 0.21), step(14.4, abs(bay))); m = mix(m, vec3(0.30, 0.31, 0.35), gothic(vec2(bay, hit.y), 12.5, 0.0, 11.0) * 0.8);
		m = mix(m, vec3(0.42, 0.43, 0.47), gothic(vec2((fract(bay / 10.6 + 0.5) - 0.5) * 10.6, hit.y), 4.0, 28.0, 40.0) * step(abs(bay), 15.0)); m = mix(m, vec3(0.50, 0.51, 0.55), gothic(vec2((fract(bay / 7.0 + 0.5) - 0.5) * 7.0, hit.y), 2.5, 56.0, 66.0) * step(abs(bay), 17.0)); m = mix(m, vec3(0.62, 0.63, 0.66), step(80.0, hit.y) * step(abs(bay), 14.4));
		m = mix(m, vec3(0.70, 0.71, 0.73), clamp(t / 420.0, 0.0, 0.62)); m *= 1.0 - 0.3 * step(0.72, n2(w.xz * vec2(0.12, 1.0) + TIME * 0.05));
		c = mix(c, m, wet); c = mix(c, vec3(0.20, 0.205, 0.235), step(-0.35, edge) * (1.0 - wet));
	}
	ALBEDO = c; EMISSION = c * 0.78;
}
void light() { if (LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT += vec3(0.22) * step(0.5, ATTENUATION); else DIFFUSE_LIGHT += floor(min(ATTENUATION, 1.0) * 4.0 + 0.5) / 4.0 * LIGHT_COLOR / PI * 1.5; }
