# RPG Falloutmon

A turn-based creature RPG. Combat is a square grid with Fallout-style action points, six original types, and terrain that burns, conducts and covers.

The **TypeScript/Phaser prototype** in `src/` is the playable rules reference (2D). The **Godot 4 (.NET / C#) 3D Combat Demo** is being built under `godot/`. Phase 1 perfects that 3D fight before the hub, regions, quests and factions.

## Play the TypeScript reference

You need [Node.js](https://nodejs.org) 22.12 or newer (22, 24 or 26).

```
npm install
npm run dev
```

Open the address that `npm run dev` prints.

| Command | What it does |
|---|---|
| `npm run dev` | Runs the 2D reference fight and reloads it when files change |
| `npm test` | Checks the TypeScript rules, the enemy AI and the balance |
| `npm run build` | Type-checks, then writes the whole reference game to one file, `dist/index.html` |

To also print how often the AI wins when it plays your side, set `SIM` first. PowerShell: `$env:SIM=1; npm test`. Bash: `SIM=1 npm test`.

## Godot 4 C# core

You need the [.NET 8 SDK](https://dotnet.microsoft.com/download) and, for the editor, Godot 4.3+ with .NET.

```
dotnet test godot/tests/Falloutmon.Core.Tests/Falloutmon.Core.Tests.csproj
```

Open `godot/project.godot` in Godot 4.3+ (.NET) to load the 3D project. Presentation adapters are stubs until the arena, HUD, camera and audio land.

## Find your way around

- `src/data.ts`, `src/battle.ts`, `src/ai.ts`: reference content, rules and AI.
- `src/sprites.ts`, `src/main.ts`, `index.html`: the 2D reference screen.
- `godot/src/Core`: pure C# combat state, commands, events, preview and AI.
- `godot/src/Godot`: adapter stubs for rendering, input, UI and audio.
- `docs/design.md`: what the full game should be, art direction, and what comes next.
- `docs/architecture.md`: module boundaries for parallel work.
- `AGENTS.md`: instructions for coding agents.
