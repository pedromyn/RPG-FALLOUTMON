// The ground of the steel city: six-sided plates, some polished so that they mirror the sky, and thin lines of light. On the square three cuts, the mark of its people.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
uniform vec4 mark = vec4(0.0, 0.0, 0.0, 0.0);      // x and z of the middle of a square, its radius, 1 for the cuts
varying vec3 w;
varying vec3 wn;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }
void fragment() {
	float far = length(VERTEX), near = smoothstep(120.0, 50.0, far); vec2 p = (abs(wn.y) > 0.5 ? w.xz : vec2(w.x + w.z, w.y)) / 2.6, s = vec2(1.0, 1.7320508), a = mod(p, s) - s * 0.5, b = mod(p - s * 0.5, s) - s * 0.5, q = dot(a, a) < dot(b, b) ? a : b, id = p - q; float e = 0.5 - max(abs(q.x), dot(abs(q), s * 0.5)), t = h(floor(id * 2.0 + 0.5));
	vec3 c = mix(vec3(0.33, 0.34, 0.37), vec3(0.42, 0.43, 0.46), t); float sky = n2(w.xz * vec2(0.10, 0.45) + far * 0.02); c = mix(c, mix(vec3(0.56, 0.58, 0.62), vec3(0.74, 0.76, 0.80), step(0.55, sky)), step(0.62, t)); c = mix(c, vec3(0.17, 0.17, 0.21), smoothstep(0.045, 0.025, e) * near);
	float hot = 0.0;
	if (mark.z > 0.0) {
		vec2 v = w.xz - mark.xy; float r = length(v); hot = step(abs(r - mark.z * 0.80), 0.16) + step(abs(r - mark.z * 0.86), 0.05); c = mix(c, c * 0.60, step(r, mark.z * 0.80) * 0.5);
		if (mark.w > 0.5) { vec2 u = mat2(vec2(0.86, 0.50), vec2(-0.50, 0.86)) * v; for (int i = -1; i <= 1; i++) { float k = float(i), l = mark.z * (0.62 - 0.10 * abs(k)), d = abs(u.x - k * mark.z * 0.24 - 0.006 * u.y * u.y) - mark.z * 0.055 * sqrt(max(0.0, 1.0 - u.y * u.y / (l * l))) + (abs(u.y) > l ? 9.0 : 0.0); c = mix(c, vec3(0.10, 0.07, 0.10), step(d, 0.35)); hot += step(d, 0.0); } }
	}
	hot = min(hot, 1.0); ALBEDO = c * (1.0 - hot); EMISSION = mix(c * vec3(0.56, 0.58, 0.68), vec3(0.98, 0.13, 0.20), hot);
}
void light() { if (LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT += vec3(0.50, 0.49, 0.47) * smoothstep(0.35, 0.65, ATTENUATION) * step(0.05, dot(NORMAL, LIGHT)) * LIGHT_COLOR / PI; else DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.8; }
