// Clouds like sheets of steel that turn round one hole; the light the city climbs to comes through it.
shader_type sky;
uniform vec3 hole = vec3(0.0, 420.0, -178.0);
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void sky() {
	vec3 d = EYEDIR, low = vec3(0.50, 0.52, 0.575); vec3 c = mix(low, vec3(0.30, 0.315, 0.37), smoothstep(0.0, 0.45, d.y));
	if (d.y > 0.01) {
		vec2 p = (POSITION + d * (hole.y - POSITION.y) / d.y).xz - hole.xz; float r = length(p) / 100.0, a = atan(p.y, p.x) + 1.6 * log(r + 0.3) - TIME * 0.006, n = n2(vec2(cos(a), sin(a)) * 2.0 + log(r + 0.2) * 2.6) * 0.75 + n2(vec2(cos(a), sin(a)) * 5.0 + vec2(log(r + 0.2) * 5.0, 9.0)) * 0.25, far = smoothstep(13.0, 5.0, r);
		vec3 s = mix(vec3(0.255, 0.27, 0.32), vec3(0.315, 0.33, 0.385), step(0.42, n)); s = mix(s, vec3(0.39, 0.405, 0.455), step(0.60, n)); s = mix(s, vec3(0.50, 0.515, 0.56), step(0.76, n)); c = mix(c, s, far);
		float k = r + 0.7 * (n - 0.5); c = mix(c, vec3(0.56, 0.575, 0.62), step(k, 1.7) * far); c = mix(c, vec3(0.76, 0.77, 0.80), step(k, 1.2)); c = mix(c, vec3(1.0, 0.98, 0.97), step(k, 0.75));
	}
	float y = d.y, x = atan(d.x, -d.z); for (int i = 0; i < 2; i++) { float m = float(i), g = x * (34.0 + 22.0 * m) + m * 3.0, t = pow(h(vec2(floor(g), m + 2.0)), 3.0) * (0.20 - 0.07 * m), e = abs(fract(g) - 0.5); c = mix(c, mix(vec3(0.455, 0.475, 0.53), vec3(0.40, 0.42, 0.475), m), step(y, t * (1.0 - 0.7 * e)) * step(e, 0.36)); }      // more of the city, far off
	COLOR = mix(c, low, smoothstep(0.05, 0.0, y) * 0.8);
}
