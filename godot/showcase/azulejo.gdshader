// Glazed tiles, white with blue painting, for walls and domes. The tones are those of toon.gdshader.
shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, specular_disabled;
#include "res://showcase/shade.gdshaderinc"
uniform vec4 tint : source_color = vec4(0.97, 0.96, 0.90, 1.0);
uniform vec4 paint : source_color = vec4(0.13, 0.36, 0.72, 1.0);
uniform vec4 spark : source_color = vec4(0.96, 0.74, 0.26, 1.0);
uniform vec3 shade : source_color = vec3(0.62, 0.62, 0.82);
uniform float size = 0.55;
varying vec3 at;
varying vec3 own;
varying vec3 world;
void vertex() { at = VERTEX; own = NORMAL; world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	if (!FRONT_FACING) { NORMAL = -NORMAL; }
	vec2 p = (abs(own.z) > abs(own.x) ? at.xy : at.zy) / size, f = fract(p) - 0.5; float r = length(f), a = atan(f.y, f.x), k = length(abs(f) - 0.5);
	vec3 c = tint.rgb; c = mix(c, paint.rgb, step(abs(r - 0.20 - 0.07 * cos(a * 4.0)), 0.035)); c = mix(c, spark.rgb, step(r, 0.075)); c = mix(c, paint.rgb, step(abs(k - 0.20), 0.05) + step(k, 0.09));
	float line = max(abs(f.x), abs(f.y)); c = mix(c, c * 0.80, step(0.482, line));
	ALBEDO = c; EMISSION = c * shade * 0.92; ROUGHNESS = 1.0;
}
void light() {
	float nl = dot(NORMAL, LIGHT);
	if (LIGHT_IS_DIRECTIONAL) {
		float lit = smoothstep(-0.06, 0.06, nl) * smoothstep(0.35, 0.65, ATTENUATION) * clouds(world);
		DIFFUSE_LIGHT += (vec3(1.0) - shade) * lit * mix(0.80, 1.12, smoothstep(0.46, 0.58, nl)) * LIGHT_COLOR / PI;
		SPECULAR_LIGHT += 0.5 * smoothstep(0.972, 0.978, dot(normalize(LIGHT + VIEW), NORMAL)) * lit;
	} else { DIFFUSE_LIGHT += smoothstep(-0.1, 0.35, nl) * ATTENUATION * LIGHT_COLOR / PI; }
}
