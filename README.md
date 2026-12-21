# RPG Falloutmon

A turn-based creature RPG for the desktop browser: DS-style pixel art, Fallout-style action points on a square grid. Right now it is one playable combat test.

## Run it

You need [Node.js](https://nodejs.org) 22.12 or newer (22, 24 or 26).

```
npm install
npm run dev
```

Open the address that `npm run dev` prints.

| Command | What it does |
|---|---|
| `npm run dev` | Runs the game and reloads it when files change |
| `npm test` | Checks the rules, the enemy AI and the balance |
| `npm run build` | Type-checks, then writes the whole game to one file, `dist/index.html` |

To also print how often the AI wins when it plays your side, set `SIM` first. PowerShell: `$env:SIM=1; npm test`. Bash: `SIM=1 npm test`.

## Find your way around

- `src/data.ts`: creatures, moves, the map and starting positions. Start here to change content.
- `src/battle.ts`: the combat rules.
- `src/ai.ts`: enemy behaviour.
- `src/sprites.ts`: all art, drawn in code.
- `src/main.ts` and `index.html`: the screen, input and animation.
- `docs/design.md`: what the full game should be, what is decided and what comes next.
- `AGENTS.md`: instructions for coding agents.
