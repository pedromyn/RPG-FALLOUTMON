# Design

A real-time action RPG about catching creatures, set in a world grown over old ruins. You explore on foot, see monsters before they see you, and choose to fight, catch, sneak past or avoid them. One monster fights beside you at a time.

The owner works alone, can code, and directs the art. Several coding agents help. `AGENTS.md` says how to work in the repository.

Last updated 22 December 2026, together with the seaside town, the bigger village, the road between them and the way up to the mountains on `action-prototype`.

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

**Goal of the demo.** Cross the ruins, earn your way into the village, help with its spring, then go down to the drowned seaside town and settle what happens to the crab the soldiers chained there. Guardians replace the old goal of lighting a beacon.

**Your fighting.** Three-hit combo, chargeable heavy swing, dodge roll, sprint, lock-on, and three healing flasks. Rolling through an attack at the right moment slows time and gives bonus damage. Sprinting, rolling and heavy swings use stamina. At most two enemies attack at once (three on the plaza), and attacks that hit an area are marked on the ground first.

**Avoiding fights.** Monsters nap or wander, and notice you by sight and sound. Sneaking is quiet and tall grass hides you while you sneak. Running is not a way through: monsters chase about as fast as you sprint, aim ahead of a runner, call others nearby, and only give up after a long chase or when you hide. Sprinting tires you twice as fast in a fight. Hitting one that has not seen you does 2.5 times the damage.

**Catching.** Bring a monster below 40% health, stay close and hold the catch key until the ring fills. The weaker it is, the faster it fills. You can hold one of each kind. Five travel with you and you can switch at any time; the others wait with the monster keeper. A few kinds are harder: Lamperon, Delfang and the guardian must be weaker first, and the ring fills more slowly. Your partner's own attacks never knock out a wild monster, so they cannot spoil a catch.

**How strong wild monsters are.** Each place has a level: 1 in the meadow, 2 up to the crossing and in the grove, 3 in the scrapyard, 4 on the plaza (Lamperon is 5). The road to the sea is 4 among the sunflowers and 5 from the fields on (a level 6 Delfang sleeps on a far bank). The seaside is 5 on the beach, 6 in the town, 7 at the soldiers' posts and the bathhouse, and 8 in the cove. The way up to the mountains is 6 to the tea terraces and 7 in the woods. One level 4 Delfang sleeps beside the grove's chest; you can take the chest and leave it alone. A level adds 16% health and 10% damage and is shown beside the health bar. Below half its health a monster gets angry and attacks twice in a row.

**Partners.** The one that is out follows you, attacks by itself, and has a special move you trigger:

| Monster | Type | What it is | Special |
|---|---|---|---|
| Kilnip (you start with it) | Ember | A pup of glowing coal with a burning pot on its head | Big cinder: a fireball that stuns |
| Bottlenewt | Tide | A newt carrying a bottle pond | Spring rain: heals you |
| Sodger | Bloom | A badger with a lawn on its back | Turf wall: blocks the next hit on you |
| Reeleon | Scrap | A gecko usher with a film reel | Spotlight: the lit enemy takes 50% more damage for 6 seconds |
| Filamoth | Volt | A moth with neon-sign wings | Chain spark: strikes up to four enemies |
| Parcoil | Bloom | A snail with a postbox for a shell | Special delivery: heals a little and refills stamina |
| Cobblekit | Stone | A mossy statue kitten | Statue drop: lands on an enemy, with a long stun |
| Candelhart | Volt | A stag with a chandelier for antlers | Candlelight: a ring of flames walks with you for 6 seconds |
| Delfang (rare) | Ember | A porcelain hound with blue fire | Blue blaze: a wave of fire that no type resists |
| Lamperon (rare) | Volt | A stained-glass bird that is a street lamp | Floodlight: a beam that hits everything in line |
| Basinback (the guardian) | Stone | A tortoise carrying a fountain | High fountain: heals and shields you |
| Beakerbill | Tide | A platypus in a lab coat | Wild brew: bursts among enemies and stuns them |
| Bellopus | Tide | An octopus in a diving bell | Big hug: holds one enemy still for long |
| Barbotter | Ember | An otter living in its grill | Fresh skewer: heals you |
| Boilpup | Scrap | A seal pup that is a boiler | Full steam: rams an enemy |
| Umisento | Tide | A sea giant that keeps a bathhouse | Big wave: rolls over a line of enemies |
| Flukejaw (rare) | Tide | A shark with an anchor and a bow | Anchor bite: one very hard bite |
| Shenmira (rare) | Tide | A clam dragon who makes mirages | Sea mist: shields you, enemies lose their way |
| Ruined Sodger, Cobblekit, Lamperon | Tide, Volt, Scrap | What the soldiers made of them | Sunken wall, Bad luck, Red light |

