# Instructions for coding agents

Read `docs/design.md` and `docs/architecture.md` before adding features. They record decisions the owner has already made; ask before changing one.

The TypeScript prototype in `src/` is the playable rules reference. The Godot 4 C# migration lives under `godot/`. Phase 1 is the 3D Combat Demo only.

## Commands

TypeScript reference:

- `npm install`, then `npm run dev` to play.
- `npm test` runs all TypeScript tests. One file: `npx vitest run src/ai.test.ts`.
- `npm run build` type-checks and bundles. Vitest does not type-check, so run both before you commit TypeScript.
- The owner is on Windows. Keep npm scripts free of Bash-only syntax.

Godot / C#:

- `dotnet test godot/tests/Falloutmon.Core.Tests/Falloutmon.Core.Tests.csproj` runs the core rules, AI and terrain tests.
- `dotnet build godot/src/Core/Falloutmon.Core.csproj` builds the pure combat library.
- Open `godot/project.godot` in Godot 4.3+ (.NET) for the 3D project.

## How the code fits together

TypeScript reference (keep intact unless fixing the living demo):

- `src/battle.ts` holds the rules and must stay free of graphics, input and Phaser. `moveTo`, `attack` and `endTurn` change the `Battle` and return a list of events (`Ev[]`).
- `src/main.ts` plays those events back as animation. While it does, the battle state is already ahead of the screen, so take on-screen HP and positions from `views`, not from `b.units`.
- `preview()` is the only place hit chance and damage are worked out. The screen, the AI and `attack()` all use it, so what the player is told matches what happens.
- `src/ai.ts` does one thing per call (`aiStep`) and returns `null` when the unit is done.
- `src/data.ts` is the content. Map letters are explained above `MAP`.
- `src/sprites.ts` draws every sprite from shapes. A new creature needs an entry in `SPECIES` and a drawing in `PORTRAITS` under the same key.

Godot 4 C# (3D Combat Demo):

- `godot/src/Core` (`Falloutmon.Core`) is pure C# with zero Godot dependency. `CombatEngine.Apply` takes a command and returns an immutable snapshot plus domain events.
- `CombatQueries.Preview` is the only hit-chance and damage calculator. HUD, AI and `Attack` all use it.
- `TacticalAi.NextCommand` returns one command or `null` when the unit is done.
- Presentation adapters live in `godot/src/Godot` and implement `IPixelPort`, `IPulsePort`, `IStagePort`, `ISynthPort`. QA uses `IGlitchPort` and `godot/tests`.
- Do not edit another module's files. See the ownership table in `docs/architecture.md`.
- Asset keys match species keys. Models are `.glb` under `godot/assets/models/`.

## Conventions

- Add a TypeScript test for each reference rule change in `src/battle.test.ts`, and pass a fixed `rng` so it is repeatable.
- Add a C# test in `godot/tests/Falloutmon.Core.Tests` for each core rule change, with a fixed RNG.
- `src/data.test.ts` and the C# 200-fight simulation fail if either side wins almost every time. If a balance change breaks them, fix the balance, not the limits.
- In the TypeScript dev mode the running scene is available in the browser console as `scene`.
- Keep the TypeScript build a single HTML file. Fonts load from Google Fonts; everything else is bundled.
- Creatures, names and art are original. Do not copy Pokémon or Fallout characters, names or assets.
- 3D art follows the PS2-era direction in `docs/design.md`: sunlit overgrown ruins, weathered scrap, bold Nocturne-like creature silhouettes, punchy combat camera, low-to-mid-poly `.glb`, readable tactical HUD.

## Sharing the repository

Several agents may work here. Check `git status` before you start, leave changes you did not make alone, use a branch for anything larger than a small fix, and commit in small steps.
