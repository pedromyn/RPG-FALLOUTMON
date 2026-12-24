// Pollen that drifts up from the singing flowers in short waves. With `fall`, the great flower's petals that come down instead.
shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled;
float h(float n) { return fract(sin(n * 91.7) * 43758.5); }
uniform float fall = 0.0;
varying vec3 tone;
void vertex() {
	float i = float(INSTANCE_ID), t = fract(TIME * (0.02 + 0.02 * h(i)) + h(i + 0.3));
	vec3 at = vec3((h(i + 0.1) - 0.5) * 110.0 + 1.5 * sin(TIME * 0.5 + i), mix(1.0, 24.0, h(i + 0.7)) + (fall > 0.0 ? 34.0 - t * 46.0 : t * 7.0) + 0.4 * sin(TIME * 2.0 + i), (h(i + 0.5) - 0.5) * 105.0);
	POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * (MODEL_MATRIX * vec4(at, 1.0)) + vec4((fall > 0.0 ? mat2(vec2(cos(i + TIME), sin(i + TIME)), vec2(-sin(i + TIME), cos(i + TIME)) * (0.35 + 0.3 * sin(TIME * 2.0 + i))) * VERTEX.xy : VERTEX.xy) * (0.6 + h(i + 0.9)) * sin(t * 3.14159), 0.0, 0.0));
	tone = mix(vec3(1.0, 0.92, 0.55), vec3(1.0, 0.70, 0.80), step(0.6, h(i + 0.2)));
	if (fall > 0.0) { tone = mix(vec3(0.80, 0.78, 0.80), vec3(0.72, 0.66, 0.84), step(0.5, h(i + 0.2))); }
}
void fragment() { vec2 q = UV - 0.5; if (fall > 0.0) { q.x *= 1.5 + 1.6 * UV.y; q.x += 0.25 * q.y * q.y; } if (length(q) > 0.5) { discard; } ALBEDO = tone * 1.25; }
