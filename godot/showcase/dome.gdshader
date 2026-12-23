// The dome over the frozen world. Every pane shows its own piece of the painted evening, also while it falls.
shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled, cull_disabled;
#include "city_evening.gdshaderinc"
uniform float broken = 0.0;       // 0 whole, about 0.3 cracked all over, 1 gone
uniform vec3 blow = vec3(0.0, 0.62, -0.78);      // where it cracks first, as seen from the middle
uniform vec3 middle = vec3(0.0);
uniform vec3 light_line : source_color = vec3(0.42, 0.95, 0.88);
varying vec3 piece;               // where on the dome this point belongs
varying float crack;
varying float drop;
varying flat float chance;
varying flat float near;
mat3 turn(vec3 k, float a) { float c = cos(a), s = sin(a); return mat3(k.x * k * (1.0 - c) + vec3(c, s * k.z, -s * k.y), k.y * k * (1.0 - c) + vec3(-s * k.z, c, s * k.x), k.z * k * (1.0 - c) + vec3(s * k.y, -s * k.x, c)); }
void vertex() {
	vec3 mid = CUSTOM0.xyz; chance = CUSTOM0.w; near = COLOR.r;
	float far = acos(clamp(dot(normalize(mid - middle), normalize(blow)), -1.0, 1.0)) / 3.14159;
	crack = clamp(broken * 6.0 - far * 2.6 - chance * 0.35, 0.0, 1.0);
	drop = max(broken * 1.9 - 0.42 - far * 0.95 - chance * 0.30, 0.0);
	vec3 axis = normalize(vec3(chance - 0.5, fract(chance * 7.3) - 0.5, fract(chance * 13.7) - 0.5) + 0.01);
	piece = VERTEX;
	if (near > 0.5) {             // small splinters that rain between the houses
		drop = max(broken - 0.30, 0.0); VERTEX = mid + turn(axis, broken * 14.0 + chance * 40.0) * (VERTEX - mid); VERTEX.y -= drop * 60.0 * (0.6 + chance);
		if (drop <= 0.0 || VERTEX.y < 0.3) VERTEX = vec3(0.0, -50.0, 0.0);
	} else if (drop > 0.0) {
		vec3 q = mid + turn(axis, drop * (2.0 + 5.0 * chance)) * (VERTEX - mid) * (1.0 - 0.10 * min(drop, 1.0)); q += normalize(middle - mid) * drop * 34.0; q.y -= drop * drop * 330.0; VERTEX = q;
	}
}
void fragment() {
	vec3 b = vec3(UV, 1.0 - UV.x - UV.y); float edge = min(b.x * UV2.x, min(b.y * UV2.y, b.z * COLOR.g * 100.0));      // metres to the nearest edge of the pane
	vec3 pane = evening(normalize(piece - middle * vec3(1.0, 0.0, 1.0)));
	float falls = step(0.0001, drop);
	pane = mix(pane, mix(pane, mix(vec3(1.0, 0.72, 0.58), vec3(0.98, 0.86, 0.72), fract(chance * 5.7)), 0.62) * (0.84 + 0.30 * chance), falls * step(fract(chance * 11.3), 0.7)); pane *= 1.0 - 0.10 * crack * (1.0 - falls) * chance; if (falls > 0.5 && !FRONT_FACING) pane = mix(pane, vec3(0.62, 0.86, 0.92), 0.35);
	float wide = mix(0.35, 0.9, crack); if (near > 0.5) { wide = 0.035; pane = mix(vec3(1.0, 0.80, 0.66), vec3(0.66, 0.92, 0.92), chance); }
	float line = 1.0 - smoothstep(wide * 0.6, wide, edge);
	ALBEDO = mix(pane, mix(mix(pane, vec3(1.0), 0.35), mix(light_line, vec3(1.0), 0.45) * 1.35, max(crack, falls)), line * mix(0.55, 1.0, crack));
}
