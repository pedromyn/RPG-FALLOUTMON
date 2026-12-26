// The sea of clouds: soft hills that drift, in flat tones, gold where the sun falls on them and lilac in the hollows.
shader_type spatial;
render_mode unshaded, shadows_disabled;
uniform vec3 sun = vec3(0.5, 0.3, 0.6);
varying vec3 w;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float puff(vec2 p) { float a = 1.0 - abs(2.0 * n2(p) - 1.0); return a * a; }
float land(vec2 p) { p += TIME * vec2(0.8, 0.3); return n2(p * 0.007) * 26.0 + puff(p * 0.017) * 13.0 + puff(p * 0.043 + 3.0) * 5.5 + puff(p * 0.11) * 1.8; }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; w.y += land(w.xz); VERTEX.y += land(w.xz); }
void fragment() {
	float e = 2.5, a = land(w.xz), far = length(VERTEX); vec3 n = normalize(vec3(a - land(w.xz + vec2(e, 0.0)), e, a - land(w.xz + vec2(0.0, e)))); float l = dot(n, normalize(sun)), k = a / 40.0;
	vec3 c = mix(vec3(0.70, 0.62, 0.86), vec3(0.88, 0.76, 0.90), smoothstep(0.20, 0.34, l + k * 0.35)); c = mix(c, vec3(1.0, 0.91, 0.88), smoothstep(0.44, 0.60, l + k * 0.35)); c = mix(c, vec3(1.0, 0.975, 0.92), smoothstep(0.70, 0.86, l + k * 0.35));
	ALBEDO = mix(c, vec3(0.98, 0.79, 0.74), smoothstep(260.0, 1100.0, far) * 0.9);
}
