// A sea of liquid metal: heavy, slow, in four greys, with a long streak of light below the shaft and rings that run out from it.
shader_type spatial;
render_mode unshaded, shadows_disabled;
uniform vec2 shaft = vec2(0.0, -175.0);
varying vec3 w;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float far = length(VERTEX), r = length(w.xz - shaft); vec2 q = w.xz * 0.030; q += 1.4 * vec2(n2(q + TIME * 0.03), n2(q + 7.0 - TIME * 0.02)); float n = n2(q * 1.3) * 0.65 + n2(q * 3.1 + 4.0) * 0.35;
	vec3 c = mix(vec3(0.19, 0.20, 0.25), vec3(0.27, 0.285, 0.335), step(0.40, n)); c = mix(c, vec3(0.38, 0.40, 0.455), step(0.55, n)); c = mix(c, vec3(0.66, 0.68, 0.73), step(abs(n - 0.60), 0.012));
	float wave = fract(r / 17.0 - TIME * 0.05 + 0.25 * n); c = mix(c, vec3(0.86, 0.88, 0.92), step(wave, 0.07) * smoothstep(150.0, 40.0, r)); c = mix(c, vec3(1.0, 0.96, 0.95), smoothstep(13.0, 12.0, r + 5.0 * n));
	vec2 to = normalize(shaft - CAMERA_POSITION_WORLD.xz), v = w.xz - CAMERA_POSITION_WORLD.xz; float side = abs(v.x * to.y - v.y * to.x), glint = step(0.52, n2(vec2(side * 0.12, dot(v, to) * 0.5 - TIME * 0.3))); c = mix(c, vec3(0.95, 0.93, 0.95), glint * step(side, 6.0 + far * 0.035) * smoothstep(10.0, 60.0, far) * 0.85);
	ALBEDO = mix(c, vec3(0.50, 0.52, 0.575), smoothstep(200.0, 900.0, far) * 0.92);
}
