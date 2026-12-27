extends Node3D
## A wild monster: it naps or wanders, notices you, fights in its own way, and gives up if you get away.

const Monster := preload("res://showcase/monster.gd")
const Shot := preload("res://action/shot.gd")
const Dex := preload("res://action/dex.gd")
const Soldier := preload("res://action/soldier.gd")
const Tricks := preload("res://action/tricks.gd")
## grip: how easily it is caught, 1 is usual. odds: the chance itself, for the hardest. run: its speed when you are far away; you sprint at 6.6.
const KINDS := {
	"lunaleia": {"name": "Lunaleia", "type": "Tide", "hp": 95.0, "speed": 2.9, "run": 5.8, "radius": 0.45, "near": 4.5, "far": 7.5, "rest": 1.7, "size": 0.60, "tall": 1.4, "middle": 0.8},
	"atrilebre": {"name": "Atrilebre", "type": "Ember", "hp": 110.0, "speed": 3.8, "run": 7.2, "radius": 0.38, "near": 2.2, "far": 7.0, "rest": 1.6, "tall": 1.7},
	"sodger": {"name": "Sodger", "type": "Bloom", "hp": 175.0, "speed": 2.5, "run": 5.4, "radius": 0.45, "near": 1.4, "far": 2.0, "rest": 1.4},
	"reeleon": {"name": "Reeleon", "type": "Scrap", "hp": 135.0, "speed": 3.0, "run": 6.4, "radius": 0.40, "near": 2.2, "far": 6.4, "rest": 1.5},
	"filamoth": {"name": "Filamoth", "type": "Volt", "hp": 85.0, "speed": 3.8, "run": 6.8, "radius": 0.40, "near": 3.6, "far": 5.8, "rest": 1.6},
	"parcoil": {"name": "Parcoil", "type": "Bloom", "hp": 120.0, "speed": 1.7, "run": 4.8, "radius": 0.42, "near": 2.0, "far": 7.0, "rest": 2.4, "turn": 0.3},
	"candelhart": {"name": "Candelhart", "type": "Volt", "hp": 190.0, "speed": 3.2, "run": 7.0, "radius": 0.48, "near": 3.2, "far": 6.5, "rest": 1.5},
	"delfang": {"name": "Delfang", "type": "Ember", "hp": 170.0, "speed": 3.4, "run": 7.0, "radius": 0.42, "near": 2.4, "far": 5.4, "rest": 1.3, "grip": 0.6, "deep": 0.3},
	"cobblekit": {"name": "Cobblekit", "type": "Stone", "hp": 120.0, "speed": 3.3, "run": 6.8, "radius": 0.36, "near": 2.0, "far": 4.2, "rest": 1.3},
	"lamperon": {"name": "Lamperon", "type": "Volt", "hp": 230.0, "speed": 3.0, "run": 6.4, "radius": 0.45, "near": 3.6, "far": 7.6, "rest": 1.5, "grip": 0.55},
	"beakerbill": {"name": "Beakerbill", "type": "Tide", "hp": 140.0, "speed": 2.6, "run": 6.0, "radius": 0.40, "near": 2.6, "far": 7.0, "rest": 2.3},
	"bellopus": {"name": "Bellopus", "type": "Tide", "hp": 185.0, "speed": 2.4, "run": 6.0, "radius": 0.55, "near": 1.6, "far": 2.5, "rest": 1.3},
	"barbotter": {"name": "Barbotter", "type": "Ember", "hp": 130.0, "speed": 3.2, "run": 6.6, "radius": 0.40, "near": 3.0, "far": 6.0, "rest": 1.6},
	"boilpup": {"name": "Boilpup", "type": "Scrap", "hp": 155.0, "speed": 3.0, "run": 6.8, "radius": 0.42, "near": 3.4, "far": 7.4, "rest": 1.6},
	"flukejaw": {"name": "Flukejaw", "type": "Tide", "hp": 280.0, "speed": 3.6, "run": 6.8, "radius": 0.80, "near": 3.6, "far": 7.0, "rest": 1.4, "grip": 0.55},
	"umisento": {"name": "Umisento", "type": "Tide", "hp": 300.0, "speed": 2.0, "run": 5.4, "radius": 0.80, "near": 1.8, "far": 7.0, "rest": 1.5, "grip": 0.55},
	"shenmira": {"name": "Shenmira", "type": "Tide", "hp": 190.0, "speed": 2.6, "run": 6.0, "radius": 0.50, "near": 4.0, "far": 7.5, "rest": 1.6, "grip": 0.55, "deep": 0.5},
	"ramophone": {"name": "Ramophone", "type": "Volt", "hp": 200.0, "speed": 2.8, "run": 6.4, "radius": 0.48, "near": 2.0, "far": 6.5, "rest": 1.5},
	"tabuleira": {"name": "Tabuleira", "type": "Ember", "hp": 170.0, "speed": 2.8, "run": 6.2, "radius": 0.45, "near": 2.0, "far": 6.8, "rest": 1.5, "tall": 1.75},
	"varalti": {"name": "Varalti", "type": "Tide", "hp": 165.0, "speed": 3.0, "run": 6.4, "radius": 0.42, "near": 2.2, "far": 7.4, "rest": 1.5, "tall": 2.0},
	"mordogosta": {"name": "Mordogosta", "type": "Tide", "hp": 260.0, "speed": 2.4, "run": 5.8, "radius": 0.60, "near": 1.8, "far": 7.0, "rest": 1.7, "tall": 2.15, "grip": 0.55},
	"guaxinistro": {"name": "Guaxinistro", "type": "Bloom", "hp": 180.0, "speed": 3.3, "run": 6.6, "radius": 0.42, "near": 2.2, "far": 7.0, "rest": 1.6, "tall": 1.95, "middle": 1.0},
	"acendelume": {"name": "Acendelume", "type": "Volt", "hp": 160.0, "speed": 3.6, "run": 6.8, "radius": 0.40, "near": 2.4, "far": 7.0, "rest": 1.6, "tall": 2.5, "middle": 1.2},
	"ratola": {"name": "Ratola", "type": "Volt", "hp": 150.0, "speed": 3.2, "run": 6.6, "radius": 0.40, "near": 2.0, "far": 6.6, "rest": 1.7, "tall": 1.75},
	"raposiris": {"name": "Raposiris", "type": "Tide", "hp": 190.0, "speed": 3.8, "run": 7.2, "radius": 0.45, "near": 2.6, "far": 7.0, "rest": 1.5, "tall": 1.75, "grip": 0.55},
	"postigo": {"name": "Postigo", "type": "Stone", "hp": 330.0, "speed": 2.2, "run": 5.6, "radius": 0.55, "near": 1.8, "far": 7.6, "rest": 1.4, "tall": 2.4, "middle": 1.1, "odds": 0.20},
	"fotocorvo": {"name": "Fotocorvo", "type": "Volt", "hp": 290.0, "speed": 2.6, "run": 6.0, "radius": 0.45, "near": 2.2, "far": 6.6, "rest": 1.4, "tall": 2.3, "middle": 1.1, "odds": 0.20},
	"sapatuba": {"name": "Sapatuba", "type": "Bloom", "hp": 185.0, "speed": 2.6, "run": 6.0, "radius": 0.45, "near": 2.0, "far": 7.0, "rest": 1.6, "tall": 1.85},
	"louvanoiva": {"name": "Louvanoiva", "type": "Bloom", "hp": 290.0, "speed": 2.8, "run": 6.2, "radius": 0.45, "near": 2.0, "far": 7.0, "rest": 1.4, "tall": 2.1, "middle": 1.1, "odds": 0.20},
	"abeluz": {"name": "Abeluz", "type": "Bloom", "hp": 165.0, "speed": 3.6, "run": 6.8, "radius": 0.40, "near": 2.4, "far": 7.0, "rest": 1.6, "tall": 1.9, "middle": 1.0},
	"leossada": {"name": "Leossada", "type": "Bloom", "hp": 240.0, "speed": 3.6, "run": 7.2, "radius": 0.55, "near": 2.4, "far": 7.4, "rest": 1.5, "tall": 1.7, "middle": 0.9, "grip": 0.55},
	"hipojardim": {"name": "Hipojardim", "type": "Bloom", "hp": 330.0, "speed": 2.2, "run": 5.8, "radius": 0.70, "near": 2.0, "far": 7.0, "rest": 1.7, "tall": 1.7, "middle": 0.9, "grip": 0.55},
	"coruronda": {"name": "Coruronda", "type": "Volt", "hp": 200.0, "speed": 2.6, "run": 6.0, "radius": 0.45, "near": 2.0, "far": 7.0, "rest": 1.6, "tall": 1.95, "middle": 0.9},
	"morcelata": {"name": "Morcelata", "type": "Volt", "hp": 180.0, "speed": 3.6, "run": 7.0, "radius": 0.45, "near": 2.4, "far": 7.4, "rest": 1.6, "tall": 2.1, "middle": 1.1},
	"jacorte": {"name": "Jacorte", "type": "Scrap", "hp": 260.0, "speed": 2.6, "run": 6.4, "radius": 0.65, "near": 2.4, "far": 7.4, "rest": 1.7, "tall": 1.2, "middle": 0.55, "grip": 0.55},
	"elefenda": {"name": "Elefenda", "type": "Scrap", "hp": 340.0, "speed": 2.0, "run": 5.6, "radius": 0.80, "near": 2.2, "far": 7.4, "rest": 1.7, "tall": 2.3, "middle": 1.2, "grip": 0.55},
	"camaleobo": {"name": "Camaleobo", "type": "Ember", "hp": 170.0, "speed": 3.2, "run": 6.4, "radius": 0.42, "near": 2.6, "far": 7.0, "rest": 1.5, "tall": 1.75},
	"abutrono": {"name": "Abutrono", "type": "Ember", "hp": 320.0, "speed": 2.2, "run": 5.8, "radius": 0.55, "near": 2.4, "far": 7.0, "rest": 1.4, "tall": 2.25, "middle": 1.1, "odds": 0.20},
	"medulustre": {"name": "Medulustre", "type": "Ember", "hp": 230.0, "speed": 2.8, "run": 6.0, "radius": 0.55, "near": 2.2, "far": 7.0, "rest": 1.6, "tall": 2.35, "middle": 1.3, "grip": 0.55},
	"morsorvete": {"name": "Morsorvete", "type": "Tide", "hp": 230.0, "speed": 2.2, "run": 5.6, "radius": 0.55, "near": 1.9, "far": 6.8, "rest": 1.7, "tall": 1.5},
	"naufraguim": {"name": "Naufraguim", "type": "Tide", "hp": 200.0, "speed": 3.0, "run": 6.2, "radius": 0.45, "near": 2.2, "far": 7.2, "rest": 1.5, "tall": 2.15, "middle": 1.0},
	"cabadalo": {"name": "Cabadalo", "type": "Volt", "hp": 300.0, "speed": 2.4, "run": 5.8, "radius": 0.45, "near": 2.0, "far": 6.6, "rest": 1.4, "tall": 2.35, "middle": 1.1, "odds": 0.20},
	"matreira": {"name": "Matreira", "type": "Ember", "hp": 240.0, "speed": 3.0, "run": 6.8, "radius": 0.50, "near": 2.2, "far": 7.4, "rest": 1.5, "tall": 1.9, "middle": 0.8},
	"miragem": {"name": "Miragem", "type": "Stone", "hp": 200.0, "speed": 3.4, "run": 7.0, "radius": 0.42, "near": 2.1, "far": 7.4, "rest": 1.5, "tall": 1.4, "middle": 0.6},
	"trilobo": {"name": "Trilobo", "type": "Tide", "hp": 280.0, "speed": 3.6, "run": 7.2, "radius": 0.65, "near": 2.4, "far": 7.6, "rest": 1.6, "tall": 1.9, "middle": 0.9, "grip": 0.55},
	"renaufragio": {"name": "Renaufragio", "type": "Tide", "hp": 400.0, "speed": 2.6, "run": 6.6, "radius": 0.90, "near": 2.8, "far": 8.2, "rest": 1.8, "tall": 3.7, "middle": 1.5, "grip": 0.55},
	"boitawake": {"name": "Boitawake", "type": "Ember", "hp": 220.0, "speed": 2.6, "run": 6.2, "radius": 0.55, "near": 2.2, "far": 5.2, "rest": 1.7, "grip": 0.55},
	"stag": {"name": "The Stag", "type": "", "hp": 230.0, "speed": 2.6, "run": 6.0, "radius": 0.40, "near": 1.7, "far": 6.5, "rest": 1.6},
	"peacock": {"name": "The Peacock", "type": "", "hp": 170.0, "speed": 3.6, "run": 6.8, "radius": 0.36, "near": 1.6, "far": 5.8, "rest": 1.2},
	"moth": {"name": "The Moth", "type": "", "hp": 180.0, "speed": 3.0, "run": 6.4, "radius": 0.36, "near": 2.2, "far": 6.0, "rest": 1.5},
	"sodger_ruined": {"name": "Ruined Sodger", "type": "Tide", "hp": 190.0, "speed": 2.7, "run": 5.8, "radius": 0.45, "near": 1.4, "far": 2.0, "rest": 1.2},
	"cobblekit_ruined": {"name": "Ruined Cobblekit", "type": "Volt", "hp": 130.0, "speed": 3.5, "run": 6.9, "radius": 0.36, "near": 2.0, "far": 4.2, "rest": 1.2},
	"lamperon_ruined": {"name": "Ruined Lamperon", "type": "Scrap", "hp": 220.0, "speed": 3.0, "run": 6.4, "radius": 0.45, "near": 3.6, "far": 7.6, "rest": 1.5, "grip": 0.55},
	"conductor": {"name": "Conductor", "type": "", "hp": 190.0, "speed": 2.8, "run": 6.2, "radius": 0.36, "near": 1.8, "far": 6.5, "rest": 1.4},
	"postman": {"name": "Postman", "type": "", "hp": 170.0, "speed": 3.0, "run": 6.4, "radius": 0.36, "near": 1.8, "far": 6.5, "rest": 1.4},
	"guard": {"name": "Crossing guard", "type": "", "hp": 230.0, "speed": 2.5, "run": 6.0, "radius": 0.40, "near": 1.6, "far": 6.0, "rest": 1.5},
	"nilo": {"name": "Nilo", "type": "", "hp": 120.0, "speed": 3.6, "run": 6.6, "radius": 0.34, "near": 1.6, "far": 5.8, "rest": 1.3},
	"lian": {"name": "Lian", "type": "", "hp": 130.0, "speed": 3.8, "run": 7.0, "radius": 0.34, "near": 1.6, "far": 5.8, "rest": 1.3},
	"teru": {"name": "Teru", "type": "", "hp": 120.0, "speed": 3.0, "run": 6.2, "radius": 0.34, "near": 2.2, "far": 6.0, "rest": 1.5},
	"goro": {"name": "Goro", "type": "", "hp": 165.0, "speed": 2.6, "run": 6.0, "radius": 0.38, "near": 1.7, "far": 6.5, "rest": 1.6},
	"yara": {"name": "Yara", "type": "", "hp": 135.0, "speed": 3.0, "run": 6.2, "radius": 0.34, "near": 1.8, "far": 6.5, "rest": 1.5},
	"cael": {"name": "Cael", "type": "", "hp": 135.0, "speed": 3.4, "run": 6.6, "radius": 0.34, "near": 2.2, "far": 6.0, "rest": 1.5},
	"luma": {"name": "Luma", "type": "", "hp": 140.0, "speed": 3.0, "run": 6.2, "radius": 0.34, "near": 1.8, "far": 6.5, "rest": 1.5},
	"fen": {"name": "Fen", "type": "", "hp": 165.0, "speed": 2.6, "run": 6.0, "radius": 0.36, "near": 1.7, "far": 6.5, "rest": 1.6},
	"sela": {"name": "Sela", "type": "", "hp": 130.0, "speed": 3.4, "run": 6.6, "radius": 0.34, "near": 2.2, "far": 6.0, "rest": 1.4},
	"jaz": {"name": "Jaz", "type": "", "hp": 130.0, "speed": 3.7, "run": 6.8, "radius": 0.34, "near": 1.6, "far": 5.8, "rest": 1.3},
	"rixa": {"name": "Rixa", "type": "", "hp": 130.0, "speed": 3.9, "run": 7.0, "radius": 0.34, "near": 1.6, "far": 5.8, "rest": 1.3},
	"bram": {"name": "Bram", "type": "", "hp": 185.0, "speed": 2.5, "run": 5.8, "radius": 0.38, "near": 1.7, "far": 6.5, "rest": 1.7},
	"lis": {"name": "Lis", "type": "", "hp": 130.0, "speed": 3.0, "run": 6.2, "radius": 0.34, "near": 1.8, "far": 6.5, "rest": 1.5},
	"asc_common": {"name": "Ascendant fighter", "type": "", "hp": 180.0, "speed": 3.4, "run": 6.8, "radius": 0.36, "near": 1.6, "far": 5.8, "rest": 1.4, "side": "asc"},
	"asc_seer": {"name": "Ascendant seer", "type": "", "hp": 150.0, "speed": 3.0, "run": 6.4, "radius": 0.36, "near": 3.4, "far": 7.4, "rest": 1.6, "side": "asc"},
	"asc_brute": {"name": "Ascendant elite", "type": "", "hp": 320.0, "speed": 2.8, "run": 6.6, "radius": 0.45, "near": 1.8, "far": 7.0, "rest": 1.6, "side": "asc", "tall": 2.4},
	"res_common": {"name": "Restorer soldier", "type": "", "hp": 180.0, "speed": 3.0, "run": 6.4, "radius": 0.34, "near": 1.8, "far": 6.5, "rest": 1.4, "side": "res"},
	"res_engineer": {"name": "Restorer engineer", "type": "", "hp": 140.0, "speed": 3.0, "run": 6.2, "radius": 0.34, "near": 3.6, "far": 7.5, "rest": 1.7, "side": "res"},
	"res_elite": {"name": "Restorer elite", "type": "", "hp": 300.0, "speed": 2.5, "run": 6.0, "radius": 0.40, "near": 1.7, "far": 6.8, "rest": 1.6, "side": "res", "tall": 2.1},
	"ovigia": {"name": "Ovigia", "type": "Volt", "hp": 130.0, "speed": 3.0, "run": 6.4, "radius": 0.50, "near": 2.0, "far": 7.2, "rest": 1.7, "side": "res", "tall": 1.2, "middle": 0.6, "machine": true},
	"con_common": {"name": "Concord mage", "type": "", "hp": 160.0, "speed": 3.0, "run": 6.2, "radius": 0.34, "near": 2.2, "far": 7.2, "rest": 1.6, "side": "con"},
	"con_singer": {"name": "Concord singer", "type": "", "hp": 140.0, "speed": 3.0, "run": 6.2, "radius": 0.34, "near": 3.6, "far": 7.6, "rest": 1.8, "side": "con"},
	"con_veiled": {"name": "Veiled one of the Concord", "type": "", "hp": 280.0, "speed": 2.6, "run": 5.8, "radius": 0.38, "near": 2.0, "far": 7.4, "rest": 1.7, "side": "con", "tall": 2.2},
	"asc_champion": {"name": "The Champion", "type": "", "hp": 1400.0, "speed": 3.4, "run": 7.0, "radius": 0.46, "near": 1.6, "far": 5.0, "rest": 1.0, "side": "asc", "tall": 2.4, "middle": 1.15},
	"res_general": {"name": "The General", "type": "", "hp": 1350.0, "speed": 3.6, "run": 6.8, "radius": 0.38, "near": 1.8, "far": 6.0, "rest": 1.0, "side": "res", "tall": 2.1, "middle": 1.0},
	"con_archmage": {"name": "The Archmage", "type": "", "hp": 1200.0, "speed": 3.2, "run": 6.2, "radius": 0.38, "near": 3.6, "far": 8.0, "rest": 1.1, "side": "con", "tall": 2.4, "middle": 1.0},
	"stationmaster": {"name": "The Stationmaster", "type": "", "hp": 1900.0, "speed": 3.0, "run": 6.4, "radius": 0.42, "near": 1.8, "far": 6.0, "rest": 1.3},
	"pharnacle": {"name": "Pharnacle", "type": "Stone", "hp": 1600.0, "speed": 3.0, "run": 3.0, "radius": 2.4, "near": 1.0, "far": 9.0, "rest": 1.5},
	"mapinguard": {"name": "Mapinguard", "type": "Ember", "hp": 1900.0, "speed": 2.4, "run": 5.2, "radius": 1.25, "near": 2.6, "far": 6.4, "rest": 1.5},
	"garredoma": {"name": "Garredoma", "type": "Bloom", "hp": 1600.0, "speed": 2.4, "run": 4.6, "radius": 1.5, "near": 2.4, "far": 6.0, "rest": 1.7},
	"basinback": {"name": "Basinback", "type": "Stone", "hp": 950.0, "speed": 1.7, "run": 2.4, "radius": 1.35, "near": 1.0, "far": 5.0, "rest": 1.35, "lv": 4, "grip": 0.45}}
