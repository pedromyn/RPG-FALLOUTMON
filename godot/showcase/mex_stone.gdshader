// The pyramid: big fitted blocks of pink stone, wet and green towards the foot of each step.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
varying vec3 o;
varying vec3 on;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { o = VERTEX; on = NORMAL; }
void fragment() {
	float u = abs(on.x) > abs(on.z) ? o.z : o.x; vec2 g = vec2(u / 3.6, o.y / 2.0); g.x += 0.5 * mod(floor(g.y), 2.0) + 0.2 * h(vec2(floor(g.y), 1.0)); vec2 k = floor(g), f = fract(g);
	vec3 c = mix(vec3(0.80, 0.52, 0.44), vec3(0.90, 0.64, 0.52), h(k)); c = mix(c, vec3(0.52, 0.32, 0.38), smoothstep(0.08, 0.05, min(min(f.x, 1.0 - f.x) * 1.8, min(f.y, 1.0 - f.y))) * smoothstep(330.0, 120.0, length(VERTEX)));
	float low = fract(o.y / 20.0), n = n2(vec2(u * 0.16, o.y * 0.3)) * 0.7 + n2(vec2(u * 0.7, o.y * 0.7)) * 0.3; c = mix(c, mix(vec3(0.36, 0.56, 0.28), vec3(0.52, 0.66, 0.32), step(0.55, n)), step(low * 1.7 + 0.18, n));
	ALBEDO = c; EMISSION = c * vec3(0.62, 0.52, 0.74);
}
void light() { if (LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT += vec3(0.42, 0.46, 0.30) * smoothstep(0.35, 0.65, ATTENUATION) * smoothstep(-0.02, 0.10, dot(NORMAL, LIGHT)) * LIGHT_COLOR / PI; else DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.6; }
