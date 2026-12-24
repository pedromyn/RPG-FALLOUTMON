// The animals of light: clear in the middle, bright at the edge, with bands that run along them.
shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled;
uniform vec3 tint : source_color = vec3(0.35, 0.85, 0.80);
uniform float fin = 0.0;
varying vec3 o;
void vertex() { o = VERTEX; VERTEX.x += 0.12 * (1.0 + fin) * VERTEX.z * 0.4 * sin(TIME * 2.0 + VERTEX.z * 0.5 + MODEL_MATRIX[3].x); }
void fragment() { float f = 1.0 - abs(dot(NORMAL, VIEW)); vec2 u = vec2(abs(o.x), o.z) / 1.5, e = fract(u) - 0.5; float b = step(length(e), 0.30 * step(0.35, fract(sin(dot(floor(u), vec2(12.9, 78.2))) * 4375.5))); vec3 c = mix(tint * 0.62, mix(tint, vec3(1.0, 0.95, 0.8), 0.6), b); c = mix(c, tint * 1.12, step(0.42, f)); c = mix(c, mix(tint, vec3(1.0), 0.65) * 1.2, step(0.66, f) * (1.0 - fin)); if (fin > 0.5) c = mix(tint, vec3(1.0), 0.35 * b) * 1.05; ALBEDO = c; }
