shader_type sky;
#include "res://showcase/brink.gdshaderinc"
void sky() { COLOR = b_sky(EYEDIR, TIME); }
