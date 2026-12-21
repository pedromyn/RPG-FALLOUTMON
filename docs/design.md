# Design

A 3-5 hour, turn-based creature RPG set in a cheerful world grown over old ruins, where three factions disagree about what creatures are. The starting idea was Pokémon with an older-Fallout grid, many side quests and characters, different alignments and endings, and the look of the DS Pokémon games.

The owner works alone, can code, and also does art or writing.

## Decided (21 December 2026)

| Area | Decision |
|---|---|
| Combat | Square grid on the same map you explore. Each unit has its own action points (AP) to split between moving, attacking and items, and acts in speed order |
| Your side | You, one companion and 2 creatures on the grid. Up to 4 creatures carried; swapping one in costs AP |
| Defeat | Creatures faint and recover at rest points. If your own character falls, the fight is lost |
| Creatures | 20-30, in about 6 original types, with terrain effects such as water conducting and grass burning |
| Recruiting | Capture by force, or befriend by earning trust. Factions react to which you use |
| Encounters | Visible on the map and avoidable: sneak, ambush, talk or attack |
| Your character | About 4 stats, plus a perk every few levels, affecting combat, creature handling and dialogue |
| Factions | Three: control creatures, free them, or live alongside them. Each tracks your reputation; there is no good/evil meter |
| World | Bright post-collapse. A hub town, 3-4 areas open in almost any order, each tied to a faction, then a shared finale |
| Quests | About 12 side quests, each with 2-3 solutions and later consequences |
| Characters | 3 recruitable companions, one per faction, plus about 25 locals |
| Endings | 4: one per faction plus an independent path, with epilogue slides |
| Look | Flat 2D pixel art in the DS style. Asset packs for tiles and characters; the creatures are original and drawn in code |
| Technology | TypeScript and Phaser, with Tiled for maps, Ink for dialogue and data files for stats |
| Platform | Desktop browser, keyboard and mouse |

## Built so far

One fight: you, Kilnip (Ember) and Filamoth (Volt) against a poacher with Bottlenewt (Tide), Sodger (Bloom) and Tinhorn (Scrap).

- Walking, attacking, healing, speed order and AP, with the cost, hit chance and damage shown first.
- Tall grass gives cover and burns, fire spreads, Tide moves put it out, and Volt moves shock everyone in the same water.
- Six types, each strong against two others. No Stone creature exists yet.
- Enemies that choose targets, use type advantages and avoid dangerous tiles.
- In 200 simulated fights, the AI playing your side won 27%.

Tiled and Ink are decided but not installed. The map is still text in `src/data.ts` and should move to Tiled with the first region.

Not built: exploring, capturing and befriending, swapping creatures, companions, items, stats and perks, levels, dialogue, quests, saving and sound. Sprites have one pose each.

## Build order

1. Combat test. Built, waiting for the owner's verdict.
2. The hub and one full region with quests.
3. The remaining regions, the finale and the endings.

## Questions for the combat test

1. Does the player think about where to stand, or just walk up and attack?
2. Is protecting your own character tense or annoying?
3. Do fire and water change the player's plans?
4. Are the code-drawn creatures good enough?

## Still open

Names (including the ones used now), final types and stats, story details and music.

## Risks

- Creature art: if the code-drawn sprites fall short, touch them up by hand, use packs or cut the roster.
- Scope: this is a lot for one person. If it runs long, cut to 3 areas and 20 creatures first.
