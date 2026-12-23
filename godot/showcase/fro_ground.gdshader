// Snow, trodden ways between the houses, and the frozen sea with its cracks. By night: the moon, and the green of the northern lights that wanders over it.
// COLOR says how far inside each kind a place is: r trodden ways, g frozen sea, b violet ice. 0.5 is the edge, and 0.1 is a metre.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
uniform bool hall = false;       // the floor of the cave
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
	float n = n2(w.xz * 0.30) * 0.65 + n2(w.xz * 1.6) * 0.35, rag = (n2(w.xz * 1.1) - 0.5) * 0.12, far = length(VERTEX); vec3 c = mix(vec3(0.72, 0.81, 0.97), vec3(0.90, 0.95, 1.0), step(0.46, n));
	float way = hall ? 0.0 : step(0.5, COLOR.r + rag), prints = step(0.60, n2(w.xz * 3.4)) * step(far, 60.0); c = mix(c, mix(vec3(0.60, 0.64, 0.80), vec3(0.50, 0.53, 0.70), prints), way); c = mix(c, vec3(0.56, 0.48, 0.52), way * step(0.70, n2(w.xz * 0.9 + 7.0)));
	float ice = hall ? 1.0 : step(0.5, COLOR.g + rag); float big = seams(w.xz * 0.085), small = seams(w.xz * 0.42 + 3.0); vec3 sea = mix(vec3(0.12, 0.14, 0.40), vec3(0.20, 0.25, 0.56), step(0.5, n2(w.xz * 0.16 + 9.0))); sea = mix(sea, vec3(0.50, 0.56, 0.90), smoothstep(0.030, 0.015, small) * step(far, 70.0) * 0.7); sea = mix(sea, vec3(0.80, 0.94, 1.0), smoothstep(0.030, 0.018, big)); if (!hall) { sea = mix(sea, vec3(0.78, 0.87, 1.0), step(0.60, n2(w.xz * vec2(0.09, 0.15) + 1.0) * 0.7 + n * 0.3)); } c = mix(c, sea, ice);
	float grown = hall ? 1.0 : step(0.5, COLOR.b + rag * 2.2); vec3 violet = mix(vec3(0.27, 0.12, 0.60), vec3(0.44, 0.24, 0.80), step(0.5, h(floor(w.xz * 0.5) + floor(n * 4.0)))); violet = mix(violet, vec3(0.80, 0.62, 1.0), smoothstep(0.05, 0.02, small)); violet = mix(violet, vec3(0.98, 0.80, 1.0), smoothstep(0.030, 0.018, big)); c = mix(c, violet, grown); ice = max(ice, grown);
	float steep = smoothstep(0.70, 0.62, normalize(wn).y + (n - 0.5) * 0.24) * (1.0 - ice); c = mix(c, mix(vec3(0.25, 0.27, 0.42), vec3(0.36, 0.38, 0.54), step(0.5, n2(vec2(w.x + w.z, w.y * 1.4) * 0.35))), steep);
	float green = smoothstep(0.50, 0.75, n2(w.xz * 0.018 + vec2(TIME * 0.03, 0.0)));
	ALBEDO = c; EMISSION = c * (hall ? vec3(0.50, 0.62, 0.78) : mix(vec3(0.37, 0.43, 0.74), vec3(0.34, 0.60, 0.70), green * 0.7));
}
void light() {
	if (LIGHT_IS_DIRECTIONAL) { if (!hall) { DIFFUSE_LIGHT += vec3(0.42) * smoothstep(0.35, 0.65, ATTENUATION) * smoothstep(-0.02, 0.12, dot(NORMAL, LIGHT)) * LIGHT_COLOR / PI; } }
	else { DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.62; }
}
