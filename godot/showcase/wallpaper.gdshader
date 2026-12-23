// Old wallpaper on the walls of a home: stripes, dots, diamonds or flowers, torn off in places down to the plaster. The pattern lies in world space.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
uniform vec3 one : source_color = vec3(0.95, 0.80, 0.72);
uniform vec3 two : source_color = vec3(0.90, 0.62, 0.55);
uniform int kind = 0;
varying vec3 w;
varying vec3 wn;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); }
void fragment() {
	vec2 p = vec2(abs(wn.x) > abs(wn.z) ? w.z : w.x, w.y); vec2 g = p * 3.2; g.x += 0.5 * mod(floor(g.y), 2.0); vec2 f = fract(g) - 0.5;
	float m = 0.0;
	if (kind == 0) { m = step(0.5, fract(p.x * 2.6)); }
	else if (kind == 1) { m = step(length(f), 0.22); }
	else if (kind == 2) { vec2 q = abs(fract(p * vec2(3.6, 2.6)) - 0.5); m = step(abs(q.x + q.y - 0.5), 0.07) + step(q.x + q.y, 0.10); }
	else { float a = atan(f.y, f.x); m = step(length(f), 0.18 + 0.09 * cos(a * 5.0)) - step(length(f), 0.07); }
	vec3 c = mix(one, two, clamp(m, 0.0, 1.0));
	float t = n2(p * vec2(1.1, 0.8) + 3.0) * 0.60 + n2(p * 3.4) * 0.26 + n2(p * 11.0) * 0.14 + 0.10 * smoothstep(0.8, 0.0, fract(w.y / 3.2));
	c = mix(c, vec3(0.97, 0.93, 0.85), step(0.675, t)); c = mix(c, vec3(0.74, 0.66, 0.62), step(0.695, t));
	c *= mix(0.80, 1.0, step(0.035, fract(w.y / 3.2)));
	ALBEDO = c; EMISSION = c * vec3(0.50, 0.47, 0.62);
}
void light() {
	if (LIGHT_IS_DIRECTIONAL) { DIFFUSE_LIGHT += vec3(0.50, 0.48, 0.34) * smoothstep(0.35, 0.65, ATTENUATION) * smoothstep(0.0, 0.2, dot(NORMAL, LIGHT)) * LIGHT_COLOR / PI; }
	else { DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.7; }
}
