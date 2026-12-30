// A flat anime flame card: hot core, orange body, red rim, flickering edge.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
uniform float seed = 0.0;
varying vec2 p;

float h(vec2 v) { return fract(sin(dot(v, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 v) {
	vec2 i = floor(v), f = fract(v);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y);
}

void vertex() {
	p = vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y * 2.0);
}

void fragment() {
	float t = TIME * 7.0 + seed;
	float y = p.y;
	float lick = 0.16 * sin(t + y * 6.0) + 0.08 * sin(t * 1.7 - y * 11.0);
	float rise = clamp((y + 1.0) * 0.5, 0.0, 1.0);
	float width = mix(0.78, 0.10, pow(rise, 0.72));
	width += (n2(vec2(p.x * 3.0 + seed, y * 4.0 - t * 0.35)) - 0.5) * 0.22;
	float d = abs(p.x - lick * rise) - width;
	d = max(d, y - 0.96);
	d = max(d, -0.98 - y);
	float mask = 1.0 - smoothstep(-0.03, 0.10, d);
	if (mask < 0.04) discard;
	float heat = (1.0 - rise) * 0.72 + (1.0 - abs(p.x - lick * rise) / max(width, 0.05)) * 0.45;
	heat += (n2(vec2(p.x * 5.0, y * 6.0 - t * 0.4)) - 0.5) * 0.18;
	vec3 deep = vec3(0.86, 0.16, 0.04);
	vec3 mid = vec3(1.0, 0.46, 0.08);
	vec3 hot = vec3(1.0, 0.92, 0.48);
	vec3 c = mix(deep, mid, smoothstep(0.18, 0.42, heat));
	c = mix(c, hot, smoothstep(0.55, 0.82, heat));
	float rim = smoothstep(0.35, 0.92, 1.0 - mask);
	c = mix(c, vec3(0.42, 0.08, 0.04), rim * 0.55);
	ALBEDO = c * 1.28;
	ALPHA = mask;
}
