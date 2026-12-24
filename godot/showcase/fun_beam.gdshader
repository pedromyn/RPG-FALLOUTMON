// Daylight that falls in long shafts, and through the hole in the vault.
shader_type spatial;
render_mode unshaded, shadows_disabled, blend_add, cull_disabled, depth_draw_never, fog_disabled;
uniform float power = 0.10;
void fragment() { float s = smoothstep(0.0, 0.10, UV.x) * smoothstep(1.0, 0.90, UV.x); ALBEDO = vec3(0.86, 0.88, 0.94); ALPHA = power * (0.6 + 0.4 * step(0.4, fract(UV.x * 5.0))) * s * (1.0 - UV.y) * smoothstep(0.0, 0.05, UV.y); }
