// The swept city: setts, slabs and the ringed paving of the square, with the light of the shop windows on it. Past the white line at LINE the wild ground begins.
shader_type spatial;
render_mode cull_back, ambient_light_disabled, specular_disabled;
uniform vec2 home;                // where the city stands in the world
const float LINE = 50.0;
const vec2 FOUNT = vec2(0.0, -54.0);
varying vec3 w;
varying vec3 l;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; l = w - vec3(home.x, 0.0, home.y); }
vec3 slabs(vec2 p, vec2 size, vec3 a, vec3 b, float gap, float blur) {
	vec2 g = p / size; g.x += 0.5 * mod(floor(g.y), 2.0); vec2 f = fract(g); vec2 e = min(f, 1.0 - f) * size;
	return mix(a, b, 0.25 + 0.5 * step(0.5, h(floor(g)))) * mix(1.0, mix(0.80, 1.0, smoothstep(gap - blur, gap + blur, min(e.x, e.y))), clamp(size.y / (blur * 4.0) , 0.0, 1.0));
}
void fragment() {
	vec2 p = l.xz; float blur = max(fwidth(p.x), fwidth(p.y)) * 0.8 + 0.003; float a = abs(p.x);
	vec3 c;
	bool cross_ = p.y < 10.0 && p.y > -2.0 && a > 7.0;
	if (l.y > 0.07) {             // pavements
		c = slabs(p, vec2(1.2, 0.8), vec3(0.86, 0.79, 0.74), vec3(0.94, 0.87, 0.80), 0.012, blur);
		float front = p.y > -30.0 ? 12.0 - a : 60.0; c += vec3(0.22, 0.13, 0.02) * step(front, 1.9 + 0.12 * sin(p.y * 1.57)) * step(0.0, front) + vec3(0.10, 0.06, 0.0) * step(front, 2.9) * step(0.0, front);
	} else if (p.y < -30.0) {     // the square
		vec2 q = p - FOUNT; float r = length(q), an = atan(q.x, q.y), ring = floor(r / 1.6), f = fract(r / 1.6), n = max(8.0, floor(ring * 1.6 * 6.283 / 1.9 / 8.0) * 8.0), s = fract(an / 6.28318 * n + 0.5 * mod(ring, 2.0));
		float e = min(min(f, 1.0 - f) * 1.6, min(s, 1.0 - s) * r * 6.283 / n);
		c = mix(vec3(0.90, 0.82, 0.75), vec3(0.97, 0.90, 0.82), h(vec2(ring, floor(an / 6.28318 * n + 0.5 * mod(ring, 2.0)))));
		float star = abs(fract(an / 6.28318 * 12.0 + 0.5) - 0.5) * 2.0; if (r < 24.0 && star < 0.62 * (1.0 - r / 24.0) + 0.02) c = vec3(0.80, 0.52, 0.45);
		if (abs(r - 24.6) < 0.8 || abs(r - 7.2) < 0.4) c = vec3(0.45, 0.52, 0.62);
		c *= mix(0.84, 1.0, smoothstep(0.012 - blur, 0.012 + blur, e));
	} else {
		c = slabs(p.yx, vec2(0.34, 0.22), vec3(0.56, 0.54, 0.63), vec3(0.66, 0.63, 0.69), 0.010, blur);
		if (!cross_ && a > 4.2) c = mix(vec3(0.50, 0.49, 0.60), vec3(0.54, 0.52, 0.62), step(0.5, n2(p * 0.8)));
		if (!cross_ && abs(a - 4.2) < 0.07) c = vec3(0.90, 0.86, 0.82);
		if (cross_ && abs(p.y - 4.0) < 0.08 && fract(p.x / 3.0) < 0.6) c = vec3(0.95, 0.90, 0.82);
		if (a < 7.0 && ((p.y > 10.8 && p.y < 13.8) || (p.y < -2.8 && p.y > -5.8)) && fract(p.x + 0.25) < 0.55) c = vec3(0.98, 0.95, 0.90);
		c += vec3(0.09, 0.05, -0.02) * step(6.0, a) * step(a, 7.0) * step(p.y, 44.0);
	}
	if (p.y > LINE - 0.45) {      // nothing beyond is swept
		float n = n2(p * 0.5) * 0.6 + n2(p * 2.1) * 0.4; vec3 road = mix(vec3(0.52, 0.49, 0.55), vec3(0.60, 0.56, 0.58), step(0.5, n));
		float crack = step(abs(n2(p * 0.7) - 0.5), 0.018) + step(abs(n2(p * 0.5 + 9.0) - 0.5), 0.014); road = mix(road, vec3(0.30, 0.42, 0.16), clamp(crack, 0.0, 1.0));
		vec3 soil = mix(vec3(0.34, 0.44, 0.17), vec3(0.50, 0.50, 0.24), step(0.52, n)); c = mix(road, soil, step(0.0, a - 6.5 + (n - 0.5) * 7.0 + (p.y - LINE) * 0.07));
		if (p.y < LINE) c = vec3(1.0, 0.98, 0.95);
	}
	ALBEDO = c; EMISSION = c * vec3(0.54, 0.47, 0.62); ROUGHNESS = 1.0;
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 5.0); if (p.y < LINE && l.y < 0.07) EMISSION += f * vec3(0.24, 0.15, 0.10);      // polished
}
void light() {
	if (LIGHT_IS_DIRECTIONAL) { DIFFUSE_LIGHT += vec3(0.46, 0.50, 0.36) * smoothstep(0.35, 0.65, ATTENUATION) * smoothstep(-0.05, 0.10, dot(NORMAL, LIGHT)) * LIGHT_COLOR / PI; }
	else { DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.7; }
}
