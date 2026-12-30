// The body of a fireball: yellow heart, orange shell, red rim, crawling noise.
shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, fog_disabled;
varying vec3 nrm;
varying vec3 view_n;

float h(vec2 v) { return fract(sin(dot(v, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 v) {
	vec2 i = floor(v), f = fract(v);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y);
}

void vertex() {
	nrm = NORMAL;
	view_n = NORMAL;
	float boil = 0.012 * sin(VERTEX.y * 16.0 + TIME * 11.0) + 0.008 * sin(VERTEX.x * 13.0 - TIME * 9.0);
	VERTEX += NORMAL * boil;
}

void fragment() {
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float n = n2(nrm.xy * 5.0 + vec2(TIME * 1.8, -TIME * 2.2)) * 0.6 + n2(nrm.yz * 7.0 - vec2(TIME * 1.4, 0.0)) * 0.4;
	float heat = facing * 0.75 + n * 0.35;
	vec3 deep = vec3(0.78, 0.12, 0.03);
	vec3 mid = vec3(1.0, 0.42, 0.06);
	vec3 hot = vec3(1.0, 0.90, 0.42);
	vec3 c = mix(deep, mid, smoothstep(0.22, 0.48, heat));
	c = mix(c, hot, smoothstep(0.58, 0.86, heat));
	float rim = smoothstep(0.55, 0.95, 1.0 - facing);
	c = mix(c, vec3(0.38, 0.06, 0.03), rim * 0.7);
	ALBEDO = c * 1.3;
}
