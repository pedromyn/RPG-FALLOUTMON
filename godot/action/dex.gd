extends RefCounted
## Everything the player can read about: monsters, their moves, weapons and outfits.

const STRONG := {"Ember": ["Bloom", "Scrap"], "Tide": ["Ember", "Stone"], "Bloom": ["Tide", "Volt"], "Volt": ["Tide", "Scrap"], "Stone": ["Ember", "Volt"], "Scrap": ["Bloom", "Stone"]}   # same chart as the grid game
const TINT := {"Ember": Color("ff8a34"), "Tide": Color("4fb8e0"), "Bloom": Color("86c24a"), "Volt": Color("ffd23a"), "Scrap": Color("a77ac0"), "Stone": Color("c2b08c"), "": Color("d8cdb8")}
const ORDER := ["atrilebre", "lunaleia", "sodger", "reeleon", "filamoth", "parcoil", "cobblekit", "candelhart", "lamperon", "delfang", "basinback", "beakerbill", "bellopus", "barbotter", "boilpup", "umisento", "flukejaw", "shenmira", "sodger_ruined", "cobblekit_ruined", "lamperon_ruined", "boitawake", "ramophone", "tabuleira", "varalti", "mordogosta", "guaxinistro", "acendelume", "ratola", "raposiris", "postigo", "fotocorvo", "sapatuba", "louvanoiva", "abeluz", "leossada", "hipojardim", "coruronda", "morcelata", "jacorte", "elefenda", "camaleobo", "abutrono", "medulustre", "morsorvete", "naufraguim", "cabadalo", "trilobo", "matreira", "miragem", "renaufragio"]
const NOW := {"tinhorn": "reeleon", "brollibat": "parcoil", "kilnip": "atrilebre", "bottlenewt": "lunaleia"}   # monsters that left the game, and what they are in an old save
const TEAM := 5              # how many you can carry; the rest wait with Tamsin
const TOP := 35              # the highest level
## rest: seconds between its own attacks. wait: seconds before the special is ready again.
const MONSTERS := {
	"atrilebre": {"name": "Atrilebre", "type": "Ember", "size": 0.78, "rest": 2.8, "wait": 7.0, "special": "Hot heels", "does": "Runs through enemies and stuns them. The more it ran before, the harder"},
	"lunaleia": {"name": "Lunaleia", "type": "Tide", "size": 0.42, "rest": 2.8, "wait": 14.0, "special": "Small sea", "does": "Heals you by 25, and up to 40 when the water in her is high"},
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
	"tabuleira": {"name": "Tabuleira", "type": "Ember", "size": 0.80, "rest": 3.0, "wait": 14.0, "special": "Hot fritter", "does": "Heals 20 and sets your weapon on fire"},
	"varalti": {"name": "Varalti", "type": "Tide", "size": 0.72, "rest": 2.8, "wait": 11.0, "special": "Wet sheet", "does": "Holds an enemy, and lightning hurts it more"},
	"mordogosta": {"name": "Mordogosta", "type": "Tide", "size": 0.68, "rest": 3.0, "wait": 13.0, "special": "Table service", "does": "Small lobsters hold up to 3 enemies"},
	"guaxinistro": {"name": "Guaxinistro", "type": "Bloom", "size": 0.80, "rest": 3.0, "wait": 12.0, "special": "Double dose", "does": "Poisons every enemy nearby"},
	"acendelume": {"name": "Acendelume", "type": "Volt", "size": 0.72, "rest": 2.8, "wait": 15.0, "special": "Street light", "does": "In its light your stamina comes back fast"},
	"ratola": {"name": "Ratola", "type": "Volt", "size": 0.80, "rest": 2.8, "wait": 11.0, "special": "Abracadabra", "does": "A surprise: a big shock, healing or a shield"},
	"raposiris": {"name": "Raposiris", "type": "Tide", "size": 0.78, "rest": 2.8, "wait": 15.0, "special": "Coat of colours", "does": "Blocks the next hit and adds to your aura"},
	"postigo": {"name": "Postigo", "type": "Stone", "size": 0.66, "rest": 3.2, "wait": 14.0, "special": "Open door", "does": "Swallows an enemy and gives it back hurt"},
	"fotocorvo": {"name": "Fotocorvo", "type": "Volt", "size": 0.68, "rest": 3.0, "wait": 13.0, "special": "Still picture", "does": "An enemy stands still, as in a photograph"},
	"sapatuba": {"name": "Sapatuba", "type": "Bloom", "size": 0.76, "rest": 2.8, "wait": 16.0, "special": "Encore", "does": "Refills stamina, and your other monsters' specials come back sooner"},
	"louvanoiva": {"name": "Louvanoiva", "type": "Bloom", "size": 0.70, "rest": 3.0, "wait": 14.0, "special": "Until death", "does": "Thorns hold an enemy and heal you by 15"},
	"abeluz": {"name": "Abeluz", "type": "Bloom", "size": 0.84, "rest": 2.6, "wait": 15.0, "special": "Honey", "does": "You heal little by little for a while"},
	"leossada": {"name": "Leossada", "type": "Bloom", "size": 0.76, "rest": 3.0, "wait": 24.0, "special": "Second heart", "does": "If you would fall soon after, you get up once"},
	"hipojardim": {"name": "Hipojardim", "type": "Bloom", "size": 0.72, "rest": 3.2, "wait": 17.0, "special": "Garden gate", "does": "A garden where you heal while you stand in it"},
	"coruronda": {"name": "Coruronda", "type": "Volt", "size": 0.76, "rest": 2.8, "wait": 10.0, "special": "Wool and iron", "does": "Strikes twice: once as Volt, once as Scrap"},
	"morcelata": {"name": "Morcelata", "type": "Volt", "size": 0.76, "rest": 2.8, "wait": 10.0, "special": "Full throttle", "does": "Flies through a whole line of enemies"},
	"jacorte": {"name": "Jacorte", "type": "Scrap", "size": 0.62, "rest": 3.0, "wait": 11.0, "special": "Five bites", "does": "Bites from five sides, and no type resists it"},
	"elefenda": {"name": "Elefenda", "type": "Scrap", "size": 0.58, "rest": 3.2, "wait": 12.0, "special": "Long arm", "does": "Fetches an enemy to you, and stuns it"},
	"camaleobo": {"name": "Camaleobo", "type": "Ember", "size": 0.86, "rest": 2.8, "wait": 16.0, "special": "Stolen crown", "does": "While you wear it your weapon does 35% more"},
	"abutrono": {"name": "Abutrono", "type": "Ember", "size": 0.64, "rest": 3.2, "wait": 14.0, "special": "Kneel!", "does": "Burns every enemy nearby and forces it down"},
	"medulustre": {"name": "Medulustre", "type": "Ember", "size": 0.68, "rest": 2.8, "wait": 12.0, "special": "Candelabra", "does": "Candles fall on up to 4 enemies, and they burn"},
	"morsorvete": {"name": "Morsorvete", "type": "Tide", "size": 0.86, "rest": 3.0, "wait": 14.0, "special": "Ice lolly", "does": "Heals you by 20 and freezes the nearest enemy"},
	"naufraguim": {"name": "Naufraguim", "type": "Tide", "size": 0.68, "rest": 2.8, "wait": 14.0, "special": "All hands", "does": "Drowned sailors strike your enemies for 6 seconds"},
	"cabadalo": {"name": "Cabadalo", "type": "Volt", "size": 0.62, "rest": 3.0, "wait": 12.0, "special": "Funeral bell", "does": "Three tolls on one enemy, each harder"},
	"matreira": {"name": "Matreira", "type": "Ember", "size": 0.66, "rest": 2.8, "wait": 13.0, "special": "Eight stories", "does": "Bites up to 3 enemies and stuns them"},
	"miragem": {"name": "Miragem", "type": "Stone", "size": 0.78, "rest": 2.6, "wait": 11.0, "special": "Never there", "does": "Appears behind an enemy, bites hard and stuns it"},
	"trilobo": {"name": "Trilobo", "type": "Tide", "size": 0.66, "rest": 3.0, "wait": 13.0, "special": "Three howls", "does": "Freezes up to 3 enemies"},
	"renaufragio": {"name": "Renaufragio", "type": "Tide", "size": 0.42, "rest": 3.4, "wait": 13.0, "special": "Shipwreck", "does": "An icy wave rolls over a line of enemies"},
	"sodger_ruined": {"name": "Ruined Sodger", "type": "Tide", "size": 0.80, "rest": 3.2, "wait": 12.0, "special": "Sunken wall", "does": "Blocks the next hit on you"},
	"cobblekit_ruined": {"name": "Ruined Cobblekit", "type": "Volt", "size": 0.86, "rest": 2.8, "wait": 9.0, "special": "Bad luck", "does": "Lands on an enemy, long stun"},
	"lamperon_ruined": {"name": "Ruined Lamperon", "type": "Scrap", "size": 0.66, "rest": 3.0, "wait": 11.0, "special": "Red light", "does": "A beam through a line of enemies"},
	"basinback": {"name": "Basinback", "type": "Stone", "size": 0.80, "rest": 3.8, "wait": 18.0, "special": "High fountain", "does": "Heals you by 25 and shields you"}}
