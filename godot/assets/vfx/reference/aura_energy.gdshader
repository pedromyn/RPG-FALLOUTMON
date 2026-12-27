shader_type spatial;
// Aura: light you see through. The body is a thin tint, its edges are drawn hard, as in anime. Every part of aura_flames.glb uses it, with its own numbers (see _tools/aura_flames_toon.json).
// UV.y runs from the foot of a part (1) to its tip (0); UV.x runs round the shroud, or across a ribbon.
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec4 tint : source_color = vec4(0.706, 0.42, 1.0, 1.0);
uniform vec4 crest : source_color = vec4(1.0, 0.831, 0.353, 1.0);      // the colour the tips turn to
uniform float crest_mix : hint_range(0.0, 1.0) = 0.0;                   // 0: one tint for all; 1: tint at the feet, crest at the tips
uniform float body : hint_range(0.0, 1.0) = 0.13;                       // alpha where it faces you
uniform float edge : hint_range(0.0, 1.0) = 0.85;                       // alpha of the bright line at its rim
uniform float across : hint_range(0.0, 1.0) = 0.0;                      // 1: the rim is the two sides of the ribbon, not where the surface turns away
uniform float streak : hint_range(0.0, 1.0) = 0.0;                      // alpha of the light that climbs over it
uniform float pale : hint_range(0.0, 1.0) = 0.6;                        // how white the rim is
uniform float speed = 1.0;
uniform float sway = 0.0;                                               // metres the tips move
uniform float open_front : hint_range(0.0, 1.0) = 0.0;                         // 1: a part that passes between the camera and the hero thins out, so the hero stays clear from every side
uniform float fade = 1.0;                                               // for coming and going

varying float beside;
varying float before;

void vertex() {
	float up = 1.0 - UV.y;
	float a = atan(VERTEX.x, VERTEX.z);
	VERTEX.xz += vec2(sin(TIME * 7.0 * speed + a * 3.0 + up * 4.0), cos(TIME * 6.0 * speed + a * 2.0 + up * 5.0)) * sway * up * up;
	vec3 axis = (MODELVIEW_MATRIX * vec4(0.0, VERTEX.y, 0.0, 1.0)).xyz;
	vec3 here = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	beside = abs(here.x - axis.x);
	before = here.z - axis.z;                                        // above 0: nearer than the hero
}

void fragment() {
	float up = 1.0 - UV.y;
	float turn = 1.0 - abs(dot(normalize(NORMAL), normalize(VIEW)));
	float side = mix(turn, abs(UV.x - 0.5) * 2.0, across);
	float tip = mix(smoothstep(0.90, 0.93, up), 0.0, across);      // the torn top of the shroud
	float mid = smoothstep(0.52, 0.58, side);                        // two hard steps, not a gradient
	float hot = max(smoothstep(0.76, 0.81, side), tip);
	float w = UV.x * 6.28318;
	float climb = sin(w * 8.0 + up * 5.0 + sin(w * 3.0) * 1.5) * 0.55 + sin(up * 13.0 - TIME * 9.0 * speed + w * 5.0) * 0.45;
	float line = smoothstep(0.66, 0.72, climb) * streak * (1.0 - across);
	vec3 c = mix(tint.rgb, crest.rgb, crest_mix * smoothstep(0.15, 0.85, up));
	ALBEDO = mix(c, vec3(1.0), pale * max(hot, line * 0.8));
	float a = max(max(body, mid * mix(body, edge, 0.50)), max(hot * edge, line));
	if (!FRONT_FACING) a *= 0.55;                                     // the far side stays behind the hero
	a *= 1.0 - open_front * smoothstep(0.0, 0.15, before) * (1.0 - smoothstep(0.28, 0.52, beside));
	ALPHA = a * fade * smoothstep(0.0, 0.07, up + across * 0.04);
}