const FLYERS := ["filamoth", "acendelume", "guaxinistro", "abeluz", "morcelata", "medulustre", "naufraguim", "lunaleia"]
## Trainers fight with the moves of others.
const STYLE := {"nilo": "peacock", "lian": "peacock", "teru": "moth", "goro": "stag", "cael": "moth", "luma": "yara", "fen": "stag", "sela": "moth", "jaz": "peacock", "rixa": "peacock", "bram": "stag", "lis": "yara"}
const DOWN := 8.0              # a beaten monster lies there this long, for you to throw your line once
const PULL := 1.3              # and pulls at it this long before you know
const BRAWL := 11.0            # monsters of other kinds this close join a fight, against everyone
const EYES := 9                # flames in one ring of Boitawake's
const HP := 1.25               # every wild monster of level 1 has this much more than KINDS says
## How long it winds up for each attack.
const LEADS := {"maul": 0.95, "quake": 1.05, "cuts": 0.55, "dash": 0.65, "whirl": 0.8, "swoop": 0.6, "butt": 0.7, "song": 0.9, "eyes": 1.05, "brew": 0.45, "sweep": 0.85, "coals": 0.8, "lunge": 0.95, "tub": 0.9, "wave": 1.0, "mist": 0.7, "breath": 0.75, "slam": 0.72, "thorns": 1.0, "charge": 0.85, "bolts": 0.45, "reel": 0.75, "flash": 0.65, "parcel": 0.6, "leap": 0.60, "pounce": 0.60, "peck": 0.6, "beam": 1.0, "clip": 0.7, "tickets": 0.75, "stamp": 0.8, "letters": 0.5, "swipe": 0.85, "halt": 0.95}
const BITE := 0.95             # and hits this much harder than its attack says

