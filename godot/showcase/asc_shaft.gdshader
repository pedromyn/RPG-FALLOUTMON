// The shaft of light in the middle of the city, open all the way up; sparks climb in it.
shader_type spatial;
render_mode unshaded, shadows_disabled, blend_add, cull_disabled, depth_draw_never, fog_disabled;
uniform float power = 0.3;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void fragment() { float edge = abs(dot(NORMAL, VIEW)); vec2 q = vec2(UV.x * 22.0, UV.y * 90.0 - TIME * 1.5); float s = step(0.965, h(floor(q))) * step(abs(fract(q.x) - 0.5), 0.12); ALBEDO = vec3(1.0, 0.93, 0.92); ALPHA = clamp(power * smoothstep(0.0, 0.9, edge) + s * 0.6 * edge, 0.0, 1.0); }
