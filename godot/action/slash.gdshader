// The crescent behind a blade: white along the edge, coloured inside, gone in a quarter of a second. UV.x runs from where the cut began to the blade, UV.y from the inside to the edge.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
void fragment() {
	float left = COLOR.a, side = UV.y;
	float edge = smoothstep(0.70, 0.86, side);                              // a hard band of white, as if inked
	float hair = step(0.5, fract(side * 7.0 + 0.3)) * 0.22;                 // brush hairs in the colour
	float body = smoothstep(0.0, 0.55, side) * (0.62 - hair);
	float worn = step((1.0 - left) * 1.25 - 0.25, side * 0.75 + UV.x * 0.35);   // it is eaten away from the inside and from its tail
	ALBEDO = mix(COLOR.rgb * 1.25, vec3(2.1), edge);
	ALPHA = clamp(max(body, edge * 0.96) * worn * smoothstep(0.0, 0.25, left), 0.0, 1.0);
}