**Levels.** The monster that is out learns from every fight, up to level 10. Each level adds 12% damage. From level 3 its special comes back a quarter sooner, and from level 5 the special is 40% stronger. The hero does not level.

**Types.** Partner attacks do 1.5 times the damage when strong and half when weak. Weapon swings have no type.

| Type | Strong against |
|---|---|
| Ember | Bloom, Scrap |
| Tide | Ember, Stone |
| Bloom | Tide, Volt |
| Volt | Tide, Scrap |
| Stone | Ember, Volt |
| Scrap | Bloom, Stone |

**Gear.** Six weapons: Scrap blade (balanced), Cog maul (slow, goes through armour), Sign axe (quick, short reach), Harpoon (longest reach), Noodle cleaver (fast and hard, very short reach) and Bell on a pole (long stuns). Five outfits: Field coat (quiet), Road plates (a third less damage, louder, rolling costs more), Yellow oilskin (cheap rolls), Night quilt (very quiet) and Diver's plates (almost half the damage, loud, expensive rolls). The bag screen has a list each for weapons, outfits, items and finds.

**Food and tonics.** Eight kinds you use up, at most nine of each: honey bun, grilled skewer, noodle broth, mint tea, sugar lumps, shell dust, moss balm and memory candy. G eats the food that wastes the least, also in a fight; everything else is used from the bag, outside fights. About one in three wild monsters leaves something behind when knocked out, and its type decides what. Chests in every area hold some.

