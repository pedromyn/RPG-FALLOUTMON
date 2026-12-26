// The petals of the great white flower: white, gold and rose towards the heart, with fine veins. They breathe slowly.
// A petal lies along +Z of its own model, so its place there says how far out a point is.
shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, specular_disabled, fog_disabled;
#include "res://showcase/shade.gdshaderinc"
uniform float reach = 30.0;
uniform float sway = 0.5;
varying vec3 o;
varying vec3 w;
void vertex() {
	o = VERTEX; float far = clamp(length(VERTEX.yz) / reach, 0.0, 1.0); vec3 here = (MODEL_MATRIX * vec4(0.0, 0.0, 1.0, 0.0)).xyz;
	VERTEX.y += sway * far * far * sin(TIME * 0.8 + here.x * 2.0 + here.y * 3.0);
	w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	if (!FRONT_FACING) { NORMAL = -NORMAL; }
	float far = clamp(length(o.yz) / reach, 0.0, 1.0), side = o.x / (2.0 + 6.0 * sin(3.1416 * pow(far, 0.72)));
	vec3 c = mix(vec3(1.0, 0.74, 0.34), vec3(1.0, 0.80, 0.84), smoothstep(0.02, 0.20, far)); c = mix(c, vec3(1.0, 0.985, 0.96), smoothstep(0.16, 0.42, far));
	float line = abs(fract(side * 4.5 + 0.5) - 0.5), px = fwidth(side * 4.5); c = mix(c, vec3(0.90, 0.80, 0.90), (1.0 - smoothstep(0.03, 0.03 + px * 1.5, line)) * 0.75 * (1.0 - smoothstep(0.55, 0.92, far)) * (1.0 - smoothstep(0.1, 0.4, px)));
	ALBEDO = c; EMISSION = c * vec3(0.60, 0.57, 0.82) * shadow_tone(OUTPUT_IS_SRGB) + vec3(0.30, 0.17, 0.04) * (1.0 - smoothstep(0.0, 0.35, far));
}
void light() {
	if (LIGHT_IS_DIRECTIONAL) { DIFFUSE_LIGHT += vec3(0.56, 0.55, 0.34) * smoothstep(0.35, 0.65, ATTENUATION) * smoothstep(-0.03, 0.06, dot(NORMAL, LIGHT)) * LIGHT_COLOR / PI; }
	else { DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.4; }
}