var game
var lv := 1                  # set by the place it lives in. 0: use the numbers in KINDS as they are
var might := 1.0
var leash := 20.0
var angry := false           # below half its health it attacks twice in a row
var again := false
var faction := ""            # "ascendants", "restorers" or "concord", for the guards of a post
var called := false          # another one woke it, so it does not wake more
var species := "sodger"
var base := "sodger"         # a ruined one fights like the healthy one
var ghost_of = null          # only a mirage of this Shenmira
var route: Array = []        # places it wanders between
var naps := false
var first_naps := false
var kind: Dictionary
var body := Monster.new()
var soldier := false         # a person in uniform: cannot be caught
var hp := 1.0
var radius := 0.4
var state := "calm"          # calm, look, chase, wind, act, tired, stunned, home, down, faint
var timer := 0.0
var home: Vector3
var facing := 0.0
var velocity := Vector3.ZERO
var notice := 0.0            # 0 unaware, 1 it has seen you
var last_seen: Vector3
var cooldown := 0.6
var leg := 0
var side := 1.0
var move := ""               # the attack being made
var aim: Vector3
var from: Vector3
var was: Vector3             # where it stood a step ago; claws.gd keeps it
var marks: Array = []
var white := 0.0
var drawn := 0.0            # how far it has wound up, without the easing
var lost := 0.0
var count := 0
var touched := false
var trial := 0.0             # it is on your line, and pulls at it this much longer
var human := false           # a person of the ordinary sort, who fights up close and gives you no rest
var steady := 0.0            # blows do not stop them for this long
var strain := 0.0            # how far its guard is worn down, see guarded()
var broken := false          # and now it is open: it stands dazed, and blows hurt it more
var paired := false          # and you have had your joint attack for that
var unhit := 0.0             # seconds since your last blow
var afar := false            # the next attack comes from a distance
var out := false             # not in play: caught, or waiting beside its trainer
var tucked := 0.0            # Parcoil is in its shell for this long
var trainer = null           # belongs to the rival
var band := ""               # soldiers or raiders, for those in the raid on the camp
var foe = null               # whom it goes after, if not you: your monster, or another wild one
var choice := 0.0            # until it looks for another
var temper := ""             # bold: sees you from further off. wary: warns you first, and attacks if you stay or come closer
var patience := 0.0          # how long a wary one has put up with you
var feud = null              # another wild one it quarrels with, whether you are there or not
var row := 0.0              # how much longer they quarrel, and then how long they leave each other alone
var tricked := false         # out of sight for a trick of its own, see tricks.gd
var absent := false          # and nowhere to be hit, or inside Postigo

func _ready() -> void:
	kind = KINDS[species].duplicate()
	base = species if Tricks.Ranks.fights(species) else STYLE.get(species, species.get_slice("_", 0))
	if lv > 0:
		kind.hp = roundf(kind.hp * HP * Dex.grown(lv, 0.16, 0.06))
		kind.lv = lv
		might = BITE * Dex.grown(lv, 0.10, 0.035)
	hp = kind.hp
	radius = kind.radius
	home = position
	if route.is_empty(): route = [position]
	soldier = species in Soldier.RANKS
	human = soldier and lv > 0
	if soldier:
		body.free()
		body = Soldier.new()
	body.species = species
	body.asleep = naps
	first_naps = naps
	body.clock = randf() * 3.0
	if kind.has("size"): body.scale = Vector3.ONE * kind.size
	add_child(body)
	if ghost_of:
		might *= 0.45
		out = true
		visible = false
		for m in body.find_children("*", "MeshInstance3D", true, false): m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

## Whom it goes after: you, or its foe in the raid.
func prey(): return foe if foe else game.hero

## Does it fight this other one, once a fight is on? Bosses, trainers' monsters and the raid keep to themselves, and the army stands together.
func rivals(o) -> bool:
	if kind.has("side") and o.get("kind") and o.kind.get("side") == kind.side: return false      # those of one faction stand together
	if o == self or not o.get("lv") or lv <= 0 or trainer or o.trainer or band or o.band or ghost_of or o.ghost_of or base == o.base: return false
	return not ((soldier or species.ends_with("_ruined")) and (o.soldier or o.species.ends_with("_ruined")))

## Whom it goes after next: whoever is close, but it does not stay with the same one.
func _pick() -> void:
	choice = randf_range(1.4, 2.8)
	foe = null
	if feud:
		if row > 0.0 and feud.alive() and feud.fighting() and feud.feud == self and not _disturbed():
			foe = feud
			return
		_make_peace()
		if state != "chase": return
	if lv <= 0 or ghost_of or band: return
	if game.spells.double and game.spells.double.alive() and position.distance_to(game.spells.double.position) < 16.0:
		foe = game.spells.double
		return
	var best: float = position.distance_to(game.hero.position) + randf() * 2.5 if game.hero.state != "down" else 99.0
	if best > 20.0 and game.hero.state != "down": return
	var others: Array = game.wilds.filter(func(w): return w.alive() and w.fighting() and rivals(w))
	if game.partner.alive(): others.append(game.partner)
	for o in others:
		if absf(o.position.y - position.y) > 2.8: continue
		var s: float = position.distance_to(o.position) + 1.2 + randf() * 2.5
		if s < best and s < 11.0:
			best = s
			foe = o
## Two that quarrel notice you when you come close: then it is everyone against everyone.
func _disturbed() -> bool:
	var h = game.hero
	return h.state != "down" and not h.hidden and h.position.distance_to(position) < (4.5 if h.crouched else 8.0) and absf(h.position.y - position.y) < 2.8

## Goes for another wild one of another kind that crossed its way.
func quarrel(o, time: float) -> void:
	voice("call")
	for p in [[self, o], [o, self]]:
		p[0].feud = p[1]
		p[0].foe = p[1]
		p[0].row = time
		p[0].choice = randf_range(1.0, 2.0)
		p[0].cooldown = randf_range(0.6, 1.6)
		p[0].last_seen = p[1].position
		p[0].lost = 0.0
		p[0].notice = 0.0
		p[0]._enter("chase")

func _make_peace() -> void:
	var o = feud
	feud = null
	foe = null
	row = -30.0
	if _disturbed():
		notice = 1.0
		last_seen = game.hero.position
		game.stats.seen[self] = true
	else:
		notice = 0.0
		_clear_marks()
		_enter("home")
	if o and is_instance_valid(o) and o.feud == self and o.state == "chase": o._make_peace()

func minds_you() -> bool: return band == "" or game.raid.minds(band)
func _bite(who, damage: float, push: Vector3) -> bool:
	game.claws.by = self
	var felt := true
	if who == game.hero: felt = who.hurt(damage, push)
	else:
		who.knock(damage, push)
		game.strokes.tremble(who, 0.5)
	game.claws.by = null
	return felt
## The raid is heard from afar, but not as if it were beside you.
func _sound(n: String, volume := 0.0, pitch := 1.0) -> void: game.sound(n, volume - (0.0 if band == "" and feud == null else 0.9 * position.distance_to(game.hero.position)), pitch)
func voice(what: String, volume := 0.0, pitch := 1.0) -> void: game.music.voice(species, what, position, volume, pitch, self)
func _shake(a: float) -> void: if band == "" and feud == null or position.distance_to(game.hero.position) < 7.0: game.shake(a)

