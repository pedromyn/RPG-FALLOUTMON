// Stone streets, moss and grass, and the raked sand of the garden: rings around the pagoda, and around every stone and house that stands in it.
// COLOR says how far inside each kind a place is: r streets, g sand. 0.5 is the edge, and 0.1 is a metre.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
uniform vec3 isles[40];
uniform int many = 0;
uniform vec2 heart;
varying vec3 w;
varying vec3 wn;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float seams(vec2 p) {
	vec2 i = floor(p), f = fract(p); float a = 8.0, b = 8.0;
	for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) { vec2 g = vec2(float(x), float(y)), o = vec2(h(i + g), h(i + g + 17.3)); float d = length(g + o - f); if (d < a) { b = a; a = d; } else if (d < b) { b = d; } }
	return b - a;
}
void vertex() { w = VERTEX; wn = NORMAL; }
void fragment() {
	float n = n2(w.xz * 0.30) * 0.6 + n2(w.xz * 1.5) * 0.4, rag = (n2(w.xz * 0.9) - 0.5) * 0.14, far = length(VERTEX), near = smoothstep(75.0, 35.0, far); vec3 c = mix(vec3(0.52, 0.60, 0.26), vec3(0.64, 0.68, 0.30), step(0.5, n)); c = mix(c, vec3(0.80, 0.42, 0.22), step(0.60, n2(w.xz * 0.5 + 8.0)) * step(0.45, n2(w.xz * 2.6)));
	vec2 p = w.xz * vec2(0.8, 1.1); p.x += 0.5 * mod(floor(p.y), 2.0); vec2 f = fract(p); float gap = min(min(f.x, 1.0 - f.x) * 1.25, min(f.y, 1.0 - f.y)); vec3 flag = mix(vec3(0.68, 0.61, 0.60), vec3(0.80, 0.73, 0.69), h(floor(p))); flag = mix(flag, vec3(0.50, 0.44, 0.48), smoothstep(0.08, 0.05, gap) * near);
	float gold = smoothstep(0.016, 0.012, seams(w.xz * 0.075)) * smoothstep(75.0, 10.0, w.z); flag = mix(flag, vec3(1.0, 0.72, 0.22), gold); float street = step(0.5, COLOR.r + rag * 0.4); c = mix(c, flag, street);
	float sand = step(0.5, COLOR.g + rag * 0.6); float line = length(w.xz - heart), best = 0.0;
	for (int i = 0; i < many; i++) { float d = length(w.xz - isles[i].xy); if (d < isles[i].z + 4.0 && isles[i].z + 4.0 - d > best) { best = isles[i].z + 4.0 - d; line = d; } }
	float q = abs(fract(line / 0.95) - 0.5) * 2.0, wide = abs(fract(line / 7.6) - 0.5) * 2.0, soft = smoothstep(130.0, 50.0, far); vec3 dune = mix(vec3(0.98, 0.92, 0.81), vec3(0.92, 0.84, 0.76), step(0.5, wide)); dune = mix(dune, vec3(0.74, 0.68, 0.72), smoothstep(0.50, 0.40, q) * soft * 0.9); dune = mix(dune, vec3(0.70, 0.64, 0.72), smoothstep(0.55, 0.35, best) * step(0.001, best)); c = mix(c, dune, sand);
	float steep = smoothstep(0.62, 0.55, normalize(wn).y); c = mix(c, vec3(0.56, 0.52, 0.56), steep);
	ALBEDO = c; EMISSION = c * vec3(0.62, 0.56, 0.70); if (gold * street * (1.0 - sand) > 0.5) EMISSION = c * 0.95;
}
void light() {
	if (LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT += vec3(0.42, 0.42, 0.32) * smoothstep(0.35, 0.65, ATTENUATION) * smoothstep(-0.02, 0.12, dot(NORMAL, LIGHT)) * LIGHT_COLOR / PI;
	else DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.6;
}