## type and cost: a magic weapon, whose swings are spells. cost: stamina for each. What they and the new axes do is in arms.gd.
const WEAPONS := {
	"blade": {"name": "Scrap blade", "note": "Balanced", "damage": 1.0, "speed": 1.0, "reach": 0.0, "stagger": 0.0, "breaks": false},
	"maul": {"name": "Cog maul", "note": "Slow and heavy. Goes through armour", "damage": 1.6, "speed": 0.76, "reach": 0.1, "stagger": 0.55, "breaks": true},
	"axe": {"name": "Sign axe", "note": "Quick, with a shorter reach", "damage": 0.84, "speed": 1.30, "reach": -0.25, "stagger": 0.0, "breaks": false},
	"harpoon": {"name": "Harpoon", "note": "The longest reach", "damage": 0.92, "speed": 0.94, "reach": 0.75, "stagger": 0.10, "breaks": false},
	"cleaver": {"name": "Noodle cleaver", "note": "Hits hard and fast, but you must stand close", "damage": 1.08, "speed": 1.10, "reach": -0.35, "stagger": 0.0, "breaks": false},
	"bell": {"name": "Bell on a pole", "note": "The third swing and heavy ones stun for longer", "damage": 1.18, "speed": 0.84, "reach": 0.0, "stagger": 0.80, "breaks": false},
	"fan": {"name": "Fan axe", "note": "Quick. A heavy swing throws it, and it cuts on its way back too", "damage": 0.95, "speed": 1.18, "reach": -0.05, "stagger": 0.0, "breaks": false},
	"anchor": {"name": "Anchor axe", "note": "Slow and wide. The third swing whirls around you, heavy ones split the ground", "damage": 1.42, "speed": 0.80, "reach": 0.30, "stagger": 0.25, "breaks": false},
	"lantern": {"name": "Lantern staff", "note": "Fire magic. Throws flames; heavy ones rise under an enemy and burn on", "damage": 1.0, "speed": 1.0, "reach": 0.0, "stagger": 0.0, "breaks": false, "type": "Ember", "cost": 9.0},
	"vane": {"name": "Weathervane", "note": "Storm magic. Lightning jumps between enemies; heavy ones call bolts on several", "damage": 1.0, "speed": 1.05, "reach": 0.0, "stagger": 0.0, "breaks": false, "type": "Volt", "cost": 10.0},
	"globe": {"name": "Snow globe", "note": "Ice magic. Splinters for close by; heavy ones freeze all around you", "damage": 1.0, "speed": 1.0, "reach": -0.2, "stagger": 0.0, "breaks": false, "type": "Tide", "cost": 9.0},
	"sword": {"name": "Sword and shield", "note": "Hold the heavy button to block. Raise the shield at the last moment and the blow goes back", "damage": 1.0, "speed": 1.0, "reach": 0.05, "stagger": 0.1, "breaks": false},
	"star": {"name": "Morning star", "note": "A spiked ball on a chain. Hold the heavy button to whirl it, let go to throw it", "damage": 1.0, "speed": 1.0, "reach": 0.8, "stagger": 0.4, "breaks": false},
	"fire": {"name": "Fire sword", "note": "What it cuts burns on. Heavy swings send out a wave of flames", "damage": 1.0, "speed": 1.0, "reach": 0.1, "stagger": 0.0, "breaks": false, "type": "Ember"},
	"ice": {"name": "Ice sword", "note": "The third swing throws splinters. Heavy ones freeze everything in a line", "damage": 1.0, "speed": 1.0, "reach": 0.1, "stagger": 0.0, "breaks": false, "type": "Tide"},
	"volt": {"name": "Lightning sword", "note": "You jump to the enemy you strike. Heavy swings dash through several", "damage": 1.0, "speed": 1.0, "reach": 0.1, "stagger": 0.0, "breaks": false, "type": "Volt"},
	"leaf": {"name": "Leaf sword", "note": "The blade grows like a vine. Heavy swings hold enemies with roots and heal you a little", "damage": 1.0, "speed": 1.0, "reach": 0.9, "stagger": 0.0, "breaks": false, "type": "Bloom"},
	"rock": {"name": "Stone sword", "note": "Slow, for two hands. Goes through armour, and heavy swings raise rocks", "damage": 1.0, "speed": 1.0, "reach": 0.25, "stagger": 0.5, "breaks": true, "type": "Stone"},
	"bow": {"name": "Berimbau bow", "note": "Shoot again on the beat for stronger arrows. A full draw goes through everything in line", "damage": 1.0, "speed": 1.0, "reach": 0.0, "stagger": 0.0, "breaks": false, "type": "Bloom"},
	"knife": {"name": "Twin machetes", "note": "Five quick cuts. Heavy ones dash through your enemies", "damage": 1.0, "speed": 1.0, "reach": -0.25, "stagger": 0.0, "breaks": false},
	"scythe": {"name": "Ice scythe", "note": "Wide, and each cut comes back two seconds later. Heavy swings go all around you", "damage": 1.0, "speed": 1.0, "reach": 0.6, "stagger": 0.1, "breaks": false},
	"mend": {"name": "Mended sword", "note": "Each cut leaves a golden seam. A heavy swing tears them all open and heals you", "damage": 1.05, "speed": 1.0, "reach": 0.15, "stagger": 0.0, "breaks": false},
	"verdict": {"name": "Two verdicts", "note": "Strike with white, then black, and the third blow judges. Heavy swings tie enemies together: they share their wounds", "damage": 1.05, "speed": 1.0, "reach": 0.15, "stagger": 0.1, "breaks": false},
	"beast": {"name": "Chained beast", "note": "Each bite makes it hungrier and stronger. A heavy one feeds it, and heals you", "damage": 1.05, "speed": 1.0, "reach": 0.1, "stagger": 0.2, "breaks": false},
	"palms": {"name": "Giving hands", "note": "The third swing lets a drop of light fall, which heals you. Heavy ones push all away and call the drops", "damage": 1.05, "speed": 1.0, "reach": 0.15, "stagger": 0.1, "breaks": false},
	"twist": {"name": "Ribbon inside out", "note": "One side burns, the other is Bloom. Heavy swings make you change places with an enemy", "damage": 1.05, "speed": 1.0, "reach": 0.15, "stagger": 0.0, "breaks": false},
	"night": {"name": "Written night", "note": "Wide. The third swing spills ink that stings, and heavy ones call down stars", "damage": 1.05, "speed": 1.0, "reach": 0.3, "stagger": 0.2, "breaks": false},
	"crown": {"name": "Broken crown", "note": "Pieces of the blade fly on from each cut. After a heavy swing all ten come down", "damage": 1.05, "speed": 1.0, "reach": 0.2, "stagger": 0.1, "breaks": false}}
