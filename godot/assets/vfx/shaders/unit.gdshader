shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec4 albedo : source_color = vec4(0.8, 0.7, 0.55, 1.0);
uniform vec4 team_rim : source_color = vec4(0.35, 0.75, 1.0, 1.0);
uniform vec4 emission_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float emission_energy = 0.0;
uniform float roughness : hint_range(0.0, 1.0) = 0.72;
uniform float metallic : hint_range(0.0, 1.0) = 0.05;
uniform float hit_flash : hint_range(0.0, 1.0) = 0.0;
uniform float dither_strength : hint_range(0.0, 0.2) = 0.03;

void fragment() {
	float wrap = clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0);
	float rim = pow(1.0 - wrap, 2.0);
	float bands = floor(wrap * 3.0) / 3.0;
	vec3 col = albedo.rgb * (0.42 + 0.58 * bands);
	col += team_rim.rgb * rim * 0.38;
	col = mix(col, vec3(1.0), hit_flash);
	float dither = fract(sin(dot(FRAGCOORD.xy, vec2(12.9898, 78.233))) * 43758.5453) - 0.5;
	col += dither * dither_strength;
	ALBEDO = clamp(col, 0.0, 1.0);
	ROUGHNESS = roughness;
	METALLIC = metallic;
	EMISSION = emission_color.rgb * emission_energy + vec3(hit_flash);
}
