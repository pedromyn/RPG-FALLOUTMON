shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled;

uniform vec4 core_color : source_color = vec4(1.0, 0.86, 0.32, 1.0);
uniform vec4 edge_color : source_color = vec4(0.95, 0.24, 0.04, 1.0);

varying float v_seed;

void vertex() {
	vec3 origin = MODEL_MATRIX[3].xyz;
	v_seed = fract(origin.x * 3.7 + origin.z * 5.3) * 6.28;
	float up = 1.0 - UV.y;
	VERTEX.x += sin(TIME * 7.0 + v_seed + up * 4.0) * 0.10 * up;
}

void fragment() {
	float up = 1.0 - UV.y;
	// A licking tongue: wide at the base, a point at the top, with a height that flickers.
	float tall = 0.82 + 0.16 * sin(TIME * 9.0 + v_seed * 3.0);
	float h = up / tall;
	float wobble = 0.05 * sin(up * 16.0 - TIME * 11.0 + v_seed);
	float half_width = 0.46 * sqrt(max(0.0, 1.0 - h)) * smoothstep(-0.15, 0.25, h);
	float d = abs(UV.x - 0.5 + wobble) / max(half_width, 0.001);
	// Hard steps instead of a soft glow keep the PS2 look and stay visible on bright grass.
	if (d > 1.0 || h > 1.0) discard;
	ALBEDO = mix(core_color.rgb, edge_color.rgb, smoothstep(0.35, 0.75, max(d, h)));
	ALPHA = 0.94;
}
