// The ground where the city was cut: paving, earth in layers, old cellars and pipes.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled;
uniform float inside = 0.0;
uniform float half_deep = 6.5;
uniform float open_top = 0.0;
varying vec3 o;
varying vec3 on;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { o = VERTEX * vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz)); on = NORMAL; if (inside < 0.5) o.y -= half_deep; else o.y -= 23.0; }
void fragment() {
	if (max(inside, open_top) > 0.5 && on.y > 0.5) discard;
	float u = abs(on.x) > 0.5 ? o.z : o.x, d = -o.y; float l = d * 0.42 + 0.7 * n2(vec2(u * 0.12, d * 0.1)); vec3 c = mix(vec3(0.42, 0.29, 0.27), vec3(0.58, 0.42, 0.34), h(vec2(floor(l), 2.0))); c = mix(c, vec3(0.32, 0.22, 0.24), smoothstep(0.12, 0.06, fract(l))); c = mix(c, vec3(0.70, 0.64, 0.58), step(open_top > 0.5 ? 0.93 : 0.80, n2(vec2(u, d) * (open_top > 0.5 ? 0.5 : 0.9))));
	vec2 p = vec2(u + 17.0, d) / vec2(8.5, 4.6); vec2 k = floor(p), f = fract(p); float cellar = step(0.12, f.x) * step(f.x, 0.88) * step(d, 5.0) * step(1.0, d) * step(0.3, h(k)) * step(length(vec2((f.x - 0.5) * 2.0, max(0.0, 0.5 - f.y) * 2.2)), 1.0); c = mix(c, mix(vec3(0.20, 0.15, 0.22), vec3(0.62, 0.34, 0.26), step(0.55, fract(d * 1.6)) * 0.35), cellar);
	c = mix(c, vec3(0.46, 0.44, 0.50), step(d, 0.8)); c *= mix(1.0, 0.35, inside * smoothstep(2.0, 34.0, d)); if (abs(on.y) > 0.5) c = inside > 0.5 ? vec3(0.08, 0.07, 0.13) : vec3(0.36, 0.26, 0.28);
	ALBEDO = c; EMISSION = c * vec3(0.62, 0.58, 0.76);
}
void light() { if (LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT += (1.0 - inside) * vec3(0.45) * smoothstep(0.35, 0.65, ATTENUATION) * step(0.05, dot(NORMAL, LIGHT)) * LIGHT_COLOR / PI; }
