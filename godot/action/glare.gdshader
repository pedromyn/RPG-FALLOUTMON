shader_type spatial;
// Light that goes through things: a ray (bright in the middle, soft at its sides) or, with rise = 1, a wall of light that fades upwards.
render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec4 tint : source_color = vec4(1.0);
uniform float fade = 1.0;
uniform float rise = 0.0;
uniform float tall = 1.0;
varying float high;

void vertex() { high = clamp(VERTEX.y / tall + 0.5, 0.0, 1.0); }

void fragment() {
	float core = pow(clamp(abs(dot(normalize(NORMAL), normalize(VIEW))), 0.0, 1.0), 1.6);
	float up = pow(clamp(1.0 - high, 0.0, 1.0), 2.2);        // at the rim it can be a hair below 0
	ALBEDO = mix(tint.rgb, vec3(1.0), mix(core * core * 0.85, up * 0.35, rise));
	ALPHA = mix(core * 0.92, up * 0.80, rise) * fade;
}
