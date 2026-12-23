// Coins that spill from the hub of the great wheel. Each one turns as it falls. For the part `coin`, as a MultiMesh whose own places do not count.
shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
uniform float drop = 66.0;
varying vec3 n;
float h(float a) { return fract(sin(a * 91.7) * 43758.5); }
void vertex() {
	float i = float(INSTANCE_ID), t = fract(TIME * (0.16 + 0.05 * h(i)) + h(i + 0.3)), a = i + TIME * (3.0 + 4.0 * h(i + 0.6)), b = i * 2.0 + TIME * 2.0, away = h(i + 0.1) * 6.283, far = 3.0 + 25.0 * h(i + 0.7);
	mat3 x = mat3(vec3(1.0, 0.0, 0.0), vec3(0.0, cos(a), sin(a)), vec3(0.0, -sin(a), cos(a))), z = mat3(vec3(cos(b), sin(b), 0.0), vec3(-sin(b), cos(b), 0.0), vec3(0.0, 0.0, 1.0)); vec3 at = vec3(sin(away) * far * t, 14.0 * t - (drop + 14.0) * t * t, 12.0 * t + cos(away) * far * t);
	VERTEX = z * x * VERTEX * (1.0 + 0.9 * h(i + 0.8)) + at; n = z * x * NORMAL;
}
void fragment() { float l = dot(normalize(n), normalize(vec3(0.3, 0.7, 0.6))); ALBEDO = mix(vec3(0.72, 0.34, 0.04), mix(vec3(1.0, 0.68, 0.12), vec3(1.0, 0.95, 0.62), step(0.75, l)), step(0.0, l)) * 1.15; }
