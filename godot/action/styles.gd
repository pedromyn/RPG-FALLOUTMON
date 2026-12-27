extends RefCounted
## How the Act 2 weapons and the swords of Acts 3 and 4 fight: the swings of each, how the arms move in them, and what they do beyond cutting.
## arms.gd passes on what hero.gd asks. What the seven late swords do is in late.gd. Times of these swings are in seconds.

const Dex := preload("res://action/dex.gd")
const Hands := preload("res://showcase/hands.gd")
const Late := preload("res://action/late.gd")

## The ways an arm can go. Each line is: when (0 the start, 1 the moment it lands, 2 the end of the cut, 3 the end), where the hand is, where the weapon points.
## Seen from the hero: x to the right, y up, z behind.
const PATHS := {
	"left": [[0.0, Vector3(0.48, 1.42, 0.02), Vector3(0.75, 0.55, 0.45)], [0.8, Vector3(0.50, 1.36, -0.28), Vector3(0.95, 0.25, -0.30)], [1.4, Vector3(0.14, 1.24, -0.50), Vector3(0.10, 0.0, -1.0)], [2.0, Vector3(-0.24, 1.14, -0.36), Vector3(-0.92, -0.22, -0.35)], [3.0, Vector3(-0.22, 1.12, -0.30), Vector3(-0.85, -0.25, 0.10)]],
	"right": [[0.0, Vector3(-0.24, 1.14, -0.30), Vector3(-0.85, -0.20, 0.35)], [0.8, Vector3(-0.18, 1.18, -0.40), Vector3(-0.92, -0.10, -0.40)], [1.4, Vector3(0.18, 1.28, -0.50), Vector3(0.0, 0.05, -1.0)], [2.0, Vector3(0.52, 1.38, -0.24), Vector3(0.92, 0.22, -0.30)], [3.0, Vector3(0.52, 1.36, -0.14), Vector3(0.80, 0.35, 0.30)]],
	"down": [[0.0, Vector3(0.28, 1.72, -0.02), Vector3(0.10, 0.60, 0.80)], [0.8, Vector3(0.26, 1.70, -0.26), Vector3(0.05, 0.95, -0.35)], [1.3, Vector3(0.15, 1.36, -0.52), Vector3(0.0, 0.05, -1.0)], [2.0, Vector3(0.08, 1.04, -0.44), Vector3(-0.05, -0.62, -0.78)], [3.0, Vector3(0.12, 1.02, -0.38), Vector3(-0.10, -0.50, -0.85)]],
	"rise": [[0.0, Vector3(0.38, 0.92, 0.02), Vector3(0.45, -0.70, 0.45)], [0.8, Vector3(0.36, 0.98, -0.26), Vector3(0.30, -0.70, -0.60)], [1.3, Vector3(0.20, 1.28, -0.52), Vector3(0.0, 0.10, -1.0)], [2.0, Vector3(0.08, 1.62, -0.36), Vector3(-0.30, 0.90, -0.30)], [3.0, Vector3(0.10, 1.60, -0.28), Vector3(-0.30, 0.90, 0.0)]],
	"stab": [[0.0, Vector3(0.40, 1.20, 0.02), Vector3(-0.12, 0.06, -1.0)], [0.7, Vector3(0.36, 1.24, -0.06), Vector3(-0.08, 0.04, -1.0)], [1.0, Vector3(0.12, 1.34, -0.58), Vector3(0.0, 0.0, -1.0)], [2.0, Vector3(0.10, 1.34, -0.60), Vector3(0.0, 0.0, -1.0)], [3.0, Vector3(0.26, 1.20, -0.36), Vector3(0.10, 0.30, -0.90)]],
	"plant": [[0.0, Vector3(0.20, 1.60, -0.10), Vector3(0.0, 0.90, 0.40)], [0.6, Vector3(0.12, 1.62, -0.34), Vector3(0.0, 0.70, -0.70)], [1.0, Vector3(0.10, 1.02, -0.46), Vector3(0.0, -0.92, -0.38)], [2.0, Vector3(0.10, 0.98, -0.46), Vector3(0.0, -0.95, -0.30)], [3.0, Vector3(0.14, 1.04, -0.40), Vector3(0.0, -0.60, -0.70)]],
	"level": [[0.0, Vector3(0.46, 1.30, -0.10), Vector3(0.90, 0.10, 0.40)], [0.6, Vector3(0.42, 1.28, -0.36), Vector3(0.95, 0.0, -0.30)], [2.0, Vector3(0.34, 1.26, -0.44), Vector3(0.85, 0.0, -0.50)], [3.0, Vector3(0.10, 1.20, -0.46), Vector3(-0.30, 0.0, -0.95)]]}
## Where the back of the hand looks when the weapon does not turn on its way.
const BACKS := {"stab": Vector3(0.9, 0.4, 0), "level": Vector3(0, -1, 0)}
const ELBOW := Vector3(1, -0.5, 0.4)

