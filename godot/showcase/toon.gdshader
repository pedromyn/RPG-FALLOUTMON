// Anime look: flat tones with a clean line between them (bright, lit, shadow, deep shadow), a warm seam where light turns to shadow, and a thin rim.
shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, specular_disabled;
#include "res://showcase/shade.gdshaderinc"
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic, hint_default_white;
uniform vec4 tint : source_color = vec4(1.0);
uniform vec3 shade : source_color = vec3(0.62, 0.55, 0.72);
uniform float edge = 0.06;       // softness of the shadow line
uniform float bias = 0.0;        // moves the shadow line
uniform float receive = 1.0;     // how much cast shadows count
uniform float rim = 0.25;
uniform float gloss = 0.0;       // hard glazed highlight
uniform float metal = 0.0;       // polished metal mirrors a drawn horizon
uniform float weave = 0.0;       // cloth: a soft sheen at its edges
uniform float cut = 0.0;         // alpha cut-out
uniform vec2 uv_scale = vec2(1.0);
uniform vec2 uv_offset = vec2(0.0);
uniform float moss = 0.0;
uniform float flash = 0.0;       // turns the figure white when it is hit
#ifdef FADE
uniform float fade = 0.0;        // dissolves something big that stands before the camera
#endif
uniform float cloth = 0.0;       // sway of hanging cloth; UV.y is how far it hangs
uniform float depth = 1.0;       // how dark the deep shadows get
varying vec3 world;
varying vec3 world_n;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() {
	float d = cloth > 0.0 ? UV.y : 0.0;
	VERTEX.z += cloth * d * d * (0.5 + 0.5 * sin(TIME * 2.2 - d * 5.0 + UV.x * 9.0));
	VERTEX.x += cloth * d * d * 0.5 * sin(TIME * 1.7 - d * 4.0);
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_n = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}
void fragment() {
#ifdef FADE
	if (fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715)))) < fade) { discard; }
#endif
	if (!FRONT_FACING) { NORMAL = -NORMAL; }
	vec4 c = texture(tex, UV * uv_scale + uv_offset) * tint;
	if (cut > 0.0) { ALPHA = c.a; ALPHA_SCISSOR_THRESHOLD = cut; }
	if (moss > 0.0) {
		float n = n2(world.xy * 2.3 + world.z) * 0.6 + n2(world.xz * 7.0 + world.y * 5.0) * 0.4;
		c.rgb *= mix(0.86, 1.08, step(0.52, n2(world.xy * 1.3 + world.zz * 2.0)));
		float m = smoothstep(0.0, 0.05, world_n.y * 0.8 + n * 0.9 - 1.02 + 0.25 * smoothstep(0.7, 0.0, world.y));
		c.rgb = mix(c.rgb, mix(vec3(0.16, 0.33, 0.07), vec3(0.36, 0.52, 0.10), step(0.5, n)), m * moss);
	}
	if (moss > 0.0) {                                                    // stone: grains, and courses worn into it
		float grain = h(floor(world.xy * 46.0) + floor(world.z * 46.0) * 7.0);
		c.rgb *= mix(1.0, 0.90 + 0.16 * grain, smoothstep(16.0, 5.0, length(VERTEX)));
	}
	if (metal > 0.0) {
		vec3 way = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz;
		float line = way.y + 0.10 * sin(way.x * 5.0);
		vec3 shine = mix(c.rgb * 0.62 + vec3(0.03, 0.01, 0.06), c.rgb, smoothstep(-0.16, -0.10, line));      // the dark ground, the land, a bright horizon, the sky
		shine = mix(shine, c.rgb * 1.12 + vec3(0.30, 0.20, 0.12), smoothstep(0.06, 0.09, line) * (1.0 - smoothstep(0.26, 0.30, line)));
		c.rgb = mix(c.rgb, shine, metal);
	}
	ALBEDO = c.rgb;
	// the darker a material's shadow already is, the more the undersides sink; skin stays soft
	vec3 sunk = 1.0 - depth * (1.0 - shade) * vec3(0.72, 0.70, 0.40);
	EMISSION = c.rgb * shade * mix(sunk, vec3(1.0), smoothstep(-0.35, -0.25, world_n.y) * 0.45 + smoothstep(0.30, 0.42, world_n.y) * 0.30);
	float f = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	EMISSION += rim * smoothstep(0.66, 0.74, f) * (0.35 + c.rgb) * clamp(world_n.y * 0.6 + 0.5, 0.0, 1.0);
	EMISSION += weave * c.rgb * 0.45 * smoothstep(0.35, 0.95, f);
	EMISSION = mix(EMISSION, vec3(1.2), flash);
	ROUGHNESS = 1.0;
}
void light() {
	float nl = dot(NORMAL, LIGHT) + bias;
	if (LIGHT_IS_DIRECTIONAL) {
		float sun = mix(1.0, smoothstep(0.35, 0.65, ATTENUATION), receive) * clouds(world);
		float lit = smoothstep(-edge, edge, nl) * sun;
		float tone = mix(0.80, 1.12, smoothstep(0.52 - edge, 0.52 + edge, nl));
		DIFFUSE_LIGHT += (vec3(1.0) - shade) * lit * tone * LIGHT_COLOR / PI;
		DIFFUSE_LIGHT += depth * (1.0 - shade.g) * vec3(0.42, 0.10, -0.08) * smoothstep(-edge, edge, nl) * smoothstep(0.17, 0.05, nl) * sun * min(LIGHT_COLOR.r * 0.6, 1.0) / PI;
		float s = dot(normalize(LIGHT + VIEW), NORMAL);
		SPECULAR_LIGHT += gloss * smoothstep(0.972, 0.978, s) * lit * vec3(0.9) + gloss * 0.35 * smoothstep(0.90, 0.92, s) * lit;
	} else {
		DIFFUSE_LIGHT += smoothstep(-0.1, 0.35, nl) * ATTENUATION * LIGHT_COLOR / PI;
	}
}
