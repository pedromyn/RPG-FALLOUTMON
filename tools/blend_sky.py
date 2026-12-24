"""Makes the sky of a way between two cities out of the skies of both: hour 0 is the first, hour 1 the second.

    python tools/blend_sky.py sal_sky fro_sky armour_sky low=1.0,0.90,0.74 bow=0.0      # settings of the first sky; those of the second begin with b.
"""
import pathlib
import re
import sys

HERE = pathlib.Path(__file__).resolve().parent.parent / "godot" / "showcase"

def half(name, tag, given):
    s = (HERE / f"{name}.gdshader").read_text(); s = s[s.index("shader_type sky;") + len("shader_type sky;"):]
    for k, v in given.items(): s = re.sub(rf"(uniform (\w+) {k} = )[^;]+;", lambda m: m[1] + (f"{m[2]}({v})" if "," in v else v) + ";", s)
    names = set(re.findall(r"^(?:float|vec2|vec3|vec4) (\w+)\(", s, re.M)) | set(re.findall(r"^uniform \w+ (\w+)", s, re.M))
    for n in names: s = re.sub(rf"(?<![\w.]){n}\b", f"{tag}{n}", s)
    at = s.index("void sky()"); body = s[s.index("{", at) + 1:s.rindex("}")]
    body = body.replace("EYEDIR", "eye").replace("COLOR", "seen").replace("TIME", "now")          # with OpenGL, only sky() itself knows TIME
    return s[:at] + f"vec3 {tag}sky(vec3 eye, float now) {{\n\tvec3 seen = vec3(0.0);" + body + "\treturn seen;\n}\n"

if __name__ == "__main__":
    a, b, out = sys.argv[1:4]; more = [x.split("=") for x in sys.argv[4:]]
    text = f"// Made by tools/blend_sky.py from {a} and {b}.\nshader_type sky;\nuniform float hour = 0.0;      // 0: the sky of the city behind you, 1: that of the city before you\n"
    text += half(a, "a_", {k: v for k, v in more if not k.startswith("b.")}) + half(b, "b_", {k[2:]: v for k, v in more if k.startswith("b.")})
    text += "void sky() {\n\tfloat k = smoothstep(0.0, 1.0, clamp(hour * 1.3 - 0.15 - 0.35 * EYEDIR.z * sin(hour * 3.14159), 0.0, 1.0));      // before you it is always a little later than behind you\n"
    text += "\tCOLOR = k <= 0.0 ? a_sky(EYEDIR, TIME) : (k >= 1.0 ? b_sky(EYEDIR, TIME) : mix(a_sky(EYEDIR, TIME), b_sky(EYEDIR, TIME), k));\n}\n"
    (HERE / f"{out}.gdshader").write_text(text)