## `at`: where the library's sword move starts, which carries the body and the legs. `path`: how the arm goes. `bare`: no light behind the blade.
const ALL := {
	"sword": {"swings": [
		{"from": 0.0, "speed": 1.0, "path": "left", "at": 0.27, "hit": 0.12, "stop": 0.24, "end": 0.42, "damage": 12.0, "lunge": 2.6, "push": 1.2},
		{"from": 0.0, "speed": 1.0, "path": "right", "at": 0.66, "hit": 0.12, "stop": 0.24, "end": 0.42, "damage": 12.0, "lunge": 2.4, "push": 1.2},
		{"from": 0.0, "speed": 1.0, "path": "stab", "at": 0.23, "hit": 0.15, "stop": 0.30, "end": 0.52, "damage": 21.0, "lunge": 5.0, "push": 4.0, "last": true}],
		"heavy": {"heavy": true, "from": 0.0, "speed": 1.0, "path": "bash", "at": 0.29, "hit": 0.10, "stop": 0.26, "end": 0.50, "damage": 14.0, "lunge": 6.0, "push": 7.0, "bare": true, "cost": 8.0}},
	"star": {"swings": [
		{"from": 0.0, "speed": 1.0, "path": "left", "at": 0.17, "hit": 0.20, "stop": 0.46, "end": 0.62, "damage": 19.0, "lunge": 1.2, "push": 3.0, "bare": true, "from_": -1.9, "to_": 1.7},
		{"from": 0.0, "speed": 1.0, "path": "right", "at": 0.58, "hit": 0.18, "stop": 0.44, "end": 0.60, "damage": 19.0, "lunge": 1.2, "push": 3.0, "bare": true, "from_": 1.9, "to_": -1.7},
		{"from": 0.0, "speed": 1.0, "path": "down", "at": 0.10, "hit": 0.42, "stop": 0.52, "end": 0.86, "damage": 34.0, "lunge": 1.6, "push": 4.0, "bare": true, "last": true}],
		"heavy": {"heavy": true, "from": 0.0, "speed": 1.0, "path": "down", "at": 0.22, "hit": 0.34, "stop": 0.42, "end": 0.95, "damage": 26.0, "lunge": 0.8, "push": 5.0, "bare": true, "cost": 6.0}},
	"fire": {"swings": [
		{"from": 0.0, "speed": 1.0, "path": "left", "at": 0.26, "hit": 0.13, "stop": 0.26, "end": 0.44, "damage": 10.0, "lunge": 2.8, "push": 1.2},
		{"from": 0.0, "speed": 1.0, "path": "rise", "at": 0.66, "hit": 0.13, "stop": 0.26, "end": 0.44, "damage": 10.0, "lunge": 2.6, "push": 1.2},
		{"from": 0.0, "speed": 1.0, "path": "down", "at": 0.18, "hit": 0.21, "stop": 0.34, "end": 0.58, "damage": 17.0, "lunge": 4.0, "push": 4.0, "last": true}],
		"heavy": {"heavy": true, "from": 0.0, "speed": 1.0, "path": "right", "at": 0.66, "hit": 0.14, "stop": 0.30, "end": 0.60, "damage": 12.0, "lunge": 2.0, "push": 3.0}},
	"ice": {"swings": [
		{"from": 0.0, "speed": 1.0, "path": "right", "at": 0.66, "hit": 0.13, "stop": 0.25, "end": 0.42, "damage": 11.0, "lunge": 2.4, "push": 1.0},
		{"from": 0.0, "speed": 1.0, "path": "left", "at": 0.26, "hit": 0.13, "stop": 0.25, "end": 0.42, "damage": 11.0, "lunge": 2.4, "push": 1.0},
		{"from": 0.0, "speed": 1.0, "path": "stab", "at": 0.20, "hit": 0.19, "stop": 0.32, "end": 0.56, "damage": 15.0, "lunge": 4.6, "push": 2.0, "last": true}],
		"heavy": {"heavy": true, "from": 0.0, "speed": 1.0, "path": "plant", "at": 0.18, "hit": 0.22, "stop": 0.36, "end": 0.72, "damage": 0.0, "lunge": 0.6, "push": 0.0}},
	"volt": {"swings": [
		{"from": 0.0, "speed": 1.0, "path": "left", "at": 0.29, "hit": 0.10, "stop": 0.21, "end": 0.40, "damage": 10.0, "lunge": 1.0, "push": 0.8},
		{"from": 0.0, "speed": 1.0, "path": "right", "at": 0.68, "hit": 0.10, "stop": 0.21, "end": 0.40, "damage": 10.0, "lunge": 1.0, "push": 0.8},
		{"from": 0.0, "speed": 1.0, "path": "down", "at": 0.22, "hit": 0.17, "stop": 0.29, "end": 0.54, "damage": 15.0, "lunge": 1.4, "push": 2.0, "last": true}],
		"heavy": {"heavy": true, "from": 0.0, "speed": 1.0, "path": "level", "at": 0.36, "hit": 0.08, "stop": 0.52, "end": 0.74, "damage": 0.0, "lunge": 0.0, "push": 0.0, "bare": true, "passes": true}},
	"leaf": {"swings": [
		{"from": 0.0, "speed": 1.0, "path": "left", "at": 0.24, "hit": 0.15, "stop": 0.30, "end": 0.48, "damage": 12.0, "lunge": 1.4, "push": 1.0, "arc": 1.5, "grow": 1.9},
		{"from": 0.0, "speed": 1.0, "path": "right", "at": 0.63, "hit": 0.15, "stop": 0.30, "end": 0.48, "damage": 12.0, "lunge": 1.4, "push": 1.0, "arc": 1.5, "grow": 1.9},
		{"from": 0.0, "speed": 1.0, "path": "stab", "at": 0.17, "hit": 0.22, "stop": 0.38, "end": 0.62, "damage": 21.0, "lunge": 1.4, "push": 3.0, "last": true, "bare": true, "grow": 5.2}],
		"heavy": {"heavy": true, "from": 0.0, "speed": 1.0, "path": "plant", "at": 0.18, "hit": 0.22, "stop": 0.36, "end": 0.72, "damage": 0.0, "lunge": 0.6, "push": 0.0}},
	"rock": {"two": 0.17, "swings": [
		{"from": 0.0, "speed": 1.0, "path": "left", "at": 0.08, "hit": 0.31, "stop": 0.50, "end": 0.74, "damage": 25.0, "lunge": 2.4, "push": 4.0, "arc": 1.6},
		{"from": 0.0, "speed": 1.0, "path": "right", "at": 0.48, "hit": 0.30, "stop": 0.49, "end": 0.74, "damage": 25.0, "lunge": 2.4, "push": 4.0, "arc": 1.6},
		{"from": 0.0, "speed": 1.0, "path": "down", "at": 0.06, "hit": 0.38, "stop": 0.54, "end": 0.92, "damage": 40.0, "lunge": 3.0, "push": 5.0, "last": true}],
		"heavy": {"heavy": true, "from": 0.0, "speed": 1.0, "path": "plant", "at": 0.16, "hit": 0.24, "stop": 0.40, "end": 0.92, "damage": 0.0, "lunge": 1.0, "push": 0.0}},
	"bow": {"swings": [
		{"from": 0.0, "speed": 1.0, "path": "draw", "at": 0.05, "hit": 0.26, "stop": 0.42, "end": 0.66, "damage": 13.0, "lunge": 0.0, "push": 1.0, "bare": true},
		{"from": 0.0, "speed": 1.0, "path": "draw", "at": 0.05, "hit": 0.26, "stop": 0.42, "end": 0.66, "damage": 13.0, "lunge": 0.0, "push": 1.0, "bare": true},
		{"from": 0.0, "speed": 1.0, "path": "draw", "at": 0.05, "hit": 0.26, "stop": 0.42, "end": 0.66, "damage": 13.0, "lunge": 0.0, "push": 1.0, "bare": true},
		{"from": 0.0, "speed": 1.0, "path": "draw", "at": 0.05, "hit": 0.26, "stop": 0.42, "end": 0.66, "damage": 13.0, "lunge": 0.0, "push": 1.0, "bare": true},
		{"from": 0.0, "speed": 1.0, "path": "draw", "at": 0.05, "hit": 0.26, "stop": 0.42, "end": 0.66, "damage": 13.0, "lunge": 0.0, "push": 1.0, "bare": true},
		{"from": 0.0, "speed": 1.0, "path": "draw", "at": 0.05, "hit": 0.26, "stop": 0.42, "end": 0.66, "damage": 13.0, "lunge": 0.0, "push": 1.0, "bare": true},
		{"from": 0.0, "speed": 1.0, "path": "draw", "at": 0.05, "hit": 0.26, "stop": 0.42, "end": 0.66, "damage": 13.0, "lunge": 0.0, "push": 1.0, "bare": true},
		{"from": 0.0, "speed": 1.0, "path": "draw", "at": 0.05, "hit": 0.26, "stop": 0.42, "end": 0.66, "damage": 22.0, "lunge": 0.0, "push": 3.0, "bare": true, "last": true}],
		"heavy": {"heavy": true, "from": 0.0, "speed": 1.0, "path": "loose", "at": 0.05, "hit": 0.03, "stop": 0.10, "end": 0.46, "damage": 24.0, "lunge": -2.0, "push": 4.0, "bare": true, "cost": 16.0}},
	"knife": {"swings": [
		{"from": 0.0, "speed": 1.0, "path": "left", "hand": "R", "at": 0.30, "hit": 0.08, "stop": 0.16, "end": 0.32, "damage": 8.0, "lunge": 2.8, "push": 0.6},
		{"from": 0.0, "speed": 1.0, "path": "left", "hand": "L", "at": 0.70, "hit": 0.08, "stop": 0.16, "end": 0.32, "damage": 8.0, "lunge": 2.8, "push": 0.6},
		{"from": 0.0, "speed": 1.0, "path": "rise", "hand": "R", "at": 0.30, "hit": 0.08, "stop": 0.16, "end": 0.32, "damage": 8.0, "lunge": 2.8, "push": 0.6},
		{"from": 0.0, "speed": 1.0, "path": "rise", "hand": "L", "at": 0.70, "hit": 0.08, "stop": 0.16, "end": 0.32, "damage": 8.0, "lunge": 2.8, "push": 0.6},
		{"from": 0.0, "speed": 1.0, "path": "down", "hand": "both", "at": 0.24, "hit": 0.15, "stop": 0.27, "end": 0.48, "damage": 17.0, "lunge": 4.4, "push": 3.0, "last": true}],
		"heavy": {"heavy": true, "from": 0.0, "speed": 1.0, "path": "level", "hand": "both", "at": 0.36, "hit": 0.05, "stop": 0.36, "end": 0.56, "damage": 0.0, "lunge": 0.0, "push": 0.0, "passes": true}},
	"scythe": {"two": 0.34, "swings": [
		{"from": 0.0, "speed": 1.0, "path": "left", "at": 0.16, "hit": 0.22, "stop": 0.42, "end": 0.62, "damage": 17.0, "lunge": 1.8, "push": -1.4, "arc": 2.0},
		{"from": 0.0, "speed": 1.0, "path": "right", "at": 0.56, "hit": 0.22, "stop": 0.42, "end": 0.62, "damage": 17.0, "lunge": 1.8, "push": -1.4, "arc": 2.0},
		{"from": 0.0, "speed": 1.0, "path": "down", "at": 0.14, "hit": 0.27, "stop": 0.42, "end": 0.74, "damage": 25.0, "lunge": 2.6, "push": 2.0, "last": true}],
		"heavy": {"heavy": true, "from": 0.0, "speed": 1.0, "path": "level", "at": 0.36, "hit": 0.14, "stop": 0.50, "end": 0.80, "damage": 18.0, "lunge": 1.4, "push": 3.0, "whirl": true}},
	"mend": {"swings": [
		{"from": 0.0, "speed": 1.0, "path": "left", "at": 0.29, "hit": 0.10, "stop": 0.21, "end": 0.38, "damage": 11.0, "lunge": 2.8, "push": 0.8},
		{"from": 0.0, "speed": 1.0, "path": "right", "at": 0.68, "hit": 0.10, "stop": 0.21, "end": 0.38, "damage": 11.0, "lunge": 2.6, "push": 0.8},
		{"from": 0.0, "speed": 1.0, "path": "rise", "at": 0.62, "hit": 0.14, "stop": 0.27, "end": 0.50, "damage": 17.0, "lunge": 3.4, "push": 2.5, "last": true}],
		"heavy": {"heavy": true, "from": 0.0, "speed": 1.0, "path": "left", "at": 0.24, "hit": 0.15, "stop": 0.30, "end": 0.62, "damage": 14.0, "lunge": 2.0, "push": 2.0}},
	"verdict": {"swings": [
		{"from": 0.0, "speed": 1.0, "path": "left", "at": 0.26, "hit": 0.13, "stop": 0.26, "end": 0.44, "damage": 13.0, "lunge": 2.4, "push": 1.0},
		{"from": 0.0, "speed": 1.0, "path": "right", "at": 0.65, "hit": 0.13, "stop": 0.26, "end": 0.44, "damage": 13.0, "lunge": 2.4, "push": 1.0},
		{"from": 0.0, "speed": 1.0, "path": "stab", "at": 0.2, "hit": 0.18, "stop": 0.32, "end": 0.58, "damage": 16.0, "lunge": 4.4, "push": 2.0, "last": true}],
		"heavy": {"heavy": true, "from": 0.0, "speed": 1.0, "path": "level", "at": 0.3, "hit": 0.14, "stop": 0.34, "end": 0.70, "damage": 0.0, "lunge": 0.0, "push": 0.0}},
	"beast": {"swings": [
		{"from": 0.0, "speed": 1.0, "path": "left", "at": 0.23, "hit": 0.16, "stop": 0.31, "end": 0.50, "damage": 13.0, "lunge": 2.8, "push": 1.5},
		{"from": 0.0, "speed": 1.0, "path": "right", "at": 0.62, "hit": 0.16, "stop": 0.31, "end": 0.50, "damage": 13.0, "lunge": 2.8, "push": 1.5},
		{"from": 0.0, "speed": 1.0, "path": "down", "at": 0.14, "hit": 0.25, "stop": 0.40, "end": 0.70, "damage": 22.0, "lunge": 3.6, "push": 3.0, "last": true}],
		"heavy": {"heavy": true, "from": 0.0, "speed": 1.0, "path": "stab", "at": 0.18, "hit": 0.20, "stop": 0.36, "end": 0.78, "damage": 20.0, "lunge": 7.0, "push": 1.0}},
	"palms": {"swings": [
		{"from": 0.0, "speed": 1.0, "path": "left", "at": 0.26, "hit": 0.13, "stop": 0.26, "end": 0.44, "damage": 11.0, "lunge": 2.2, "push": 1.0},
		{"from": 0.0, "speed": 1.0, "path": "right", "at": 0.65, "hit": 0.13, "stop": 0.26, "end": 0.44, "damage": 11.0, "lunge": 2.2, "push": 1.0},
		{"from": 0.0, "speed": 1.0, "path": "rise", "at": 0.6, "hit": 0.17, "stop": 0.31, "end": 0.56, "damage": 17.0, "lunge": 2.6, "push": 3.0, "last": true}],
		"heavy": {"heavy": true, "from": 0.0, "speed": 1.0, "path": "rise", "at": 0.55, "hit": 0.20, "stop": 0.34, "end": 0.74, "damage": 0.0, "lunge": 0.4, "push": 0.0}},
	"twist": {"swings": [
		{"from": 0.0, "speed": 1.0, "path": "left", "at": 0.27, "hit": 0.12, "stop": 0.25, "end": 0.42, "damage": 12.0, "lunge": 2.6, "push": 1.0},
		{"from": 0.0, "speed": 1.0, "path": "right", "at": 0.66, "hit": 0.12, "stop": 0.25, "end": 0.42, "damage": 12.0, "lunge": 2.6, "push": 1.0},
		{"from": 0.0, "speed": 1.0, "path": "down", "at": 0.2, "hit": 0.19, "stop": 0.32, "end": 0.56, "damage": 14.0, "lunge": 3.4, "push": 2.5, "last": true}],
		"heavy": {"heavy": true, "from": 0.0, "speed": 1.0, "path": "level", "at": 0.32, "hit": 0.12, "stop": 0.30, "end": 0.62, "damage": 0.0, "lunge": 0.0, "push": 0.0}},
	"night": {"swings": [
		{"from": 0.0, "speed": 1.0, "path": "left", "at": 0.19, "hit": 0.19, "stop": 0.37, "end": 0.56, "damage": 16.0, "lunge": 2.0, "push": 0.6, "arc": 1.7},
		{"from": 0.0, "speed": 1.0, "path": "right", "at": 0.58, "hit": 0.19, "stop": 0.37, "end": 0.56, "damage": 16.0, "lunge": 2.0, "push": 0.6, "arc": 1.7},
		{"from": 0.0, "speed": 1.0, "path": "down", "at": 0.13, "hit": 0.27, "stop": 0.42, "end": 0.74, "damage": 25.0, "lunge": 2.6, "push": 2.0, "last": true}],
		"heavy": {"heavy": true, "from": 0.0, "speed": 1.0, "path": "rise", "at": 0.52, "hit": 0.22, "stop": 0.36, "end": 0.80, "damage": 0.0, "lunge": 0.4, "push": 0.0}},
	"crown": {"swings": [
		{"from": 0.0, "speed": 1.0, "path": "left", "at": 0.25, "hit": 0.14, "stop": 0.27, "end": 0.45, "damage": 12.0, "lunge": 2.0, "push": 1.0},
		{"from": 0.0, "speed": 1.0, "path": "right", "at": 0.64, "hit": 0.14, "stop": 0.27, "end": 0.45, "damage": 12.0, "lunge": 2.0, "push": 1.0},
		{"from": 0.0, "speed": 1.0, "path": "stab", "at": 0.19, "hit": 0.20, "stop": 0.34, "end": 0.60, "damage": 18.0, "lunge": 3.6, "push": 3.0, "last": true}],
		"heavy": {"heavy": true, "from": 0.0, "speed": 1.0, "path": "rise", "at": 0.55, "hit": 0.20, "stop": 0.36, "end": 0.86, "damage": 0.0, "lunge": 0.0, "push": 0.0}}}