const OUTFITS := {
	"coat": {"name": "Field coat", "note": "Light and quiet", "guard": 1.0, "roll": 24.0, "noise": 1.0},
	"plates": {"name": "Road plates", "note": "Hits hurt a third less. Louder, and rolling tires you more", "guard": 0.65, "roll": 34.0, "noise": 1.35},
	"oilskin": {"name": "Yellow oilskin", "note": "Rolling costs a third less", "guard": 1.0, "roll": 16.0, "noise": 1.1},
	"quilt": {"name": "Night quilt", "note": "Soft and padded. Monsters hear you much later", "guard": 0.92, "roll": 26.0, "noise": 0.6},
	"diver": {"name": "Diver's plates", "note": "Hits hurt almost half as much. Loud, and rolling is hard work", "guard": 0.55, "roll": 42.0, "noise": 1.5}}

## Things you find and keep. They work by themselves.
const FINDS := {
	"flask": {"name": "A blue flask", "note": "You can carry one more"},
	"glass": {"name": "Sea glass", "note": "Rolling costs a third less"},
	"seeds": {"name": "A bag of sunflower seeds", "note": "Your monster's special move comes back a fifth sooner"},
	"herbs": {"name": "Herbs from a roof garden", "note": "A flask heals a third more"},
	"knot": {"name": "A sailor's knot", "note": "Your catching line holds more often"},
	"lens": {"name": "A lens from the lighthouse", "note": "The time after a perfect dodge lasts longer"},
	"gloves": {"name": "Picker's gloves", "note": "Beaten monsters leave something behind more often"},
	"laces": {"name": "Red laces", "note": "Sprinting tires you half as much"},
	"whistle": {"name": "A tin whistle", "note": "Your monster's attacks do 15% more damage"},
	"mitts": {"name": "Stoker's mitts", "note": "Flames on the ground no longer hurt you"},
	"cinder": {"name": "A cinder that never cools", "note": "Your weapon hits a little harder"},
	"treats": {"name": "Tamsin's treats", "note": "Your monster learns a quarter more from fights"},
	"bell_brass": {"name": "The driver's bell", "note": "Each monster you beat or catch brings your monster's special move back 3 seconds sooner"},
	"tags": {"name": "Rook's old name tag", "note": "Knocking out a monster heals you a little"}}

