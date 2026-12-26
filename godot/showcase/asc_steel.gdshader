// Brushed steel in flat tones: it mirrors a pale sky, a dark horizon and a grey sea, each in one step. Plates with seams, and rows of windows on what is built for people.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
uniform vec3 tint : source_color = vec3(0.62, 0.64, 0.68);
uniform float rooms = 0.0;               // how many of the windows there are, 0 to 1
uniform float shine = 1.0;
varying vec3 o;
varying vec3 on;
varying flat float who;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { o = VERTEX * vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz)); on = NORMAL; who = floor(MODEL_MATRIX[3].x) + floor(MODEL_MATRIX[3].z) * 3.0 + floor(MODEL_MATRIX[3].y); }
void fragment() {
	float far = length(VERTEX); vec3 a = abs(on), n = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz, v = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz, r = reflect(-v, n);
	vec2 p = a.y > 0.75 ? o.xz : vec2(o.x * on.z - o.z * on.x, o.y); float grain = n2(vec2(p.x * 0.5 + who, p.y * 0.05)) - 0.5, k = r.y + 0.07 * grain;
	float lum = mix(0.62, 0.30, step(k, 0.03)); lum = mix(lum, 0.86, step(0.26, k)); lum = mix(lum, 1.16, step(0.58, k)); lum = mix(lum, 0.50, step(k, -0.16)); lum = mix(lum, 0.36, step(k, -0.52)); lum = mix(0.66, lum, shine);
	vec2 g = p / vec2(5.2, 7.6); g.x += 0.5 * mod(floor(g.y), 2.0); vec2 f = fract(g); vec3 c = tint * lum * mix(0.93, 1.05, h(floor(g) + who)); c = mix(c, c * 0.62, smoothstep(0.022, 0.010, min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y))) * smoothstep(260.0, 90.0, far));
	float lit = 0.0; vec3 lamp = vec3(0.0);
	if (rooms > 0.0 && a.y < 0.6) {
		vec2 q = p / vec2(1.7, 3.5), i = floor(q), e = fract(q); float band = step(0.30, h(vec2(i.y, who))), row = h(vec2(floor(i.x / 5.0), i.y) + who); float hole = step(0.10, e.x) * step(e.x, 0.90) * step(0.34, e.y) * step(e.y, 0.70) * step(1.0 - rooms, row) * band * step(4.0, abs(o.y));
		float s = h(i + who + 3.0); lit = hole * step(0.42, s); lamp = s > 0.93 ? vec3(1.0, 0.20, 0.24) : mix(vec3(0.92, 0.95, 1.0), vec3(1.0, 0.80, 0.52), step(0.74, s)); c = mix(c, vec3(0.13, 0.14, 0.18), hole);
	}
	ALBEDO = c; EMISSION = mix(c * mix(vec3(0.50, 0.52, 0.62), vec3(0.72, 0.74, 0.80), smoothstep(-0.5, 0.6, n.y)), lamp * 1.05, lit);
}
void light() { if (LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT += vec3(0.46, 0.46, 0.46) * smoothstep(0.35, 0.65, ATTENUATION) * smoothstep(-0.02, 0.05, dot(NORMAL, LIGHT)) * LIGHT_COLOR / PI; else DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.7; }