const SIDE := 0.6            # how far the archer stands turned away
const BEAT := 0.42           # the bow's beat, counted from the start of a shot
const PARRY := 0.24          # this soon after raising the shield, a blow comes back
const ECHO := 2.0            # the scythe's cuts come back after this long
const CHAIN := 2.75          # how far out the spiked ball swings

var arms: set = _given
var late := Late.new()
var held := 0.0              # how long the heavy button has been held
var good := false            # the next shot is on the beat
var tried := false           # the beat has been tried in this shot
var ticked := false
var going: Array = []        # where a dash leads: places, one after the other
var dash_from := Vector3.ZERO
var passed: Array = []       # whom the dash has struck
var ring := 0.0              # how far the ball has turned overhead
var bite := 0.0              # time until the whirling ball bites again
var orb := Vector3.ZERO      # where a throw of the ball goes
var lifted := Vector3.ZERO   # where the ball was when the swing began
var turned := 0.0            # how far the archer stands turned now
var was := {}                # the arms when this began, to go on from there
var now := {}
var key := ""
var mix := 1.0

func _given(to) -> void:
	arms = to
	late.arms = to
func _hero(): return arms.game.hero
func _held(): return _hero().body.held

# ---- what the hero asks -------------------------------------------------

func begin() -> void:
	var h = _hero()
	var g = arms.game
	arms.aim = null
	tried = false
	ticked = false
	passed = []
	going = []
	h.body.lead = "L" if h.swing.get("hand", "R") == "L" else "R"
	if late.has(): return late.begin()
	match h.weapon:
		"star":
			lifted = _held().head
			if arms.heavy():
				var w = g.moves._nearest(8.0)
				var far: float = 3.4 + 4.0 * h.charge
				if w and absf(h.forward().angle_to(_flat(w.position - h.position))) < 0.9: far = clampf(_flat(w.position - h.position).length(), 2.0, far)
				orb = _ground(h.forward() * far)
		"bow":
			var w = g.moves._nearest(16.0)
			if w and (w == g.locked or w.fighting() or absf(h.forward().angle_to(_flat(w.position - h.position))) < 0.9):
				arms.aim = w
				h.facing = atan2(w.position.x - h.position.x, w.position.z - h.position.z)
			if h.combo == 0: good = false
		"volt": _plan_volt()
		"knife": if arms.heavy():
			going = [h.position + h.forward() * (4.6 + 2.0 * h.charge)]
			dash_from = h.position
			h.safe = maxf(h.safe, 0.34)

