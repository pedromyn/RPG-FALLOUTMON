// The skin of Ocaso: a window into a universe. What you see depends on where you look, not on the skin, so it lies infinitely deep behind it. Galaxies upon galaxies, in flat tones.
shader_type spatial;
render_mode unshaded, fog_disabled;
uniform float power = 1.0;
uniform float flash = 0.0;
varying vec3 world;
varying vec3 world_n;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float haze(vec2 p) { return n2(p) * 0.5 + n2(p * 2.1 + 3.0) * 0.3 + n2(p * 4.3 + 7.0) * 0.2; }
float stars(vec2 q, float many, float size) {
	vec2 c = floor(q * many); vec2 at = vec2(h(c), h(c + 19.0)) * 0.7 + 0.15; float r = h(c + 41.0);
	return step(0.55, r) * (1.0 - smoothstep(size * r * 0.6, size * r, length(fract(q * many) - at)));
}
// One leaning spiral in each square of a net; how bright it is, and how near its heart.
vec2 spiral(vec2 q, float many, float seed) {
	vec2 c = floor(q * many) + seed; vec2 f = fract(q * many) - 0.5 - (vec2(h(c), h(c + 5.0)) - 0.5) * 0.3;
	float a = h(c + 9.0) * 6.28; f = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * f; f.y *= mix(1.3, 3.2, h(c + 13.0));
	float r = length(f) / mix(0.20, 0.36, h(c + 17.0)); float t = atan(f.y, f.x);
	float arm = 0.5 + 0.5 * sin(2.0 * t + 5.5 * log(r + 0.08) + TIME * 0.12);
	return vec2(step(0.25, h(c + 23.0)) * smoothstep(1.0, 0.25, r) * mix(arm, 1.0, smoothstep(0.35, 0.1, r)), smoothstep(0.26, 0.14, r) * step(0.25, h(c + 23.0)));
}
void vertex() { world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; world_n = normalize(MODEL_NORMAL_MATRIX * NORMAL); }
void fragment() {
	vec3 e = normalize(world - CAMERA_POSITION_WORLD); vec3 b = abs(e);
	vec2 q = b.y > max(b.x, b.z) ? e.xz / b.y : (b.x > b.z ? e.yz / b.x + 7.0 : e.xy / b.z + 13.0);
	q += world.xy * 0.00035 + world.z * 0.0002;            // a little of it moves with the skin
	float cloud = haze(q * 5.0); float cloud2 = haze(q * 4.0 + 31.0);
	vec3 c = vec3(0.035, 0.030, 0.115);
	c = mix(c, vec3(0.11, 0.07, 0.30), step(0.46, cloud)); c = mix(c, vec3(0.24, 0.10, 0.44), step(0.57, cloud)); c = mix(c, vec3(0.50, 0.16, 0.50), step(0.67, cloud));
	c = mix(c, vec3(0.06, 0.18, 0.42), step(0.60, cloud2) * 0.85); c = mix(c, vec3(0.10, 0.36, 0.62), step(0.70, cloud2) * 0.85);
	vec2 g = spiral(q, 4.5, 0.0); vec2 k = spiral(q + 0.37, 9.0, 57.0);
	c = mix(c, vec3(0.36, 0.40, 0.86), step(0.22, k.x)); c = mix(c, vec3(0.74, 0.80, 1.0), step(0.55, k.x));
	c = mix(c, vec3(0.62, 0.24, 0.66), step(0.18, g.x)); c = mix(c, vec3(0.98, 0.52, 0.58), step(0.40, g.x)); c = mix(c, vec3(1.0, 0.84, 0.66), step(0.64, g.x)); c = mix(c, vec3(1.0, 0.98, 0.90), max(step(0.5, g.y), step(0.5, k.y)));
	c += stars(q, 46.0, 0.10) * vec3(1.0, 0.95, 0.85) + stars(q + 3.0, 100.0, 0.13) * vec3(0.6, 0.75, 1.0);
	float up = smoothstep(-0.3, 0.9, world_n.y); c *= mix(0.62, 1.12, up);      // enough shape to tell its body
	float f = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0); c += smoothstep(0.62, 0.70, f) * vec3(0.10, 0.10, 0.26) + smoothstep(0.82, 0.88, f) * vec3(0.32, 0.30, 0.55) * up;
	ALBEDO = mix(c * power, vec3(1.2), flash);
}
