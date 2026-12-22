// Leaves in the air: each one falls, sways and turns by itself inside a box that repeats.
shader_type spatial;
render_mode cull_disabled, unshaded, shadows_disabled;
uniform vec3 size = vec3(70.0, 34.0, 80.0);
varying vec3 tone;
float h(float n) { return fract(sin(n * 12.9898) * 43758.5); }
void vertex() {
	float i = float(INSTANCE_ID), t = TIME * (0.55 + 0.5 * h(i + 5.0));
	vec3 at = vec3(h(i), h(i + 1.3), h(i + 2.7)) * size; at.y = mod(at.y - t * 1.1, size.y); at.x = mod(at.x + t * 0.8 + 1.2 * sin(t * 1.7 + i), size.x); at.z += 0.8 * cos(t * 1.3 + i);
	float a = t * 2.0 + i, b = t * 2.7 + i * 2.0; vec3 v = VERTEX; v.xy = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * v.xy; v.yz = mat2(vec2(cos(b), sin(b)), vec2(-sin(b), cos(b))) * v.yz;
	VERTEX = v + at - size * vec3(0.5, 0.0, 0.5); tone = mix(vec3(0.88, 0.25, 0.13), mix(vec3(0.95, 0.50, 0.13), vec3(1.0, 0.80, 0.30), step(0.6, h(i + 8.0))), step(0.3, h(i + 8.0)));
}
void fragment() { ALBEDO = tone; }
