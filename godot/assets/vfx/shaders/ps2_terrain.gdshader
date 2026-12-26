shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec4 albedo : source_color = vec4(0.42, 0.55, 0.28, 1.0);
uniform float roughness : hint_range(0.0, 1.0) = 0.88;
uniform float metallic : hint_range(0.0, 1.0) = 0.0;
uniform float dither_strength : hint_range(0.0, 0.25) = 0.045;
uniform vec4 rim_color : source_color = vec4(1.0, 0.90, 0.70, 1.0);
uniform float rim_strength : hint_range(0.0, 1.0) = 0.10;
uniform sampler2D detail : source_color, hint_default_white, filter_nearest_mipmap, repeat_enable;
uniform float detail_scale = 0.4;

varying vec3 v_world;
varying vec3 v_normal;

void vertex() {
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_normal = abs((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

float hash21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec2 grid = floor(v_world.xz * 2.0);
	float n = hash21(grid) * 0.08 + hash21(grid + 19.2) * 0.04;
	// Project along the dominant axis so tops and sides both keep the same texel size.
	vec2 uv = v_normal.y > 0.5 ? v_world.xz : (v_normal.x > v_normal.z ? v_world.zy : v_world.xy);
	vec3 base = albedo.rgb * texture(detail, uv * detail_scale).rgb * (0.94 + n);

	float dither = hash21(FRAGCOORD.xy) - 0.5;
	base += dither * dither_strength;

	float rim = pow(1.0 - clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0), 2.4) * rim_strength;
	ALBEDO = clamp(base + rim_color.rgb * rim, 0.0, 1.0);
	ROUGHNESS = roughness;
	METALLIC = metallic;
	SPECULAR = 0.25;
}
