// The judge: poured concrete with the seams of its moulds, stains of rain, and the lit windows of the people who work inside.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled;
uniform float rooms = 1.0;
varying vec3 o;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { o = VERTEX; }
void fragment() {
	if (!FRONT_FACING) NORMAL = -NORMAL;
	bool arm = o.y > 90.0 && abs(o.x) > 44.0; float u = arm ? o.x * 0.6 : atan(o.x, o.z) * 42.0; float far = length(VERTEX); vec2 g = vec2(u, o.y) / vec2(7.0, 5.0), k = floor(g), f = fract(g);
	vec3 c = mix(vec3(0.25, 0.24, 0.34), vec3(0.30, 0.28, 0.38), h(k)); c = mix(c, c * 0.72, smoothstep(0.030, 0.015, min(min(f.x, 1.0 - f.x) * 1.4, min(f.y, 1.0 - f.y))) * smoothstep(420.0, 200.0, far));
	c = mix(c, c * 0.80, (arm ? 0.0 : 1.0) * step(0.60, n2(vec2(u * 0.35, o.y * 0.025)) * 0.8 + 0.2 * n2(vec2(u * 1.3, o.y * 0.1))));
	vec2 q = vec2(u, o.y) / vec2(3.5, 5.0), i = floor(q), e = fract(q); float hole = step(0.34, e.x) * step(e.x, 0.66) * step(0.22, e.y) * step(e.y, 0.80) * step(0.50, h(floor(i / vec2(4.0, 3.0)))) * step(9.0, o.y) * step(o.y, 158.0) * (arm ? 0.0 : 1.0) * rooms, on = step(0.60, h(i + 7.0));
	c = mix(c, vec3(0.15, 0.14, 0.24), hole); ALBEDO = c; EMISSION = mix(c * mix(vec3(0.44, 0.43, 0.64), vec3(0.62, 0.56, 0.70), smoothstep(-0.4, 0.6, (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y)), vec3(1.0, 0.70, 0.34) * 1.1, hole * on);
}
void light() { if (LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT += vec3(0.60, 0.55, 0.42) * smoothstep(0.35, 0.65, ATTENUATION) * smoothstep(-0.03, 0.05, dot(NORMAL, LIGHT)) * LIGHT_COLOR / PI; else DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.6; }
