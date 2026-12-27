# Design

A real-time action RPG about catching creatures, set in a world grown over old ruins. You explore on foot, see monsters before they see you, and choose to fight, catch, sneak past or avoid them. One monster fights beside you at a time.

The owner works alone, can code, and directs the art. Several coding agents help. `AGENTS.md` says how to work in the repository.

Last updated 23 December 2026, together with the soldiers' city as the end of the demo on `action-prototype`.

Every feature below is in one of four states. Do not treat one as another:

- **Built**: in the code, and can be played or run now.
- **Decided**: chosen by the owner, not finished yet.
- **Waiting for approval**: made, but the owner has not said yes.
- **Open**: nobody has decided. Ask the owner; do not fill the gap yourself.

## How the direction changed

1. **21 December:** a turn-based RPG with action points on a square grid, first in 2D (TypeScript), then in 3D (Godot and C#).
2. **22 December:** the owner played the 3D grid fight and rejected both its gameplay and its look. They asked for anime-style characters, more charming monsters, and a smaller action RPG with avoidable encounters.
3. **22 December:** the owner chose real-time action for the next playable test, played it, liked it ("simple and yet effective") and asked for it to grow. That demo is now the game being developed.

The grid versions are still in the repository and still pass their tests. They are parked: keep them working, but add no features to them unless the owner asks.

## The game now (Built)

Everything here is in `godot/action/`. Controls are in `godot/action/README.md`.

**The opening (Built, 26 December 2026).** A new game begins in Deepwell (Poço Fundo), the hero's village inside a giant well that runs dry, under the dome that nobody there knows of. The father leads the village and sends the hero to the hollow of the greenhouses: five glass bells in which rain, leaves and night stand still, because the Seed holds them and drinks the well. The hero touches it and gains magic. Rain, water and the fire of the burnt street are free again, and that gives the hero away: somebody with magic once destroyed that street. Those who love the hero have to carry out the banishment, and the father reads the sentence. The walk away ends in the ruins where the game used to begin. Decided by the owner: the village, the Seed, the banishment, the father, and the look with the greenhouses. Picked by the building agent: names, texts, which monsters live in the bells, and that the hero has no Tree of skills before the Seed. Garredoma, the Seed's guardian, was approved by the owner on 26 December 2026. It sleeps under the Seed, which it took for its egg, and has to be beaten before the Seed can be touched. It is neither killed nor caught: it goes aside and lies down. Its four attacks and all numbers are the building agent's.

**Goal of the demo.** Cross the ruins, earn your way into the village, help with its spring, then go down to the drowned seaside town and settle what happens to the crab the soldiers chained there. Guardians replace the old goal of lighting a beacon.

**Your fighting.** Three-hit combo, chargeable heavy swing, dodge roll, sprint, lock-on, and three healing flasks. Rolling through an attack at the right moment slows time and gives bonus damage. Sprinting, rolling and heavy swings use stamina. At most two enemies attack you at once (three where they are strong, one more if a person is among them), and attacks that hit an area are marked on the ground first. A blow that lands flashes, shakes and pushes the screen (owner, 23 December 2026).

**Everyone against each other.** The owner named the raid on the soldiers' camp as the model for every fight (23 December 2026). So once a fight starts, awake monsters of other kinds close by join in, and everyone goes after whoever is near: you, your monster, or each other. Soldiers and ruined monsters stand together. What they do to each other hurts less and never finishes one; that is up to you. Your own monster can be hit too: when it has taken enough it is dizzy for 7 seconds, and you can swap it for another. People run straight at you, attack in quick pairs and cannot be stopped again and again.

**The camera** is close behind the hero's shoulder, as in a soulslike (owner, 23 December 2026). It swings round behind you by itself when you walk sideways, unless you just turned it.

**Aura** (idea picked by the owner on a card, 23 December 2026; numbers, ranks and sound are the building agent's picks). A meter that fills with style: a perfect dodge or a whole three-hit combo gives 1000, a catch 1000, a sneak attack or a knock-out 500. Being hit costs 500, and falling costs all of it. The screen shouts each change. At 10,000 aura mode starts by itself: for about 12 seconds you glow, your weapon does half as much damage again, and the chance to catch doubles (95% at most), while a beat plays and your monster hops along. Style during it gives half, and makes it last longer. Resting empties the meter, and it is not saved.

**Climbing.** West of the plaza stand the overgrown apartment towers: a yard, stairs, open homes and a bridge lead up to a garden on the roof, with a chest and a view over the whole starting area. A fallen block is the short way up, but brambles close it until an Ember monster burns them away. That stays so for good. Monsters live on every floor, and one on another floor neither sees nor hits you. Walls between you and the camera get a soft round hole.

**Avoiding fights.** Monsters nap or wander, and notice you by sight and sound. Sneaking is quiet and tall grass hides you while you sneak. Running is not a way through: monsters chase about as fast as you sprint, aim ahead of a runner, call others nearby, and only give up after a long chase or when you hide. Sprinting tires you twice as fast in a fight. Hitting one that has not seen you does 2.5 times the damage.

**Catching.** Beat a monster and it lies there for 8 seconds. Press the catch key once: your line holds with the chance you see, or it breaks free and is gone (owner, 23 December 2026). You can hold one of each kind. Five travel with you and you can switch at any time; the others wait with the monster keeper. The chance is 70% for most kinds and 40% for the strong ones, 3 points less for each level above the first, 12 more with the sailor's knot and 20 more with sugar lumps, and never below 15% (the building agent's numbers). The guardian of the village always lets itself be caught.

**One game** (owner, 26 December 2026: the acts are only for the story, the game is one). When the dome breaks you walk on into Salvador, and from there through all cities and ways, in one saved game. A fire halfway through each place lets you rest, and you get up there after a fall.

**How fights begin outside the dome** (owner, 26 December 2026: not always everyone against everyone, but enemies should come into conflict with you by themselves). Monsters live along the way. Bold kinds attack when they see you; wary ones growl first and leave you alone if you go round them; rivals quarrel with each other, and you are in it if you come close. Which kinds are bold, and all numbers, are the building agent's picks.

**Levels by place** (owner, 26 December 2026). From 10 in Salvador up by about one for each place to 30 in the impossible city; the numbers are the building agent's picks.

**Giants in their cities** (owner, 26 December 2026). Ladeira sleeps in the upper town of Salvador, Vão in the rift of Istanbul. You wake them yourself; the city around is the battlefield. Beaten, they sleep on.

**How strong wild monsters are.** Each place has a level: 1 in the meadow, 2 up to the crossing and in the grove, 3 in the scrapyard, 4 on the plaza (Lamperon is 5). The road to the sea is 4 among the sunflowers and 5 from the fields on (a level 6 Delfang sleeps on a far bank). The seaside is 5 on the beach, 6 in the town, 7 at the soldiers' posts and the bathhouse, and 8 in the cove. The way up to the mountains is 6 to the tea terraces and 7 in the woods. One level 4 Delfang sleeps beside the grove's chest; you can take the chest and leave it alone. A level adds 16% health and 10% damage and is shown beside the health bar. Below half its health a monster gets angry and attacks twice in a row.

**Partners.** The one that is out follows you, attacks by itself, and has a special move you trigger:

| Monster | Type | What it is | Special |
|---|---|---|---|
| Atrilebre (you start with it) | Ember | A hare that burns by friction: the more it runs, the more it burns | Hot heels: runs through enemies and stuns them |
| Lunaleia | Tide | A whale calf with a small sea inside and a moon that pulls it | Small sea: heals you, more when her water is high |
| Sodger | Bloom | A badger with a lawn on its back | Turf wall: blocks the next hit on you |
| Reeleon | Scrap | A gecko usher with a film reel | Spotlight: the lit enemy takes 50% more damage for 6 seconds |
| Filamoth | Volt | A moth with neon-sign wings | Chain spark: strikes up to four enemies |
| Parcoil | Bloom | A snail with a postbox for a shell | Special delivery: heals a little and refills stamina |
| Cobblekit | Stone | A mossy statue kitten | Statue drop: lands on an enemy, with a long stun |
| Candelhart | Volt | A stag with a chandelier for antlers | Candlelight: a ring of flames walks with you for 6 seconds |
| Delfang (rare) | Ember | A porcelain hound with blue fire | Blue blaze: a wave of fire that no type resists |
| Lamperon (rare) | Volt | A stained-glass bird that is a street lamp | Floodlight: a beam that hits everything in line |
| Basinback (the guardian) | Stone | An upright snapping tortoise with a fountain and glazed tiles for a shell, and a hammer made from a piece of it | High fountain: heals and shields you |
| Beakerbill | Tide | A platypus in a lab coat | Wild brew: bursts among enemies and stuns them |
| Bellopus | Tide | An octopus in a diving bell | Big hug: holds one enemy still for long |
| Barbotter | Ember | An otter living in its grill | Fresh skewer: heals you |
| Boilpup | Scrap | A seal pup that is a boiler | Full steam: rams an enemy |
| Umisento | Tide | A sea giant that keeps a bathhouse | Big wave: rolls over a line of enemies |
| Flukejaw (rare) | Tide | A shark with an anchor and a bow | Anchor bite: one very hard bite |
| Shenmira (rare) | Tide | A clam dragon who makes mirages | Sea mist: shields you, enemies lose their way |
| Ruined Sodger, Cobblekit, Lamperon | Tide, Volt, Scrap | What the soldiers made of them | Sunken wall, Bad luck, Red light |

**Levels.** The monster that is out learns from every fight, up to level 35. Each level adds 12% damage up to level 10, and 5% after that. From level 3 its special comes back a quarter sooner, and from level 5 the special is 40% stronger. The hero does not level. Outside the dome the hero's blows and toughness rise with the strongest monster you carry past level 10, about 2% a level, so that weapons keep up (the building agent's pick, 26 December 2026; not confirmed by the owner). Out there the others you carry learn 40% of what the one that is out learns.

