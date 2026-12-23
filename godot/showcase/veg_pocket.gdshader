// The 37 pockets of the wheel: red and black in turn, and one green.
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
varying vec3 o;
void vertex() { o = VERTEX; }
void fragment() { float a = atan(o.x, o.z) / 6.28318 * 37.0, k = mod(floor(a), 37.0), r = length(o.xz); vec3 c = mod(k, 2.0) < 0.5 ? vec3(0.86, 0.04, 0.14) : vec3(0.06, 0.04, 0.12); if (k < 0.5) { c = vec3(0.04, 0.66, 0.30); } c = mix(c, vec3(1.0, 0.86, 0.62), step(abs(r - 23.4), 0.16)); float f = abs(fract(a) - 0.5), pip = step(length(vec2(f * 4.4, r - 27.6)), 1.15); c = mix(c, vec3(1.0, 0.92, 0.80), pip); ALBEDO = c; EMISSION = c * 0.75; }
