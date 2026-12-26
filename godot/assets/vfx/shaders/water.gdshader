shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx, depth_draw_opaque;

uniform vec4 shallow : source_color = vec4(0.16, 0.46, 0.55, 0.88);
uniform vec4 deep : source_color = vec4(0.05, 0.22, 0.34, 0.95);
uniform float wave_amp = 0.035;
uniform float wave_freq = 2.4;
uniform float flow_speed = 0.55;

varying vec3 v_world;
varying float v_wave;

void vertex() {
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float w = sin(v_world.x * wave_freq + TIME * flow_speed) * 0.55
		+ cos(v_world.z * (wave_freq * 0.8) - TIME * flow_speed * 1.2) * 0.45;
	v_wave = w;
	VERTEX.y += w * wave_amp;
}

void fragment() {
	vec3 n = normalize(NORMAL + vec3(v_wave * 0.18, 0.0, -v_wave * 0.14));
	NORMAL = n;
	float fres = pow(1.0 - clamp(dot(n, VIEW), 0.0, 1.0), 2.2);
	vec3 col = mix(deep.rgb, shallow.rgb, 0.45 + v_wave * 0.2);
	col = mix(col, vec3(0.70, 0.84, 0.88), fres * 0.35);
	float sparkle = step(0.985, fract(sin(dot(floor(v_world.xz * 18.0 + TIME), vec2(12.9, 78.2))) * 43758.5));
	col += sparkle * 0.12;
	ALBEDO = col;
	ALPHA = mix(deep.a, 0.95, fres);
	ROUGHNESS = 0.4;
	METALLIC = 0.0;
	SPECULAR = 0.25;
}
