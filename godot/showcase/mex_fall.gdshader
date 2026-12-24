// The gift of the pyramid: water in flat tones, with threads of foam and here and there a stream of orange petals. UV: metres across it, metres down it.
shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled;
uniform float foam = 0.0;
uniform float flat_ = 0.0;
varying vec3 o;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { o = VERTEX; }
void fragment() {
	vec2 at = flat_ > 0.5 ? vec2(atan(o.x, o.z) * 30.0, length(o.xz)) : UV; float n = n2(vec2(at.x * 0.55, at.y * 0.10 - TIME * 1.6)) * 0.62 + n2(vec2(at.x * 1.9, at.y * 0.22 - TIME * 2.6)) * 0.38;
	vec3 c = mix(vec3(0.12, 0.62, 0.76), vec3(0.30, 0.80, 0.86), step(0.40, n)); c = mix(c, vec3(0.62, 0.93, 0.94), step(0.54, n)); c = mix(c, vec3(0.97, 1.0, 1.0), step(0.64 - 0.20 * foam, n));
	float drift = n2(vec2(at.x * 0.22 + 7.0, at.y * 0.012 - TIME * 0.2)), dots = n2(vec2(at.x * 2.6, at.y * 1.1 - TIME * 11.0)); c = mix(c, vec3(1.0, 0.56, 0.10), step(0.60, drift) * step(0.64, dots) * (1.0 - foam));
	ALBEDO = c;
}
