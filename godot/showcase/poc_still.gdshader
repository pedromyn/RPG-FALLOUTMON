// Fire that stopped burning in the middle of a flicker: hard as amber, bright at its heart, violet at its tips. Nothing in it moves.
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float tall = 9.0;
uniform float power = 1.0;
varying float y;
varying vec3 n;
void vertex() { y = VERTEX.y / tall; n = normalize(MODEL_NORMAL_MATRIX * NORMAL); }
void fragment() {
	float f = 1.0 - abs(dot(NORMAL, VIEW)); float face = 0.80 + 0.35 * step(0.15, n.x * 0.7 + n.y * 0.4 + n.z * 0.3) ;
	vec3 c = mix(vec3(1.0, 0.90, 0.45), vec3(1.0, 0.48, 0.16), smoothstep(0.0, 0.38, y)); c = mix(c, vec3(0.86, 0.20, 0.42), smoothstep(0.35, 0.68, y)); c = mix(c, vec3(0.45, 0.22, 0.80), smoothstep(0.65, 1.0, y));
	ALBEDO = (c * face + vec3(1.0, 0.75, 0.6) * smoothstep(0.62, 0.80, f) * 0.5) * power;
}