## The moment a swing lands, called until it is over. Returns true if there is nothing left to cut.
func work(first: bool) -> bool:
	var h = _hero()
	var g = arms.game
	if first and arms.third(): g.aura.owed = h.swing.get("bare", false)
	if late.has(): return late.work(first)
	match h.weapon:
		"sword": if first and arms.heavy():
			g.fx.ring(h.position + h.forward() * 0.9 + Vector3(0, 1.1, 0), Color("ffe7a0"), 1.0)
			g.sound("hit_resist", -6.0, 0.8)
		"star": return _ball_work(first)
		"fire": if first and arms.heavy(): _wave()
		"ice":
			if first and arms.heavy(): _frost_line()
			elif first and arms.third(): _splinters()
			return arms.heavy()
		"volt": return arms.heavy()
		"leaf":
			if arms.heavy():
				if first: _roots()
				return true
			if arms.third():
				if first: _reach_out()
				return true
		"rock":
			if first and arms.heavy(): _lift_rocks()
			elif first and arms.third():
				g.fx.puff(h.position + h.forward() * 1.9, Color("d9cfa6"), 0.32, 7)
				g.shake(0.24)
			return arms.heavy()
		"bow":
			if first: _pierce() if arms.heavy() else _shoot()
			return true
		"knife": return arms.heavy()
	return false

func landed(w, damage: float) -> void:
	var g = arms.game
	if late.has(): return late.landed(w, damage)
	match _hero().weapon:
		"fire": if w.alive(): g.moves.alight[w] = 2.95      # the first flames come a second later
		"volt": if arms.third() and _hero().struck.size() == 1:
			var from: Vector3 = w.position + Vector3(0, w.middle(), 0)
			var more: Array = arms._near(w.position, 4.5).filter(func(o): return o != w and o.fighting())
			for o in more.slice(0, 3):
				arms._arc(from, o.position + Vector3(0, o.middle(), 0))
				arms._hit(o, 9.0, 0.6, 0.2, w.position)
		"scythe": _echo(w, damage)

## The attack button, while a swing is on its way.
func pressed() -> void:
	var h = _hero()
	if h.weapon != "bow" or tried or arms.heavy(): return
	tried = true
	good = absf(h.timer - BEAT) < 0.115
	if good:
		arms.game.fx.ring(h.position + Vector3(0, 1.3, 0) + h.forward() * 0.5, Color("ffe27a"), 0.7)
		arms.game.sound("confirm", -8.0, 1.5)

## Holding the button wears you out: then it goes by itself.
func spent() -> bool: return _hero().weapon in ["star", "sword"] and _hero().stamina <= 1.0