func alive() -> bool: return not out and not (absent and trainer == null) and not state in ["faint", "down"]
func napping() -> bool: return body.asleep
func height() -> float: return kind.tall if kind.has("tall") else {"sodger": 1.5, "cobblekit": 1.4, "lamperon": 2.75, "reeleon": 1.75, "parcoil": 1.5, "candelhart": 2.8, "delfang": 1.9, "beakerbill": 1.6, "bellopus": 1.8, "barbotter": 1.75, "boilpup": 1.6, "flukejaw": 2.6, "umisento": 2.2, "shenmira": 2.35, "boitawake": 2.2, "ramophone": 2.2}.get(base, 1.95 if soldier else 2.05)
## Beaten, and lying there for you to catch.
func catchable() -> bool: return not out and state == "down" and trial <= 0.0
func may_be_caught() -> bool: return (lv > 0 or self == game.guardian) and not soldier and not kind.has("machine") and trainer == null and ghost_of == null and (not game.partner.has(species) or game.giant != null and game.giant.has_method("lends"))
## How likely your line holds, 0 to 1.
func chance() -> float:
	var c: float = kind.odds if kind.has("odds") else 0.40 if kind.get("grip", 1.0) < 1.0 else 0.70
	c -= 0.03 * clampi(lv - 1, 0, 9)
	if "knot" in game.hero.finds: c += 0.12
	if game.pack.on("sugar"): c += 0.20
	return minf(game.tree.line(clampf(c, 0.15, 0.95)) * game.aura.luck(), 0.95)

## Your one throw.
func try_catch() -> void:
	trial = PULL
	timer = 0.0

func _on_the_line(dt: float) -> void:
	var was := trial
	trial = maxf(trial - dt, 0.0)
	game.fx.rope(game.hero.body.hand_place(), position + Vector3(0, middle() * 0.6, 0), Color("ffe27a"))
	for k in 3: if was > PULL - 0.4 * (k + 1) and trial <= PULL - 0.4 * (k + 1):
		body.hop = 0.25
		game.fx.ring(position + Vector3(0, 0.3, 0), Color("ffe27a"), 0.9 + 0.2 * k)
		game.sound("hover", -5.0, 0.8 + 0.15 * k)
	if trial > 0.0: return
	if randf() < chance(): return game.catch_it(self)
	game.fx.number(position + Vector3(0, 1.6, 0), "It broke free!", Color("ffb08a"), 1.2)
	game.sound("cancel", -3.0, 0.8)
	_give_up()

## Nobody caught it: it is off.
func _give_up() -> void:
	_faint()
	game.fell(self)
	game.partner.gain(worth() * game.partner.behind(lv))

func fighting() -> bool: return not out and state in ["chase", "wind", "act", "tired", "stunned"]
func middle() -> float: return kind.middle if kind.has("middle") else 0.95 if base in FLYERS + ["lamperon", "candelhart", "flukejaw", "umisento", "shenmira", "boitawake", "ramophone"] or soldier else 0.65
## People, trainers' monsters and wild ones from level 4 have a guard that wears down. Guardians and bosses, which have scripts of their own, do not have one yet.
func guarded() -> bool: return get_script().get_base_script() == null and ghost_of == null and (soldier or human or trainer != null or lv >= 4)
const SAG := 3.5             # seconds without a blow before it recovers
const OPEN := 2.6            # seconds it stays broken
func guard_size() -> float: return clampf(kind.hp * 0.6, 90.0, 300.0)
## Heavy blows wear it down more than quick ones, and so do those after a perfect dodge and of a type it is weak to.
func wear(much: float) -> bool:
	if not guarded() or broken or not alive() or much <= 0.0: return false
	unhit = 0.0
	strain += much
	if strain < guard_size(): return false
	_clear_marks()
	velocity = Vector3.ZERO
	cooldown = OPEN
	_enter("stunned")
	broken = true
	paired = false
	strain = 0.0
	game.fx.number(position + Vector3(0, 2.3, 0), "Guard broken!", Color("ffe27a"), 1.3)
	game.fx.star(position + Vector3(0, middle(), 0), Color("fff0c0"), 2.6)
	game.fx.ring(position + Vector3(0, 0.2, 0), Color("ffe27a"), 2.4)
	game.freeze(0.12)
	game.shake(0.35)
	_sound("hit_resist", 0.0, 0.7)
	game.aura.gain(1000, "break")
	return true
func forward() -> Vector3: return Vector3(sin(facing), 0, cos(facing))

func _enter(s: String) -> void:
	state = s
	timer = 0.0
	if tricked and s != "act": game.tricks.back(self)

func _face(p: Vector3, speed: float, dt: float) -> void:
	facing = rotate_toward(facing, atan2(p.x - position.x, p.z - position.z), speed * kind.get("turn", 1.0) * dt)

func _go(p: Vector3, speed: float, dt: float, turn := true) -> void:
	var d := p - position
	d.y = 0
	if d.length() < 0.15: return
	velocity = velocity.lerp(d.normalized() * speed, 1.0 - exp(-8.0 * dt))
	if turn: _face(p, 6.0, dt)

## How quickly it is noticing you right now, per second.
func _senses() -> float:
	var hero = prey()
	if hero.state == "down" or not minds_you(): return 0.0
	var d: Vector3 = hero.position - position
	if absf(d.y) > 2.8 and d.length() < 9.0: return 0.0      # on another floor
	d.y = 0
	var far := d.length()
	var heard: float = 0.0
	if far < hero.noise * (0.7 if naps and state == "calm" else 1.0) and far > 0.0: heard = 2.2 * (1.0 - far / hero.noise) + 0.45
	heard *= game.mood(self)
	if body.asleep: return heard * kind.get("deep", 1.0)
	var sight := (2.0 if hero.hidden else (6.5 if hero.crouched else 10.0)) * (1.4 if temper == "bold" else 1.0)
	if far < sight and absf(forward().angle_to(d)) < 1.05 and game.world.clear(position + Vector3(0, 0.9, 0), hero.position + Vector3(0, 0.9 if hero.crouched else 1.4, 0)) >= 1.0:
		return maxf(heard, (0.6 + 3.6 * (1.0 - far / sight)) * game.mood(self))
	return heard

## A wary one that sees you stands its ground and growls. It comes for you when you go on towards it, or stay too long. Go round it, and it leaves you alone.
func _warn(s: float, far: float, dt: float) -> float:
	if s <= 0.0 or notice + s * dt < 0.9:
		patience = maxf(patience - 0.4 * dt, 0.0)
		return s
	if far < 4.0 or patience > 5.0: return s
	var was := patience
	patience += dt * (1.5 if far < 6.5 else 0.7)
	if was == 0.0 or floori(was / 1.7) != floori(patience / 1.7):
		body.hop = 0.35
		body.strike = 0.5
		_sound("turn", -7.0, 0.55)
		voice("call", 0.0, 0.78)
		game.fx.number(position + Vector3(0, height() + 0.2, 0), "Grrr..." if patience < 3.4 else "GRRR!", Color("ffd45a") if patience < 3.4 else Color("ff8a4a"), 0.9)
	notice = 0.9
	return 0.0001

func wake() -> void:
	notice = 1.0
	feud = null
	patience = 0.0
	body.asleep = false
	naps = false
	_enter("chase")
	cooldown = randf_range(0.5, 0.9)
	last_seen = game.hero.position
	lost = 0.0
	game.stats.seen[self] = true
	_sound("turn", -8.0, 1.2)
	voice("call", 1.0)
	if not called and trainer == null and band == "":
		for w in game.wilds:                      # friends close by come to help
			if w != self and w != game.rival and w.lv > 0 and w.lv <= lv + 1 and not w.out and w.state in ["calm", "look"] and w.position.distance_to(position) < 6.5:
				w.called = true
				w.notice = 1.0
		for w in game.wilds:                      # and others see their chance: everyone against everyone
			if rivals(w) and not w.out and w.state in ["calm", "look"] and not w.napping() and w.lv <= lv + 1 and w.position.distance_to(position) < BRAWL:
				w.called = true
				w.notice = 1.0
	called = false
	choice = randf_range(0.2, 0.8)

## Back at home, rested, as if nothing had happened.
func reset() -> void:
	_clear_marks()
	if ghost_of: fade_away()
	if out and trainer == null: return
	position = home
	foe = null
	feud = null
	row = 0.0
	patience = 0.0
	velocity = Vector3.ZERO
	hp = kind.hp
	notice = 0.0
	trial = 0.0
	steady = 0.0
	strain = 0.0
	broken = false
	visible = true
	body.scale = Vector3.ONE * kind.get("size", 1.0)
	body.rotation = Vector3.ZERO
	body.dizzy = false
	angry = false
	again = false
	called = false
	body.asleep = first_naps
	naps = first_naps
	_enter("calm")

func caught() -> void:
	_clear_marks()
	out = true
	visible = false
	body.dizzy = false

func _beside_trainer(dt: float) -> void:
	var p: Vector3 = trainer.position + Basis(Vector3.UP, trainer.facing) * Vector3(-1.3, 0, 0.1)
	var d: Vector3 = p - position
	d.y = 0
	position += d.limit_length(3.0 * dt)
	facing = lerp_angle(facing, trainer.facing if d.length() < 0.2 else atan2(d.x, d.z), 1.0 - exp(-6.0 * dt))
	body.walk = 1.0 if d.length() > 0.2 else 0.0
	body.wind = 0.0
	body.strike = 0.0
	body.flash(0.0)
	rotation.y = facing
	body.animate(dt)

