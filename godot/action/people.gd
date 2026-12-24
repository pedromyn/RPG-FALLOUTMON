extends RefCounted
## The trainers you can battle: who they are, where they stand, what they send out and what you win.
## look: a person in showcase/person.gd. The owner approved the five designs on 22 December 2026.
## Two in each area. They travel, so most of them wait for you in two places. prize: things from Dex, given once.

const Road := preload("res://action/road.gd")
const Seaside := preload("res://action/seaside.gd")
const Railway := preload("res://action/railway.gd")
const Capital := preload("res://action/capital.gd")
const ALL := {
	"nilo_ruins": {"name": "Nilo", "look": "nilo", "at": Vector3(-4.6, 0, -9.0), "turn": 1.2, "lv": 2, "team": ["parcoil", "filamoth"], "prize": ["gloves", "bun", "bun"],
		"call": "Psst! Stranger! Want to lose a bet?", "hello": ["I'm Nilo. I carry letters, and sometimes I swap them, just to see what happens.", "Here's the bet: my monsters against you two. Win, and you get my spare gloves. Lose, and I get to laugh. Deal?"],
		"go": "Catch me if you can!", "lost": "Hey, that was my trick! Fine, take the gloves. Beaten monsters drop all sorts of things, if you know where to look.", "won": "Ha! Up you get. That was funny. Again?", "after": "My lot need a nap. Come back once you've rested."},
	"lian_plaza": {"name": "Lian", "look": "lian", "at": Vector3(8.4, 0, -40.2), "turn": -0.9, "lv": 4, "team": ["candelhart", "lamperon"], "prize": ["bell", "skewer"],
		"call": "You're in my lane, slowpoke!", "hello": ["Lian. Fastest on this plaza, and on any other.", "I won a bell in my last race, and it's far too heavy to race with. Beat my two, and you can drag it around."],
		"go": "Three, two, one!", "lost": "A photo finish! No? All right, not even close. The bell's yours.", "won": "Too slow! Here, take my hand. Try again when you've got your breath back.", "after": "Engines have to cool down. So do monsters. Rest first."},
	"teru_mill": {"name": "Teru", "look": "teru", "at": Vector3(-29.4, 0, -82.6), "turn": 0.5, "lv": 4, "team": ["bottlenewt", "filamoth"], "prize": ["laces", "tea", "tea"],
		"call": "It's going to rain. Probably. Do you have a minute?", "hello": ["I'm Teru. I forecast the weather, and I'm right almost half the time.", "My monsters make the weather, you see. Would you stand in it for a moment? For science?"],
		"go": "Showers, with a chance of lightning!", "lost": "Sunny! I didn't see that coming. I never do. Take these laces, they're good for running from rain.", "won": "Oh dear, I forgot to say: heavy showers. Are you all right?", "after": "Clear skies until you've rested. That one I'm sure of."},
	"goro_green": {"name": "Goro", "look": "goro", "at": Vector3(31.0, 0, -92.8), "turn": -1.5, "lv": 5, "team": ["cobblekit", "barbotter"], "prize": ["whistle", "bun", "bun"],
		"call": "You there! You look like you skipped breakfast.", "hello": ["Goro. I cook on the street, from the first hungry person to the last. It makes strong arms and strong monsters.", "Nobody eats before they've worked. A round with my two, and then we'll see what's in the pan."],
		"go": "Order up!", "lost": "Ha! Well done, and I mean that as a cook! Take the whistle I call mine with. Yours will listen up.", "won": "Knocked flat like a pancake! Up! Eat something, and try again.", "after": "The stove has to cool down, and so do we. Come back after a sleep."},
	"nilo_road": {"name": "Nilo", "look": "nilo", "at": Road.AT + Vector3(5.6, 0, -13.0), "turn": -1.4, "lv": 5, "team": ["parcoil", "reeleon", "filamoth"], "prize": ["candy", "candy", "broth", "sugar"],
		"call": "Psst! In the flowers! No, the other flowers!", "hello": ["Nilo, courier! I've a parcel here with nobody's name on it. I didn't open it. It opened itself.", "Win against my three, and it has your name on it."],
		"go": "Special delivery!", "lost": "Signed, sealed, delivered. It rattles nicely, doesn't it?", "won": "Return to sender! Up you get.", "after": "No more post today. Get some rest first."},
	"teru_sandbar": {"name": "Teru", "look": "teru", "at": Road.AT + Vector3(7.6, 0, -111.4), "turn": -0.6, "lv": 6, "team": ["bottlenewt", "filamoth", "umisento"], "prize": ["oilskin", "tea"],
		"call": "Careful! I forecast a very large wave!", "hello": ["Teru, weather and warnings. Out here by the sea there's so much more of it.", "I've been keeping an oilskin for somebody who can stand in a real storm. Shall we find out?"],
		"go": "Storm warning!", "lost": "The storm has passed, and you're still standing! Then the oilskin is yours.", "won": "That was the wave I meant. Let me help you up.", "after": "Calm seas until you've rested."},
	"lian_beach": {"name": "Lian", "look": "lian", "at": Seaside.AT + Vector3(-3.4, 0, 3.6), "turn": 0.8, "lv": 6, "team": ["candelhart", "boilpup", "lamperon"], "prize": ["harpoon", "skewer"],
		"call": "Sand! I hate sand! You, distract me!", "hello": ["Lian, racer. Wheels and beaches don't get along, so I'm stuck here until the tide turns.", "I fished a harpoon out of the bay. A race for it? First team to fall over loses."],
		"go": "Full steam!", "lost": "Over the line before me! The harpoon goes to the winner.", "won": "And I didn't even need my wheels! Come on, up.", "after": "Pit stop. Come back once you've rested."},
	"yara_square": {"name": "Yara", "look": "yara", "at": Seaside.AT + Vector3(7.4, 0, -31.0), "turn": -0.9, "lv": 7, "team": ["bellopus", "beakerbill", "shenmira"], "prize": ["diver", "broth"],
		"call": "Hush. Do you hear the town singing under the water?", "hello": ["I'm Yara. I sing here at night, for those who stayed below.", "They left me a diver's suit of plates. It should go to somebody strong enough to bring it back up. Will you sing with us?"],
		"go": "Then listen closely.", "lost": "What a song that was. Wear the plates well, and always come back up.", "won": "Sleep now. No, not that deep. Come back up.", "after": "The song needs silence too. Rest first."},
	"goro_tea": {"name": "Goro", "look": "goro", "at": Vector3(153.2, 7.5, -378.4), "turn": -2.4, "lv": 7, "team": ["barbotter", "cobblekit", "boilpup"], "prize": ["broth", "broth", "skewer", "moss"],
		"call": "Smell that? Fresh tea, and nobody to fry with it!", "hello": ["Goro, cook. I came up here for the tea leaves, and stayed for the view.", "It's a steep climb from here, so I packed food for whoever is strong enough to make it. Are you? Three of mine say you aren't."],
		"go": "Everything on the fire!", "lost": "Cleaned the plate! Here's your lunch. Eat it warm.", "won": "Undercooked! Sit down, get your breath back, and we'll try again.", "after": "Kitchen's closed until you've rested."},
	"yara_maples": {"name": "Yara", "look": "yara", "at": Vector3(206.5, 20.2, -377.4), "turn": -1.0, "lv": 7, "team": ["ramophone", "beakerbill", "candelhart"], "prize": ["candy", "candy", "sugar", "shell"],
		"call": "Listen. Somebody left the music on.", "hello": ["Yara, singer. I followed a song up from the sea, and it ended at a shut tunnel.", "So I wait here for the first tram, and practise. Will you be my audience? It's a loud song."],
		"go": "From the top!", "lost": "Applause! No, that's for you. Take these. They taste like an evening you'd forgotten.", "won": "That was the quiet part. Up, before the leaves cover you.", "after": "My voice needs a rest, and so do you."},
	"lian_rails": {"name": "Lian", "look": "lian", "at": Railway.AT + Vector3(20.6, 0, 9.0), "turn": 0.3, "lv": 7, "team": ["boilpup", "cobblekit", "candelhart"], "prize": ["skewer", "skewer", "candy", "candy"],
		"call": "Rails! Finally something fast!", "hello": ["Lian, racer. Look at those rails! No sand, no potholes, all the way to the sky.", "They say no train has run here for years. So I need someone to race me on foot. Or on paws. Ready?"],
		"go": "Full steam, for real this time!", "lost": "You're faster than a train! All right, there are no trains, but still. Here, for the road.", "won": "First stop: the ground. All change! Come on, up.", "after": "We're refuelling. Get some rest, then we race again."},
	"nilo_square": {"name": "Nilo", "look": "nilo", "at": Railway.AT + Vector3(3.6, 15, -31.4), "turn": -0.8, "lv": 8, "team": ["parcoil", "reeleon", "delfang"], "prize": ["broth", "sugar", "sugar", "tea"],
		"call": "Psst! Post for the mountain!", "hello": ["Nilo, courier. Every door here is shut, and I have a whole bag of letters. So I read them out loud. They love it.", "There's one for you, too: \"Dear stranger, I bet you can't beat my three. Yours, Nilo.\" Shall I read it again?"],
		"go": "Express delivery!", "lost": "Paid in full! I'll write home about that one. To everyone's home.", "won": "Stamped! Up you get. I'll write you a nicer letter.", "after": "The post office is closed until you've rested."},
	"yara_gate": {"name": "Yara", "look": "yara", "at": Capital.AT + Vector3(-10.6, 0, 66.4), "turn": 0.7, "lv": 7, "team": ["bellopus", "beakerbill", "ramophone"], "prize": ["candy", "candy", "broth"],
		"call": "Listen. Not one bird sings behind that wall.", "hello": ["Yara, the singer. I came for the city's song, but it only knows one note, over and over.", "Let's play it something longer, you and I. Loud enough for the people in there to hear."],
		"go": "From the first verse!", "lost": "Did you hear? Something in there sang along, for a moment. Take these for the road.", "won": "You lost the tune. It happens. Take a breath, and up you get.", "after": "Rest your voice. We'll sing again."},
	"teru_street": {"name": "Teru", "look": "teru", "at": Capital.AT + Vector3(29.4, 0, 9.4), "turn": -1.9, "lv": 8, "team": ["bottlenewt", "filamoth", "parcoil"], "prize": ["broth", "broth", "tea", "sugar"],
		"call": "Same clouds as yesterday. The very same ones!", "hello": ["Teru, the weather forecaster. This is a dream for me: the weather here never changes, so I'm always right.", "It's also terribly dull. Would you help me make a little rain?"],
		"go": "Sunset, followed by a storm!", "lost": "Rain, in this city! Did you see the gutters? They'd never been used. Here, you've earned it.", "won": "Dry again. Always dry. Are you all right?", "after": "The forecast says: rest first."}}

