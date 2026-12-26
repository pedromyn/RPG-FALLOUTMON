shader_type sky;
#include "res://showcase/dusk.gdshaderinc"
void sky() {
	float hill = 0.012 + 0.045 * dusk_fbm(vec2(atan(EYEDIR.x, -EYEDIR.z) * 2.9, 2.0));
	vec3 c = dusk_sky(EYEDIR, TIME);
	COLOR = mix(c, mix(vec3(0.62, 0.36, 0.46), vec3(0.94, 0.62, 0.48), smoothstep(hill, 0.0, EYEDIR.y)), step(EYEDIR.y, hill));
}