**Types.** Partner attacks do 1.5 times the damage when strong and half when weak. Weapon swings have no type, except spells, which have the type of their weapon.

| Type | Strong against |
|---|---|
| Ember | Bloom, Scrap |
| Tide | Ember, Stone |
| Bloom | Tide, Volt |
| Volt | Tide, Scrap |
| Stone | Ember, Volt |
| Scrap | Bloom, Stone |

**Gear.** Eleven weapons (the last five approved by the owner on 23 December 2026): Scrap blade (balanced), Cog maul (slow, goes through armour), Sign axe (quick, short reach), Harpoon (longest reach), Noodle cleaver (fast and hard, very short reach) and Bell on a pole (long stuns); two axes with moves of their own, the Anchor axe (slow and wide, the third swing whirls all around, heavy ones split the ground) and the Fan axe (quick, a heavy swing throws it and it comes back); three magic weapons whose swings are spells that cost stamina, the Lantern staff (Ember: flames, a pillar of fire), the Weathervane (Volt: lightning that jumps, bolts on several) and the Snow globe (Tide: splinters close by, a frost that freezes). Without stamina a magic weapon is a weak stick. Five outfits: Field coat (quiet), Road plates (a third less damage, louder, rolling costs more), Yellow oilskin (cheap rolls), Night quilt (very quiet) and Diver's plates (almost half the damage, loud, expensive rolls). The bag screen has a list each for weapons, outfits, items and finds.

