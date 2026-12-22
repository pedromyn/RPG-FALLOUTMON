shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled, fog_disabled;
uniform vec4 ink : source_color = vec4(0.16, 0.07, 0.09, 1.0);
uniform float width = 1.6;       // pixels at 1080p
uniform float cloth = 0.0;
uniform sampler2D tex : source_color, hint_default_white;
uniform float cut = 0.0;
#ifdef FADE
uniform float fade = 0.0;
#endif
void vertex() {
	float d = cloth > 0.0 ? UV.y : 0.0;
	VERTEX.z += cloth * d * d * (0.5 + 0.5 * sin(TIME * 2.2 - d * 5.0 + UV.x * 9.0));
	VERTEX.x += cloth * d * d * 0.5 * sin(TIME * 1.7 - d * 4.0);
	vec4 clip = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	vec2 n = (PROJECTION_MATRIX * vec4(MODELVIEW_NORMAL_MATRIX * NORMAL, 0.0)).xy;
	float w = width * mix(1.0, 0.45, smoothstep(3.0, 12.0, clip.w));
	clip.xy += normalize(n + 1e-5) * vec2(VIEWPORT_SIZE.y / VIEWPORT_SIZE.x, 1.0) * (w / 540.0) * clip.w * min(length(n), 1.0);
	POSITION = clip;
}
void fragment() {
#ifdef FADE
	if (fade > 0.0) { discard; }
#endif
	if (cut > 0.0) { ALPHA = texture(tex, UV).a; ALPHA_SCISSOR_THRESHOLD = cut; }
	ALBEDO = ink.rgb;
}
