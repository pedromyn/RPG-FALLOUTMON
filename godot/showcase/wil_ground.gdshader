// Streets of blue slabs with moss in the joints, and pools of light where drops of the willow landed.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
uniform vec3 square = vec3(0.0, 0.0, 60.0);     // middle and radius
uniform vec3 tree = vec3(0.0, 0.0, -190.0);
varying vec3 w;
varying vec3 nw;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; nw = NORMAL; }
void fragment() {
	float far = length(VERTEX), near = smoothstep(110.0, 35.0, far); vec3 c; bool up = nw.y > 0.6; vec2 s = w.xz - square.xy; float r = length(s), a = atan(s.x, s.y); vec2 p = w.xz / vec2(2.4, 1.7);
	if (up && r < square.z) p = vec2(a * floor(r / 2.4 + 0.5) * 0.95, r / 2.4); if (!up) p = vec2(atan(w.x - tree.x, w.z - tree.z) * 60.0, w.y / 1.3);
	p.x += 0.5 * mod(floor(p.y), 2.0); vec2 f = fract(p); c = mix(vec3(0.20, 0.32, 0.46), vec3(0.27, 0.40, 0.54), h(floor(p))); vec2 g = up ? w.xz : vec2(p.x * 2.4, w.y); float m = n2(g * 0.35); c = mix(c, vec3(0.10, 0.20, 0.32), step(min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y)), 0.05) * near); c = mix(c, mix(vec3(0.10, 0.34, 0.34), vec3(0.15, 0.44, 0.38), step(0.5, n2(g * 2.0))), step(0.72, m + 0.10 * n2(g * 3.0)));
	if (!up) c *= 0.72; float hot = 0.0;
	if (up && r < square.z) { hot = step(abs(r - square.z * 0.80), 0.28) + step(abs(r - square.z * 0.36), 0.22) + step(abs(sin(a * 6.0)) * r, 0.24) * step(square.z * 0.36, r) * step(r, square.z * 0.80); }
	vec2 u = w.xz / 8.0, i = floor(u); vec2 e = (fract(u) - 0.5 - 0.4 * (vec2(h(i), h(i + 5.0)) - 0.5)) * 8.0; float pool = up && r > square.z ? step(0.72, h(i + 3.0)) : 0.0; float l = length(e) + 0.5 * n2(w.xz * 1.6); c = mix(c, c * 1.5 + vec3(0.12, 0.10, 0.02), pool * step(l, 2.0)); hot = max(hot, pool * step(l, 0.95));
	c = mix(c, vec3(1.0, 0.80, 0.42), min(hot, 1.0) * 0.9); ALBEDO = c; EMISSION = c * mix(vec3(0.62, 0.68, 0.82), vec3(1.15), min(hot, 1.0));
}
void light() { if (LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT += vec3(0.30, 0.34, 0.40) * smoothstep(0.35, 0.65, ATTENUATION) * max(NORMAL.y, 0.6) / PI * 1.6; else DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI; }
