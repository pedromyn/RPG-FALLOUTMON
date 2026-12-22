// Draws nothing: hides one part of a mesh, such as a weapon that is not in the hand.
shader_type spatial;
render_mode unshaded, shadows_disabled;
void vertex() { VERTEX = vec3(0.0); }