## Behind the raised shield. A blow from the front costs stamina instead of health, and one that comes just as you raise it goes back.
func blocks(damage: float, push: Vector3) -> bool:
	var h = _hero()
	var g = arms.game
	if h.weapon != "sword" or h.state != "charge" or push.length() < 0.1 or _flat(push).normalized().dot(h.forward()) > 0.25: return false
	var at: Vector3 = h.position + Vector3(0, 1.2, 0) + h.forward() * 0.5
	if held <= PARRY:
		h.safe = 0.45
		h.stamina = minf(h.stamina + 25.0, 100.0)
		h.edge = maxf(h.edge, 1.4)
		g.slow = 0.35
		g.fx.number(h.position + Vector3(0, 2.0, 0), "Perfect block!", Color("ffe27a"), 0.9)
		g.fx.ring(at, Color("ffe27a"), 1.8)
		g.fx.burst(at, Color("fff2c0"), 16, 6.0, 0.08)
		g.sound("hit_super", -5.0, 1.5)
		g.aura.gain(1000)
		for w in arms._near(h.position, 3.2): if absf(h.forward().angle_to(_flat(w.position - h.position))) < 1.1: arms._hit(w, 26.0, 5.0, 1.3, h.position, true)
		return true
	var cost := damage * 1.1
	if h.stamina < cost:                                     # the shield is knocked aside
		h.stamina = 0.0
		g.fx.number(h.position + Vector3(0, 2.0, 0), "Guard broken!", Color("ff9a66"), 0.9)
		return false
	h.stamina -= cost
	h.rest = 0.5
	h.safe = 0.18
	h.velocity += _flat(push) * 0.8
	g.fx.burst(at, Color("cfe0ff"), 8, 3.6, 0.06)
	g.sound("hit_resist", -4.0, 0.9)
	g.shake(0.12)
	return true

func stance() -> float: return -turned

# ---- every step ---------------------------------------------------------

func tick(dt: float) -> void:
	var h = _hero()
	var g = arms.game
	held = held + dt if h.state == "charge" else 0.0
	if h.state != "swing" or not h.swing.has("passes"): going = []
	if not going.is_empty() and h.timer >= h.swing.hit - 0.04: _go(dt)
	match h.weapon:
		"star": if h.state == "charge": _whirl(dt)
		"bow": if h.state == "swing" and not ticked and not arms.heavy() and h.timer >= BEAT - 0.02:
			ticked = true                                       # the beat, to be heard and seen
			g.fx.burst(h.body.blade(0.0), Color("ffe27a"), 4, 1.6, 0.05)
			g.sound("step_path", -5.0, 1.7)
		"fire", "volt", "ice", "leaf": if h.state in ["swing", "charge"] and fmod(g.clock, 0.08) < dt: g.fx.burst(h.body.blade(randf_range(0.3, 1.0)), Dex.TINT[arms.edge()], 1, 0.9, 0.05 + 0.03 * h.charge * float(h.state == "charge"))

static func _flat(v: Vector3) -> Vector3: return Vector3(v.x, 0, v.z)

## The place that far from the hero, on the ground.
func _ground(way: Vector3) -> Vector3: return arms.game.world.settle(_hero().position + way, 0.3)[0]

# ---- spiked ball --------------------------------------------------------

## A place around the hero, for the ball: an angle from the front to the left, how far and how high.
func _round(a: float, far: float, high: float) -> Vector3:
	var h = _hero()
	return h.position + h.forward().rotated(Vector3.UP, a) * far + Vector3(0, high, 0)

func _ball_at() -> Variant:
	var h = _hero()
	if h.state == "charge": return _round(ring, 1.35, 2.25)
	if h.state != "swing": return null
	var s: Dictionary = h.swing
	var t: float = h.timer
	if s.has("from_"):
		if t > s.stop + 0.04: return null
		var k: float = clampf(t / s.stop, 0.0, 1.0)
		var a: float = lerpf(s.from_, s.to_, smoothstep(0.15, 1.0, k))
		return lifted.lerp(_round(a, lerpf(1.6, CHAIN, smoothstep(0.1, 0.5, k)), 1.0), smoothstep(0.0, 0.35, k))
	if t > s.end - 0.12: return null
	var goal: Vector3 = orb if arms.heavy() else _ground(h.forward() * CHAIN)
	goal.y += 0.22
	var k: float = clampf(t / s.hit, 0.0, 1.0)
	var top: Vector3 = h.position + Vector3(0, 3.1, 0) - h.forward() * 0.4
	if k >= 1.0: return goal
	return lifted.lerp(top, k * 2.0).lerp(top.lerp(goal, k), k) if arms.heavy() else lifted.lerp(top, minf(k * 1.6, 1.0)).lerp(goal, smoothstep(0.55, 1.0, k))

func _ball_work(first: bool) -> bool:
	var h = _hero()
	var g = arms.game
	if h.swing.has("from_"):
		var a: Vector3 = h.position
		var b: Vector3 = _held().head
		for w in arms._near(h.position, CHAIN + 0.5):
			if w in h.struck: continue
			var p := Vector2(w.position.x, w.position.z)
			if p.distance_to(Geometry2D.get_closest_point_to_segment(p, Vector2(a.x, a.z), Vector2(b.x, b.z))) > 0.55 + w.radius: continue
			h.struck.append(w)
			arms._hit(w, h.swing.damage, h.swing.push, 0.25, h.position)
			g.freeze(0.07)
		return true
	if not first: return true
	var hard: float = h.charge if arms.heavy() else 0.3
	var at: Vector3 = orb if arms.heavy() else _ground(h.forward() * CHAIN)
	var size := 1.5 + 0.8 * hard
	_rocks(at, size * 0.7, 6, 0.5)
	g.fx.ring(at + Vector3(0, 0.12, 0), Color("ffe0a0"), size)
	g.fx.puff(at, Color("d9cfa6"), 0.40, 9)
	g.sound("attack_stone", -2.0, 0.8)
	g.shake(0.28 + 0.16 * hard)
	var some := false
	for w in arms._near(at, size):
		some = true
		arms._hit(w, h.swing.damage + (26.0 * h.charge if arms.heavy() else 0.0), h.swing.push, 0.7 + 0.6 * hard, at, hard > 0.75)
	if some: g.freeze(0.12)
	return true

## Overhead, faster and faster, for as long as you hold on.
func _whirl(dt: float) -> void:
	var h = _hero()
	var g = arms.game
	ring += (7.0 + 9.0 * h.charge) * dt
	h.stamina = maxf(h.stamina - 15.0 * dt, 0.0)
	h.rest = 0.5
	bite -= dt
	if bite > 0.0: return
	bite = 0.40 - 0.12 * h.charge
	g.sound("attack_neutral", -14.0, 0.7 + 0.3 * h.charge)
	if held > 0.25: for w in arms._near(h.position, 1.7): arms._hit(w, 7.0, 2.0, 0.1, h.position)

# ---- fire ---------------------------------------------------------------

