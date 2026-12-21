# Instructions for coding agents

Read `docs/design.md` before adding features. It records decisions the owner has already made; ask before changing one.

## Commands

- `npm install`, then `npm run dev` to play.
- `npm test` runs all tests. One file: `npx vitest run src/ai.test.ts`.
- `npm run build` type-checks and bundles. Vitest does not type-check, so run both before you commit.
- The owner is on Windows. Keep npm scripts free of Bash-only syntax.

## How the code fits together

- `src/battle.ts` holds the rules and must stay free of graphics, input and Phaser. `moveTo`, `attack` and `endTurn` change the `Battle` and return a list of events (`Ev[]`).
- `src/main.ts` plays those events back as animation. While it does, the battle state is already ahead of the screen, so take on-screen HP and positions from `views`, not from `b.units`.
- `preview()` is the only place hit chance and damage are worked out. The screen, the AI and `attack()` all use it, so what the player is told matches what happens.
- `src/ai.ts` does one thing per call (`aiStep`) and returns `null` when the unit is done.
- `src/data.ts` is the content. Map letters are explained above `MAP`.
- `src/sprites.ts` draws every sprite from shapes. A new creature needs an entry in `SPECIES` and a drawing in `PORTRAITS` under the same key.

## Conventions

- Add a test for each rule change in `src/battle.test.ts`, and pass a fixed `rng` so it is repeatable.
- `src/data.test.ts` simulates 200 fights and fails if either side wins almost every time. If a balance change breaks it, fix the balance, not the limits.
- In dev mode the running scene is available in the browser console as `scene`.
- Keep the build a single HTML file. Fonts load from Google Fonts; everything else is bundled.
- Creatures, names and art are original. Do not copy Pokémon or Fallout characters, names or assets.

## Sharing the repository

Several agents may work here. Check `git status` before you start, leave changes you did not make alone, use a branch for anything larger than a small fix, and commit in small steps.
