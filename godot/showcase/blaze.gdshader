shader_type spatial;
render_mode unshaded, shadows_disabled;
// Drawn fire for sculpted flames: hot where the shape faces you, red along its edge, with a wobble that climbs.
uniform vec3 deep : source_color = vec3(1.0, 0.22, 0.05);
uniform vec3 mid : source_color = vec3(1.0, 0.52, 0.08);
uniform vec3 hot : source_color = vec3(1.0, 0.88, 0.40);
varying vec3 p;
void vertex() {
	p = VERTEX;
	VERTEX.x += 0.010 * sin(TIME * 7.0 + p.y * 18.0 + p.z * 9.0);
	VERTEX.z += 0.010 * cos(TIME * 6.0 + p.y * 16.0 + p.x * 9.0);
}
void fragment() {
	float t = abs(dot(normalize(NORMAL), VIEW)) + 0.10 * sin(p.y * 26.0 - TIME * 8.0 + sin(p.x * 20.0 + p.z * 17.0) * 1.5);
	vec3 c = mix(deep, mid, smoothstep(0.52, 0.57, t)); c = mix(c, hot, smoothstep(0.90, 0.94, t));
	ALBEDO = c * 1.12;
}