## A wave of flames runs along the ground.
func _wave() -> void:
	var h = _hero()
	var g = arms.game
	var hard: float = h.charge
	var way: Vector3 = h.forward()
	var from: Vector3 = h.position
	var struck: Array = h.struck
	g.sound("tile_ignite", -3.0, 0.8)
	for k in 5 + int(3.0 * hard):
		var p: Vector3 = _ground(way * (1.6 + 1.15 * k))
		if g.world.clear(from + Vector3(0, 0.8, 0), p + Vector3(0, 0.8, 0)) < 1.0: break
		g.later(0.055 * k, func():
			var side := way.cross(Vector3.UP) * (0.35 + 0.10 * k)
			for m in [-1.0, 0.0, 1.0]: g.fx.flame(p + side * m, 0.55, 1.5 + 0.5 * hard - 0.4 * absf(m))
			g.shake(0.08)
			for w in arms._near(p, 0.9 + 0.08 * k):
				if w in struck: continue
				struck.append(w)
				arms._hit(w, 15.0 + 20.0 * hard, 2.5, 0.4 + 0.5 * hard, from, hard > 0.75)
				if w.alive(): g.moves.alight[w] = 3.95)

# ---- ice ----------------------------------------------------------------

func _splinters() -> void:
	var from: Vector3 = _hero().body.blade(0.8)
	for k in 5: arms._ball(from, _hero().forward().rotated(Vector3.UP, (k - 2) * 0.13), 3.0, 0.10, 20.0, 0.22)
	arms.game.fx.burst(from, Color("dff6ff"), 8, 3.0, 0.05)

## Ice breaks out of the ground in a line and freezes what stands on it.
func _frost_line() -> void:
	var h = _hero()
	var g = arms.game
	var hard: float = h.charge
	var way: Vector3 = h.forward()
	var from: Vector3 = h.position
	var struck: Array = h.struck
	g.sound("hit_super", -6.0, 1.6)
	for k in 5 + int(3.0 * hard):
		var p: Vector3 = _ground(way * (1.5 + 1.1 * k))
		if g.world.clear(from + Vector3(0, 0.8, 0), p + Vector3(0, 0.8, 0)) < 1.0: break
		g.later(0.05 * k, func():
			g.fx.ice(p, 0.45, 4, 1.0 + 0.8 * hard)
			g.shake(0.07)
			for w in arms._near(p, 0.85):
				if w in struck: continue
				struck.append(w)
				_hold(w, 18.0 + 16.0 * hard, 1.2 + 1.2 * hard, hard > 0.75)
				if w.alive(): g.fx.ice(w.position, w.radius + 0.25, 7, 1.0 + 1.0 * hard))

## A blow that holds them still for a while, but not twice in a row. Returns whether it did.
func _hold(w, damage: float, long: float, breaks := false) -> bool:
	var fresh: bool = not arms.cold.has(w)
	arms._hit(w, damage, 0.0, long if fresh else 0.3, _hero().position, breaks)
	if fresh and w.alive(): arms.cold[w] = arms.THAW
	return fresh

# ---- lightning ----------------------------------------------------------

## Beside this one, as you come from there.
func _beside(w, from: Vector3) -> Vector3:
	var d := _flat(from - w.position)
	return arms.game.world.settle(w.position + (d.normalized() if d.length() > 0.05 else -_hero().forward()) * (w.radius + 1.0), 0.32)[0]

func _open(a: Vector3, b: Vector3) -> bool: return arms.game.world.clear(a + Vector3(0, 1, 0), b + Vector3(0, 1, 0)) >= 1.0

func _plan_volt() -> void:
	var h = _hero()
	var g = arms.game
	if not arms.heavy():                                       # you are with them before the blade is
		var w = g.moves._nearest(7.0)
		if w == null or not w.fighting() and w != g.locked: return
		h.facing = atan2(w.position.x - h.position.x, w.position.z - h.position.z)
		if _flat(w.position - h.position).length() < w.radius + 1.7: return
		var to := _beside(w, h.position)
		if not _open(h.position, to): return
		_flash(h.position, to)
		h.position = to
		h.velocity = Vector3.ZERO
		return
	var all: Array = arms._near(h.position, 9.0).filter(func(w): return w.fighting() or w == g.locked)
	all.sort_custom(func(a, b): return a.position.distance_to(h.position) < b.position.distance_to(h.position))
	var from: Vector3 = h.position
	for w in all.slice(0, 2 + int(3.0 * h.charge)):
		var to: Vector3 = g.world.settle(w.position + _flat(w.position - from).normalized() * (w.radius + 0.9), 0.32)[0]      # out on its far side
		if not _open(from, to): continue
		going.append(to)
		passed.append(w)
		from = to
	if going.is_empty(): going = [_ground(h.forward() * 5.0)]
	h.safe = maxf(h.safe, 0.10 + 0.09 * going.size())
	dash_from = h.position
	held = 0.0

func _flash(a: Vector3, b: Vector3) -> void:
	arms._arc(a + Vector3(0, 0.9, 0), b + Vector3(0, 0.9, 0))
	arms.game.sound("tile_volt", -9.0, randf_range(1.2, 1.5))

## One step of a dash.
func _go(dt: float) -> void:
	var h = _hero()
	var g = arms.game
	var fast := 62.0 if h.weapon == "volt" else 24.0
	var to: Vector3 = going[0]
	var a: Vector3 = h.position
	var p: Vector3 = g.world.settle(a.move_toward(to, fast * dt), 0.32)[0]
	var stuck := _flat(p - a).length() < fast * dt * 0.3
	h.position = p
	h.velocity = Vector3.ZERO
	if _flat(to - a).length() > 0.2: h.facing = atan2(to.x - a.x, to.z - a.z)
	if h.weapon == "knife":
		for w in g.wilds:
			if w in passed or not g.moves._fair(w): continue
			var q := Vector2(w.position.x, w.position.z)
			if q.distance_to(Geometry2D.get_closest_point_to_segment(q, Vector2(a.x, a.z), Vector2(p.x, p.z))) > w.radius + 0.85: continue
			passed.append(w)
			var hard: float = h.charge
			for k in 2: g.later(0.10 * k, func():
				arms._hit(w, 9.0 + 9.0 * hard, 0.5, 0.3 + 0.5 * hard, a)
				if is_instance_valid(w): _slash(w, k))
	if _flat(to - p).length() < 0.25 or stuck:
		going.pop_front()
		if h.weapon == "volt":
			_flash(dash_from, p)
			dash_from = p
			if not passed.is_empty():
				var w = passed.pop_front()
				arms._hit(w, 17.0 + 15.0 * h.charge, 0.5, 0.4 + 0.5 * h.charge, p, h.charge > 0.75)
				g.freeze(0.03)

## A cut that hangs in the air for a moment.
func _slash(w, k: int, tint := Color("fff2cc")) -> void:
	var c: Vector3 = w.position + Vector3(0, w.middle(), 0)
	var side: Vector3 = _hero().forward().cross(Vector3.UP) * (0.7 + w.radius)
	var up := Vector3(0, 0.55 if k % 2 == 0 else -0.55, 0)
	arms.game.fx.beam(c - side - up, c + side + up, tint, 0.16)

# ---- plant --------------------------------------------------------------

