// Sand and paving: dunes with ripples in flat tones, and by the houses slabs over which the sand has blown.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
uniform float paved = 0.0;
varying vec3 w;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float far = length(VERTEX), near = smoothstep(80.0, 30.0, far), n = n2(w.xz * 0.05) * 0.6 + n2(w.xz * 0.21) * 0.4; vec3 c = mix(vec3(0.88, 0.62, 0.40), vec3(0.95, 0.72, 0.48), step(0.48, n)); float rip = sin(w.x * 1.1 + w.z * 3.2 + 5.0 * n2(w.xz * 0.16)); c = mix(c, c * 0.88, step(0.55, rip) * near);
	if (paved > 0.5) {
		vec2 p = w.xz * 0.55; p.x += 0.5 * mod(floor(p.y), 2.0); vec2 f = fract(p); vec3 s = mix(vec3(0.70, 0.50, 0.42), vec3(0.79, 0.59, 0.48), h(floor(p))); vec2 q = w.xz - vec2(0.0, -21.0);
		if (w.z < 8.0) { float r = length(q), a = atan(q.x, q.y), star = r * (0.86 + 0.14 * abs(cos(a * 4.0))); s = mix(s, vec3(0.18, 0.28, 0.48), step(abs(star - 19.0), 0.9)); s = mix(s, vec3(0.92, 0.66, 0.26), step(abs(star - 17.2), 0.35) + step(abs(star - 20.8), 0.35)); float k = abs(fract(a * 10.0 / 6.2832) - 0.5); s = mix(s, vec3(0.18, 0.28, 0.48), step(abs(r - 11.0), 2.6) * step(k, 0.22)); s = mix(s, vec3(0.92, 0.66, 0.26), step(r, 3.2)); }
		s = mix(s, vec3(0.42, 0.28, 0.32), smoothstep(0.045, 0.02, min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y))) * near); c = mix(s, c, step(0.60, n2(w.xz * 0.13 + 9.0) * 0.75 + n2(w.xz * 0.9) * 0.25 + smoothstep(9.0, 30.0, abs(w.x)) * 0.10 - 0.16 * step(w.z, 8.0) * smoothstep(33.0, 24.0, length(q))));
	}
	ALBEDO = c; EMISSION = c * vec3(0.50, 0.45, 0.68);
}
void light() { if (LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT += vec3(0.60, 0.50, 0.30) * smoothstep(0.35, 0.65, ATTENUATION) * smoothstep(0.10, 0.18, dot(NORMAL, LIGHT)) * LIGHT_COLOR / PI; else DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.8; }
