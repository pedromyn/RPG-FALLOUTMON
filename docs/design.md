# Design

A real-time action RPG about catching creatures, set in a world grown over old ruins. You explore on foot, see monsters before they see you, and choose to fight, catch, sneak past or avoid them. One monster fights beside you at a time.

The owner works alone, can code, and directs the art. Several coding agents help. `AGENTS.md` says how to work in the repository.

Last updated 22 December 2026, at commit `c81dec4` of `action-prototype`.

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

**Goal of the demo.** Cross the ruins and light the beacon at the north end of the plaza. It only lights when nothing is chasing you, so running past everything does not win.

**Your fighting.** Three-hit combo, chargeable heavy swing, dodge roll, sprint, lock-on, and three healing flasks. Rolling through an attack at the right moment slows time and gives bonus damage. Sprinting, rolling and heavy swings use stamina. At most two enemies attack at once, and attacks that hit an area are marked on the ground first.

**Avoiding fights.** Monsters nap or wander, and notice you by sight and sound. Sneaking is quiet, tall grass hides you while you sneak, and monsters give up if you get far enough away. Hitting one that has not seen you does 2.5 times the damage.

**Catching.** Bring a monster below 40% health, stay close and hold the catch key until the ring fills. The weaker it is, the faster it fills. You can hold one of each kind, up to all five in the demo, and switch at any time. Your partner's own attacks never knock out a wild monster, so they cannot spoil a catch.

**Partners.** The one that is out follows you, attacks by itself, and has a special move you trigger:

| Monster | Type | What it is | Special |
|---|---|---|---|
| Kilnip (you start with it) | Ember | A living clay kiln | Big cinder: a fireball that stuns |
| Bottlenewt | Tide | A newt carrying a bottle pond | Spring rain: heals you |
| Sodger | Bloom | A badger with a lawn on its back | Turf wall: blocks the next hit on you |
| Tinhorn | Scrap | A beetle in a tin can | Full charge: rams, with a long stun |
| Filamoth | Volt | A moth whose body is a light bulb | Chain spark: strikes up to four enemies |

**Types.** Partner attacks do 1.5 times the damage when strong and half when weak. Weapon swings have no type.

| Type | Strong against |
|---|---|
| Ember | Bloom, Scrap |
| Tide | Ember, Stone |
| Bloom | Tide, Volt |
| Volt | Tide, Scrap |
| Stone | Ember, Volt |
| Scrap | Bloom, Stone |

**Gear.** Three weapons: Scrap blade (balanced), Cog maul (slow, goes through armour), Sign axe (quick, short reach). Two outfits: Field coat (quiet) and Road plates (a third less damage, louder, rolling costs more). The bag screen changes monster, weapon and outfit.

**Map.** A meadow, a grove to the west with a chest (Road plates), a scrapyard to the east with a chest (Cog maul), and the plaza. Two camps restore you and bring back monsters you knocked out. If you fall, you wake at the last camp you rested at and keep everything.

**Rook.** A rival trainer in the plaza with an axe and his own Bottlenewt, Fizz. In the code today his duel is optional and winning it gives you the Sign axe.

## Next (Decided, not in the game yet)

The owner settled these on 22 December. They are being built on `action-prototype`; check the code before assuming any of it is still missing.

| Area | Decision |
|---|---|
| Hero | A wandering swordsman: dark hair, yellow top, long dramatic purple cape, sharp armour, few but bold details. He has no name yet, and people call him "stranger" |
| Rook | The silver-haired rival, wild and battle-worn: torn red scarf, bandaged arms, mismatched armour, a scar |
| Rook's duel | He guards the way into the village and you must duel him. Win or lose, he lets you through. Winning earns his weapon and his respect |
| First village | Small patched houses under the arches of a huge old building, with gardens, laundry and lanterns. Warm and safe |
| Village services | An inn to rest at, and a keeper who looks after spare monsters. The team you carry stays at five. No money and no shop yet |
| First quest | A fountain tortoise (Stone) blocks the village's spring. Its own water ran dry, which is why it is upset. You can beat it, catch it, or find out what is wrong and calm it |
| New wild monsters | An umbrella bat (Tide), a mossy statue kitten (Stone), and a tall street-lamp heron (Volt) that is rarer and harder to catch |
| Growth | Monsters that fight beside you level up, and their specials improve. The hero does not level |

