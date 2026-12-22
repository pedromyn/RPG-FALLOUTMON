# Real-time action test

A small world to try real-time fights, avoidable monsters, catching, loot and a rival. Open `action/action.tscn` and press F6.
It is a throwaway-friendly experiment: the grid combat and its rules in `src/Core` are not touched or used,
apart from the same type names and match-ups.

Goal: reach the rusted beacon at the north end of the plaza and light it. It only catches when nothing is chasing you.
On the way: a grove to the west and a scrapyard to the east with a chest each, two camps to rest at, and Rook, a rival who waits in the plaza.
The duel is optional and gives you a third weapon. If you fall you wake up at the last camp with everything you had.

Catching: bring a monster below 40% health, then hold F close to it until the ring fills. One monster fights beside you at a time.

| | Keyboard and mouse | Gamepad |
|---|---|---|
| Move, look | WASD, mouse | sticks |
| Swing (three-hit combo) | left click or J | X |
| Heavy swing (hold to charge) | right click or K | Y |
| Dodge roll | Space | B |
| Sprint | Shift | RB |
| Sneak (toggle) | C or Ctrl | press left stick |
| Your monster's special move | E | LB |
| Catch (hold), open, talk, rest | F | A |
| Switch monster | 1 to 5, X for the next | D-pad right |
| Bag: monsters, weapon, outfit | I | Back |
| Drink a flask | Q | D-pad up |
| Lock on | Tab or middle click | press right stick |
| Pause, faster graphics, wake at camp | Esc, F2, R | -, -, Start |

- `game.gd` runs everything in one `step(dt)`. Set `bot` to a function that returns an `intent` to play it from a script.
- `hero.gd` moves, dodges and swings. `partner.gd` is your team and the one that is out. `wild.gd` has the wild monsters: numbers in `KINDS`, senses in `_senses`, attacks at the bottom.
- `dex.gd` holds the content: match-ups, monsters, weapons and outfits. `rival.gd` is Rook. `bag.gd` is the bag screen.
- `world.gd` is the place, with its own simple collision. `fx.gd` holds warnings, trails and numbers. `hud.gd` draws the screen.
- Models, shaders and their licences: see `../showcase/README.md`.
