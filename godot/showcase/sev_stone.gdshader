// Poured concrete, the skin of the whole city: seams of its moulds, stains of rain, and thousands of lit windows, all of one size however large the giant is.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled;
uniform float rooms = 1.0;
varying vec3 o;
varying flat float who;
varying vec3 raw;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { o = VERTEX * length(MODEL_MATRIX[1].xyz); raw = VERTEX; who = floor(MODEL_MATRIX[3].x) + floor(MODEL_MATRIX[3].z) * 3.0; }
void fragment() {
	bool within = !FRONT_FACING; if (within) NORMAL = -NORMAL; within = within && raw.y < 88.0; float s = length(o.xz), u = atan(o.x, o.z) * 24.0 * max(1.0, floor(s / 18.0 + 0.5)), far = length(VERTEX); vec2 g = vec2(u, o.y) / vec2(6.0, 4.6), k = floor(g) + who, f = fract(g);
	vec3 c = mix(vec3(0.29, 0.30, 0.33), vec3(0.35, 0.36, 0.39), h(k)); c = mix(c, c * 0.70, smoothstep(0.034, 0.018, min(min(f.x, 1.0 - f.x) * 1.3, min(f.y, 1.0 - f.y))) * smoothstep(330.0, 140.0, far)); c = mix(c, c * 0.76, step(0.60, n2(vec2(u * 0.4, o.y * 0.03) + who) * 0.8 + 0.2 * n2(vec2(u * 1.4, o.y * 0.12))));
	vec2 q = vec2(u, o.y) / vec2(2.4, 3.6), i = floor(q), e = fract(q); float some = within ? 0.25 : 0.46; float hole = step(0.30, e.x) * step(e.x, 0.70) * step(0.20, e.y) * step(e.y, 0.78) * step(some, h(floor(i / vec2(4.0, 3.0)) + who)) * step(5.0, o.y) * rooms * (raw.y > 88.0 ? step(raw.z, 2.0) : step(raw.y, 78.0) * step(length(raw.xz), 31.5)) * (within ? 0.0 : 1.0), r = h(i + 7.0 + who), on = step(0.38, r);
	c = mix(c, vec3(0.12, 0.12, 0.17), hole); ALBEDO = within ? c * 0.25 : c; float up = smoothstep(-0.4, 0.6, (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y); vec3 lamp = mix(vec3(1.0, 0.72, 0.34), vec3(1.0, 0.46, 0.20), step(0.86, r)); EMISSION = mix((within ? 0.2 : 1.0) * c * mix(vec3(0.50, 0.52, 0.60), vec3(0.70, 0.70, 0.76), up) + (within ? mix(vec3(0.88, 0.40, 0.10), vec3(0.16, 0.07, 0.05), smoothstep(5.0, 66.0, raw.y)) : vec3(0.0)), lamp * 1.15, hole * on);
}
void light() { if (LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT += vec3(0.56, 0.54, 0.50) * smoothstep(0.35, 0.65, ATTENUATION) * smoothstep(-0.03, 0.05, dot(NORMAL, LIGHT)) * LIGHT_COLOR / PI; else DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.8; }
