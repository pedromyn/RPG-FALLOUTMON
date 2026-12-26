// The ground of the hollow: moss in flat patches, a path of pale stone, and under each bell the floor of its own weather.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
uniform vec3 middle = vec3(0.0);
uniform vec4 bells[5];                          // x, z, radius, kind: 0 rain, 1 flowers, 2 leaves, 3 night, 4 the Seed
uniform vec2 road[11];
uniform vec3 shade : source_color = vec3(0.60, 0.52, 0.66);
varying vec3 pos;
varying vec3 pos_n;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
vec2 crack(vec2 p) {
	vec2 i = floor(p), f = fract(p); float a = 9.0, b = 9.0, id = 0.0;
	for (int y = -1; y < 2; y++) for (int x = -1; x < 2; x++) { vec2 g = vec2(float(x), float(y)); vec2 o = g + 0.5 + 0.42 * (vec2(h(i + g), h(i + g + 17.0)) * 2.0 - 1.0) - f; float d = dot(o, o); if (d < a) { b = a; a = d; id = h(i + g + 5.0); } else if (d < b) b = d; }
	return vec2(sqrt(b) - sqrt(a), id);
}
void vertex() { pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; pos_n = normalize(MODEL_NORMAL_MATRIX * NORMAL); }
void fragment() {
	vec2 s = pos.xz - middle.xz; float near = smoothstep(120.0, 30.0, length(VERTEX)); float a = n2(s * 0.16), b = n2(s * 0.75), t = n2(s * 2.6); float mossy = a * 0.7 + b * 0.3; vec3 glow = vec3(0.0);
	vec3 c = mix(vec3(0.36, 0.70, 0.62), vec3(0.54, 0.82, 0.66), smoothstep(0.46, 0.50, mossy)); c = mix(c, vec3(0.74, 0.90, 0.72), smoothstep(0.64, 0.67, mossy)); c = mix(c, vec3(0.80, 0.66, 0.86), smoothstep(0.66, 0.69, n2(s * 0.09 + 9.0))); c *= 0.94 + 0.10 * step(0.55, t) * near;
	float d = 99.0; for (int i = 0; i < 10; i++) { vec2 u = road[i], v = road[i + 1] - u; d = min(d, length(s - u - v * clamp(dot(s - u, v) / dot(v, v), 0.0, 1.0))); }
	d += 1.1 * (n2(s * 0.5) - 0.5); vec2 k = crack(s / 1.7); float way = smoothstep(3.0, 2.9, d) * smoothstep(0.07, 0.10, k.x); vec3 stone = mix(vec3(0.84, 0.80, 0.92), vec3(0.96, 0.92, 0.95), k.y);
	for (int i = 0; i < 5; i++) {
		vec2 q = s - bells[i].xy; float r = length(q), R = bells[i].z; if (r > R) continue; float w = bells[i].w; float g = n2(q * 0.35 + w * 7.0) * 0.65 + b * 0.35;
		if (w < 0.5) { float ring = smoothstep(0.80, 0.86, sin(length(q - vec2(5.0, -3.0)) * 2.6)) + smoothstep(0.80, 0.86, sin(length(q + vec2(7.0, 6.0)) * 2.6)); c = mix(vec3(0.16, 0.42, 0.58), vec3(0.26, 0.58, 0.70), smoothstep(0.45, 0.48, g)); c = mix(c, vec3(0.72, 0.94, 0.98), clamp(ring, 0.0, 1.0) * smoothstep(0.35, 0.55, n2(q * 0.4)) * 0.8); }
		else if (w < 1.5) { c = mix(vec3(0.50, 0.80, 0.44), vec3(0.74, 0.92, 0.52), smoothstep(0.46, 0.49, g)); c = mix(c, vec3(1.0, 0.78, 0.88), step(0.86, h(floor(q * 1.6))) * smoothstep(0.30, 0.22, length(fract(q * 1.6) - 0.5)) * near); }
		else if (w < 2.5) { c = mix(vec3(0.60, 0.22, 0.42), vec3(0.86, 0.36, 0.42), smoothstep(0.40, 0.43, g)); c = mix(c, vec3(1.0, 0.66, 0.50), smoothstep(0.60, 0.63, g)); c *= 0.9 + 0.2 * step(0.6, n2(q * 3.0)); }
		else if (w < 3.5) { c = mix(vec3(0.13, 0.13, 0.34), vec3(0.20, 0.22, 0.50), smoothstep(0.45, 0.48, g)); float spot = step(0.90, h(floor(q * 1.1))) * smoothstep(0.22, 0.16, length(fract(q * 1.1) - 0.5)); glow = vec3(0.25, 0.9, 1.0) * spot; stone = vec3(0.42, 0.42, 0.72); }
		else { c = mix(vec3(0.20, 0.22, 0.44), vec3(0.30, 0.34, 0.58), smoothstep(0.45, 0.48, g)); c = mix(c, vec3(0.54, 0.46, 0.36), smoothstep(12.0, 9.0, r + 3.0 * g)); float v = smoothstep(0.05, 0.02, abs(n2(q * 0.45) - 0.5)) * smoothstep(R * 0.9, 6.0, r); glow = vec3(1.0, 0.74, 0.30) * v * 0.8; stone = vec3(0.50, 0.48, 0.74); way *= smoothstep(9.0, 12.0, r); }
	}
	c = mix(c, stone, way); if (pos_n.y < 0.72) c = mix(vec3(0.46, 0.44, 0.70), vec3(0.60, 0.58, 0.80), step(0.5, n2(vec2(s.x + s.y, pos.y * 2.0) * 0.4)));
	ALBEDO = c; EMISSION = c * shade + glow * (1.0 - way);
}
#include "res://showcase/shade.gdshaderinc"
void light() {
	if (LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT += (vec3(1.0) - shade) * smoothstep(-0.05, 0.05, dot(NORMAL, LIGHT)) * smoothstep(0.35, 0.65, ATTENUATION) * clouds(pos) * LIGHT_COLOR / PI;
	else DIFFUSE_LIGHT += smoothstep(-0.1, 0.35, dot(NORMAL, LIGHT)) * ATTENUATION * LIGHT_COLOR / PI;
}
