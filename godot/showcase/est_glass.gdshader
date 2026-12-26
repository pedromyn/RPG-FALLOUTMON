// Old glass of the bells: nearly invisible in its middle, milky at its edge, with hard bands of light.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform vec3 tint : source_color = vec3(0.75, 0.95, 0.95);
uniform vec3 middle = vec3(0.0);
uniform float fill = 0.0;                        // how much of the sky inside the bell replaces the one outside; from outside you still see in a little
uniform float tall = 30.0;
uniform vec3 low : source_color = vec3(0.40, 0.36, 0.75);
uniform vec3 high : source_color = vec3(0.05, 0.06, 0.20);
varying vec3 pos;
void vertex() { pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float edge = 1.0 - abs(dot(normalize(NORMAL), VIEW)); vec3 s = pos - middle; float a = atan(s.x, s.z);
	float band = smoothstep(0.02, 0.0, abs(fract(a * 0.955 + s.y * 0.012) - 0.30) - 0.045) + smoothstep(0.01, 0.0, abs(fract(a * 0.955 + s.y * 0.012) - 0.40) - 0.012); band *= smoothstep(2.0, 9.0, s.y) * smoothstep(0.15, 0.45, edge);
	ALBEDO = mix(tint, vec3(1.0), 0.35 + 0.4 * band); ALPHA = clamp(0.055 + 0.46 * smoothstep(0.55, 1.0, edge) + 0.26 * band, 0.0, 0.75);
	if (fill > 0.0) { float h = clamp(s.y / tall, 0.0, 1.0); vec3 sky = mix(low, high, smoothstep(0.0, 0.75, h)); float far = length(CAMERA_POSITION_WORLD.xz - middle.xz) < tall * 0.86 ? 1.0 : 0.62; ALBEDO = mix(sky, vec3(1.0), 0.16 * band + 0.25 * smoothstep(0.8, 1.0, edge) * (1.0 - step(1.0, far))); ALPHA = fill * far; }
}