## The blade grows out like a vine and strikes everything on its way.
func _reach_out() -> void:
	var h = _hero()
	var far := 0.0
	for k in 11:
		var p: Vector3 = h.position + h.forward() * (0.5 * (k + 1)) + Vector3(0, 1.0, 0)
		if arms.game.world.clear(h.position + Vector3(0, 1, 0), p) < 1.0: break
		far = 0.5 * (k + 1)
	for w in _in_line(far, 0.45): arms._hit(w, h.swing.damage, 3.0, 0.4, h.position)
	arms.game.fx.burst(h.position + h.forward() * far + Vector3(0, 1.1, 0), Color("a8e07a"), 9, 3.0, 0.06)
	arms.game.freeze(0.05)

func _in_line(far: float, wide: float) -> Array:
	var h = _hero()
	var f: Vector3 = h.forward()
	return arms._near(h.position, far).filter(func(w):
		var d := _flat(w.position - h.position)
		var on: float = d.dot(f)
		return on > -0.3 and (d - f * on).length() < wide + w.radius)

## Roots hold several of them, and what they take comes back to you.
func _roots() -> void:
	var h = _hero()
	var g = arms.game
	var hard: float = h.charge
	var all: Array = arms._near(h.position, 7.5).filter(func(w): return w.fighting() or w == g.locked or _flat(w.position - h.position).length() < 3.0)
	all.sort_custom(func(a, b): return a.position.distance_to(h.position) < b.position.distance_to(h.position))
	all = all.slice(0, 2 + int(2.0 * hard))
	g.fx.ring(h.position + Vector3(0, 0.15, 0), Color("8fd05a"), 2.2)
	if all.is_empty(): g.fx.thorns(_ground(h.forward() * 2.0), 0.9)
	g.sound("step_tall", 0.0, 0.7)
	for k in all.size():
		var w = all[k]
		g.later(0.08 * k + 0.05, func():
			if not is_instance_valid(w) or not w.alive(): return
			g.fx.thorns(w.position, w.radius + 0.4)
			if _hold(w, 13.0 + 11.0 * hard, 1.4 + 1.2 * hard): h.hp = minf(h.hp + 3.0, 100.0)
			g.fx.burst(h.position + Vector3(0, 1.1, 0), Color("9ff5a8"), 4, 1.5, 0.06))

# ---- stone --------------------------------------------------------------

## Rocks rise ahead of you and throw them back.
func _lift_rocks() -> void:
	var h = _hero()
	var g = arms.game
	var hard: float = h.charge
	var way: Vector3 = h.forward()
	var from: Vector3 = h.position
	var struck: Array = h.struck
	g.sound("attack_stone", -1.0, 0.7)
	g.shake(0.3 + 0.15 * hard)
	for k in 3:
		g.later(0.12 * k, func():
			for m in range(-k, k + 1):
				var p: Vector3 = g.world.settle(from + way.rotated(Vector3.UP, m * 0.42) * (1.9 + 1.5 * k), 0.3)[0]
				_rocks(p, 0.5, 3, 0.8 + 0.4 * hard)
				g.fx.puff(p, Color("d9cfa6"), 0.30, 4)
				for w in arms._near(p, 1.0):
					if w in struck: continue
					struck.append(w)
					arms._hit(w, 28.0 + 26.0 * hard, 5.0, 0.7 + 0.7 * hard, from, true)
			g.shake(0.14))

## Pieces of rock that come up and sink again.
func _rocks(p: Vector3, size: float, many: int, tall: float) -> void:
	var mat: Material = arms.game.world.Looks.toon({"tint": Color("b9ab94"), "shade": Color(0.56, 0.54, 0.66)})
	for i in many:
		var a := i * TAU / many + randf_range(-0.3, 0.3)
		var m := MeshInstance3D.new()
		m.mesh = CylinderMesh.new()
		m.mesh.top_radius = 0.05
		m.mesh.bottom_radius = 0.24 + 0.16 * tall
		m.mesh.height = tall * randf_range(0.8, 1.4)
		m.mesh.radial_segments = 5
		m.mesh.rings = 1
		m.material_override = mat
		var o := Vector3(cos(a), 0, sin(a)) * size * randf_range(0.5, 1.0)
		m.rotation = Vector3(o.z * 0.6, a, -o.x * 0.6)
		var high: float = m.mesh.height
		arms.game.fx._keep(m, 0.8, func(n, t): n.position = p + o + Vector3(0, high * (minf(t * 9.0, 1.0) * 0.9 - maxf(t - 0.65, 0.0) * 3.0 - 0.5), 0))

# ---- bow ----------------------------------------------------------------

func _shoot() -> void:
	var h = _hero()
	var g = arms.game
	var from: Vector3 = arms._muzzle() if arms.aim == null else h.position + Vector3(0, 1.3, 0) + h.forward() * 0.45
	var damage: float = h.swing.damage * (1.6 if good else 1.0)
	var s = arms._ball(from, arms._way(from), damage, 0.13 if good else 0.09, 30.0, 0.55, 0.35 if arms.third() or good else 0.0)
	s.get_child(0).visible = false                          # the arrow itself, with a glint on it
	_feather(s, s.velocity)
	g.fx.burst(from, Color("ffe27a") if good else Color("a8e07a"), 8 if good else 4, 2.4, 0.06)
	g.sound("attack_neutral", -6.0, 1.5 if good else 1.25)
	if good: g.aura.gain(150)
	good = false

func _feather(n: Node3D, way: Vector3) -> void:
	var m := MeshInstance3D.new()
	m.mesh = _held().arrow.mesh
	n.add_child(m)
	m.transform = Transform3D(Basis.looking_at(way, Vector3.UP if absf(way.normalized().y) < 0.95 else Vector3.RIGHT), -way.normalized() * 0.5)

## The full draw goes through everything in line.
func _pierce() -> void:
	var h = _hero()
	var g = arms.game
	var hard: float = h.charge
	var from: Vector3 = h.position + Vector3(0, 1.3, 0)
	var way: Vector3 = arms._way(from)
	var far := 9.0 + 7.0 * hard
	far *= g.world.clear(from, from + way * far)
	var to: Vector3 = from + way * far
	g.fx.beam(from + way * 0.6, to, Color("a8e07a"), 0.20 + 0.25 * hard)
	for k in 4: g.fx.burst(from.lerp(to, k / 4.0 + 0.15), Color("c8f09a"), 4, 2.0, 0.06)
	g.sound("attack_neutral", -1.0, 0.8)
	g.shake(0.14 + 0.14 * hard)
	for w in _in_line(far, 0.35):
		arms._hit(w, h.swing.damage + 28.0 * hard, 4.0, 0.4 + 0.6 * hard, h.position, hard > 0.75)

# ---- scythe -------------------------------------------------------------

## The cut comes back a while later, wherever they are by then.
func _echo(w, damage: float) -> void:
	var g = arms.game
	var how := {"type": "", "stagger": 0.0}
	g.later(ECHO, func():
		if not is_instance_valid(w) or not w.alive(): return
		_slash(w, randi() % 2, Color("a8dcff"))
		w.hurt(damage * 0.5, Vector3.ZERO, how)
		g.sound("attack_neutral", -9.0, 1.7))

# ---- the arms -----------------------------------------------------------