**Food and tonics.** Eight kinds you use up, at most nine of each: honey bun, grilled skewer, noodle broth, mint tea, sugar lumps, shell dust, moss balm and memory candy. G eats the food that wastes the least, also in a fight; everything else is used from the bag, outside fights. About one in three wild monsters leaves something behind when knocked out, and its type decides what. Chests in every area hold some.

**Trainers** (owner's wish, 22 December 2026: battles with trainers and loot in every area, at least two trainers in each). Five characters, fourteen battles: Nilo and Lian in the first ruins, Teru and Goro around the village, Nilo and Teru on the road, Lian and Yara by the sea, Goro and Yara on the way up to the mountains, Lian and Nilo in the railway town, Yara and Teru by the soldiers' city. They send out two or three monsters with more health than wild ones; from level 5 on, the last two come out together. Losing costs nothing. Each gives a prize the first time and a rematch after you have rested. The owner approved their looks on 22 December 2026. The trainers fight beside their monsters with a weapon of their own (owner, 23 December 2026), and a battle ends when all of them are down.

**Swapping monsters.** Every town has a place for it (owner's wish): Tamsin in the village, and one of her dens on the squares of the seaside town and of the railway town.

**Side quests** (owner's wish: at least one in each town):

| Quest | Town | What to do | What you get |
|---|---|---|---|
| A light for the inn | Village | Give Olla a Filamoth. It stays by her door | Night quilt, and a honey bun after each night at the inn |
| The 6:10 to the sea | Station behind the spring | Once the spring runs, read the note on the tram and ring its bell. Wild monsters and soldiers come for it, and everyone fights everyone. Then ride to the end of the broken bridge | Two memory candies, a broth, and the tram as a shortcut between the station and the end of the bridge |
| Quiet nights | Village | Beat or catch three Reeleons for Tamsin | Treats: your monster learns a quarter more |
| The cold grill | Seaside | Leave a Barbotter at the market stall | Noodle cleaver, and a skewer after each rest by the sea |
| Warm feet | Railway town | Leave a Boilpup with the family in the green carriage | A blue flask and a broth. Resting in the town gives you a broth |
| Wrong signals | Railway town | Beat or catch four Lamperons or Ramophones | Memory candy, sugar and shell dust |
| Another tune | Soldiers' city | Leave a Ramophone at the tea room, for the soldier who serves the dummies | Two memory candies and two broths |
| Let them rest | Seaside | Beat or catch four ruined monsters for Rook | His old name tag: knocking out a monster heals you a little |

**Finds.** Things that work by themselves once you have them: the driver's bell (each monster you beat or catch brings your monster's special move back 3 seconds sooner; it lies in the last tram at the end of the broken bridge, which you can also reach on foot, without the quest), a blue flask (one more flask, soldiers' camp), sea glass (rolling costs a third less, the cove), a sailor's knot (a better chance to catch, for freeing the crab), a lens (a longer bonus after a perfect dodge, for beating it).

**Map.** A meadow, a grove to the west with a chest (Road plates), a scrapyard to the east with a chest (Cog maul), the plaza, and the village behind it with the spring court at its far end. Around the village's hall lie the millside (mill, forge, cottages, a stream) and the monsters' green (dens, a greenhouse, a treehouse you can climb). The monsters that wait with Tamsin walk about on the green. The mill and the stream run only once the spring does. Past the old tram station a road leads to the sea (owner's wish, design approved 22 December 2026): a meadow with sunflowers that hide you when you sneak, flooded fields whose banks you can walk on, a noodle bar in an old tram, a broken viaduct and a sandbar. A chest on a bank east of the road holds sunflower seeds (your monster's special move comes back a fifth sooner). Then the seaside: a beach, houses along a boardwalk, a square, a market, a bathhouse, a way over sunken roofs to the soldiers' wrecked ferry, a hidden cove, and the pier. East of the soldiers' ferry a path climbs to the mountains (design approved by the owner, 22 December 2026): a sandy cove, terraces of tea with a stall and a camp, bamboo, a circle of stone travellers, maples, and a tram tunnel. The tunnel is shut for now; behind it will be the mountain railway town. Seven more chests hold food and tonics, at least one in each area. Six camps and the inn restore you and bring back monsters you knocked out. If you fall, you wake where you last rested and keep everything. The old railway bridge beside the sunflowers can be walked, from the embankment to the last tram.

**Rook.** The rival stands before a fence in the village gate, with his Lunaleia, Fizz. You have to duel him. Losing is not a defeat: he helps you up and lets you in either way. Winning, then or in a rematch, gives you the Sign axe.

**The village.** Olla runs the inn, where a night heals you. Tamsin keeps the monsters you do not carry, and swaps them. Wenna gives the first quest. There is no money and no shop.

**The troubled guardian.** Basinback lies on the spring and is upset because its own basin ran dry. The three ways to end it:

| Ending | How | What you get |
|---|---|---|
| Calmed | Sneak up, look closer, and have a Tide monster fill its basin | A fourth flask. It stays beside the spring as a friend |
| Caught | Beat it in a fight, then catch it | Basinback itself |
| Beaten | Knock it out | A charm that makes heavy swings 25% stronger |

Wenna, Rook and the others speak about what you did.

**The lighthouse in chains.** Soldiers in old uniforms hold the town: conductors, postmen and crossing guards, whom you fight but cannot catch (see `docs/monsters.md`). Rook waits on the beach. He used to be one of them. The soldiers chained Pharnacle, a giant hermit crab living in a lighthouse, so that it holds back the sea for them. The two ways to end it:

| Ending | How | What you get |
|---|---|---|
| Freed | Sneak along the pier and break the chain at both posts. A ruined monster guards each | A sailor's knot. Pharnacle stays and its light shines again |
| Beaten | Fight it from the pier | A lens from the lighthouse |

**The last stoker.** Behind the tunnel lies the mountain railway town: a valley platform, a street of carriages people live in, a station square and, at the top, an old engine on its turntable (town and boss approved 23 December 2026). Its people stay behind their doors and write notices. Mapinguard, the railway's last stoker, swallowed the engines' fire to keep them warm; now it burns and is always hungry. The two ways to end it:

| Ending | How | What you get |
|---|---|---|
| Kindled | Gather three loads of coal in the town, sneak past Mapinguard and have an Ember monster light the old engine | Stoker's mitts: flames on the ground no longer hurt you. The cable car runs, the town is warm, and Mapinguard sleeps beside its engine |
| Beaten | Fight it on the top terrace. The oven in its belly is its weak spot while it breathes fire | A cinder that never cools: your weapon hits a little harder. The town's lamps go out and the air turns cold |

The quest's steps, rewards, letters and numbers are the building agent's picks. The town's monsters are approved ones from other places, level 7 to 9. Its side quests are "Warm feet" (give a Boilpup) and "Wrong signals" (four Lamperons or Ramophones); Lian and Nilo battle here; Tamsin has a den on the square.

**The soldiers' city.** A tram on the railway town's platform takes you there at any time, but its gate is shut. Each guardian you settle, helped or beaten, sets one of the gate's three clocks going, and the third opens the doors. Inside, everything stands at ten past six: soldiers walk their rounds among shop dummies, and the Stationmaster waits before the clock hall. You talk to him, and then you fight him. He swings the minute hand of the tower clock, thrusts with it, lets a golden hand sweep round him (roll through it) and makes the hours strike one after another. Twice he turns back his own clock and heals until a heavy swing or a monster's special stops him. When he is beaten, the time goes on, the soldiers stop minding you, and the end card shows. You can keep playing after it.

The way there by tram, the fight, the dialogue, the side quest and the numbers are the building agent's picks. After his last words the dome breaks: a scene of about 15 seconds before the hall and at the open gate, with Rook beside you (`godot/action/finale.gd`). The real sky stays over the city afterwards. That the other places keep their old sky, and the timing, are the building agent's picks too.

**Regions remember.** Where the guardian was helped, wild monsters take longer to mind you. Where it was beaten, they mind you sooner. The save keeps both endings, and what the factions think of you is partly worked out from them (see "The Tree, trust and the endings").

**Saving.** The game saves by itself when you rest, catch something, find something or decide something. You start again where you last rested. There is one save.

**Approved designs.** On 22 December the owner said yes to the hero (a wandering swordsman with a long purple cape; no name yet, people say "stranger"), Rook (silver hair, torn red scarf, battle-worn), the four new monsters, the village and its three people. The names, the quest's rewards, the level numbers and the dialogue were the building agent's picks. The owner has not commented on them, so they are easy to change.

## Waiting for approval

The two guides of the last stories, asked for by the owner on 26 December 2026 (`showcase/guides.gd`), are called Alvor and Sachi in the game. The owner has said yes to the fairy's look; the saviour's waits:

- **The saviour** (Make something new, against Pranto): a being of the fourth dimension in a human shape, who guides you to fights in pocket dimensions.
- **The fairy** (Destroy everything, with Ocaso): from outside this dimension, guides you to monsters beyond understanding. The owner called her "perfeita" on 26 December 2026 and asked for human size and a book that she holds all the time; both are done (`HOLDS` in `guides.gd`, `Hands.carry`). A grown woman in a long wedding dress, with coral hair, a sun clip and wings that are tears in the world.

The bosses of the two routes (27 December 2026, looks approved by the owner, the fights built and not judged yet). The owner wrote who they are; how they are fought is the agent's proposal:

| Boss | Place | What you break, and what makes it special |
|---|---|---|
| Olvido | The house that never ends | Three white things from the engineer's home. She and the only other creature there paint them, and only what has its colour back can be broken. Its marks fade before its blows land |
| Afã | A planet with one throne | Three threads of his crown. He runs over you and round his world. When he stumbles the Champion holds him |
| YH | A garden without a way out | Three golden gates. At the end the wings open, and there is wind |
| Alvor | Before the last door | Three moving corners of his cube. One blow arrives at four moments, and what he does here he does on the other side |
| Oco | A red waste of bones | Three rolling eyes. Close one and it is blind on that side |
| Depois | Darkness with a last light | Three splinters of its armour. It strikes at what is newest; what it swallows lights a splinter, and only then can you break it |
| Zênite | A sky of every magic | Three crystals, of the type it uses just now |
| Sachi | A story with holes in it | Three of her books. She does not get up again |

They leave six moves: Remembrance, Second wind, Shelter, Blind spot, Devour and Prism. After "Make something new" the hero wears a coat of shrouds.

Their stories are the two routes under "The Tree, trust and the endings". Two earlier drafts, "What was never buried" and "The silence", were rejected on 26 December 2026.

## The raid on the soldiers' camp (Built)

The owner chose on 22 December 2026 that you first meet the masked raiders when they raid a soldiers' camp by the sea: "they fight the soldiers in front of you, and you help one side or slip past". The raiders' looks are approved (on 23 December the owner replaced the stag and the peacock with six men without anything on their heads, `stag_a` to `stag_c` and `peacock_a` to `peacock_c`; every game shows two of them; `who` = `stag`, `peacock`, `moth` in `person.gd`, branch `raiders`). The rest of this section was the planning agent's proposal. It is built that way in `raid.gd`, is easy to change, and waits for the owner's verdict.

**Where and when.** The camp at the wrecked ferry, the first time you come near it. From a distance you hear the fight and see the maul swing over the crates, so you can stop and watch before anyone minds you.

**Who.** The stag (cog maul), the peacock (sabre) and the moth (glaive) against a conductor, a postman and a crossing guard. The raiders came for the monsters the soldiers keep there and mean to turn into ruined ones.

**You choose by what you do.** No menu asks you. The first side you hit becomes your enemy and the other one fights beside you. Blows pass those who help you, unless you lock on to one of them: then both sides turn on you. If you beat both, neither trusts you and the captured monsters run free. While you only watch, nobody there falls.

| What you do | What happens there | What changes later |
|---|---|---|
| Help the raiders | The soldiers fall back and the captured monsters run off into the town | Raiders trust you more, soldiers less. The camp stays empty. The stag tells you why they do not like teams |
| Help the soldiers | The raiders climb away over the ferry | Soldiers trust you more, raiders less. The soldiers in the camp let you walk through. The captured monsters stay |
| Slip past | Sneak round along the shore. The fight ends without you and the raiders carry off half of what they came for | Neither side's trust changes, but both mention that you watched |

**If you already settled Pharnacle**, the raiders know it: the moth thanks you for a crab set free, or blames you for one beaten.

**Never a dead end.** Losing puts you back where you last rested, and the raid waits for you. The way up to the mountains opens in all three cases.

## The Tree, trust and the endings (Built)

The owner approved the Tree of skills, the choice after each aspect and the endings, and asked on 26 December 2026 for them to be built. **The skills, the numbers, what opens each ending and what trust does are the agent's proposals**; the owner has not judged them yet.

**Points.** Beaten and caught monsters, guardians, trainers, side quests and settled aspects give points for the Tree (H). The trunk with six simple skills is open from the start. Each of the ten branches opens when you have settled its aspect and holds a skill for 1 point, a spell for 2 and a strong skill for 3. All points can be taken back outside a fight. Up to four spells and guardians' moves fit on the button.

**Plant or destroy.** Planting an aspect gives 1 point and makes it part of the new Tree. Destroying it gives 3 points and 3% more damage for good. It cannot be undone.

**Trust.** The Restorers like the old order (Kingdom, Severity, Understanding) planted, the Ascendants what is destroyed, the Concord what is planted. Breaking a faction's post costs trust. Those who trust you let you pass; those who see an enemy notice you sooner.

| Ending | Open when |
|---|---|
| Restore | Kingdom, Severity and Understanding are planted |
| Rule | At least seven aspects are destroyed |
| Live together | At least four aspects are planted |
| Make something new | You forgave the leaders of all three factions, tied the Knot from a thread of each, and faced Alvor |
| Destroy everything | You killed the leaders of all three factions, put out the fires of five ways with Sachi, and faced her |

**What the owner decided about them** (26 December 2026). Rule stays as it is. After Live together the hero becomes a being apart from that world: a protector in full exile who holds up what they made. Make something new uses the seeds to build something that is no Tree, has a questline of its own and needs all three factions. Destroy everything is the contrast to the others and needs the leaders beaten and a questline apart from the main story. Restore stays. Restore, Rule and Live together share one last boss after the temple of mourning; the other two have one each.

**The two routes, as the owner decided them** (27 December 2026). The seeds were replaced by the Knot. After each fight with a leader you kill or forgive: forgiving ties you to Alvor, a being of the fourth dimension, killing to Sachi, a fairy from outside this world. Alvor leads into three pocket dimensions, whose beings took the shape of a pain (Olvido, Afã, YH); Sachi opens the bodies of the dead leaders (Oco, Depois, Zênite). At the end of each route you fight the guide's true form, and both die; then comes Pranto or Ocaso. After Pranto the three who tied the Knot become the seeds of the new world, and the hero takes over Alvor's task, in clothes like Pranto's. After Ocaso you put out a last small sun, which was Sachi's.

**The three last fights.** Built since 26 December 2026; the owner has not played them yet. After you choose an ending before the Source, its last boss comes first, on a floor behind the Source, and the ending follows once you have won. If you lose, you can try again with the same choice.

| Boss | Before | What brings it down |
|---|---|---|
| Alfim, the end and the beginning | Restore, Rule, Live together | Break two of the three small planets that go round you |
| Pranto, all that was never buried | Make something new | Tear out two of its three roots. Only the lights of your three threads protect you from its strongest attack |
| Ocaso, whom you called | Destroy everything | Put out two of the three embers of broken worlds |

At half its life each opens, and its core comes down to you. The attacks, the numbers, the lines and what brings them down are the building agent's picks.

**The agent's proposals.** The threads: the Ascendants' seer in Istanbul wants six fights without a rest, the Restorers' engineer in Kyoto three lost pieces, the Concord's mage in Hong Kong a small light carried to the fire of Cairo. The fires: in five ways a hole in the air, beside which Sachi waits; you can never rest there again. Three forgiven open the one route, three killed the other, and a mixture shuts both. Sachi made this world because she was alone. All lines and numbers. **Not built yet:** the eight fights (`BOSSES` in `vows.gd`; until then each counts as won), their six abilities, and the hero's new clothes.

You choose among the open ones before the Source, at the end of the impossible city, and can come back to see the others. The leaders' fights are not needed for it (see below). An aspect can only be settled once its giant in its city is beaten. A destroyed one sinks into the ground, a planted one sleeps on.

**The three leaders.** Built since 26 December 2026; the owner has not played them yet. Beating all three belongs to the ending in which everything is destroyed; for every other ending nobody has to fight them. When a faction's post has fallen in Svalbard (Ascendants), Severity (Restorers) or Cairo (Concord), its leader calls you to the faction's own city. The Champion fights with bare hands: he leaps, rushes, throws the floor and dares you to hit him. The General cuts and thrusts, opens doors of light and lets her city fire on the square. The Archmage throws stars, draws a star around you, vanishes and darkens the sky; two singers heal her. At half health each changes. The building agent chose the places, the attacks and the lines. The Champion's giant armour has no approved design, so he fights without it.

## Look

**People** look like anime characters, in the spirit of *Pandora's Tower* and *Shin Megami Tensei*. **Monsters** are charming first: round, readable shapes, expressive faces, and each with its own way of moving.

**The rule for a new monster** (owner, 22 December 2026): an animal grown together with something people left behind, such as a newt and a bottle, on two legs or with clothes or a job where that suits it. No creatures from folklore; Umisento, Shenmira and Boitawake were approved before this rule and stay. The owner has paused new monsters for now.

**The world** is sunlit ruins overgrown with grass and moss, with rusted scrap and old road signs. It should feel warm rather than bleak.

**Shading** is flat anime colour with deep coloured shadows, drifting cloud shadows and ink outlines (approved by the owner, 23 December 2026), from the shaders in `godot/showcase/`. The scenery gets its lines from one ink layer over the picture, people and monsters have a line of their own.

**Originality.** All names, creatures and art are original. Works named here are references for mood only. Never copy characters, names or assets from them, or from Pokémon or Fallout. Outside assets need a licence that allows use in a released game, recorded in `godot/showcase/README.md`.

**Approval.** The owner wants to see designs before they go into the game. For a new character, monster or place, show pictures (front, side, back and close-up) and wait for a yes.

## The plan for the full game

On 22 December the owner asked for the demo to grow into a full game and settled the points below one by one. They replace the numbers of the turn-based plan of 21 December. Rows marked Open need the owner's answer first.

| Area | What the owner chose | State |
|---|---|---|
| World | One connected open world. You can settle the guardians in any order | Decided |
| Finding your way | Danger, with shortcuts to open: you can walk anywhere from the start, far regions hit much harder, and monsters' powers open shortcuts and secrets | Decided. Shortcuts are not built |
| Guardians | Each region has one in trouble. Help it or defeat it. Settling them opens the finale | Built in all three regions |
| What a choice does | A helped region blooms and turns friendlier. A region whose guardian was defeated grows harsher, with tougher monsters and rarer loot | Partly built: wild monsters mind you later or sooner |
| Factions | Control: soldiers rebuilding the old order. Free: the masked raiders of the wild, who want people out of wild places and distrust your team. Live alongside: the village | Decided. The soldiers and the raiders are built. The soldiers wear their second look: faces, half masks, sand-coloured uniforms with crystals and lit traces |
| Trust and endings | Your choices earn or lose each faction's trust. At the finale you join one that trusts you or go your own way: 5 endings | Decided. Built since 26 December 2026, see "The Tree, trust and the endings" |
| Ruined monsters | The soldiers make them. You can catch them | Built |
| Rook | He used to be a soldier. His scars come from that army, and he guards the village from it | Built |
| Regions | First ruins, village, seaside town, mountain railway town, and an area between every two towns. The first ruins grow with overgrown apartment towers | Built |
| In every town | A place to swap monsters and at least one side quest | Built |
| In every area | Battles with at least two trainers, and loot | Built |
| Companions | No human companions | Decided |
| The finale | The city on the horizon: the grey towers you see from the first ruins are the soldiers' city, and at the end you walk in. Spotless and frozen in time: every window lit, trams running, shop dummies for people | Built. The way there (a tram from the railway town) is the building agent's pick |
| Other regions after the railway town | None. The regions are the first ruins, the seaside and the railway town, then the city | Decided |
| Who waits in the clock hall | The Stationmaster, a human leader who keeps every clock at ten past six and once commanded Rook. In the demo you defeat him | Decided; design (long white hair and beard, amber shades, a torn field coat with steel plates; `who` = stationmaster in `person.gd`) approved. Built |
| What opens the city's gate | Settling all three guardians, by helping or by beating them. Each one sets one of the gate's stopped clocks going again, and the third opens the city | Decided. Built. The look of the clocks and doors (`godot/showcase/gate.gd`) waits for the owner |
| What the Stationmaster wants | To freeze the world until he finds an answer to what happened | Decided |
| How the demo ends | You defeat him, the city opens, and the dome around the heroes breaks | Built. The owner approved the dome on 23 December 2026 |
| How the hero grows | No hero level. Each guardian you settle teaches one move, a different one for helping and for beating it (table below). Gear and the monsters' levels stay as they are | Decided. Built |
| Number of monsters | | Open |

**Moves the guardians teach.** The owner approved all six on 23 December. They share one new button, and you pick which one is ready. Helping gives moves that protect you, beating gives moves that hit harder. Costs, cooldowns and damage are the building agent's picks (`ALL` in `godot/action/moves.gd`), and so is that catching Basinback counts as helping it.

| Guardian | Help it | Beat it |
|---|---|---|
| Basinback | Spring guard: a ring of water blocks a hit and heals you a little | Stone drop: leap up and slam the ground, knocking enemies down |
| Pharnacle | Lighthouse flash: a burst of light stuns everything around you | Great claw: a spectral claw drags an enemy to you |
| Mapinguard | Kindled blade: your weapon burns for a while | Coal throw: hurl a burning coal that explodes |

**The end of the demo.** In the owner's words, 23 December: "Stationmaster quer congelar o mundo até que ele encontre uma resposta pro que aconteceu, depois de derrotar ele a cidade se abre e a demo acaba com o domo cercando os protagonistas quebrando". The building agent's reading, not confirmed: the dome covers everything you have walked through, nobody knew it was there, and the evening over the city was painted on it. It cracks from above the clock hall, falls in pieces that still show their bit of evening, and the real sky is behind it. The demo ends before you see what lies outside. The four endings with the factions belong to the full game after the demo.

Replaced by the real-time demo: action points, turn order, the grid, and fielding you, a companion and two creatures at once.

Still wanted from the plan of 21 December: encounters you can see and avoid, and a desktop game for keyboard and mouse. The demo also supports a gamepad.

## Build order

1. **Real-time demo.** Built.
2. **First village.** Rook at the gate, the village, the first quest, the new monsters, levels and saving. Built, and the designs are approved.
3. **Second playable demo.** Harder fights, new monsters, the bigger village, the drowned seaside town, the road to it and the way from it up to the mountains. Built, and the designs are approved. The dialogue, numbers and rewards are the building agent's picks; the owner has not commented on them.
4. **The mountain railway town.** Built, with Mapinguard. The town and the boss are approved.
5. **The soldiers' city.** Built as the end of the demo, with the breaking dome.
6. **What comes after.** What trust changes later (owner, 22 December 2026). Settle the rest with the owner.

## Open questions

- The hero's name, and the final name of the game.
- The rows marked Open in the plan for the full game.
- Whether fire, water and grass should affect each other in real time, as they did on the grid. Today they do not.
- Music. Twenty provisional pieces made by a script play now (26 December 2026); the final music is open.

## Risks

- **Scope.** The owner asked for smaller. Prefer polishing what is there over adding systems.
- **Characters.** Faces and bodies come from free VRoid samples dressed by script, so other games can use the same base. A unique hero needs VRoid Studio or an artist.
- **Balance.** On 22 December the owner said enemies were too easy to run through, so the fights were made harder. With `check/play.gd`, a player who never dodges now loses before the plaza, one who dodges two attacks in three gets through on a first try about four times in ten, and sprinting to the gate always fails. Keep that when changing numbers.

## Parked: the grid combat

One turn-based fight, in two versions that share the same rules: TypeScript in `src/`, and Godot with C# in `godot/src/` and `godot/scenes/combat_demo.tscn`. You, Kilnip and Filamoth face a poacher with Bottlenewt, Sodger and Tinhorn.

Each unit splits action points between moving and attacking, in speed order. Tall grass gives cover and burns, fire spreads, Tide moves put it out, and Volt moves shock everyone in the same water. Cost, hit chance and damage are shown before you commit. In 200 simulated fights, the AI playing your side wins about a quarter in the TypeScript version.

Its structure is described in `docs/architecture.md`, and its art direction there (PS2-era 3D) no longer applies to the game.