The game will also save progress. That was the building agent's proposal, and the owner has not objected.

## Waiting for approval

These are in the repository but the owner has not said yes to them. Do not build on their details.

- The redesigned hero and Rook models.
- The four new monster models: Brollibat (umbrella bat), Cobblekit (statue kitten), Lamperon (street-lamp heron) and Basinback (fountain tortoise). An agent made up these four names, and the owner has not commented on them.

## Look

**People** look like anime characters, in the spirit of *Pandora's Tower* and *Shin Megami Tensei*. **Monsters** are charming first: round, readable shapes, expressive faces, and each with its own way of moving.

**The rule for a new monster:** an animal grown together with something people left behind. A newt and a bottle, a moth and a light bulb, a bat and an umbrella. If you cannot say it in that form, it does not fit.

**The world** is sunlit ruins overgrown with grass and moss, with rusted scrap and old road signs. It should feel warm rather than bleak.

**Shading** is flat anime colour with coloured shadows and ink outlines, from the shaders in `godot/showcase/`.

**Originality.** All names, creatures and art are original. Works named here are references for mood only. Never copy characters, names or assets from them, or from Pokémon or Fallout. Outside assets need a licence that allows use in a released game, recorded in `godot/showcase/README.md`.

**Approval.** The owner wants to see designs before they go into the game. For a new character, monster or place, show pictures (front, side, back and close-up) and wait for a yes.

## The original plan for the full game (Open)

These were decided on 21 December for the turn-based game. The owner has since asked to scale the game back and has not said which of them survive. Use them as background, and ask before building any of them.

| Area | Original decision |
|---|---|
| Length | 3-5 hours |
| Creatures | 20-30, in about 6 types |
| Recruiting | Capture by force, or befriend by earning trust, with factions reacting to which you use |
| Your character | About 4 stats, and a perk every few levels. The decision that the hero does not level replaces this for now |
| Factions | Three: control creatures, free them, or live alongside them. Reputation with each, no good/evil meter |
| World | A hub town and 3-4 areas open in almost any order, then a shared finale |
| Quests | About 12 side quests, each with 2-3 solutions and later consequences. The first quest follows this |
| Characters | 3 recruitable human companions and about 25 locals |
| Endings | 4: one per faction plus an independent path |

Replaced by the real-time demo: action points, turn order, the grid, and fielding you, a companion and two creatures at once.

Still wanted from it: encounters you can see and avoid, and a desktop game for keyboard and mouse. The demo also supports a gamepad.

## Build order

1. **Real-time demo.** Built.
2. **First village.** Rook at the gate, the village, the first quest, the new monsters, levels and saving. In progress.
3. **What comes after.** Open. Settle it with the owner once they have played the village.

## Open questions

- The hero's name, and the final name of the game.
- Which parts of the original plan come back.
- Whether fire, water and grass should affect each other in real time, as they did on the grid. Today they do not.
- Music. There is none yet, only sound effects and wind.

## Risks

- **Scope.** The owner asked for smaller. Prefer finishing the village over adding systems.
- **Characters.** Faces and bodies come from free VRoid samples dressed by script, so other games can use the same base. A unique hero needs VRoid Studio or an artist.
- **Balance.** The fights were tuned so that careless button mashing barely survives, dodging wins comfortably, and careful sneaking goes unseen. Keep that when changing numbers.

## Parked: the grid combat

One turn-based fight, in two versions that share the same rules: TypeScript in `src/`, and Godot with C# in `godot/src/` and `godot/scenes/combat_demo.tscn`. You, Kilnip and Filamoth face a poacher with Bottlenewt, Sodger and Tinhorn.

Each unit splits action points between moving and attacking, in speed order. Tall grass gives cover and burns, fire spreads, Tide moves put it out, and Volt moves shock everyone in the same water. Cost, hit chance and damage are shown before you commit. In 200 simulated fights, the AI playing your side wins about a quarter in the TypeScript version.

Its structure is described in `docs/architecture.md`, and its art direction there (PS2-era 3D) no longer applies to the game.