## Things you carry and use up. for: seconds it works.
const CARRY := 9             # of each kind
const ITEMS := {
	"bun": {"name": "Honey bun", "note": "Heals 40", "heal": 40.0, "tint": Color("f2b04a")},
	"skewer": {"name": "Grilled skewer", "note": "Heals 25. Your swings do 25% more damage for 40 seconds", "heal": 25.0, "for": 40.0, "tint": Color("e8622c")},
	"broth": {"name": "Noodle broth", "note": "Heals you completely", "heal": 100.0, "tint": Color("ffe2a0")},
	"tea": {"name": "Mint tea", "note": "Fills your stamina, and it comes back faster for a minute", "for": 60.0, "tint": Color("8fd05a")},
	"sugar": {"name": "Sugar lumps", "note": "Your chance to catch is 20 points higher for a minute", "for": 60.0, "tint": Color("ffd9e6")},
	"shell": {"name": "Shell dust", "note": "Blocks the next hit on you, for half a minute", "tint": Color("c2b08c")},
	"moss": {"name": "Moss balm", "note": "You make half as much noise for a minute", "for": 60.0, "tint": Color("6f9a3c")},
	"candy": {"name": "Memory candy", "note": "The monster beside you learns a good deal", "tint": Color("a77ac0")}}
## What a beaten monster may leave behind, by its type.
const LEAVES := {"Ember": ["skewer", "skewer", "bun"], "Tide": ["tea", "bun", "broth"], "Bloom": ["bun", "bun", "moss"], "Volt": ["sugar", "tea", "candy"], "Stone": ["shell", "shell", "bun"], "Scrap": ["candy", "shell", "skewer"], "": ["bun", "skewer", "broth"]}   # "" are the soldiers

## How much more something is at a level: `early` for each up to 10, `late` for each after that, where the hero grows in other ways.
static func grown(lv: int, early: float, late: float) -> float: return 1.0 + early * (clampi(lv, 1, 10) - 1) + late * maxi(lv - 10, 0)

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
