// Houses seen from afar, many of them in one mesh: the tones of toon.gdshader without its details. The colour comes with each corner, its shadow colour in UV and UV2.x, and UV2.y is how much it glows by itself.
shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, specular_disabled;
#include "res://showcase/shade.gdshaderinc"
varying vec3 shade;
varying float glow;
varying vec3 world;
varying vec3 world_n;
vec3 to_linear(vec3 c) { return mix(pow((c + 0.055) / 1.055, vec3(2.4)), c / 12.92, lessThan(c, vec3(0.04045))); }
void vertex() {
	shade = vec3(UV, UV2.x);
	glow = UV2.y;
	if (!OUTPUT_IS_SRGB) { COLOR.rgb = to_linear(COLOR.rgb); shade = to_linear(shade); }
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_n = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}
void fragment() {
	if (!FRONT_FACING) { NORMAL = -NORMAL; }
	vec3 sunk = 1.0 - (1.0 - shade) * vec3(0.72, 0.70, 0.40);
	ALBEDO = glow > 0.0 ? vec3(0.0) : COLOR.rgb;
	EMISSION = glow > 0.0 ? COLOR.rgb * glow : COLOR.rgb * shade * mix(sunk, vec3(1.0), smoothstep(-0.35, -0.25, world_n.y) * 0.45 + smoothstep(0.30, 0.42, world_n.y) * 0.30);
	ROUGHNESS = 1.0;
}
void light() {
	if (LIGHT_IS_DIRECTIONAL) {
		float nl = dot(NORMAL, LIGHT), sun = smoothstep(0.35, 0.65, ATTENUATION) * clouds(world);
		DIFFUSE_LIGHT += (vec3(1.0) - shade) * smoothstep(-0.06, 0.06, nl) * sun * mix(0.80, 1.12, smoothstep(0.46, 0.58, nl)) * LIGHT_COLOR / PI;
	} else { DIFFUSE_LIGHT += smoothstep(-0.1, 0.35, dot(NORMAL, LIGHT)) * ATTENUATION * LIGHT_COLOR / PI; }
}
