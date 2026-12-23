extends RefCounted
## Everything the player can read about: monsters, their moves, weapons and outfits.

const STRONG := {"Ember": ["Bloom", "Scrap"], "Tide": ["Ember", "Stone"], "Bloom": ["Tide", "Volt"], "Volt": ["Tide", "Scrap"], "Stone": ["Ember", "Volt"], "Scrap": ["Bloom", "Stone"]}   # same chart as the grid game
const TINT := {"Ember": Color("ff8a34"), "Tide": Color("4fb8e0"), "Bloom": Color("86c24a"), "Volt": Color("ffd23a"), "Scrap": Color("a77ac0"), "Stone": Color("c2b08c"), "": Color("d8cdb8")}
const ORDER := ["kilnip", "bottlenewt", "sodger", "reeleon", "filamoth", "parcoil", "cobblekit", "candelhart", "lamperon", "delfang", "basinback", "beakerbill", "bellopus", "barbotter", "boilpup", "umisento", "flukejaw", "shenmira", "sodger_ruined", "cobblekit_ruined", "lamperon_ruined", "boitawake", "ramophone"]
const NOW := {"tinhorn": "reeleon", "brollibat": "parcoil"}   # monsters that left the game, and what they are in an old save
const TEAM := 5              # how many you can carry; the rest wait with Tamsin
const TOP := 10              # the highest level
## rest: seconds between its own attacks. wait: seconds before the special is ready again.
const MONSTERS := {
	"kilnip": {"name": "Kilnip", "type": "Ember", "size": 0.78, "rest": 2.8, "wait": 7.0, "special": "Big cinder", "does": "Throws a fireball that stuns"},
	"bottlenewt": {"name": "Bottlenewt", "type": "Tide", "size": 0.78, "rest": 2.8, "wait": 14.0, "special": "Spring rain", "does": "Heals you by 35"},
	"sodger": {"name": "Sodger", "type": "Bloom", "size": 0.80, "rest": 3.4, "wait": 12.0, "special": "Turf wall", "does": "Blocks the next hit on you"},
	"reeleon": {"name": "Reeleon", "type": "Scrap", "size": 0.80, "rest": 2.8, "wait": 12.0, "special": "Spotlight", "does": "Lit enemies take 50% more damage"},
	"filamoth": {"name": "Filamoth", "type": "Volt", "size": 0.78, "rest": 2.6, "wait": 9.0, "special": "Chain spark", "does": "Strikes up to 4 enemies"},
	"parcoil": {"name": "Parcoil", "type": "Bloom", "size": 0.86, "rest": 3.2, "wait": 12.0, "special": "Special delivery", "does": "Heals 20 and refills stamina"},
	"cobblekit": {"name": "Cobblekit", "type": "Stone", "size": 0.86, "rest": 3.0, "wait": 9.0, "special": "Statue drop", "does": "Lands on an enemy, long stun"},
	"candelhart": {"name": "Candelhart", "type": "Volt", "size": 0.66, "rest": 3.2, "wait": 14.0, "special": "Candlelight", "does": "A ring of fire that walks with you"},
	"lamperon": {"name": "Lamperon", "type": "Volt", "size": 0.66, "rest": 3.0, "wait": 11.0, "special": "Floodlight", "does": "A beam through a whole line of enemies"},
	"delfang": {"name": "Delfang", "type": "Ember", "size": 0.80, "rest": 2.8, "wait": 10.0, "special": "Blue blaze", "does": "A wave of fire that no type resists"},
	"beakerbill": {"name": "Beakerbill", "type": "Tide", "size": 0.80, "rest": 3.0, "wait": 9.0, "special": "Wild brew", "does": "Bursts among enemies and stuns them"},
	"bellopus": {"name": "Bellopus", "type": "Tide", "size": 0.75, "rest": 2.8, "wait": 10.0, "special": "Big hug", "does": "Holds one enemy still for long"},
	"barbotter": {"name": "Barbotter", "type": "Ember", "size": 0.78, "rest": 2.6, "wait": 13.0, "special": "Fresh skewer", "does": "Heals you by 35"},
	"boilpup": {"name": "Boilpup", "type": "Scrap", "size": 0.80, "rest": 3.2, "wait": 9.0, "special": "Full steam", "does": "Rams an enemy, long stun"},
	"flukejaw": {"name": "Flukejaw", "type": "Tide", "size": 0.50, "rest": 3.2, "wait": 11.0, "special": "Anchor bite", "does": "One very hard bite"},
	"umisento": {"name": "Umisento", "type": "Tide", "size": 0.62, "rest": 3.4, "wait": 11.0, "special": "Big wave", "does": "Rolls over a line of enemies"},
	"shenmira": {"name": "Shenmira", "type": "Tide", "size": 0.62, "rest": 2.8, "wait": 14.0, "special": "Sea mist", "does": "Shields you, enemies lose their way"},
	"ramophone": {"name": "Ramophone", "type": "Volt", "size": 0.70, "rest": 3.0, "wait": 13.0, "special": "Old waltz", "does": "Every enemy nearby stops to listen"},
	"boitawake": {"name": "Boitawake", "type": "Ember", "size": 0.62, "rest": 2.8, "wait": 11.0, "special": "Wide awake", "does": "A ring of fire around an enemy, stuns all it touches"},
	"sodger_ruined": {"name": "Ruined Sodger", "type": "Tide", "size": 0.80, "rest": 3.2, "wait": 12.0, "special": "Sunken wall", "does": "Blocks the next hit on you"},
	"cobblekit_ruined": {"name": "Ruined Cobblekit", "type": "Volt", "size": 0.86, "rest": 2.8, "wait": 9.0, "special": "Bad luck", "does": "Lands on an enemy, long stun"},
	"lamperon_ruined": {"name": "Ruined Lamperon", "type": "Scrap", "size": 0.66, "rest": 3.0, "wait": 11.0, "special": "Red light", "does": "A beam through a line of enemies"},
	"basinback": {"name": "Basinback", "type": "Stone", "size": 0.80, "rest": 3.8, "wait": 18.0, "special": "High fountain", "does": "Heals you by 25 and shields you"}}
