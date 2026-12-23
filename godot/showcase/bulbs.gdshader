// Rows of light bulbs that chase each other.
shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
uniform vec3 tint : source_color = vec3(1.0, 0.82, 0.36);
uniform float size = 1.1;
varying vec3 o;
varying vec3 on;
void vertex() { o = VERTEX; on = NORMAL; }
void fragment() { vec3 a = abs(on); vec2 p = (a.z > a.x ? o.xy : o.zy) / size; if (a.y > 0.8) { p = o.xz / size; } float far = max(fwidth(p.x), fwidth(p.y)), run = 0.45 + 0.75 * step(0.5, fract((floor(p.x) + floor(p.y)) / 3.0 - TIME * 1.5)), dotted = smoothstep(0.42, 0.34, length(fract(p) - 0.5)); vec3 back = tint * vec3(0.42, 0.18, 0.16); ALBEDO = mix(mix(back, tint * 1.5 * run, dotted), tint * 0.75, smoothstep(0.3, 0.8, far)); }
