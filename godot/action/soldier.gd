extends "res://showcase/monster.gd"
## A soldier's or raider's body for wild.gd: it answers like a monster's, and shows a person who moves with the animation library.

const Person := preload("res://showcase/person.gd")
const RANKS := ["conductor", "postman", "guard", "stag", "peacock", "moth", "stationmaster", "nilo", "lian", "teru", "goro", "yara",
	"cael", "luma", "fen", "sela", "jaz", "rixa", "bram", "lis",
	"asc_common", "asc_seer", "asc_brute", "res_common", "res_engineer", "res_elite", "con_common", "con_singer", "con_veiled",
	"asc_champion", "res_general", "con_archmage"]      # three soldiers, three masked raiders, the soldiers' leader, the trainers, and the grunts and leaders of the three factions
## What the trainers fight with, from the hero's own weapons.
const ARMS := {"nilo": "blade", "lian": "axe", "teru": "harpoon", "goro": "cleaver", "yara": "bell",
	"cael": "leaf", "luma": "bell", "fen": "fire", "sela": "scythe", "jaz": "volt", "rixa": "knife", "bram": "rock", "lis": "ice"}
## The men among the raiders come in three looks each. Every game picks one.
const LOOKS := {"stag": ["stag_a", "stag_b", "stag_c"], "peacock": ["peacock_a", "peacock_b", "peacock_c"]}
## The blow of each attack: animation, how fast, and where in it the blow begins.
const BLOWS := {"maul": ["Sword_Attack", 1.0, 0.42], "quake": ["Sword_Attack", 1.0, 0.42], "cuts": ["Sword_Attack", 1.7, 0.42], "dash": ["Push", 1.4, 0.0], "whirl": ["Sword_Attack", 1.1, 0.42], "swoop": ["Sword_Attack", 1.3, 0.42],
	"clip": ["Sword_Attack", 1.25, 0.42], "tickets": ["Spell_Simple_Shoot", 1.2, 0.0], "stamp": ["Sword_Attack", 1.2, 0.42], "letters": ["Spell_Simple_Shoot", 1.0, 0.0], "halt": ["Push", 1.6, 0.0], "swipe": ["Sword_Attack", 1.1, 0.42],
	"song": ["Spell_Simple_Shoot", 1.0, 0.0], "cleave": ["Sword_Attack", 1.25, 0.42], "thrust": ["Push", 1.3, 0.0], "dial": ["Spell_Simple_Shoot", 0.8, 0.0], "hours": ["Spell_Simple_Shoot", 1.0, 0.0],
	"rake": ["Sword_Attack", 1.6, 0.42], "haul": ["Push", 1.4, 0.0], "stalks": ["Sword_Attack", 1.2, 0.42], "gaze": ["Spell_Simple_Shoot", 1.0, 0.0], "gore": ["Push", 1.4, 0.0], "stomp": ["Sword_Attack", 1.0, 0.42], "lance": ["Sword_Attack", 1.3, 0.42], "pierce": ["Push", 1.3, 0.0],
	"pulse": ["Spell_Simple_Shoot", 1.0, 0.0], "doors": ["Spell_Simple_Shoot", 1.0, 0.0], "bash": ["Push", 1.6, 0.0], "halves": ["Sword_Attack", 1.1, 0.42], "tome": ["Sword_Attack", 1.2, 0.42], "sparks": ["Spell_Simple_Shoot", 1.2, 0.0], "chorus": ["Spell_Simple_Shoot", 1.0, 0.0],
	"hymn": ["Spell_Simple_Shoot", 0.8, 0.0], "eclipse": ["Spell_Simple_Shoot", 0.8, 0.0], "starfall": ["Spell_Simple_Shoot", 1.0, 0.0],
	"fists": ["Sword_Attack", 1.9, 0.42], "leap": ["Sword_Attack", 1.2, 0.42], "rush": ["Push", 1.5, 0.0], "plate": ["Sword_Attack", 1.6, 0.42],
	"lunge": ["Push", 1.6, 0.0], "gates": ["Spell_Simple_Shoot", 1.0, 0.0], "volley": ["Spell_Simple_Shoot", 0.9, 0.0], "machines": ["Spell_Simple_Shoot", 0.9, 0.0], "salute": ["Spell_Simple_Shoot", 0.7, 0.0],
	"staff": ["Sword_Attack", 1.4, 0.42], "stars": ["Spell_Simple_Shoot", 1.6, 0.0], "rain": ["Spell_Simple_Shoot", 1.0, 0.0], "sign": ["Spell_Simple_Shoot", 0.8, 0.0], "blink": ["Spell_Simple_Shoot", 1.4, 0.0], "choir": ["Spell_Simple_Shoot", 0.8, 0.0]}

var person := Person.new()
var move := ""               # the attack being made, set by wild.gd
var struck := false
var down := false
var fall := "Death01"
var inks: Array = []

func _ready() -> void:
	person.who = LOOKS[species][Time.get_ticks_usec() % 3] if LOOKS.has(species) else species
	person.arms = ARMS.get(species, "")
	if ARMS.has(species): fall = "Fixing_Kneeling"
	add_child(person)
	for p in person.parts:
		if p[3] is ShaderMaterial and p[3].shader.resource_path.ends_with("toon.gdshader") and not p[3] in skins: skins.append(p[3])
	for m in find_children("*", "MeshInstance3D", true, false): m.lod_bias = 0.4      # they are detailed, and come in groups

func animate(dt: float) -> void:
	clock += dt
	if down: person.play(fall, 0.12, 1.3)
	elif dizzy: person.play("Hit_Chest", 0.1, 0.45)
	elif strike > 0.9 and not struck and BLOWS.has(move):
		struck = true
		person.restart(BLOWS[move][0], 0.05, BLOWS[move][1], BLOWS[move][2])
		if BLOWS[move][0] == "Sword_Attack": person.pace = "cut"
	elif strike > 0.0: pass
	elif wind > 0.0 and move in ["clip", "stamp", "swipe", "maul", "quake", "cuts", "whirl", "cleave", "rake", "stalks", "stomp", "lance", "halves", "tome", "fists", "plate", "staff"]:
		if not struck: person.play("Sword_Attack", 0.18, 0.42)
	elif wind > 0.0: person.play("Spell_Simple_Idle" if move in ["tickets", "letters", "song", "hours", "dial", "rewind", "gaze", "pulse", "doors", "sparks", "chorus", "hymn", "eclipse", "starfall", "gates", "volley", "machines", "salute", "stars", "rain", "sign", "blink", "choir"] else "Sword_Idle", 0.2)
	elif walk > 1.6: person.play("Jog_Fwd", 0.2, clampf(walk * 0.55, 0.9, 1.3))
	elif walk > 0.12: person.play("Walk_Formal", 0.25, clampf(walk * 1.1, 0.7, 1.7))
	else: person.play("Sword_Idle" if awake else "Idle", 0.3)
	if strike <= 0.0: struck = false
	person.animate(dt)

var awake := false           # it has seen you
