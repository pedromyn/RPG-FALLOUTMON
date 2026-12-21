shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled;

uniform vec4 steam_color : source_color = vec4(0.86, 0.90, 0.92, 0.55);

varying vec2 v_uv;

void vertex() {
	v_uv = UV;
	VERTEX.y += TIME * 0.15;
	VERTEX.x += sin(TIME * 2.0 + VERTEX.y * 4.0) * 0.03;
}

void fragment() {
	float d = distance(v_uv, vec2(0.5));
	float a = smoothstep(0.5, 0.12, d) * steam_color.a;
	ALBEDO = steam_color.rgb;
	ALPHA = a * (0.7 + 0.3 * sin(TIME * 3.0));
}
