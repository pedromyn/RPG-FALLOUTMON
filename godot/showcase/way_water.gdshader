// Water that runs along a band, wherever that leads: UV.y goes along it, UV.x across.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform vec3 deep : source_color = vec3(0.16, 0.52, 0.76);
uniform vec3 pale : source_color = vec3(0.42, 0.80, 0.92);
uniform vec3 foam : source_color = vec3(0.94, 1.0, 1.0);
uniform float speed = 0.8;
uniform float wide = 6.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	vec2 q = vec2(UV.x * wide, UV.y * 0.30 - TIME * speed); float a = n2(q * vec2(1.2, 0.8)) * 0.65 + n2(q * vec2(3.0, 1.6) + 4.0) * 0.35;
	vec3 c = mix(deep, pale, step(0.45, a)); c = mix(c, mix(pale, foam, 0.85), step(0.68, a)); c = mix(c, foam, step(0.5 - 0.5 / wide, abs(UV.x - 0.5) + 0.03 * n2(q * 4.0)));
	ALBEDO = c;
}
