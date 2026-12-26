// The lift of the white city: a beam of light in which small doorways of light rise.
shader_type spatial;
render_mode unshaded, shadows_disabled, blend_add, cull_disabled, depth_draw_never, fog_disabled;
uniform float power = 0.3;
void fragment() { float edge = abs(dot(NORMAL, VIEW)); vec2 q = vec2(UV.x * 14.0, UV.y * 34.0 + TIME * 0.6), f = fract(q) - 0.5; float d = f.y < 0.0 ? length(f * vec2(1.0, 0.8)) : abs(f.x), door = step(d, 0.24) * step(f.y, 0.28) * step(0.72, fract(sin(dot(floor(q), vec2(12.99, 78.2))) * 4375.5)); ALBEDO = vec3(0.62, 0.88, 1.0); ALPHA = clamp(power * smoothstep(0.0, 0.9, edge) + door * 0.5 * edge, 0.0, 1.0); }