const WEAPONS := {
	"blade": {"name": "Scrap blade", "note": "Balanced", "damage": 1.0, "speed": 1.0, "reach": 0.0, "stagger": 0.0, "breaks": false},
	"maul": {"name": "Cog maul", "note": "Slow and heavy. Goes through armour", "damage": 1.6, "speed": 0.76, "reach": 0.1, "stagger": 0.55, "breaks": true},
	"axe": {"name": "Sign axe", "note": "Quick, with a shorter reach", "damage": 0.84, "speed": 1.30, "reach": -0.25, "stagger": 0.0, "breaks": false}}
const OUTFITS := {
	"coat": {"name": "Field coat", "note": "Light and quiet", "guard": 1.0, "roll": 24.0, "noise": 1.0},
	"plates": {"name": "Road plates", "note": "Hits hurt a third less. Louder, and rolling tires you more", "guard": 0.65, "roll": 34.0, "noise": 1.35}}

## Things you find and keep. They work by themselves.
const FINDS := {
	"flask": {"name": "A blue flask", "note": "You can carry one more"},
	"glass": {"name": "Sea glass", "note": "Rolling costs a third less"},
	"seeds": {"name": "A bag of sunflower seeds", "note": "Your monster's special move comes back a fifth sooner"},
	"herbs": {"name": "Herbs from a roof garden", "note": "A flask heals a third more"},
	"knot": {"name": "A sailor's knot", "note": "Your catching line works faster"},
	"lens": {"name": "A lens from the lighthouse", "note": "The time after a perfect dodge lasts longer"}}

## What a level needs, counted from the one before.
static func step_up(level: int) -> int: return 35 + 25 * level

static func level(xp: float) -> int:
	var l := 1
	while l < TOP and xp >= step_up(l):
		xp -= step_up(l)
		l += 1
	return l

## How far along it is to the next level, 0 to 1.
static func progress(xp: float) -> float:
	var l := 1
	while l < TOP and xp >= step_up(l):
		xp -= step_up(l)
		l += 1
	return 1.0 if l == TOP else xp / step_up(l)

static func xp_for(want: int) -> float:
	var sum := 0.0
	for l in range(1, want): sum += step_up(l)
	return sum

static func power(attack: String, defend: String) -> float:
	if defend in STRONG.get(attack, []): return 1.5
	if attack in STRONG.get(defend, []): return 0.5
	return 1.0
