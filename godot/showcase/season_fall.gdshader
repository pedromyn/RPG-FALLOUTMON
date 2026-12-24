// What falls from the tree of seasons: snow at its top, which turns into red leaves and then into petals on its way down.
shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled;
uniform float low = -30.0;
uniform float high = 190.0;
uniform float reach = 125.0;
varying vec3 tone;
varying float kind;
float h(float n) { return fract(sin(n * 91.7) * 43758.5); }
void vertex() {
	float i = float(INSTANCE_ID), t = fract(TIME * (0.010 + 0.008 * h(i)) + h(i + 0.3)), y = mix(high, low, t), a = h(i + 0.1) * 6.28318 + 0.5 * t, r = reach * sqrt(mix(0.12, 1.0, h(i + 0.7)));
	vec3 at = vec3(r * sin(a) + 2.5 * sin(TIME * 0.6 + i), y, r * cos(a) + 2.5 * cos(TIME * 0.5 + i)); float q = y + 24.0 * (h(i + 0.5) - 0.5), turn = i + TIME * (0.6 + h(i));
	kind = step(q, 82.0) + step(q, 36.0);
	POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * (MODEL_MATRIX * vec4(at, 1.0)) + vec4(mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn)) * (0.45 + 0.4 * sin(TIME * 1.6 + i))) * VERTEX.xy * (0.6 + 0.8 * h(i + 0.9)) * (kind < 0.5 ? 0.6 : 1.0), 0.0, 0.0));
	float u = h(i + 0.2); tone = kind < 0.5 ? vec3(0.92, 0.95, 1.0) : (kind < 1.5 ? mix(vec3(0.90, 0.26, 0.08), vec3(1.0, 0.62, 0.12), step(0.5, u)) : mix(vec3(1.0, 0.44, 0.62), vec3(1.0, 0.76, 0.84), step(0.5, u)));
}
void fragment() { vec2 q = UV - 0.5; if (kind > 0.5) { q.x *= 1.5 + 1.4 * UV.y; } if (length(q) > 0.5) { discard; } ALBEDO = tone; }
