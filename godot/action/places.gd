extends RefCounted
## The cities of Acts 2 to 4 and the ways between them, in the order in which you travel. Each looks as its scene in showcase/ does, and what you can walk on is worked out from that: see check/ground.gd.
## start and goal are places in the scene's own measure: where you come in, and where the way goes on. room is what of it you can walk in at most: x, z, width, depth.

## wild: the monsters that live there, many: how many of them there are (8 if it does not say), people: the trainers of People.ACT2 who wait there.
const ALL := {
	"salvador": {"name": "Salvador", "scene": "salvador", "start": Vector3(-6, 0, 20), "goal": Vector3(30, 14, -100), "room": Rect2(-90, -110, 180, 140), "wild": ["sapatuba", "louvanoiva", "abeluz", "leossada", "hipojardim"], "many": 10, "people": ["luma", "cael"]},
	"root_road": {"name": "The root over the sea", "scene": "root_road", "start": Vector3(0, 9, 226), "goal": Vector3(0, 9, -226), "room": Rect2(-70, -236, 140, 472), "wild": ["sapatuba", "abeluz", "coruronda", "morcelata"]},
}