func tick(dt: float) -> void:
	if ghost_of and not out and not ghost_of.fighting(): fade_away()
	if out:
		if trainer and visible: _beside_trainer(dt)
		return
	if position.distance_squared_to(game.hero.position) > 900.0 and state in ["calm", "look"]: return   # too far away to matter
	if game.tricks.inside.has(self): return
	timer += dt
	steady = maxf(steady - dt, 0.0)
	unhit += dt
	if unhit > SAG: strain = maxf(strain - 18.0 * dt, 0.0)
	if broken and state != "stunned":
		broken = false
		steady = maxf(steady, 2.0)
	if foe and not foe.alive(): foe = null
	if row > 0.0:
		row = maxf(row - dt, 0.0)
		if row <= 0.0 and feud: choice = 0.0
		if feud and row <= 0.0 and state == "chase": _make_peace()
	elif row < 0.0: row = minf(row + dt, 0.0)
	if state == "chase" and band == "":
		choice -= dt
		if choice <= 0.0: _pick()
	var hero = prey()
	var to: Vector3 = hero.position - position
	to.y = 0
	var far := to.length()
	var stop := true
	match state:
		"calm", "look", "home":
			var s := _senses()
			if state == "home": s *= 0.5
			if temper == "wary" and not body.asleep: s = _warn(s, far, dt)
			if s > 0.0:
				notice = minf(notice + s * dt, 1.0)
				last_seen = hero.position
			else: notice = maxf(notice - 0.22 * dt, 0.0)
			if notice >= 1.0:
				wake()
			elif state == "home":
				stop = false
				_go(home, kind.speed, dt)
				hp = minf(hp + 14.0 * dt, kind.hp)
				if position.distance_to(home) < 0.6: _enter("calm")
			elif notice > 0.35 and not body.asleep:
				if state == "calm":
					_enter("look")
					_sound("hover", -8.0, 0.8)
				_face(last_seen, 3.0, dt)
				if timer > 1.6 and position.distance_to(last_seen) > 2.5 and notice > 0.6 and temper != "wary":
					stop = false
					_go(last_seen, kind.speed * 0.45, dt)
			else:
				if state == "look" and notice < 0.1: _enter("calm")
				if far < 18.0 and not body.asleep and randf() < dt / 11.0: voice("call", -9.0, 1.08)
				if state == "calm" and route.size() > 1:
					var p: Vector3 = route[leg]
					if position.distance_to(p) < 0.4:
						if timer > 2.4:
							leg = (leg + 1) % route.size()
							timer = 0.0
					else:
						stop = false
						_go(p, kind.speed * 0.42, dt)
						timer = 0.0
		"chase":
			var sees: bool = far < 15.0 and absf(hero.position.y - position.y) < 2.8 + 0.3 * maxf(far - 4.0, 0.0) and not (foe == null and hero.hidden and far > 2.5)
			if sees:
				last_seen = hero.position
				lost = 0.0
			else: lost += dt
			if trainer or band and game.raid.on: lost = 0.0
			elif lost > 4.5 or position.distance_to(home) > leash + 6.0 or (far > leash and lost > 1.0):
				notice = 0.3
				_enter("home")
				game.fx.number(position + Vector3(0, 1.7, 0), "...", Color("cfd6e0"))
			if state == "chase":
				stop = false
				cooldown -= dt
				if not sees:
					_go(last_seen, kind.run * 0.85, dt)
				elif human and cooldown < 0.45 and not afar and far > 2.3: _go(hero.position, kind.run, dt)      # straight at you
				elif far > kind.far: _go(hero.position, kind.run if far > kind.far + 1.5 else kind.speed * 1.15, dt)
				elif far < kind.near: _go(position - to, kind.speed * 0.8, dt, false)
				else:
					if timer > 1.8:
						timer = 0.0
						side = -side
					velocity = velocity.lerp(to.normalized().cross(Vector3.UP) * side * kind.speed * (0.75 if human else 0.6), 1.0 - exp(-5.0 * dt))
				if sees: _face(hero.position, 7.0, dt)
				if sees and cooldown <= 0.0 and far < (9.0 if afar or not human or cooldown < -1.4 else 3.0) and game.may_attack(self): _wind_up(far)
		"wind": _winding(dt)
		"act": stop = _acting(dt)
		"tired":
			if timer > (0.25 if human else 0.65): _enter("chase")
		"stunned":
			body.dizzy = true
			if timer > cooldown:
				body.dizzy = false
				cooldown = 0.1 if human else 0.45
				steady = 2.6 if human else 0.0
				_enter("chase")
		"down":
			body.dizzy = true
			body.rotation.z = lerpf(body.rotation.z, 0.55 if trial <= 0.0 else 0.35 * sin(timer * 16.0), 1.0 - exp(-8.0 * dt))
			if trial > 0.0: _on_the_line(dt)
			elif timer > DOWN: _give_up()
		"faint":
			body.dizzy = timer < 1.0
			if not soldier: body.rotation.z = lerpf(body.rotation.z, 1.35, 1.0 - exp(-6.0 * dt))
			if timer > 1.3 and trainer == null: body.scale = Vector3.ONE * kind.get("size", 1.0) * maxf(1.0 - (timer - 1.3) * 4.0, 0.01)
			if timer > 1.55 and visible and trainer == null:
				visible = false
				game.fx.puff(position + Vector3(0, 0.2, 0), Color("fff3dc"), 0.34, 9)
	if stop: velocity = velocity.lerp(Vector3.ZERO, 1.0 - exp(-7.0 * dt))
	var p := position + velocity * dt
	for w in game.wilds:
		if w == self or not w.alive(): continue
		var d: Vector3 = p - w.position
		if absf(d.y) > 2.8: continue
		d.y = 0
		var gap: float = radius + w.radius - d.length()
		if gap > 0.0 and d.length() > 0.001: p += d.normalized() * gap * 0.5
	var r: Array = game.world.settle(p, radius)
	position = r[0]
	touched = r[1]
	drawn = move_toward(drawn, 1.0 if state == "wind" else 0.0, dt * 4.5)
	body.wind = 1.0 - pow(1.0 - drawn, 3.0) + 0.06 * sin(drawn * PI)      # quickly back, and then it holds
	body.strike = move_toward(body.strike, 0.0, dt * (2.0 + 5.0 * absf(body.strike - 0.5)))      # out at once, and a soft end
	body.walk = clampf(velocity.length() / 2.2, 0.0, 2.0) if alive() else 0.0
	tucked = maxf(tucked - dt, 0.0)
	body.tuck = move_toward(body.tuck, 1.0 if tucked > 0.0 else 0.0, dt * 9.0)
	body.empty = state == "act" and move == "reel"
	white = maxf(white - dt * 7.0, 0.0)
	body.flash(white)
	if soldier:
		body.set("move", move)
		body.set("awake", state in ["look", "chase", "tired"])
		body.set("down", state == "faint")
	rotation.y = facing
	body.position.y = lerpf(body.position.y, game.world.sink(position) if not base in FLYERS else 0.0, 1.0 - exp(-10.0 * dt))
	body.animate(dt)

# ---- attacks -----------------------------------------------------------
func _wind_up(far: float) -> void:
	_enter("wind")
	if randf() < 0.4: voice("call", -4.0, 1.12)
	count = 0
	marks.clear()
	aim = _ahead()
	if Tricks.fights(base):
		game.tricks.wind_up(self, far)
		if minds_you(): game.claws.gather(self, _lead())
		if not minds_you(): _clear_marks()
		return
	match base:
		"beakerbill": move = "brew"
		"conductor":
			move = "clip" if far < 3.0 else "tickets"
			if move == "clip": marks = [game.fx.warn(position + (aim - position).normalized() * 1.5, 1.55, 0.7)]
			else: for a in [-0.36, 0.0, 0.36]: marks.append(game.fx.warn(position, 0.32, 0.75, (aim - position).normalized().rotated(Vector3.UP, a) * 8.0))
		"postman":
			move = "stamp" if far < 4.6 else "letters"
			if move == "stamp": for k in 3: marks.append(game.fx.warn(position + (aim - position).normalized() * (1.4 + 1.6 * k), 1.2, 0.8 + 0.42 * k))
			else: for k in 3: marks.append(game.fx.warn(_letter(k), 1.2, 1.35 + 0.22 * k))
		"yara":
			move = "swipe" if far < 3.0 else "song"
			if move == "swipe": marks = [game.fx.warn(position + (aim - position).normalized() * 1.0, 2.2, 0.85)]
			else: for k in 2: marks.append(game.fx.warn(position, 0.85, 0.9 + 0.55 * k, _horn(k) * 9.0, Color("f2b81a")))
		"guard":
			move = "swipe" if far < 3.0 else "halt"
			if move == "swipe": marks = [game.fx.warn(position + (aim - position).normalized() * 1.0, 2.2, 0.85)]
			else: marks = [game.fx.warn(position, 0.8, 0.95, (aim - position).normalized() * 9.0)]
		"stag":
			move = "maul" if far < 3.6 else "quake"
			if move == "maul": marks = [game.fx.warn(position + (aim - position).normalized() * 1.7, 1.9, 0.95)]
			else: marks = [game.fx.warn(position, 0.8, 1.05, (aim - position).normalized() * 9.0)]
		"peacock":
			move = "cuts" if far < 2.6 else "dash"
			if move == "cuts": for k in 2: marks.append(game.fx.warn(position + (aim - position).normalized() * (1.2 + 0.9 * k), 1.35, 0.55 + 0.38 * k, Vector3.ZERO, Color("2fb6b0")))
			else: marks = [game.fx.warn(position, 0.6, 0.65, (aim - position).normalized() * 7.5, Color("2fb6b0"))]
		"moth":
			move = "whirl" if far < 3.2 else "swoop"
			if move == "whirl": marks = [game.fx.warn(position, 2.7, 0.8, Vector3.ZERO, Color("a98cf0"))]
			else: marks = [game.fx.warn(aim, 1.7, 1.1, Vector3.ZERO, Color("a98cf0"))]
		"bellopus":
			move = "sweep"
			marks = [game.fx.warn(position + (aim - position).normalized() * 1.2, 2.3, 0.85, Vector3.ZERO, Color("ff7a8a"))]
		"barbotter":
			move = "coals"
			for a in [-0.42, 0.0, 0.42]: marks.append(game.fx.warn(position, 0.34, 0.8, (aim - position).normalized().rotated(Vector3.UP, a) * 7.0))
		"boilpup":
			move = "charge"
			marks = [game.fx.warn(position, 0.66, 1.1, (aim - position).normalized() * 12.0)]
		"flukejaw":
			move = "lunge"
			marks = [game.fx.warn(position, 0.95, 0.95, (aim - position).normalized() * 10.0, Color("36b8e6"))]
		"umisento":
			move = "tub" if far < 2.8 else "wave"
			if move == "tub": marks = [game.fx.warn(position + forward() * 0.9, 2.2, 0.9, Vector3.ZERO, Color("36b8e6"))]
			else: marks = [game.fx.warn(position, 1.5, 1.0, (aim - position).normalized() * 11.0, Color("36b8e6"))]
		"shenmira":
			move = "breath"
			if ghost_of == null and not game.wilds.any(func(w): return w.get("ghost_of") == self and not w.out) and randf() < 0.7: move = "mist"
			else: marks = [game.fx.warn(position, 0.34, 0.75, (aim - position).normalized() * 9.0, Color("f0a0d8"))]
		"ramophone":
			move = "butt" if far < 2.7 else "song"
			if move == "butt": marks = [game.fx.warn(position + (aim - position).normalized() * 1.4, 1.5, 0.7, Vector3.ZERO, Color("f2b81a"))]
			else: for k in 2: marks.append(game.fx.warn(position, 0.85, 0.9 + 0.55 * k, _horn(k) * 9.0, Color("f2b81a")))
		"boitawake":                               # every eye on its body lights up
			move = "eyes"
			for k in EYES: marks.append(game.fx.warn(position, 0.3, 1.05, (aim - position).normalized().rotated(Vector3.UP, k * TAU / EYES) * 6.0, Color("ff7a24")))
		"sodger":
			move = "slam" if far < 2.9 else "thorns"
			if move == "slam": marks = [game.fx.warn(position + forward() * 1.3, 1.75, 0.72)]
			else: marks = [game.fx.warn(aim, 1.45, 1.0, Vector3.ZERO, Color("6fbf3a"))]
		"reeleon":
			move = "flash" if far < 2.7 else "reel"
			if move == "flash": marks = [game.fx.warn(position + (aim - position).normalized() * 1.5, 1.45, 0.65, Vector3.ZERO, Color("f2b81a"))]
			else:
				var along := (aim - position).normalized() * 8.5
				aim = position + along * maxf(game.world.clear(position + Vector3(0, 0.6, 0), position + along + Vector3(0, 0.6, 0)), 0.15)      # it does not go through walls
				marks = [game.fx.warn(position, 0.6, 0.75, aim - position)]
		"parcoil":
			move = "parcel"
			marks = [game.fx.warn(aim, 1.55, 1.45, Vector3.ZERO, Color("6fbf3a"))]
		"candelhart":
			move = "charge"
			marks = [game.fx.warn(position, 0.66, 0.85, (aim - position).normalized() * 9.0, Color("ff9a2a"))]
		"delfang":
			move = "leap"
			marks = [game.fx.warn(aim, 1.7, 1.02, Vector3.ZERO, Color("4f8cff"))]
		"filamoth":
			move = "bolts"
		"cobblekit":
			move = "pounce"
			marks = [game.fx.warn(aim, 1.3, 0.95)]
		"lamperon":
			move = "peck" if far < 2.6 else "beam"
			if move == "peck": marks = [game.fx.warn(position + (aim - position).normalized() * 1.7, 1.25, 0.6, Vector3.ZERO, Color("f2b81a"))]
			else: marks = [game.fx.warn(position, 0.75, 1.0, (aim - position).normalized() * 12.0, Color("f2b81a"))]
	if minds_you(): game.claws.gather(self, _lead())
	else: _clear_marks()          # the marks on the ground are only for what can hit you
	_sound({"maul": "attack_stone", "quake": "attack_stone", "cuts": "attack_scrap", "dash": "attack_scrap", "whirl": "attack_scrap", "swoop": "step_tall", "butt": "attack_scrap", "song": "tile_volt", "eyes": "tile_ignite", "brew": "step_water", "sweep": "step_water", "coals": "tile_ignite", "lunge": "step_water", "tub": "attack_tide", "wave": "attack_tide", "mist": "tile_steam", "breath": "hover", "jet": "step_water", "slam": "attack_stone", "thorns": "step_tall", "charge": "attack_scrap", "bolts": "tile_volt", "reel": "hover", "flash": "hover", "parcel": "step_tall", "leap": "tile_ignite", "pounce": "attack_stone", "peck": "hover", "beam": "tile_volt", "clip": "attack_scrap", "tickets": "hover", "stamp": "attack_stone", "letters": "step_tall", "swipe": "attack_scrap", "halt": "attack_scrap"}[move], -9.0, 0.8)

