// The floor at the brink. Far away it goes over into the sky.
shader_type spatial;
render_mode cull_back, ambient_light_disabled, specular_disabled, fog_disabled;
#include "res://showcase/brink.gdshaderinc"
uniform vec3 middle = vec3(0.0);
uniform float burn = 0.0;         // how bright the cracks are
varying vec3 at;
void vertex() { at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = at.xz - middle.xz; float r = length(p);
	vec3 e = normalize(at - CAMERA_POSITION_WORLD);
	float far = smoothstep(70.0, 620.0, length(at - CAMERA_POSITION_WORLD));
	vec3 c; vec3 lit = vec3(0.0);
	if (mood == 0) {                                 // a film of water, morning on one side and night on the other
		float edge = p.x + 1.4 * sin(p.y * 0.16) + (b_n(p * 0.7) - 0.5) * 1.2;
		float night = step(0.0, edge);
		float shine = step(0.60, b_n(vec2(p.x * 0.10, p.y * 0.55 + TIME * 0.12)) * 0.65 + b_n(vec2(p.x * 0.33, p.y * 1.3 - TIME * 0.2)) * 0.35);
		c = mix(mix(vec3(0.84, 0.66, 0.62), vec3(0.97, 0.82, 0.70), shine), mix(vec3(0.26, 0.21, 0.46), vec3(0.36, 0.30, 0.60), shine), night);
		float way = min(min(abs(r - 10.0), abs(r - 20.0)), abs(r - 30.0));                 // the ways of its planets
		vec3 gold = mix(vec3(1.0, 0.93, 0.72), vec3(0.96, 0.76, 0.44), night);
		c = mix(c, gold, step(way, 0.09) * 0.8); c = mix(c, vec3(0.98, 0.78, 0.36), step(abs(edge), 0.13));
	} else if (mood == 1) {                          // ash, with ink that has run together on it
		float n = b_f(p * 0.12);
		c = mix(vec3(0.36, 0.34, 0.38), vec3(0.47, 0.45, 0.48), step(0.48, n)); c = mix(c, vec3(0.55, 0.53, 0.55), step(0.60, n));
		vec2 q = p * mat2(vec2(0.88, 0.47), vec2(-0.47, 0.88)); q.x += (b_n(q * 0.4) - 0.5) * 1.6;
		float own = b_h(vec2(floor(q.x * 1.1), 3.0)); float len = b_n(vec2(floor(q.x * 1.1) * 7.3, q.y * 0.22));
		c = mix(c, vec3(0.20, 0.18, 0.23), step(abs(fract(q.x * 1.1) - 0.5), 0.09 * own) * step(0.52, len) * (1.0 - smoothstep(18.0, 60.0, r)));
		float ink = b_f(p * 0.055 + 20.0); c = mix(c, vec3(0.07, 0.06, 0.09), step(0.635, ink)); c = mix(c, vec3(0.30, 0.28, 0.36), step(0.635, ink) * step(0.62, b_n(vec2(p.x * 0.3, p.y * 1.1 + TIME * 0.1))) * 0.6);
	} else {                                         // plates of ash over embers
		vec2 g = p * 0.17; vec2 i = floor(g); float n1 = 9.0; float n2 = 9.0; vec2 cell = vec2(0.0);
		for (int u = -1; u <= 1; u++) { for (int v = -1; v <= 1; v++) { vec2 k = i + vec2(float(u), float(v)); float l = length(g - k - vec2(b_h(k), b_h(k + 17.0)) * 0.9); if (l < n1) { n2 = n1; n1 = l; cell = k; } else if (l < n2) { n2 = l; } } }
		c = mix(vec3(0.62, 0.55, 0.57), vec3(0.76, 0.69, 0.68), b_h(cell + 3.0)); c *= mix(0.93, 1.0, step(0.5, b_n(p * 1.1)));
		float gap = n2 - n1; float open = mix(0.022, 0.085, smoothstep(20.0, 60.0, r)) * (0.5 + b_n(p * 0.5));
		float crack = 1.0 - smoothstep(open, open + 0.012, gap); c = mix(c, vec3(0.16, 0.10, 0.17), crack);
		lit = vec3(1.0, 0.34, 0.16) * crack * step(gap, open * 0.55) * (0.55 + 0.6 * burn + 0.15 * sin(TIME * 1.3 + p.x * 0.2));
	}
	vec3 sky = b_sky(normalize(vec3(e.x, 0.0, e.z)), TIME);
	ALBEDO = c * (1.0 - far); EMISSION = mix(c * vec3(0.52, 0.52, 0.62) + lit, sky, far); ROUGHNESS = 1.0;
}
void light() {
	if (LIGHT_IS_DIRECTIONAL) { DIFFUSE_LIGHT += vec3(0.52, 0.50, 0.42) * smoothstep(0.35, 0.65, ATTENUATION) * LIGHT_COLOR / PI; }
	else { DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.7; }
}
