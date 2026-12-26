# RPG Falloutmon

A real-time action RPG about catching creatures in a world grown over old ruins. You can fight, catch, sneak past or avoid what lives there, and one monster fights beside you.

The game is the Godot demo in `godot/action/`, developed on the `action-prototype` branch. The earlier turn-based grid fight, in 2D (`src/`) and 3D (`godot/src/`), is kept but no longer developed.

## Play the demo

You need Godot 4.3 with .NET.

1. Open `godot/project.godot` in Godot and let it import the assets.
2. Open `action/action.tscn` and press F6. F5 starts the older grid fight.

The controls are in `godot/action/README.md`.

## The older 2D grid fight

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

## The older 3D grid fight

You need the [.NET 8 SDK](https://dotnet.microsoft.com/download) and, for the editor, Godot 4.3+ with .NET.

```
dotnet test godot/tests/Falloutmon.Core.Tests/Falloutmon.Core.Tests.csproj
```

Open `godot/project.godot` in Godot 4.3 (.NET) and press F5 to play it.

## Find your way around

- `docs/design.md`: what is built, decided, waiting for approval and open.
- `AGENTS.md`: instructions for coding agents, including how several can work at once.
- `godot/action/`: the game. `godot/showcase/`: its characters, monsters and shaders. `tools/sculpt/`: the scripts that make the models.
- `docs/architecture.md`: how the older 3D grid fight is built.
