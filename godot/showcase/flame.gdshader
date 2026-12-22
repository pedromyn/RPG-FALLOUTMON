shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform bool inside = false;     // the glow behind the kiln door
varying vec3 p;
float h(vec2 v) { return fract(sin(dot(v, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 v) { vec2 i = floor(v), f = fract(v); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() {
	p = vec3(UV, 0.0);
	if (!inside) {
		float b = max(UV.y + 0.02, 0.0);
		VERTEX.x += b * 0.42 * sin(TIME * 7.0 - b * 14.0);
		VERTEX.z += b * 0.25 * cos(TIME * 5.3 - b * 11.0);
		VERTEX.y += b * 0.35 * sin(TIME * 9.0);
	}
}
void fragment() {
	vec3 deep = vec3(1.0, 0.16, 0.02), mid = vec3(1.0, 0.47, 0.04), hot = vec3(1.0, 0.90, 0.42);
	float t;
	if (inside) {
		t = 0.62 + (p.y - 0.5) * 0.95 + (n2(vec2(p.x * 5.2, -p.y * 3.6 - TIME * 2.4)) - 0.5) * 0.9;
	} else {
		t = 1.0 - p.y * 3.6 - (1.0 - abs(dot(normalize(NORMAL), VIEW))) * 0.75 + (n2(vec2(p.x * 16.0, p.y * 14.0 - TIME * 3.0)) - 0.5) * 0.35;
	}
	vec3 c = mix(deep, mid, smoothstep(0.16, 0.20, t)); c = mix(c, hot, smoothstep(0.52, 0.56, t));
	ALBEDO = c * 1.25;
}
