# Real-time action test

A small meadow to try real-time fights and avoidable monsters. Open `action/action.tscn` and press F6.
It is a throwaway-friendly experiment: the grid combat and its rules in `src/Core` are not touched or used,
apart from the same type names and match-ups.

Goal: reach the rusted beacon at the north end and light it. It only catches when nothing is chasing you.

| | Keyboard and mouse | Gamepad |
|---|---|---|
| Move, look | WASD, mouse | sticks |
| Swing (three-hit combo) | left click or J | X |
| Heavy swing (hold to charge) | right click or K | Y |
| Dodge roll | Space | B |
| Sprint | Shift | RB |
| Sneak (toggle) | C or Ctrl | press left stick |
| Kilnip's big cinder | E | LB |
| Drink a flask | Q | D-pad up |
| Lock on | Tab or middle click | press right stick |
| Pause, faster graphics, play again | Esc, F2, R | -, -, Start |

- `game.gd` runs everything in one `step(dt)`. Set `bot` to a function that returns an `intent` to play it from a script.
- `hero.gd` moves, dodges and swings. `partner.gd` is Kilnip. `wild.gd` has the monsters: numbers in `KINDS`, senses in `_senses`, attacks at the bottom.
- `world.gd` is the place, with its own simple collision. `fx.gd` holds warnings, trails and numbers. `hud.gd` draws the screen.
- Models, shaders and their licences: see `../showcase/README.md`.
