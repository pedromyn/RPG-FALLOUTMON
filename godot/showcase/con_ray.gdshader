// The light a tower throws over the clouds. UV.y runs from the lamp outwards.
shader_type spatial;
render_mode unshaded, shadows_disabled, blend_add, cull_disabled, depth_draw_never, fog_disabled;
uniform float power = 0.3;
void fragment() { float edge = abs(dot(NORMAL, VIEW)); ALBEDO = vec3(1.0, 0.86, 0.55); ALPHA = clamp(power * smoothstep(0.0, 0.8, edge) * pow(clamp(1.0 - UV.y * 2.0, 0.0, 1.0), 1.4), 0.0, 1.0); }
