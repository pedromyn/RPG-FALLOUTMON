// The eyes: gold, with ten lights round the pupil.
shader_type spatial;
render_mode unshaded, shadows_disabled;
varying vec3 o;
void vertex() { o = VERTEX; }
void fragment() {
	vec2 p = vec2(o.x - 29.0 * sign(o.x), o.y - 101.0); float r = length(p), a = atan(p.x, p.y) + TIME * 0.12; r /= 1.18; vec3 c = mix(vec3(0.10, 0.07, 0.26), vec3(1.0, 0.72, 0.24), step(r, 10.4)); c = mix(c, vec3(0.78, 0.38, 0.14), step(abs(r - 10.2), 0.5)); c = mix(c, vec3(1.0, 0.86, 0.46), step(r, 9.0) * step(0.5, fract(a * 20.0 / 6.2832)));
	float k = (floor(a * 10.0 / 6.2832) + 0.5) * 0.62832; c = mix(c, vec3(1.0, 1.0, 0.94) * 1.3, step(length(vec2(sin(a), cos(a)) * r - 7.0 * vec2(sin(k), cos(k))), 1.25)); c = mix(c, vec3(0.10, 0.06, 0.22), step(r, 4.2)); c = mix(c, vec3(1.0, 0.96, 0.8) * 1.3, step(r, 1.3)); ALBEDO = c * 1.08;
}
