shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
uniform vec3 haze : source_color;
uniform float seed;
uniform vec2 size;
varying vec3 p;
float h(vec2 v) { return fract(sin(dot(v, vec2(127.1, 311.7))) * 43758.5); }
void vertex() {
	p = VERTEX;
	POSITION = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	// the last thing before the sky, however far the camera sees
	POSITION.z = OUTPUT_IS_SRGB ? min(POSITION.z, POSITION.w * 0.99999) : max(POSITION.z, POSITION.w * 0.000001);      // OpenGL counts the other way
}
void fragment() {
	float top = size.y * 0.5 - p.y;                       // distance below the roof
	float step_x = floor((p.x + size.x) / 0.55);
	if (top < h(vec2(step_x, seed)) * h(vec2(floor(step_x / 3.0), seed + 1.0)) * size.y * 0.35) { discard; }
	vec2 cell = vec2(p.x / 0.55, p.y / 0.85), f = fract(cell);
	float window = step(0.25, f.x) * step(f.x, 0.75) * step(0.25, f.y) * step(f.y, 0.75) * step(0.3, h(floor(cell) + seed));
	vec3 c = haze * (1.0 - 0.09 * window);
	ALBEDO = mix(vec3(0.90, 0.82, 0.70), c, clamp((size.y * 0.5 + p.y) / size.y * 1.3 - 0.1, 0.0, 1.0));
}
