// The dome over the general's house: clean glass, seen only at its edge and where the sky runs over it.
shader_type spatial;
render_mode unshaded, shadows_disabled, cull_back, depth_draw_never;
varying vec3 n;
void vertex() { n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }
void fragment() { float edge = 1.0 - abs(dot(NORMAL, VIEW)), band = step(0.90, sin(n.y * 7.0 + n.x * 5.0)); ALBEDO = vec3(0.90, 0.97, 1.0); ALPHA = clamp(0.05 + 0.40 * edge * edge + 0.16 * band, 0.0, 0.6); }