## The eight trainers of Act 2. The owner approved the designs on 24 December 2026. They belong to no region: until the roads of Act 2 are built, they wait on the test field of fellows.gd.
const ACT2 := {
	"cael": {"name": "Cael", "look": "cael", "lv": 5, "team": ["abeluz", "morcelata", "abutrono"], "prize": ["tea", "broth"],
		"call": "Don't step on the string!", "hello": ["I'm Cael. This kite is sewn from every coat I ever wore out.", "The wind brings me strange friends. Want to see how high they'll throw you?"],
		"go": "Up, up, up!", "lost": "Down I come! That was a good wind. Take these.", "won": "You flew! Badly, but you flew. Here, up.", "after": "No wind just now. Give it a moment."},
	"luma": {"name": "Luma", "look": "luma", "lv": 5, "team": ["sapatuba", "tabuleira", "cabadalo"], "prize": ["skewer", "bun"],
		"call": "You walk off the beat, do you know that?", "hello": ["Luma. My drum used to wash people's clothes. Now it wakes the dead. Well, one of them. You'll meet him.", "Dance with us?"],
		"go": "One, two, and!", "lost": "Now that was rhythm! Eat something, you've earned it.", "won": "You missed the beat. It hits back when you do. Come on, up.", "after": "Even a drum needs a rest between songs."},
	"fen": {"name": "Fen", "look": "fen", "lv": 5, "team": ["acendelume", "medulustre", "fotocorvo"], "prize": ["sugar", "tea"],
		"call": "Stop. The light is red.", "hello": ["I'm Fen. I carry the old lamps from place to place, so that no road forgets what light is.", "It's green now. Show me that you can see where you're going."],
		"go": "Lights on.", "lost": "You shine brighter than all four of mine. Take this.", "won": "It went dark for a moment, didn't it? Follow my voice. Up.", "after": "The lamps have to cool. Wait a little."},
	"sela": {"name": "Sela", "look": "sela", "lv": 5, "team": ["varalti", "coruronda", "louvanoiva"], "prize": ["shell", "tea"],
		"call": "How do you stand all that ground under you?", "hello": ["Sela. I cross the land on the old power lines. Down here it's far too wide.", "Let's see who loses their balance first."],
		"go": "Don't look down!", "lost": "I fell! I never fall. Do that again some day.", "won": "The trick is to look ahead. Hold on to my pole. There.", "after": "Let me find my balance first."},
	"jaz": {"name": "Jaz", "look": "jaz", "lv": 5, "team": ["ratola", "guaxinistro", "postigo"], "prize": ["candy", "sugar"],
		"call": "Pick a card. Any card. Not that one.", "hello": ["Jaz, master of the impossible. I once made a door vanish. It came back hungry.", "For my next trick I need somebody brave from the audience."],
		"go": "Watch closely!", "lost": "And the audience takes the prize! I didn't even see how you did it.", "won": "And you're on the floor! No trick, sorry. Take my hand.", "after": "The show starts again in a moment."},
	"rixa": {"name": "Rixa", "look": "rixa", "lv": 5, "team": ["camaleobo", "jacorte", "leossada"], "prize": ["skewer", "candy"],
		"call": "Hey! This way! Follow the arrow!", "hello": ["I'm Rixa! See the arrow? It points at the best thing around. That's me.", "I've jumped over wells, walls and a sleeping giant. You're next!"],
		"go": "No brakes!", "lost": "What a crash! Best one this month! Take these.", "won": "That's how my first ten jumps went, too. Up! Again!", "after": "Give me a second, I'm still seeing stars."},
	"bram": {"name": "Bram", "look": "bram", "lv": 5, "team": ["hipojardim", "elefenda", "trilobo"], "prize": ["broth", "shell"],
		"call": "Mind the hole. And the other hole.", "hello": ["Bram. I drill for water. Most days I find rust, some days I find friends. Big ones.", "They need the exercise. So do you, by the look of it."],
		"go": "Dig in!", "lost": "Solid as bedrock, you are. Here, for the road.", "won": "Down you went. I know the feeling. Give me your hand.", "after": "We're having a drink of water. You should, too."},
	"lis": {"name": "Lis", "look": "lis", "lv": 5, "team": ["morsorvete", "naufraguim", "raposiris"], "prize": ["tea", "sugar"],
		"call": "Hush. The sky is just about to say something.", "hello": ["I'm Lis. I follow the lights up there. I caught a little of one in a jar.", "They say it shows who somebody really is. Shall we hold it up to you?"],
		"go": "Then let it shine.", "lost": "I saw it. It was very bright. Keep these.", "won": "Lie still a moment. From there you see the most of the sky.", "after": "The light is faint now. It comes back."}}
