// The lake: still and dark, with the light of the willow lying on it in long broken streaks, and rings where its drops fall.
shader_type spatial;
render_mode unshaded;
uniform vec3 tree = vec3(0.0, 130.0, -190.0);
varying vec3 w;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec3 v = normalize(w - CAMERA_POSITION_WORLD); float far = length(VERTEX); vec2 rip = vec2(n2(w.xz * vec2(0.30, 0.9) + TIME * 0.2), n2(w.xz * vec2(0.4, 0.8) - TIME * 0.17)) - 0.5; vec3 r = normalize(vec3(v.x + rip.x * 0.05, -v.y, v.z + rip.y * 0.10));
	vec3 c = mix(vec3(0.030, 0.105, 0.19), vec3(0.055, 0.19, 0.29), smoothstep(0.35, 0.02, r.y)); c = mix(c, vec3(0.065, 0.22, 0.31), 0.6 * step(0.60, n2(w.xz * vec2(0.05, 0.22) + TIME * 0.05)));
	vec2 o = w.xz - tree.xz; float b = dot(o, r.xz), a2 = dot(r.xz, r.xz), k = b * b - a2 * (dot(o, o) - 158.0 * 158.0);      // where the mirrored view meets the hanging branches
	if (k > 0.0) { float t = (-b - sqrt(k)) / a2; if (t < 0.0) t = (-b + sqrt(k)) / a2; if (t > 0.0) { vec3 q = w + r * t; float a = atan(q.x - tree.x, q.z - tree.z); float s = n2(vec2(a * 70.0, 1.0)); float low = 26.0 + 34.0 * n2(vec2(a * 9.0, 4.0)); float g = step(0.42, s) * smoothstep(low - 4.0, low, q.y) * smoothstep(185.0, 60.0, q.y); c = mix(c, mix(vec3(0.16, 0.50, 0.50), vec3(1.0, 0.80, 0.42), smoothstep(110.0, 45.0, q.y)), g * 0.62); } }
	vec2 u = w.xz / 13.0, i = floor(u); float f = fract(TIME * 0.22 + h(i)); vec2 e = (fract(u) - 0.5 - 0.5 * (vec2(h(i + 2.0), h(i + 5.0)) - 0.5)) * 13.0; float ring = abs(length(e) - 3.4 * f); c = mix(c, vec3(0.65, 0.90, 0.78), step(ring, 0.07) * (1.0 - f) * smoothstep(120.0, 40.0, far) * step(0.45, h(i + 9.0)));
	ALBEDO = c;
}