## Where it aims: at you, or ahead of you when you run past it.
func _ahead() -> Vector3:
	var hero = prey()
	var p: Vector3 = hero.position + (hero.velocity * 0.75 if hero.velocity.length() > 5.4 and hero.state == "move" else Vector3.ZERO)
	return game.world.settle(p, 0.2)[0]

## Where the postman's letters come down: at your feet and on both sides.
func _letter(k: int) -> Vector3: return aim + (aim - position).normalized().rotated(Vector3.UP, PI / 2) * [0.0, 1.9, -1.9][k]

## Which way each of Ramophone's horns sings: the first to your left, the second to your right, both over where you stand.
func _horn(k: int) -> Vector3: return (aim - position).normalized().rotated(Vector3.UP, [0.16, -0.16][k])

func _lead() -> float: return game.tricks.lead(move) if Tricks.fights(base) else 1.1 if move == "charge" and base == "boilpup" else LEADS.get(move, 0.8)

func _winding(dt: float) -> void:
	_face(aim, 9.0, dt)
	if timer > _lead() - game.claws.early(move):
		_enter("act")
		from = position
		body.strike = 1.0

func _done(tired: bool) -> void:
	cooldown = kind.rest * (0.30 if human else 0.65) + randf_range(0.0, 0.5)
	again = (angry or human and randf() < 0.55) and not again
	afar = randf() < 0.3
	if again:                                     # no pause for you this time
		cooldown = 0.15
		tired = false
	_enter("tired" if tired else "chase")

