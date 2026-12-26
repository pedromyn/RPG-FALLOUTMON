// A thin, perfectly calm sheet of water: a mirror for the sky and for whatever stands in it and is on the screen.
shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never;
#include "res://showcase/dusk.gdshaderinc"
uniform sampler2D screen_tex : hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec3 body : source_color = vec3(0.10, 0.16, 0.24);
uniform float shore = 0.35;      // how ragged the edge is
uniform float thin = 0.0;        // 1: hardly any depth, the ground shows through where you look straight down
uniform int steps = 28;          // fewer in the light mode
varying vec3 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
// The depth may only be read inside fragment(), or OpenGL refuses the shader.
#define FAR_AT(uv) far_of(texture(depth_tex, uv).r, uv, INV_PROJECTION_MATRIX, OUTPUT_IS_SRGB)
float far_of(float z, vec2 uv, mat4 inv, bool opengl) {
	vec4 v = inv * vec4(uv * 2.0 - 1.0, opengl ? z * 2.0 - 1.0 : z, 1.0);
	return -v.z / v.w;
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p) + (dusk_n(w.xz * 0.9) - 0.5) * shore + (dusk_n(w.xz * 3.1) - 0.5) * shore * 0.3;
	if (r > 0.94) { discard; }
	vec3 up = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	vec3 eye = normalize(VERTEX);
	vec3 ray = reflect(eye, up);
	vec3 dir = (INV_VIEW_MATRIX * vec4(ray, 0.0)).xyz;
	dir.y = max(dir.y, 0.02);
	vec3 c = dusk_sky(normalize(dir), TIME);
	float t = 0.06, step_ = 0.10;
	for (int i = 0; i < steps; i++) {                                    // walk along the mirrored ray until it is behind something
		vec3 at = VERTEX + ray * t;
		if (at.z > -0.05) { break; }
		vec4 v = PROJECTION_MATRIX * vec4(at, 1.0);
		vec2 uv = v.xy / v.w * 0.5 + 0.5;
		if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) { break; }
		float gap = -at.z - FAR_AT(uv);
		if (gap > 0.0 && gap < 0.35 + step_ * 1.6) {
			float a = t - step_, b = t;
			for (int k = 0; k < 4; k++) {
				float m = (a + b) * 0.5; vec3 q = VERTEX + ray * m; vec4 u = PROJECTION_MATRIX * vec4(q, 1.0);
				if (-q.z > FAR_AT((u.xy / u.w * 0.5 + 0.5))) { b = m; } else { a = m; }
			}
			vec4 u = PROJECTION_MATRIX * vec4(VERTEX + ray * b, 1.0);
			vec2 hit = u.xy / u.w * 0.5 + 0.5;
			vec3 seen = textureLod(screen_tex, hit, 0.0).rgb;
			float rim = smoothstep(0.0, 0.06, min(min(hit.x, 1.0 - hit.x), 1.0 - hit.y));
			c = mix(c, seen, rim);
			break;
		}
		step_ *= 1.14;
		t += step_;
	}
	float look = clamp(-dot(eye, up), 0.0, 1.0);                          // 1 looking straight down
	float glass = mix(1.0, 0.62, smoothstep(0.25, 0.85, look));
	ALBEDO = mix(body, c * vec3(0.94, 0.93, 0.98), glass);
	ALBEDO = mix(ALBEDO, vec3(1.0, 0.80, 0.66), step(0.905, r) * 0.55);
	ALPHA = mix(0.97, mix(0.88, 0.45, smoothstep(0.3, 0.8, look)), thin);
}