**Trainers** (owner's wish, 22 December 2026: battles with trainers and loot in every area, at least two trainers in each). Five characters, ten battles: Nilo and Lian in the first ruins, Teru and Goro around the village, Nilo and Teru on the road, Lian and Yara by the sea, Goro and Yara on the way up to the mountains. They send out two or three monsters with more health than wild ones; from level 5 on, the last two come out together. Losing costs nothing. Each gives a prize the first time and a rematch after you have rested. **Their looks are not approved yet**, so the hero's body in other colours stands in for them.

**Swapping monsters.** Every town has a place for it (owner's wish): Tamsin in the village, and one of her dens on the square of the seaside town.

**Side quests** (owner's wish: at least one in each town):

| Quest | Town | What to do | What you get |
|---|---|---|---|
| A light for the inn | Village | Give Olla a Filamoth. It stays by her door | Night quilt, and a honey bun after each night at the inn |
| Quiet nights | Village | Beat or catch three Reeleons for Tamsin | Treats: your monster learns a quarter more |
| The cold grill | Seaside | Leave a Barbotter at the market stall | Noodle cleaver, and a skewer after each rest by the sea |
| Let them rest | Seaside | Beat or catch four ruined monsters for Rook | His old name tag: knocking out a monster heals you a little |

**Finds.** Things that work by themselves once you have them: a blue flask (one more flask, soldiers' camp), sea glass (rolling costs a third less, the cove), a sailor's knot (faster catching, for freeing the crab), a lens (a longer bonus after a perfect dodge, for beating it).

**Map.** A meadow, a grove to the west with a chest (Road plates), a scrapyard to the east with a chest (Cog maul), the plaza, and the village behind it with the spring court at its far end. Around the village's hall lie the millside (mill, forge, cottages, a stream) and the monsters' green (dens, a greenhouse, a treehouse you can climb). The monsters that wait with Tamsin walk about on the green. The mill and the stream run only once the spring does. Past the old tram station a road leads to the sea (owner's wish, design approved 22 December 2026): a meadow with sunflowers that hide you when you sneak, flooded fields whose banks you can walk on, a noodle bar in an old tram, a broken viaduct and a sandbar. A chest on a bank east of the road holds sunflower seeds (your monster's special move comes back a fifth sooner). Then the seaside: a beach, houses along a boardwalk, a square, a market, a bathhouse, a way over sunken roofs to the soldiers' wrecked ferry, a hidden cove, and the pier. East of the soldiers' ferry a path climbs to the mountains (design approved by the owner, 22 December 2026): a sandy cove, terraces of tea with a stall and a camp, bamboo, a circle of stone travellers, maples, and a tram tunnel. The tunnel is shut for now; behind it will be the mountain railway town. Seven more chests hold food and tonics, at least one in each area. Six camps and the inn restore you and bring back monsters you knocked out. If you fall, you wake where you last rested and keep everything.

**Rook.** The rival stands before a fence in the village gate, with his Bottlenewt, Fizz. You have to duel him. Losing is not a defeat: he helps you up and lets you in either way. Winning, then or in a rematch, gives you the Sign axe.

**The village.** Olla runs the inn, where a night heals you. Tamsin keeps the monsters you do not carry, and swaps them. Wenna gives the first quest. There is no money and no shop.

**The troubled guardian.** Basinback lies on the spring and is upset because its own basin ran dry. The three ways to end it:

| Ending | How | What you get |
|---|---|---|
| Calmed | Sneak up, look closer, and have a Tide monster fill its basin | A fourth flask. It stays beside the spring as a friend |
| Caught | Weaken it in a fight, then catch it | Basinback itself |
| Beaten | Knock it out | A charm that makes heavy swings 25% stronger |

Wenna, Rook and the others speak about what you did.

**The lighthouse in chains.** Soldiers in old uniforms hold the town: conductors, postmen and crossing guards, whom you fight but cannot catch (see `docs/monsters.md`). Rook waits on the beach. He used to be one of them. The soldiers chained Pharnacle, a giant hermit crab living in a lighthouse, so that it holds back the sea for them. The two ways to end it:

| Ending | How | What you get |
|---|---|---|
| Freed | Sneak along the pier and break the chain at both posts. A ruined monster guards each | A sailor's knot. Pharnacle stays and its light shines again |
| Beaten | Fight it from the pier | A lens from the lighthouse |

**Regions remember.** Where the guardian was helped, wild monsters take longer to mind you. Where it was beaten, they mind you sooner. The save keeps both endings, so faction trust can later be worked out from them; trust itself is not built (see the plan for the full game).

**Saving.** The game saves by itself when you rest, catch something, find something or decide something. You start again where you last rested. There is one save.

**Approved designs.** On 22 December the owner said yes to the hero (a wandering swordsman with a long purple cape; no name yet, people say "stranger"), Rook (silver hair, torn red scarf, battle-worn), the four new monsters, the village and its three people. The names, the quest's rewards, the level numbers and the dialogue were the building agent's picks. The owner has not commented on them, so they are easy to change.

## Waiting for approval

- The looks of the five trainers. Swap them in by setting `look` in `godot/action/people.gd`.

## The raid on the soldiers' camp (Decided, not built)

The owner chose on 22 December 2026 that you first meet the masked raiders when they raid a soldiers' camp by the sea: "they fight the soldiers in front of you, and you help one side or slip past". The raiders' looks are approved (`who` = `stag`, `peacock`, `moth` in `person.gd`, branch `raiders`). The rest of this section is the planning agent's proposal and easy to change.

**Where and when.** The camp at the wrecked ferry, the first time you come near it. From a distance you hear the fight and see the maul swing over the crates, so you can stop and watch before anyone minds you.

**Who.** The stag (cog maul), the peacock (sabre) and the moth (glaive) against a conductor, a postman and a crossing guard. The raiders came for the monsters the soldiers keep there and mean to turn into ruined ones.

**You choose by what you do.** No menu asks you. The first side you hit becomes your enemy and the other one fights beside you. Hit both, and both turn on you.

| What you do | What happens there | What changes later |
|---|---|---|
| Help the raiders | The soldiers fall back and the captured monsters run off into the town | Raiders trust you more, soldiers less. The camp stays empty. The stag tells you why they do not like teams |
| Help the soldiers | The raiders climb away over the ferry | Soldiers trust you more, raiders less. The soldiers in the camp let you walk through. The captured monsters stay |
| Slip past | Sneak round along the shore. The fight ends without you and the raiders carry off half of what they came for | Neither side's trust changes, but both mention that you watched |

**If you already settled Pharnacle**, the raiders know it: the moth thanks you for a crab set free, or blames you for one beaten.

**Never a dead end.** Losing puts you back where you last rested, and the raid waits for you. The way up to the mountains opens in all three cases.

## Look

**People** look like anime characters, in the spirit of *Pandora's Tower* and *Shin Megami Tensei*. **Monsters** are charming first: round, readable shapes, expressive faces, and each with its own way of moving.

**The rule for a new monster** (owner, 22 December 2026): an animal grown together with something people left behind, such as a newt and a bottle, on two legs or with clothes or a job where that suits it. No creatures from folklore; Umisento, Shenmira and Boitawake were approved before this rule and stay. The owner has paused new monsters for now.

**The world** is sunlit ruins overgrown with grass and moss, with rusted scrap and old road signs. It should feel warm rather than bleak.

**Shading** is flat anime colour with coloured shadows and ink outlines, from the shaders in `godot/showcase/`.

**Originality.** All names, creatures and art are original. Works named here are references for mood only. Never copy characters, names or assets from them, or from Pokémon or Fallout. Outside assets need a licence that allows use in a released game, recorded in `godot/showcase/README.md`.

**Approval.** The owner wants to see designs before they go into the game. For a new character, monster or place, show pictures (front, side, back and close-up) and wait for a yes.

## The plan for the full game

On 22 December the owner asked for the demo to grow into a full game and settled the points below one by one. They replace the numbers of the turn-based plan of 21 December. Rows marked Open need the owner's answer first.

| Area | What the owner chose | State |
|---|---|---|
| World | One connected open world. You can settle the guardians in any order | Decided |
| Finding your way | Danger, with shortcuts to open: you can walk anywhere from the start, far regions hit much harder, and monsters' powers open shortcuts and secrets | Decided. Shortcuts are not built |
| Guardians | Each region has one in trouble. Help it or defeat it. Settling them opens the finale | Built in two regions |
| What a choice does | A helped region blooms and turns friendlier. A region whose guardian was defeated grows harsher, with tougher monsters and rarer loot | Partly built: wild monsters mind you later or sooner |
| Factions | Control: soldiers rebuilding the old order. Free: the masked raiders of the wild, who want people out of wild places and distrust your team. Live alongside: the village | Decided. The soldiers are built; their new look (half masks, sand-coloured uniforms with crystals and lit traces) is approved, branch `soldiers-city`, not in the game yet |
| Trust and endings | Your choices earn or lose each faction's trust. At the finale you join one that trusts you or go your own way: 4 endings | Decided, not built |
| Ruined monsters | The soldiers make them. You can catch them | Built |
| Rook | He used to be a soldier. His scars come from that army, and he guards the village from it | Built |
| Regions | First ruins, village, seaside town, mountain railway town, and an area between every two towns. The first ruins grow with overgrown apartment towers | Railway town and towers: not in the game |
| In every town | A place to swap monsters and at least one side quest | Built for the first two towns |
| In every area | Battles with at least two trainers, and loot | Built for the areas in the game |
| Companions | No human companions | Decided |
| The finale | The city on the horizon: the grey towers you see from the first ruins are the soldiers' city, and at the end you walk in. Spotless and frozen in time: every window lit, trams running, shop dummies for people | Decided; design approved (`godot/showcase/city.gd`), not built in yet |
| Other regions after the railway town | None. The regions are the first ruins, the seaside and the railway town, then the city | Decided |
| Who waits in the clock hall | The Stationmaster, a human leader who keeps every clock at ten past six and once commanded Rook. In the demo you defeat him | Decided; design (long white hair and beard, amber shades, a torn field coat with steel plates; `who` = stationmaster in `person.gd`) approved, not built in yet |
| What opens the city's gate | Settling all three guardians, by helping or by beating them. Each one sets one of the gate's stopped clocks going again, and the third opens the city | Decided, not built |
| What the Stationmaster wants | To freeze the world until he finds an answer to what happened | Decided |
| How the demo ends | You defeat him, the city opens, and the dome around the heroes breaks | Decided; pictures of the dome (`godot/showcase/dome.gd`) waiting for a yes |
| How the hero grows | No hero level. Each guardian you settle teaches one move, a different one for helping and for beating it (table below). Gear and the monsters' levels stay as they are | Decided, not built |
| Number of monsters | | Open |

**Moves the guardians teach.** The owner approved all six on 23 December. They share one new button, and you pick which one is ready. Helping gives moves that protect you, beating gives moves that hit harder. Costs, cooldowns, damage and what catching a guardian teaches are not settled.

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
4. **What comes after.** The raid on the soldiers' camp, trust, the overgrown apartment towers and the mountain railway town (owner, 22 December 2026). Settle the rest with the owner.

## Open questions

- The hero's name, and the final name of the game.
- The rows marked Open in the plan for the full game.
- Whether fire, water and grass should affect each other in real time, as they did on the grid. Today they do not.
- Music. There is none yet, only sound effects and wind.

## Risks

- **Scope.** The owner asked for smaller. Prefer polishing what is there over adding systems.
- **Characters.** Faces and bodies come from free VRoid samples dressed by script, so other games can use the same base. A unique hero needs VRoid Studio or an artist.
- **Balance.** On 22 December the owner said enemies were too easy to run through, so the fights were made harder. With `check/play.gd`, a player who never dodges now loses before the plaza, one who dodges two attacks in three gets through on a first try about four times in ten, and sprinting to the gate always fails. Keep that when changing numbers.

## Parked: the grid combat

One turn-based fight, in two versions that share the same rules: TypeScript in `src/`, and Godot with C# in `godot/src/` and `godot/scenes/combat_demo.tscn`. You, Kilnip and Filamoth face a poacher with Bottlenewt, Sodger and Tinhorn.

Each unit splits action points between moving and attacking, in speed order. Tall grass gives cover and burns, fire spreads, Tide moves put it out, and Volt moves shock everyone in the same water. Cost, hit chance and damage are shown before you commit. In 200 simulated fights, the AI playing your side wins about a quarter in the TypeScript version.

Its structure is described in `docs/architecture.md`, and its art direction there (PS2-era 3D) no longer applies to the game.