## Returns whether it stands still.
func _acting(dt: float) -> bool:
	if Tricks.fights(base): return game.tricks.acting(self, dt)
	var hero = prey()
	match move:
		"butt":
			if count == 0:
				count = 1
				var at := position + forward() * 1.4
				game.fx.ring(at + Vector3(0, 0.5, 0), Color("ffe08a"), 1.7)
				_sound("attack_stone", -5.0, 1.2)
				_hit_circle(at, 1.5, 21.0)
			if timer < 0.12: velocity = forward() * 5.0
			if timer > 0.45: _done(true)
			return timer >= 0.12
		"song":                                    # one wave of sound from each horn, the second half a second later
			for k in 2:
				var t := timer - 0.55 * k
				if t < 0.0 or t > 0.6: continue
				if t <= dt:
					body.strike = 1.0
					_sound("attack_volt", -6.0, 0.7 + 0.35 * k)
				var along := 9.0 * t / 0.6
				var front := position + _horn(k) * along
				if fmod(t, 0.12) < dt: game.fx.ring(Vector3(front.x, game.world.height(Vector2(front.x, front.z)) + 0.7, front.z), Color("ffe27a"), 0.95)
				var d: Vector3 = hero.position - position - _horn(k) * along
				if count <= k and Vector2(d.x, d.z).length() < 1.1 and _bite(hero, 15.0 * might, _horn(k) * 5.0): count = k + 1
			if timer > 1.25: _done(true)
		"eyes":                                    # a ring of small flames, then a second one through the gaps
			if count < 2 and timer > count * 0.55:
				for k in EYES: _spit((k + 0.5 * count) * TAU / EYES, 8.5, 13.0, Color("ff7a24"), 0.17)
				count += 1
				body.strike = 1.0
				game.fx.ring(position + Vector3(0, 0.8, 0), Color("ffb060"), 1.6)
				_sound("attack_ember", -6.0, 1.0 + 0.15 * count)
			if timer > 1.0: _done(true)
		"clip":                                    # the giant punch snaps shut
			if count == 0:
				count = 1
				var at := position + forward() * 1.5
				game.fx.ring(at + Vector3(0, 0.6, 0), Color("ffe2b0"), 1.8)
				game.fx.burst(at + Vector3(0, 0.8, 0), Color("fff0c0"), 9)
				_sound("attack_scrap", -4.0, 1.2)
				_hit_circle(at, 1.55, 22.0)
			if timer > 0.45: _done(true)
		"tickets":
			if count == 0:
				count = 1
				for a in [-0.36, 0.0, 0.36]: _spit(a, 13.0, 13.0, Color("ffe9a8"), 0.15)
				_sound("attack_volt", -11.0, 1.5)
			if timer > 0.45: _done(true)
		"maul":                                    # the cog comes down
			if count == 0:
				count = 1
				var at := position + forward() * 1.7
				game.fx.ring(at + Vector3(0, 0.1, 0), Color("ffe2b0"), 2.0)
				game.fx.puff(at, Color("d9c79a"), 0.28, 8)
				_sound("attack_stone", -3.0, 0.8)
				_shake(0.14)
				_hit_circle(at, 1.9, 26.0)
			if timer > 0.55: _done(true)
		"quake":                                   # a crack runs through the ground
			var t := timer / 0.5
			if count < 6 and t * 6.0 >= count:
				var at := from + forward() * (1.2 + 1.5 * count)
				count += 1
				game.fx.puff(at, Color("d9c79a"), 0.26, 5)
				game.fx.ring(at + Vector3(0, 0.1, 0), Color("ffe2b0"), 0.9)
				if count == 1:
					_sound("attack_stone", -4.0, 0.9)
					_shake(0.10)
				_hit_circle(at, 0.9, 17.0)
			if timer > 0.75: _done(true)
		"cuts":                                    # twice, the second further
			if count < 2 and timer > count * 0.38:
				var at := position + forward() * (1.2 + 0.4 * count)
				count += 1
				body.strike = 1.0
				game.fx.ring(at + Vector3(0, 0.9, 0), Color("a8f0ea"), 1.4)
				_sound("attack_scrap", -6.0, 1.3 + 0.1 * count)
				_hit_circle(at, 1.35, 13.0)
			if timer < 0.45: velocity = forward() * 2.4
			if timer > 0.75: _done(true)
			return timer >= 0.45
		"dash":
			velocity = forward() * 15.0
			if count == 0 and game.claws.passes(self, position - velocity * dt, hero, radius + 0.6):
				if _bite(hero, 18.0 * might, forward() * 4.0): count = 1
			if timer > 0.48 or touched and timer > 0.06: _done(true)
			return false
		"whirl":
			if count == 0:
				count = 1
				game.fx.ring(position + Vector3(0, 0.9, 0), Color("dccfff"), 2.8)
				_sound("attack_scrap", -5.0, 0.8)
				_hit_circle(position, 2.7, 20.0)
			if timer < 0.35: facing += TAU * dt / 0.35
			if timer > 0.55: _done(true)
		"swoop":                                   # over your head, blade first
			var t := clampf(timer / 0.5, 0.0, 1.0)
			position = game.world.settle(from.lerp(aim, t), radius)[0]
			body.position.y = sin(t * PI) * 1.9
			if t >= 1.0:
				body.position.y = 0.0
				body.strike = 1.0
				game.fx.ring(aim + Vector3(0, 0.1, 0), Color("dccfff"), 1.8)
				_sound("attack_stone", -6.0, 1.3)
				_hit_circle(aim, 1.7, 19.0)
				_done(true)
		"stamp":                                   # three postmarks in a row, each further away
			if count < 3 and timer > count * 0.42:
				var at := from + forward() * (1.4 + 1.6 * count)
				count += 1
				body.strike = 1.0
				game.fx.ring(at + Vector3(0, 0.1, 0), Color("ff6a4a"), 1.4)
				game.fx.puff(at, Color("d9c79a"), 0.2, 5)
				_sound("attack_stone", -5.0, 1.0 + 0.1 * count)
				_shake(0.08)
				_hit_circle(at, 1.2, 17.0)
			if timer < 0.84: velocity = forward() * 3.4
			if timer > 1.25: _done(true)
			return timer >= 0.84
		"letters":
			if count == 0:
				count = 1
				for k in 3:
					var p := _letter(k)
					marks.append(game.fx.lob(position + Vector3(0, 1.3, 0), p, 0.85 + 0.22 * k))
					game.later(0.85 + 0.22 * k, func():
						if state in ["faint", "stunned"] or out: return
						game.fx.burst(p + Vector3(0, 0.3, 0), Color("fffaf0"), 9)
						_sound("attack_stone", -9.0, 1.4)
						_hit_circle(p, 1.2, 14.0))
			if timer > 1.4: _done(true)
		"swipe":
			if count == 0:
				count = 1
				var at := position + forward() * 1.0
				game.fx.ring(at + Vector3(0, 0.5, 0), Color("ffb0a0"), 2.3)
				_sound("attack_scrap", -4.0, 0.7)
				_hit_circle(at, 2.2, 22.0)
			if timer > 0.5: _done(true)
		"halt":                                    # behind the sign, straight at you
			velocity = forward() * 12.0
			body.strike = 1.0
			if count == 0 and game.claws.passes(self, position - velocity * dt, hero, radius + 0.7):
				if _bite(hero, 20.0 * might, forward() * 9.0): count = 1
			if touched and timer > 0.06:
				velocity = -forward() * 3.0
				cooldown = 2.2
				_enter("stunned")
				game.fx.number(position + Vector3(0, 2.1, 0), "Stunned!", Color("ffd45a"))
				_sound("hit_super", -4.0, 0.7)
				_shake(0.16)
			elif timer > 0.75: _done(true)
			return false
		"slam":
			if count == 0:
				count = 1
				var at := position + forward() * 1.3
				game.fx.ring(at + Vector3(0, 0.1, 0), Color("ffe2b0"), 1.9)
				game.fx.puff(at, Color("d9c79a"), 0.26, 7)
				_sound("attack_stone", -4.0)
				_shake(0.10)
				_hit_circle(at, 1.75, 22.0)
			if timer > 0.35: _done(true)
		"thorns":
			if count == 0:
				count = 1
				game.fx.thorns(aim, 1.35)
				_sound("attack_bloom", -5.0)
				_hit_circle(aim, 1.45, 17.0)
			if timer > 0.3: _done(false)
		"brew":
			if count < 3 and timer > count * 0.32:
				count += 1
				body.strike = 0.7
				var p: Vector3 = game.world.settle(hero.position + hero.velocity * randf_range(0.0, 0.7), 0.2)[0]
				marks.append(game.fx.warn(p, 1.15, 0.8, Vector3.ZERO, Color("7ddc3c")))
				marks.append(game.fx.lob(position + Vector3(0, 1.0, 0), p, 0.8, "flask"))
				game.later(0.8, func():
					if state in ["faint", "stunned"] or out: return
					game.fx.burst(p + Vector3(0, 0.2, 0), Color("8fff5a"), 8)
					_sound("attack_tide", -10.0, 1.4)
					_hit_circle(p, 1.15, 9.0)
					game.burn(p, 1.25, 4.0, 0.0, "brew"))
			if timer > 1.6: _done(true)
		"sweep":
			if count == 0:
				count = 1
				var at := position + forward() * 1.2
				game.fx.ring(at + Vector3(0, 0.3, 0), Color("ffb0b8"), 2.4)
				_sound("attack_tide", -5.0, 0.8)
				_hit_circle(at, 2.3, 22.0)
			if timer > 0.4 and not again:
				cooldown = 1.3
				_enter("stunned")
				game.fx.number(position + Vector3(0, 1.8, 0), "Dizzy!", Color("ffd45a"))
				again = angry
			elif timer > 0.4: _done(false)
		"coals":
			if count == 0:
				count = 1
				for a in [-0.42, 0.0, 0.42]: _spit(a, 12.0, 14.0, Color("ff7a24"), 0.17)
				_sound("attack_ember", -7.0, 1.2)
			if timer > 0.4: _done(true)
		"lunge":
			velocity = forward() * 15.5
			if count == 0 and game.claws.passes(self, position - velocity * dt, hero, radius + 0.6):
				if _bite(hero, 27.0 * might, forward() * 6.0): count = 1
			if fmod(timer, 0.10) < dt: game.fx.burst(position + Vector3(0, 0.6, 0), Color("9fdcf2"), 3, 1.6, 0.07)
			if timer > 0.62 or touched and timer > 0.1:
				if count == 1: _done(true)
				else:
					cooldown = 1.7
					_enter("stunned")
					game.fx.number(position + Vector3(0, 2.4, 0), "Stuck!", Color("ffd45a"))
			return false
		"tub":
			if count == 0:
				count = 1
				var at := position + forward() * 0.9
				game.fx.ring(at + Vector3(0, 0.1, 0), Color("bfefff"), 2.4)
				game.fx.burst(at + Vector3(0, 0.4, 0), Color("9fdcf2"), 14)
				_sound("attack_stone", -4.0, 0.8)
				_shake(0.14)
				_hit_circle(at, 2.2, 26.0)
			if timer > 0.45: _done(true)
		"wave":
			if timer <= dt:
				from = position
				marks.append(game.fx.wave(position, forward(), 11.0, 0.85))
				_sound("step_water", -2.0, 0.6)
			var d: Vector3 = hero.position - from
			d.y = 0
			var along := d.dot(forward())
			if count == 0 and absf(along - 11.0 * timer / 0.85) < 0.8 and (d - forward() * along).length() < 1.6:
				if _bite(hero, 20.0 * might, forward() * 9.0): count = 1
			if timer > 0.9: _done(true)
		"mist":
			if count == 0:
				count = 1
				game.fx.puff(position + Vector3(0, 0.4, 0), Color("f6e6f4"), 0.5, 12)
				_sound("tile_steam", -4.0)
				var spots := []
				var turn := randf() * TAU
				for k in 3: spots.append(game.world.settle(hero.position + Vector3.FORWARD.rotated(Vector3.UP, turn + k * TAU / 3.0) * 4.6, radius)[0])
				position = spots[0]
				for w in game.wilds: if w.get("ghost_of") == self and spots.size() > 1: w.appear(spots.pop_back())
				_face(hero.position, 60.0, 1.0)
			if timer > 0.5: _done(false)
		"breath":
			if count < 3 and timer > count * 0.13:
				count += 1
				_spit(0.0, 12.0, 12.0, Color("ff9ae0"), 0.17)
				if count == 1: _sound("attack_tide", -9.0, 1.3)
			if timer > 0.6: _done(true)
		"charge":
			velocity = forward() * (14.5 if base == "boilpup" else 12.0)
			if count == 0 and game.claws.passes(self, position - velocity * dt, hero, radius + 0.55):
				if _bite(hero, 20.0 * might, forward() * 5.0): count = 1
			if base == "candelhart" and position.distance_to(from) > 1.1:   # candles drop behind it and burn on
				game.burn(from, 0.55, 2.0, 6.0 * might)
				from = position
			if touched and timer > 0.06:           # it ran into a wall
				velocity = -forward() * 3.0
				cooldown = 2.6
				_enter("stunned")
				game.fx.burst(position + forward() * 0.4 + Vector3(0, 0.8, 0), Color("ffd45a"), 12)
				game.fx.number(position + Vector3(0, 1.7, 0), "Stunned!", Color("ffd45a"))
				_sound("hit_super", -4.0, 0.7)
				_shake(0.18)
			elif timer > (0.8 if base == "boilpup" else 0.75):
				if base == "boilpup":              # it lets off its steam
					game.fx.puff(position + Vector3(0, 0.3, 0), Color("f4ece8"), 0.55, 12)
					_sound("tile_steam", -3.0)
					_hit_circle(position, 1.9, 12.0)
				_done(true)
			return false
		"bolts":
			if count < 3 and timer > count * 0.42:
				count += 1
				body.strike = 0.7
				var p: Vector3 = hero.position + hero.velocity * 0.30
				p.y = position.y
				marks.append(game.fx.warn(p, 1.15, 0.72, Vector3.ZERO, Color("f2b81a")))
				game.later(0.72, func():
					if state in ["faint", "stunned"]: return
					game.fx.bolt(p)
					_sound("attack_volt", -8.0, randf_range(0.95, 1.1))
					_hit_circle(p, 1.15, 14.0))
			if timer > 2.0: _done(true)
		"reel":
			if timer <= dt:
				marks.append(game.fx.reel(position + Vector3(0, 0.6, 0), aim + Vector3(0, 0.6, 0), 1.1))
				_sound("attack_scrap", -6.0, 1.3)
			var back := timer > 0.55
			var t := timer / 0.55 if not back else maxf(2.0 - timer / 0.55, 0.0)
			if count < (2 if back else 1) and Vector2(hero.position.x, hero.position.z).distance_to(Vector2(lerpf(position.x, aim.x, t), lerpf(position.z, aim.z, t))) < 0.75:
				if _bite(hero, 14.0 * might, (aim - position).normalized() * (-3.0 if back else 3.0)): count = 2 if back else 1
			if timer > 1.1: _done(true)
		"flash":
			if count == 0:
				count = 1
				var at := position + forward() * 1.5
				game.fx.ring(at + Vector3(0, 0.6, 0), Color("fff0a8"), 1.7)
				game.fx.burst(at + Vector3(0, 0.8, 0), Color("fff6cc"), 12)
				_sound("attack_volt", -8.0, 1.4)
				var d: Vector3 = hero.position - at
				d.y = 0
				if d.length() < 1.6 and _bite(hero, 10.0 * might, forward() * 3.0) and hero == game.hero:
					hero.stamina = maxf(hero.stamina - 45.0, 0.0)
					game.fx.number(hero.position + Vector3(0, 2.1, 0), "Dazzled!", Color("fff0a8"), 0.9)
			if timer > 0.35: _done(true)
		"parcel":
			if count == 0:
				count = 1
				marks.append(game.fx.lob(position + Vector3(0, 0.9, 0), aim, 0.85))
				_sound("turn", -8.0, 0.8)
			if timer > 0.85:
				game.fx.ring(aim + Vector3(0, 0.1, 0), Color("ffb3c8"), 1.7)
				game.fx.burst(aim + Vector3(0, 0.3, 0), Color("ffb3c8"), 9)
				game.fx.thorns(aim, 1.1)
				_sound("attack_bloom", -5.0)
				_hit_circle(aim, 1.55, 14.0)
				_done(true)
		"leap":
			var t := clampf(timer / 0.42, 0.0, 1.0)
			position = game.world.settle(from.lerp(aim, t), radius)[0]
			body.position.y = sin(t * PI) * 1.7
			if t >= 1.0:
				body.position.y = 0.0
				game.fx.ring(aim + Vector3(0, 0.1, 0), Color("6fd0ff"), 2.0)
				_sound("attack_ember", -4.0, 0.8)
				_shake(0.10)
				_hit_circle(aim, 1.7, 18.0)
				for k in 7: game.burn(aim + Vector3.FORWARD.rotated(Vector3.UP, k * TAU / 7.0) * 1.7, 0.5, 1.3, 7.0 * might, "blue")
				_done(true)
		"pounce":
			if count == 0:
				count = 1
				from = position
			var t := clampf(timer / 0.35, 0.0, 1.0)
			position = game.world.settle(from.lerp(aim, t), radius)[0]
			body.position.y = sin(t * PI) * 1.5
			if t >= 1.0:
				body.position.y = 0.0
				game.fx.ring(aim + Vector3(0, 0.1, 0), Color("e2d8c4"), 1.5)
				game.fx.puff(aim, Color("d9c79a"), 0.2, 5)
				_sound("attack_stone", -7.0, 1.2)
				_hit_circle(aim, 1.3, 16.0)
				_done(true)
		"peck":
			if count == 0:
				count = 1
				var at := position + forward() * 1.7
				game.fx.bolt(at)
				_sound("attack_volt", -8.0, 1.2)
				_hit_circle(at, 1.25, 17.0)
			if timer > 0.35: _done(true)
		"beam":
			if count == 0:
				count = 1
				game.fx.beam(position + Vector3(0, 0.9, 0) + forward() * 0.6, position + Vector3(0, 0.9, 0) + forward() * 12.0, Color("ffe27a"))
				_sound("attack_volt", -4.0, 0.7)
				var d: Vector3 = hero.position - position
				d.y = 0
				var along := d.dot(forward())
				if along > 0.0 and along < 12.0 and (d - forward() * along).length() < 0.95 and game.world.clear(position + Vector3(0, 0.9, 0), hero.position + Vector3(0, 0.9, 0)) >= 1.0: _bite(hero, 24.0 * might, forward() * 4.0)
			if timer > 0.6: _done(true)
	return true

