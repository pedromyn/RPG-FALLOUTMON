// Pollen that drifts up from the singing flowers in short waves.
shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled;
float h(float n) { return fract(sin(n * 91.7) * 43758.5); }
varying vec3 tone;
void vertex() {
	float i = float(INSTANCE_ID), t = fract(TIME * (0.02 + 0.02 * h(i)) + h(i + 0.3));
	vec3 at = vec3((h(i + 0.1) - 0.5) * 110.0 + 1.5 * sin(TIME * 0.5 + i), mix(1.0, 24.0, h(i + 0.7)) + t * 7.0 + 0.4 * sin(TIME * 2.0 + i), (h(i + 0.5) - 0.5) * 105.0);
	POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * (MODEL_MATRIX * vec4(at, 1.0)) + vec4(VERTEX.xy * (0.6 + h(i + 0.9)) * sin(t * 3.14159), 0.0, 0.0));
	tone = mix(vec3(1.0, 0.92, 0.55), vec3(1.0, 0.70, 0.80), step(0.6, h(i + 0.2)));
}
void fragment() { if (length(UV - 0.5) > 0.5) { discard; } ALBEDO = tone * 1.25; }
