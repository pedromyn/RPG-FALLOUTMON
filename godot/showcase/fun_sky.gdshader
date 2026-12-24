// A sky of ash, in flat bands, without a sun.
shader_type sky;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void sky() {
	vec3 d = EYEDIR; vec2 p = d.xz / (abs(d.y) + 0.22); float n = n2(p * vec2(1.1, 2.6)) * 0.6 + n2(p * vec2(3.0, 7.0) + 4.0) * 0.3 + n2(p * 14.0) * 0.1;
	vec3 c = mix(vec3(0.44, 0.45, 0.48), vec3(0.52, 0.53, 0.555), step(0.40, n)); c = mix(c, vec3(0.61, 0.615, 0.635), step(0.54, n)); c = mix(c, vec3(0.70, 0.705, 0.72), step(0.68, n)); COLOR = mix(c, vec3(0.66, 0.665, 0.68), smoothstep(0.26, 0.0, d.y));
}
