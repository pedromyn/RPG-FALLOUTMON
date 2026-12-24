// An evening that never gets dark: violet above, rose below, great soft clouds, stars with four points and a slow curtain of green light.
shader_type sky;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void sky() {
	vec3 d = EYEDIR; float y = d.y, x = atan(d.x, -d.z); vec3 c = mix(vec3(1.0, 0.82, 0.92), vec3(0.78, 0.66, 0.96), smoothstep(0.0, 0.24, y)); c = mix(c, vec3(0.45, 0.46, 0.88), smoothstep(0.18, 0.55, y)); c = mix(c, vec3(0.24, 0.24, 0.62), smoothstep(0.5, 1.0, y));
	float wave = 0.52 + 0.10 * sin(x * 2.0 + TIME * 0.05) + 0.05 * sin(x * 5.0 - TIME * 0.08), up = (y - wave) / 0.30; float rays = 0.6 + 0.4 * step(0.5, n2(vec2(x * 16.0 + TIME * 0.05, 1.0))); c = mix(c, vec3(0.50, 0.96, 0.84), step(0.0, up) * smoothstep(1.0, 0.0, up) * 0.42 * rays);
	vec2 s = d.xz / (0.35 + max(y, 0.0)) * 9.0, k = floor(s), f = fract(s) - 0.5; float r = h(k); vec2 o = f - (vec2(h(k + 3.1), h(k + 7.7)) - 0.5) * 0.5; float star = abs(o.x) * abs(o.y) * 60.0 + length(o) * 5.0; c = mix(c, vec3(1.0, 0.97, 1.0), step(star, 0.55 * smoothstep(0.80, 1.0, r)) * smoothstep(0.24, 0.40, y));
	vec2 p = vec2(x * 2.2, y * 5.0); float puff = n2(p * 1.2 + vec2(TIME * 0.004, 2.0)) * 0.56 + n2(p * 3.0 + 4.0) * 0.30 + n2(p * 7.0) * 0.14, cover = puff + 0.16 * smoothstep(0.34, 0.04, y) - 0.05; float lit = puff - (n2((p + vec2(0.10, 0.16)) * 1.2 + vec2(TIME * 0.004, 2.0)) * 0.56 + n2((p + vec2(0.10, 0.16)) * 3.0 + 4.0) * 0.30);
	vec3 cloud = mix(vec3(0.86, 0.74, 0.97), vec3(1.0, 0.90, 0.97), step(0.04, lit)); c = mix(c, cloud, step(0.56 + 0.5 * smoothstep(0.45, 0.75, y), cover)); c = mix(c, vec3(1.0, 0.97, 1.0), step(0.56 + 0.5 * smoothstep(0.45, 0.75, y), cover) * step(cover, 0.575));
	COLOR = mix(c, vec3(0.86, 0.78, 0.94), smoothstep(0.03, -0.03, y));
}
