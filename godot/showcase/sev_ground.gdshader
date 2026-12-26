// Wet slabs in rings round the pit, dug up by claws; the cuts still glow. In the pit: sand and scratches.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
uniform float low = 0.0;                 // 1: the floor of the pit
uniform vec2 mid = vec2(0.0, -60.0);
varying vec3 w;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 v = w.xz - mid; float r = length(v), a = atan(v.x, v.y); if (low < 0.5 && r < 37.4) discard; float far = length(VERTEX), near = smoothstep(110.0, 40.0, far), n = n2(w.xz * 0.16) * 0.7 + n2(w.xz * 1.1) * 0.3;
	bool road = abs(w.x) < 9.0 && w.z > -22.0; vec2 p = road ? w.xz / vec2(3.0, 2.2) : vec2(a * floor(r / 4.0 + 1.0) * 1.2, r / 4.0); if (road) p.x += 0.5 * mod(floor(p.y), 2.0); vec2 f = fract(p); vec3 c = mix(vec3(0.24, 0.245, 0.28), vec3(0.31, 0.31, 0.345), h(floor(p))); c = mix(c, vec3(0.14, 0.14, 0.18), smoothstep(0.06, 0.03, min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y))) * near);
	if (low > 0.5) { c = mix(vec3(0.36, 0.34, 0.34), vec3(0.43, 0.40, 0.385), step(0.5, n)); c = mix(c, vec3(0.20, 0.19, 0.22), step(abs(r - 24.0), 0.5) + step(abs(r - 9.0), 0.35)); }
	float pool = smoothstep(0.62, 0.63, n) * (1.0 - low), g = n2(vec2(w.x * 0.3, w.z * 1.5)); c = mix(c, mix(vec3(0.16, 0.17, 0.22), vec3(0.80, 0.50, 0.28), step(0.62, g)), pool * 0.85);
	vec2 cell = w.xz / (low > 0.5 ? 13.0 : 21.0), k = floor(cell), q = (fract(cell) - 0.5) * (low > 0.5 ? 13.0 : 21.0); float t = h(k) * 6.28, cut = 9.0; q = mat2(vec2(cos(t), sin(t)), vec2(-sin(t), cos(t))) * q; for (int i = -1; i <= 1; i++) { float x = float(i); float l = 4.4 - 0.7 * abs(x); cut = min(cut, abs(q.y - 1.15 * x - 0.03 * q.x * q.x) - 0.24 * sqrt(max(0.0, 1.0 - q.x * q.x / (l * l))) + (abs(q.x) > l ? 1.0 : 0.0)); }
	float has = step(low > 0.5 ? 0.45 : 0.62, h(k + 5.0)); c = mix(c, vec3(0.09, 0.08, 0.11), has * step(cut, 0.10)); float hot = has * step(cut, 0.0); c = mix(c, vec3(1.0, 0.42, 0.12), hot); ALBEDO = c; EMISSION = c * mix(vec3(0.52, 0.53, 0.64), vec3(1.2), hot);
}
void light() { if (LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT += vec3(0.50, 0.48, 0.44) * smoothstep(0.35, 0.65, ATTENUATION) * LIGHT_COLOR / PI; else DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.9; }
