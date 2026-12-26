# Architecture of the parked grid fight

> This describes only the turn-based C# fight in `godot/src/`, which is parked. The game is now the real-time demo in `godot/action/`: see `docs/design.md` and `AGENTS.md`. Where this file talks about phases, art direction or what comes next, those two win.

FALLOUTMON is moving from the TypeScript/Phaser prototype in `src/` to Godot 4 (.NET / C#) with 3D graphics. The TypeScript demo stays runnable as the rules reference. New work lives under `godot/`.

Phase 1 is the **3D Combat Demo** only. Hub, regions, quests and factions wait.

## Goals

- Keep every proven combat rule from `src/battle.ts`, `src/ai.ts` and `src/data.ts`.
- Let architecture/core, 3D rendering/VFX, input/camera/loop, scenes/UI/assets, audio, and QA work in parallel.
- Make combat a pure function: **command → domain engine → immutable state snapshot + domain events**.
- Keep Godot, rendering, audio and UI out of `Falloutmon.Core`.

## Module map

```
godot/
  project.godot                 Godot 4.3+ C# project (Forward+)
  Falloutmon.Godot.sln          Must share the assembly name or Godot will not build or export
  export_presets.cfg            Windows export
  Falloutmon.Godot.csproj       Editor entry; compiles src/Godot
  src/Core/                     Falloutmon.Core — pure .NET, zero Godot
  src/Godot/                    Godot adapters (pixel, pulse, stage, synth)
  tests/Falloutmon.Core.Tests/  Headless rules and AI tests (glitch)
  assets/                       Models, textures, concept art, VFX, UI, audio
  scenes/                       Godot scenes (stubs until presentation lands)
```

| Module | Codename | Owns | Must not |
|---|---|---|---|
| `Falloutmon.Core` | core | State, commands, events, grid/terrain, AP, types, preview, AI, ports | Reference Godot, scenes, assets |
| 3D Rendering & VFX | `pixel` | Arena meshes, lighting, fog, bloom, elemental VFX | Change combat results or preview math |
| Input / Camera / Turn pacing | `pulse` | Pointer, keyboard, orbit camera, playback timing | Apply rules locally |
| Scenes / UI / Asset manifest | `stage` | HUD, unit cards, timeline, `.glb` / texture manifest | Compute hit chance or damage |
| 3D / Adaptive audio | `synth` | Spatial cues, UI ticks, combat stingers | Drive game state |
| QA / Headless simulation | `glitch` | Core tests, 200-fight sims, replay | Patch balance limits to make a sim pass |

Each presentation module talks to core only through the ports in `Falloutmon.Core.Ports` and the immutable `CombatState` snapshot.

## Global state flow

```
player or AI intent
        │
        ▼
 CombatCommand          MoveTo | Attack | EndTurn
        │
        ▼
 CombatEngine.Apply     pure reducer; input snapshot is not mutated
        │
        ├── CombatState     next immutable snapshot
        └── CombatEvent[]   step, attack, hit, heal, miss, faint, tile, round, turn, end
        │
        ▼
 adapters play events against the previous on-screen view
```

Rules:

1. Only `CombatEngine.Apply` changes combat state.
2. `CombatQueries.Preview` is the only place hit chance and damage are worked out. The HUD, the AI and `Attack` all use it.
3. While events play back, the snapshot is already ahead of the screen. On-screen HP and positions come from the view, not from the latest snapshot. `ArenaView` is the playback clock: it raises `EventStarted` for each event, which drives sound and camera, and the HUD and input wait while `Playing` is true.
4. `TacticalAi.NextCommand` returns one command or `null` when the unit is done, matching `aiStep` in the prototype.
5. Queries (`Reachable`, `Targets`, `Preview`, `HasLos`) never mutate state.

The TypeScript prototype mutated a `Battle` object in place. The C# core keeps the same outcomes and uses snapshots so adapters can hold the previous state while animating.

## Core library (`godot/src/Core`)

`Falloutmon.Core.csproj` targets `net8.0` and has no Godot package reference.

| Area | Types |
|---|---|
| Content | `CombatData` — species, map letters, starting placements (ported from `src/data.ts`) |
| State | `CombatState`, `Unit`, `Tile`, `Move`, `Species`, `Pos` |
| Commands | `MoveToCommand`, `AttackCommand`, `EndTurnCommand` |
| Events | `CombatEvent` records matching the prototype `Ev` list |
| Rules | `CombatQueries` — reachable tiles, line of sight, targets, preview, type multiplier |
| Engine | `CombatEngine.CreateBattle`, `CombatEngine.Apply` |
| AI | `TacticalAi.NextCommand` |
| HUD read model | `CombatQueries.Telegraph` — AP spend, hits, terrain notes for hover |
| Ports | `IPixelPort`, `IPulsePort`, `IStagePort`, `ISynthPort`, `IGlitchPort` |

Combat constants match the prototype: fire damage 6, fire lasts 2 rounds, tall grass cover −25 accuracy, water costs 2 AP unless Tide, Ember ignores fire, type multiplier 1.5 / 0.5 / 1.

Map letters: `.` grass, `,` path, `"` tall grass, `~` water, `T` tree, `R` ruin. Ash appears only after fire burns out.

## Boundary ports

All ports live in `Falloutmon.Core.Ports`. Adapters implement them. Core never calls Godot.

### `IPixelPort` — 3D rendering and VFX (`pixel`)

Receives a snapshot plus the events to play. Draws the diorama arena, units, fire, water and elemental VFX. Does not decide hits.

### `IPulsePort` — input, camera, turn pacing (`pulse`)

Turns pointer and keyboard into commands. Owns orbit/framing and how long each event holds the screen. Asks core for reachable tiles and targets; never invents a legal move.

### `IStagePort` — scenes, UI, asset manifest (`stage`)

Binds the tactical HUD to a `HudSnapshot` / `Telegraph`. Resolves creature keys to `.glb` and portrait paths through `AssetManifest`. Does not compute damage.

### `ISynthPort` — 3D and adaptive audio (`synth`)

Plays a cue per domain event and sets arena ambience from terrain (water, fire, wind). Mix follows the snapshot; it does not apply damage.

### `IGlitchPort` — QA and headless simulation (`glitch`)

Runs seeded fights with `TacticalAi` on both sides. Used by tests and later by a Godot headless runner. Balance changes must keep the 200-fight win band; fix the fight, not the limits.

Godot adapter stubs sit in `godot/src/Godot/`:

| Port | Stub |
|---|---|
| `IPixelPort` | `src/Godot/Arena/ArenaView.cs` |
| `IPulsePort` | `src/Godot/Input/BattleInput.cs` |
| `IStagePort` | `src/Godot/Ui/CombatHud.cs` |
| `ISynthPort` | `src/Godot/Audio/CombatAudio.cs` |
| `IGlitchPort` | `src/Godot/Sim/HeadlessSim.cs` |

`CombatSession` wires a core battle to those ports. Stubs may no-op until the presentation teams fill them in.

## File ownership

Do not edit another module's files. If a contract is missing, add it in `Falloutmon.Core` in a core-owned change, then consume it.

| Path | Owner |
|---|---|
| `godot/src/Core/**` | core |
| `godot/src/Godot/Arena/**`, `godot/assets/models/**`, `godot/assets/textures/**`, `godot/assets/vfx/**` | pixel |
| `godot/src/Godot/Input/**` | pulse |
| `godot/src/Godot/Ui/**`, `godot/scenes/**`, `godot/assets/ui/**`, `godot/assets/manifest/**` | stage |
| `godot/src/Godot/Audio/**`, `godot/assets/audio/**` | synth |
| `godot/tests/**`, `godot/src/Godot/Sim/**` | glitch |
| `godot/assets/concept/**` | pixel, with stage for UI concepts |
| `src/**` TypeScript prototype | reference only; change only to fix the living demo |

## Rendering, shaders and 3D presentation

These guidelines bind `pixel` and `stage`. They are art direction, not a license to put rule logic in shaders.

**References.** Arena atmosphere follows *Shadow of the Colossus* (sunlit overgrown ruins, bloom, fog). Props and grit follow *Fallout: New Vegas* and classic Fallout. Creature form and combat punch follow *Shin Megami Tensei III: Nocturne*: bold silhouettes, sharp-contrast shading, dramatic turn framing, high-impact UI energy. Copy none of those games' characters, names or assets.

**Meshes.** Stylized low-to-mid-poly `.glb`. Strong silhouettes at the tactical camera. Feet planted on the tile centre. Collision and picking use the combat grid, not mesh bounds.

**Textures.** Crisp painterly / weathered sheets. Prefer a consistent texel density. Filter mode is a project-wide choice: unfiltered for a hard PS2 read, or light filtering if edges crawl. Do not mix noisy photogrammetry with painted props.

**Shading.** Sharp contrast on creatures so forms read like Nocturne monsters: clear light/shadow masses, limited muddy midtones, no soft photoreal wrap that dissolves the silhouette.

**Lighting.** One directional sun, soft bloom, distance fog. Weathered stone, moss, rusted scrap, industrial ruin props. Atmospheric perspective should separate the arena from the far ruins without hiding tile state.

**PS2 discipline.** Optional subtle vertex snap or dither if it helps the era read. No heavy chromatic aberration, no film grain that dirties the grid, no depth-of-field that blurs the active unit.

**Arena readability.** Tall grass, fire, ash, water, trees and ruins must be identifiable from the default camera. Burning tiles and conducting water need a persistent state, not only a one-shot VFX.

**Shaders.** Terrain state (fire remaining, ash, wet) is driven by the snapshot. Shaders may animate; they may not spread fire or apply damage.

**Camera.** Dramatic turn-based framing: default three-quarter shot, punch-in on the active unit and target when a command resolves, then return to a grid-readable view. Keep the whole 16×11 demo grid readable between beats. `pulse` owns camera input and pacing; `pixel` owns the rig nodes.

**UI energy.** `stage` draws a crisp, high-impact tactical HUD: timeline, AP pips, hover telegraph, unit cards. Fallout tactile craft plus Nocturne battle punch. No prototype browser chrome.

Godot renderer: Forward+ for the desktop 3D Combat Demo. Mobile remains a later export concern.

## Asset conventions

All Godot-era assets live under `godot/assets/`.

```
godot/assets/
  concept/          AI-assisted concept art and paintovers (png/webp)
    creatures/
    characters/
    arenas/
    ui/
  models/
    creatures/      <key>.glb     e.g. kilnip.glb
    characters/     you.glb, poacher.glb
    arenas/         tiles, ruins, scrap props
    props/
  textures/
    creatures/      <key>_albedo.png, <key>_orm.png
    arenas/
    ui/
  vfx/
    ember/  tide/  bloom/  volt/  stone/  scrap/
  ui/
    hud/  icons/  fonts/
  audio/
    combat/  ui/  ambience/
  manifest/
    assets.json     key → model, textures, portrait, vfx
```

Rules:

- Creature and character keys match `CombatData` / TypeScript `SPECIES` keys: `you`, `kilnip`, `filamoth`, `poacher`, `bottlenewt`, `sodger`, `tinhorn`.
- Models are `.glb`, Y-up, metres, origin at the feet.
- One creature folder may hold concept, mesh and textures; the manifest is the only lookup `stage` and `pixel` share.
- Do not copy Pokémon or Fallout characters, names, logos or assets.
- Placeholder boxes are allowed until a `.glb` exists. The key still has to match.

## TypeScript reference

`src/battle.ts`, `src/ai.ts`, `src/data.ts` and the Vitest suite remain the playable proof of the rules. When C# and TypeScript disagree, the TypeScript tests and this document's constants win until the owner changes a rule.

Run the reference demo with `npm install`, `npm run dev`, `npm test`, `npm run build`.

## Godot / .NET commands

From `godot/`:

- `dotnet test tests/Falloutmon.Core.Tests/Falloutmon.Core.Tests.csproj` — core rules, AI and terrain.
- `dotnet build src/Core/Falloutmon.Core.csproj` — core library only.
- Open `godot/project.godot` in Godot 4.3+ (.NET) to run the editor project.
- `godot --headless --path . --export-release Windows` writes `build/windows/Falloutmon.exe` (needs the 4.3 .NET export templates).

The owner is on Windows. Keep npm scripts free of Bash-only syntax. `dotnet` commands above are the same on Windows.

## What this phase does not include

Full 3D mesh production, shader graphs, audio synthesis, and finished UI scenes. Those teams implement against the ports after this scaffold lands.
