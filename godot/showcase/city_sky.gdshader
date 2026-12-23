// The sky over the soldiers' city: always the same evening, its clouds as even as wallpaper and never moving.
shader_type sky;
#include "city_evening.gdshaderinc"
void sky() { COLOR = evening(EYEDIR); }
