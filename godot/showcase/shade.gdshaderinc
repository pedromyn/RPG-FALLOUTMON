// Shared by everything the sun shines on.
const vec2 SUN_SLANT = vec2(0.886, 0.797);       // how far the light moves sideways for each metre it falls; close to the suns of the places, not exactly any one of them
// Deepens the shadows on the ground. OpenGL has no glow to lift them again, so there they stay lighter.
vec3 shadow_tone(bool opengl) { return opengl ? vec3(1.15, 1.10, 1.28) : vec3(0.80, 0.80, 0.92); }
float cloud_h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float cloud_n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(cloud_h(i), cloud_h(i + vec2(1, 0)), f.x), mix(cloud_h(i + vec2(0, 1)), cloud_h(i + vec2(1, 1)), f.x), f.y); }
// Shadows of clouds that drift over the land: 1 in the sun, less under a cloud.
float clouds(vec3 w) {
	vec2 p = (w.xz + w.y * SUN_SLANT) * 0.055 + vec2(TIME * 0.022, TIME * 0.010);
	return 1.0 - 0.45 * smoothstep(0.60, 0.67, cloud_n(p) * 0.72 + cloud_n(p * 2.7 + 5.0) * 0.28);
}
