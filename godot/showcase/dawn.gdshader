// The inside of the saviour's coat: a window into another morning. Like cosmos.gdshader, what you see depends on where you look, so it lies far behind the cloth.
shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;
uniform float cloth = 0.0;       // sways with the cloth it lies in, as in toon.gdshader
uniform float rise = 0.0;        // lifts the horizon
uniform float tall = 1.0;        // how much larger than a person it is
varying vec3 world;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() {
	float d = cloth > 0.0 ? UV.y : 0.0;
	VERTEX.z += cloth * d * d * (0.5 + 0.5 * sin(TIME * 2.2 - d * 5.0 + UV.x * 9.0));
	VERTEX.x += cloth * d * d * 0.5 * sin(TIME * 1.7 - d * 4.0);
	 world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec3 e = normalize(world - CAMERA_POSITION_WORLD); vec2 q = vec2(atan(e.x, e.z), e.y);
	float up = world.y / tall * 0.55 + q.y * 0.8 + (n2(q * 7.0 + world.xz) - 0.5) * 0.05 - rise;      // the horizon hangs low in the cloth
	vec3 c = vec3(1.0, 0.93, 0.70);
	c = mix(c, vec3(1.0, 0.72, 0.56), step(0.22, up)); c = mix(c, vec3(0.96, 0.52, 0.56), step(0.36, up)); c = mix(c, vec3(0.62, 0.42, 0.66), step(0.50, up)); c = mix(c, vec3(0.32, 0.34, 0.64), step(0.64, up)); c = mix(c, vec3(0.16, 0.22, 0.48), step(0.80, up));
	float cloud = n2(vec2(q.x * 9.0 + TIME * 0.03, up * 34.0)) * 0.65 + n2(vec2(q.x * 22.0, up * 70.0)) * 0.35;
	c = mix(c, vec3(1.0, 0.88, 0.80), step(0.66, cloud) * step(up, 0.72) * 0.75);
	vec2 s = q * 70.0; vec2 at = vec2(h(floor(s)), h(floor(s) + 19.0)) * 0.6 + 0.2; c += step(0.72, h(floor(s) + 41.0)) * step(length(fract(s) - at), 0.09) * step(0.52, up);
	ALBEDO = c;
}