## Poses for as long as something is held, and swings.
func _goal() -> Dictionary:
	var h = _hero()
	var on: Dictionary = ALL[h.weapon]
	if h.weapon == "bow":
		if not h.state in ["charge", "swing"]: return {}
		var t: float = h.timer
		var pull: float
		if h.state == "charge": pull = h.charge
		elif arms.heavy(): pull = 1.0 if t < h.swing.hit else 0.0
		else: pull = smoothstep(0.0, 0.20, t) if t < h.swing.hit else 0.0
		return _archer(pull)
	if h.state == "charge":
		match h.weapon:
			"sword": return {"R": [Vector3(0.46, 1.36, -0.02), Hands.hold(Vector3(0.10, 0.62, -0.75), Vector3(1, 0.1, 0)), ELBOW], "L": [Vector3(-0.04, 1.26, -0.50), Hands.hold(Vector3(0.04, 1, -0.05), Vector3(-0.05, 0.05, -1)), Vector3(-1, -0.7, 0.1)]}
			"star": return {"R": [Vector3(0.24, 1.86, -0.10), Hands.hold(Vector3(0.1 * cos(ring), 1, 0.2), Vector3(1, 0, 0)), Vector3(1, 0, 0.3)]}
			"knife": return _both(_on_path("level", 0.0))
			_: return _grip(_on_path(on.heavy.path, 0.0), on)
	if h.state != "swing": return {}
	var s: Dictionary = h.swing
	if s.path == "bash": return _shield_out(_phase())
	var a := _on_path(s.path, _phase())
	match s.get("hand", "R"):
		"L": return {"L": _mirror(a), "R": _on_path("left", 0.0)}
		"both": return _both(a)
	if h.weapon == "knife": return {"R": a, "L": _mirror(_on_path("left", 0.0))}
	if h.weapon == "sword": return {"R": a, "L": [Vector3(-0.26, 1.18, -0.30), Hands.hold(Vector3(0.0, 1, 0.1), Vector3(-0.6, 0, -0.8)), Vector3(-1, -0.6, 0.2)]}
	return _grip(a, on)

## Where the swing is: 1 when it lands, 2 when the cut ends, 3 at its end.
func _phase() -> float:
	var s: Dictionary = _hero().swing
	var t: float = _hero().timer
	if t < s.hit: return (_hero().draw(t / s.hit) if not s.has("bare") else t / s.hit)
	if t < s.stop: return 1.0 + (_hero().snap((t - s.hit) / (s.stop - s.hit)) if not s.has("bare") else (t - s.hit) / (s.stop - s.hit))
	return minf(2.0 + (t - s.stop) / (s.end - s.stop), 3.0)

func _on_path(path: String, t: float) -> Array:
	var line: Array = PATHS[path]
	var k := 0
	while k < line.size() - 2 and t > line[k + 1][0]: k += 1
	var x := clampf((t - line[k][0]) / (line[k + 1][0] - line[k][0]), 0.0, 1.0)
	var back: Vector3 = BACKS[path] if BACKS.has(path) else -line[1][2].cross(line[2][2]).normalized()
	return [line[k][1].lerp(line[k + 1][1], x), Hands.hold(line[k][2].normalized().slerp(line[k + 1][2].normalized(), x), back), ELBOW]

static func _mirror(a: Array) -> Array:
	var b: Basis = a[1]
	var m := Vector3(-1, 1, 1)
	return [a[0] * m, Basis(-b.x * m, b.y * m, b.z * m), a[2] * m]

func _both(a: Array) -> Dictionary: return {"R": a, "L": _mirror(a)}

## With two hands on long hilts.
func _grip(a: Array, on: Dictionary) -> Dictionary:
	if not on.has("two"): return {"R": a}
	return {"R": a, "L": [a[0] + a[1].z * on.two, a[1], Vector3(-1, -0.6, 0)]}

func _shield_out(t: float) -> Dictionary:
	var out := smoothstep(0.3, 1.0, t) * (1.0 - smoothstep(2.0, 3.0, t))
	return {"L": [Vector3(-0.10, 1.24, -0.34 - 0.24 * out), Hands.hold(Vector3(0.0, 1, -0.05), Vector3(-0.05, 0.05, -1)), Vector3(-1, -0.7, 0.1)], "R": _on_path("left", 0.0)}

func _archer(pull: float) -> Dictionary:
	var aim := Vector3(-sin(SIDE), 0, -cos(SIDE))
	var l := Vector3(-0.02, 1.34, -0.04) + aim * 0.56
	return {"L": [l, Hands.hold(Vector3(0.05, 1, 0), Vector3.UP.cross(aim)), Vector3(-0.4, -1, 0)], "R": [l - aim * lerpf(0.34, 0.62, pull) + Vector3(0, 0.0, 0), Hands.hold(aim, Vector3(0.1, 1, 0)), Vector3(0.8, 0.1, 1.0)]}

var posed := false           # a scene says where the arms are: see ending.gd
## Called right before the body is drawn.
func pose(dt: float) -> void:
	if arms == null or posed: return
	var h = _hero()
	var body = h.body
	var gear = body.held
	if gear == null:
		body.grasp = {}
		return
	var goal := _goal()
	var bow: bool = h.weapon == "bow" and not goal.is_empty()
	turned = move_toward(turned, SIDE if bow else 0.0, 6.0 * dt)
	var here: String = h.weapon + h.state + (h.swing.get("path", "") + str(h.combo) if h.state == "swing" else "")
	if here != key:                                             # go on from where the arms are
		key = here
		was = now.duplicate() if body.grasp_weight > 0.05 else {}
		mix = 0.0
	mix = minf(mix + dt / 0.07, 1.0)
	body.grasp_weight = move_toward(body.grasp_weight, 0.0 if goal.is_empty() else 1.0, dt / (0.16 if goal.is_empty() else 0.07))
	if h.state in ["hurt", "down", "roll"]: body.grasp_weight = 0.0
	if not goal.is_empty():
		now = {}
		var chest: int = body.hero.find_bone("J_Bip_C_UpperChest")
		var off: Vector3 = body.hero.get_bone_global_pose(chest).origin - body.hero.get_bone_global_rest(chest).origin
		off.y *= 0.8
		for s in goal:
			var a: Array = goal[s]
			var how: Basis = a[1].orthonormalized()
			var at: Vector3 = a[0]
			if was.has(s) and mix < 1.0:
				at = was[s][0].lerp(at, mix)
				how = Basis(was[s][1].get_rotation_quaternion().slerp(how.get_rotation_quaternion(), mix))
			now[s] = [at, how, a[2]]
		body.grasp = {}
		for s in now: body.grasp[s] = [now[s][0] + off, now[s][1], now[s][2]]
	var long := 1.0
	if h.state == "swing" and h.swing.has("grow"): long = lerpf(1.0, h.swing.grow, smoothstep(0.6, 1.2, _phase()) * (1.0 - smoothstep(1.8, 2.6, _phase())))
	gear.stretch = long
	gear.drawn = 0.0
	if h.weapon == "bow" and h.state == "charge": gear.drawn = maxf(h.charge, 0.06)
	elif h.weapon == "bow" and h.state == "swing" and h.timer < h.swing.hit: gear.drawn = 1.0 if arms.heavy() else maxf(smoothstep(0.0, 0.2, h.timer), 0.06)
	if gear.ball: gear.drive = _ball_at()