func _spit(turn: float, speed: float, damage: float, tint: Color, size := 0.16) -> void:
	var s := Shot.new()
	s.game = game
	s.from_wild = true
	s.by = self
	s.tint = tint
	s.size = size
	s.velocity = (aim - position).normalized().rotated(Vector3.UP, turn) * speed + Vector3(0, 0.35, 0)
	s.position = position + Vector3(0, 0.75, 0) + s.velocity.normalized() * 0.5
	s.damage = damage * might
	s.life = 0.75
	game.shots.append(s)
	game.add_child(s)

## A mirage steps out of the mist, and bursts when it is hit.
func appear(p: Vector3) -> void:
	position = p
	out = false
	visible = true
	hp = ghost_of.hp
	notice = 1.0
	angry = false
	cooldown = randf_range(0.6, 2.0)
	_enter("chase")

func fade_away() -> void:
	_clear_marks()
	out = true
	visible = false
	game.fx.puff(position + Vector3(0, 0.5, 0), Color("f6e6f4"), 0.4, 9)
	if game.locked == self: game.locked = null

func far_to(h) -> float:
	return Vector2(h.position.x - position.x, h.position.z - position.z).length()

func _hit_circle(p: Vector3, size: float, damage: float) -> void:
	game.claws.strike(self, p, size, func(who):
		var d: Vector3 = who.position - p
		d.y = 0
		_bite(who, damage * might, d.normalized() * 3.0))

func hurt(damage: float, push: Vector3, how: Dictionary) -> void:
	if not alive() or band and not game.raid.struck(self): return
	if ghost_of:
		fade_away()
		game.fx.number(position + Vector3(0, 1.8, 0), "A mirage!", Color("ff9ae0"))
		return
	damage *= game.lit(self) * game.tricks.soaked(self, how.type) * (1.25 if broken else 1.0)
	var wears: float = (7.0 + 22.0 * clampf(how.stagger, 0.0, 1.2)) * (1.6 if how.get("crit", false) else 1.0) * (1.25 if how.get("breaks", false) else 1.0) * (0.6 if how.get("own_idea", false) else 1.0)
	if Tricks.fights(base): game.tricks.struck(self, how)
	var note := ""
	var tint := Color.WHITE
	var sound := "hit_normal"
	if how.type != "":
		var m: float = Dex.power(how.type, kind.type)
		if how.get("breaks", false): m = maxf(m, 1.0)
		damage *= m
		wears *= m if m >= 1.0 else 0.6
		if m > 1.0: tint = Color("ffa03a")
		if m < 1.0: tint = Color("a9bccb")
	elif not fighting() and notice < 0.5:          # it never saw you coming
		damage *= 2.5
		note = "Sneak attack! "
		tint = Color("ffe27a")
		how.stagger = maxf(how.stagger, 0.9)
		sound = "hit_super"
		game.stats.sneaks += 1
		game.aura.gain(500)
	elif species in ["parcoil", "guard"] and not state in ["stunned", "act", "tired"] and forward().dot(push.normalized()) < -0.25 and not how.get("breaks", false):
		damage *= 0.55 if soldier else 0.3          # it ducks into its shell, or behind its sign, when hit from the front
		tucked = 0.6
		how.stagger = 0.0
		wears = 0.0
		tint = Color("a9bccb")
		sound = "hit_resist"
	if how.get("crit", false): tint = Color("ffe27a")
	hp -= damage
	white = 1.0
	velocity += push * (0.3 if base in ["sodger", "umisento", "flukejaw", "guard"] else 1.0)
	game.fx.number(position + Vector3(0, 1.5, 0), note + str(roundi(damage)), tint, 1.15 if note else 1.0)
	game.fx.burst(position + Vector3(0, middle(), 0), Dex.TINT[how.type] if how.type != "" else Color("fff0c0"))
	_sound(sound, -5.0, randf_range(0.92, 1.1))
	if hp <= 0.0 and may_be_caught():
		hp = 0.0
		_clear_marks()
		_enter("down")
		notice = 0.0
		game.aura.gain(500)
		game.freeze(0.14)
		_sound("faint", -6.0, 1.2)
		voice("down", -2.0, 1.1)
		if game.locked == self: game.locked = null
		return
	if hp <= 0.0:
		_faint()
		if trainer == null: game.fell(self)
		game.aura.gain(500)
		game.partner.gain(worth() * game.partner.behind(lv))
		game.freeze(0.12)
		_sound("faint", -4.0)
		voice("down")
		if game.locked == self: game.locked = null
		return
	if damage > 12.0 and randf() < 0.6: voice("hurt", -3.0)
	if not fighting() or feud: wake()
	if lv > 0 and not angry and hp < kind.hp * 0.5:
		angry = true
		game.fx.number(position + Vector3(0, 2.1, 0), "Angry!", Color("ff6a4a"))
	if band == "" and how.type == "" and randf() < 0.5:      # it turns on you
		foe = null
		choice = 2.0
	if damage > 0.0 and wear(wears): return
	if how.stagger >= 0.5 and state != "stunned" and (steady <= 0.0 or how.stagger >= 1.0):
		_clear_marks()
		cooldown = how.stagger
		_enter("stunned")

## Whether a person's weapon is coming down just now, so that a blade can meet it.
func striking() -> bool: return soldier and state == "wind" and move in ["clip", "stamp", "swipe", "maul", "cuts", "whirl"] and timer > LEADS[move] - 0.17
func parried(push: Vector3) -> void:
	_clear_marks()
	velocity = push
	cooldown = 0.55
	_enter("stunned")
	wear(60.0)

func _faint() -> void:
	_clear_marks()
	_enter("faint")
	notice = 0.0

## A blow from somebody else than you. It hurts less, and never ends the fight: that is up to you.
func knock(damage: float, push: Vector3) -> void:
	if not alive(): return
	hp -= game.raid.dent(self, damage) if band else clampf(damage * 0.4, 0.0, maxf(hp - kind.hp * 0.3, 0.0))
	white = 1.0
	velocity += push * 0.6
	game.fx.burst(position + Vector3(0, middle(), 0), Color("fff0c0"), 5)
	_sound("hit_normal", -9.0, randf_range(0.85, 1.0))
	if hp <= 0.0: _faint()
	elif not fighting(): wake()

## What your monster learns from it.
func worth() -> float: return KINDS[species].hp / 4.0 * (1.0 + 0.15 * maxi(lv - 1, 0))

func _clear_marks() -> void:
	for m in marks: game.fx.cancel(m)
	marks.clear()
