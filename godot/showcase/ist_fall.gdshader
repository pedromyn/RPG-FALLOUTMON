// The sea where it falls off the edge: sheets of water in flat tones that tear into threads and mist. UV.x is metres along the edge, UV.y metres down.
shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled, fog_disabled;
uniform float tall = 65.0;
varying vec2 at;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { at = UV; }
void fragment() {
	float down = at.y / tall, fall = sqrt(at.y + 1.0) * 5.0 - TIME * 4.0, n = n2(vec2(at.x * 0.9, fall * 0.45)) * 0.6 + n2(vec2(at.x * 2.7, fall * 0.8)) * 0.4;
	vec3 c = mix(vec3(0.10, 0.45, 0.66), vec3(0.26, 0.70, 0.82), step(0.42, n)); c = mix(c, vec3(0.92, 0.97, 1.0), step(0.60, n + 0.12 * exp(-at.y * 0.4))); c = mix(c, vec3(0.50, 0.62, 0.95), 0.6 * down);
	if (n < (down - 0.45) * 1.3 || (down > 0.97)) { discard; }
	ALBEDO = c;
}
