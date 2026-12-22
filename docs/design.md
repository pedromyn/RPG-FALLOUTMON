# Design

A 3-5 hour, turn-based creature RPG set in a world grown over old ruins, where three factions disagree about what creatures are. The starting idea was Pokémon with an older-Fallout grid, many side quests and characters, different alignments and endings.

The owner works alone, can code, and also does art or writing. The Godot migration is structured so architecture, rendering, input, UI, audio and QA can proceed in parallel without sharing files.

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
| World | Post-collapse. A hub town, 3-4 areas open in almost any order, each tied to a faction, then a shared finale |
| Quests | About 12 side quests, each with 2-3 solutions and later consequences |
| Characters | 3 recruitable companions, one per faction, plus about 25 locals |
| Endings | 4: one per faction plus an independent path, with epilogue slides |
| Look | PS2-era 3D: sunlit overgrown ruins, weathered retro-futurist scrap, bold creature silhouettes, punchy combat framing. See Visual & 3D Art Direction |
| Technology | Godot 4 (.NET / C#) with 3D graphics. Pure C# combat core. The TypeScript/Phaser prototype stays in `src/` as the rules reference |
| Platform | Desktop, keyboard and mouse. The TypeScript demo remains a browser reference |

Combat rules proven in the TypeScript prototype stay intact: AP, speed order, six types, tall-grass cover, fire spread, Tide extinguish, and Volt water conduction.

## Visual & 3D Art Direction

The 3D Combat Demo is a stylized diorama arena, not a photoreal wasteland and not a return to flat 2D pixel art.

**World and arena.** PS2-era 3D inspired by *Shadow of the Colossus*: atmospheric sunlit ruins overgrown with moss and grass, bloom, distance fog, weathered stone, evocative low-to-mid-poly silhouettes, and dramatic framing. Blend that with *Fallout: New Vegas* and classic Fallout: weathered retro-futuristic wasteland tech, rusted scrap, industrial ruin props, and grounded grit. The arena should read as a tabletop diorama you can orbit: readable tiles, clear height for cover, and props that never hide a unit's feet or the fire/water state of a tile.

**Creatures and people.** Original 3D models, rigs and textures. *Shin Megami Tensei III: Nocturne* is the creature-design reference: bold, stylized PS2 silhouettes, sharp-contrast shading, and Kaneko-inspired striking monster forms that stay readable at a glance. Kilnip is a living clay kiln, Filamoth a moth whose body is a bulb, Bottlenewt a newt carrying a bottle pond, Sodger a badger with a lawn on its back, Tinhorn a scrap-metal beast. People wear worn field kit, not copied Fallout or SMT costumes. Names, creatures and art stay original.

**Camera.** Dramatic, punchy turn-based combat framing in the spirit of Nocturne: the active unit and the target read immediately, attacks land with a clear beat, and the default shot still keeps the grid, fire and water readable.

**Pipeline.** AI-assisted concept art and texture sheets feed a folder layout under `godot/assets/`. Final in-game assets are `.glb` meshes with painterly, weathered albedo/roughness sheets. Concept art lives beside the models it informs. See `docs/architecture.md` for paths and naming.

**Lighting and materials.** Directional sun, soft bloom, distance fog, and a disciplined texture filter (crisp unfiltered or lightly filtered, never muddy). Optional subtle vertex snap or dither is allowed if it serves the PS2 read. Avoid modern PBR clutter, heavy chromatic aberration, and noisy film grain that hides the grid.

**Elemental 3D VFX.** Each type needs a readable combat effect that also telegraphs terrain:

- **Bloom / grass:** spores, leaf bursts, tall-grass sway, cover shimmer.
- **Ember / fire:** ignition on tall grass, spreading flame, ash after burnout.
- **Tide / water:** jets, splash, steam when fire is put out.
- **Volt / lightning:** arcs that jump through a connected water body, including friendly fire.
- **Stone** and **Scrap:** chips, dust, metal sparks. Stone has no creature in the demo yet; still reserve the VFX slot.

VFX must show the same tiles and units the rules just changed. They never invent extra hits.

## Sophisticated Tactical UI & Front-End

The combat HUD is a tactile industrial/diegetic tactical RPG interface inspired by classic Fallout and New Vegas, with the crisp, high-impact energy of Nocturne's battle UI: sharp layout, readable type, metal-and-paper panels, punchy turn feedback, and no amateur browser-prototype look.

Required combat surfaces for Phase 1:

- **Turn-order timeline** along one edge, portraits in speed order, current actor marked, fainted units removed.
- **AP pips and spend preview.** Remaining AP as pips; hovering a walk or a move ghosts the pips that action would spend.
- **Hover telegraphing.** Hit chance, expected damage, type strength, heal amount, and terrain chains (ignite, spread risk, extinguish, water conduction, fire on the path) come only from the core preview calculator.
- **Unit cards.** Active unit and inspected unit: name, type, HP, AP, moves, weaknesses.
- **Diegetic readability.** Grid highlights, path ribbons, range rings and cover marks sit on the 3D arena. HUD panels frame the fight; they do not cover unit feet or burning tiles.

Keyboard and mouse remain first-class: click or arrows to aim, number keys for moves, confirm, cancel, end turn.

## Built so far

**TypeScript reference (playable).** One fight: you, Kilnip (Ember) and Filamoth (Volt) against a poacher with Bottlenewt (Tide), Sodger (Bloom) and Tinhorn (Scrap). Walking, attacking, healing, speed order and AP, with cost, hit chance and damage shown first. Tall grass gives cover and burns, fire spreads, Tide moves put it out, and Volt moves shock everyone in the same water. Six types, each strong against two others. No Stone creature exists yet. Enemies choose targets, use type advantages and avoid dangerous tiles. In 200 simulated fights, the AI playing your side won 27%.

**Godot 3D Combat Demo (this phase).** The same fight, playable from start to finish under `godot/`: 3D arena, sculpted props, tactical HUD, camera, elemental effects and sound. Walkable tiles and move range are always drawn, units carry health bars, and damage floats off whoever was hit. Waiting for the owner's verdict on the questions below. The creature models have no animation yet.

Not built: exploring, capturing and befriending, swapping creatures, companions, items, stats and perks, levels, dialogue, quests, saving, and finished 3D art.

## Build order

1. **3D Combat Demo.** Perfect the Godot 4 C# fight: same rules as the TypeScript test, 3D arena, tactical UI, camera, VFX and audio. Do not expand into the hub, regions, quests or factions until this fight is the one the owner wants to keep playing.
2. The hub and one full region with quests.
3. The remaining regions, the finale and the endings.

## Questions for the combat test

1. Does the player think about where to stand, or just walk up and attack?
2. Is protecting your own character tense or annoying?
3. Do fire and water change the player's plans?
4. Do the 3D silhouettes, camera and terrain VFX make positions and elemental chains readable at a glance?
5. Does the tactical HUD (timeline, AP pips, hover telegraph) feel like a finished tactics game rather than a prototype overlay?

## Still open

Names (including the ones used now), final types and stats, story details and music.

## Risks

- Creature art: 3D models and rigs are slower than code-drawn sprites. If the roster art slips, cut creatures before cutting combat readability.
- Scope: hub, regions, quests and factions wait until the 3D Combat Demo is solid. If the full game runs long, cut to 3 areas and 20 creatures first.
- Parallel work: rendering, UI, audio and input must stay behind the documented ports. If a team edits `Falloutmon.Core` to make a scene easier, the rules drift from the TypeScript reference.
