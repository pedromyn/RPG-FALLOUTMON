# The game

Real-time fights, avoidable monsters, catching, loot, a rival, a first village, a road through flooded fields, a drowned seaside town, a path up to the mountains, a railway town at its end and the soldiers' city where the demo ends. Open `action/action.tscn` and press F6.
The grid combat in `src/Core` is separate; only the type names and match-ups are the same.

Goal: get past Rook into the village, help Wenna with the spring, then follow the road past the tram station to the sea and free or beat the crab in chains. N on the title, in the pause (Esc) and in the bag starts a new game; the old save is kept as `save_before.json`.
On the way: a grove to the west and a scrapyard to the east with a chest each, and camps to rest at.
Rook lets you in whether you win or lose; winning gives you his axe. If you fall you wake up where you last rested with everything you had.
The game saves by itself. At the title, Enter goes on with your game and N starts a new one.

Catching: beat a monster, then press F once before it gets away. The number says how likely your line holds. One monster fights beside you at a time.

| | Keyboard and mouse | Gamepad |
|---|---|---|
| Move, look | WASD, mouse | sticks |
| Swing (three-hit combo) | left click or J | X |
| Heavy swing (hold to charge) | right click or K | Y |
| Dodge roll | Space | B |
| Dash; hold to sprint | Shift | RB |
| With full aura: aura mode, finishing blow | Z, B (or the side buttons of the mouse) | LT, RT |
| Sneak (toggle) | C or Ctrl | press left stick |
| Your monster's special move; joint attack on a broken guard | E | LB |
| The move a guardian taught you; pick the other | R, T | D-pad left, - |
| Catch, open, talk, go on, rest | F | A |
| Switch monster | 1 to 5, X for the next | D-pad right |
| Bag: monsters, weapon, outfit | I | Back |
| Drink a flask | Q | D-pad up |
| Eat | G | D-pad down |
| Lock on | Tab or middle click | press right stick |
| Pause, map, settings | Esc, M, O | Start, then choose |
| Light graphics, wake at camp | F2, R | in the settings, Y |

- `game.gd` runs everything in one `step(dt)`. Set `bot` to a function that returns an `intent` to play it from a script.
- `hero.gd` moves, dodges and swings. `partner.gd` is your team and the one that is out. `wild.gd` has the wild monsters: numbers in `KINDS`, senses in `_senses`, attacks at the bottom.
- `dex.gd` holds the content: match-ups, monsters, weapons and outfits. `rival.gd` is Rook. `bag.gd` is the bag, and Tamsin's screen.
- `village.gd` places the village, `quest.gd` has the quest and what people say, `guardian.gd` is Basinback, `pharnacle.gd` the lighthouse crab.
- `raid.gd` is the masked raiders' attack on the soldiers' camp, and `towers.gd` the apartment towers by the plaza.
- `aura.gd` is the aura meter, filled by dodges, combos, catches and knock-outs, and the mode you can spend it on. `duet.gd` is the joint attack with your monster.
- `moves.gd` holds the moves the guardians teach, `trim.gd` what is left out on weak computers, `capital.gd` the soldiers' city, `stationmaster.gd` whom you fight there, and `afar.gd` what makes the city light to draw.
- `people.gd` and `trainer.gd` are the trainers, `side.gd` the side quests and dens, `pack.gd` food, tonics and what monsters leave behind.
- `outskirts.gd` is what surrounds the village, `road.gd` the way to the sea `seaside.gd` the town there `hill.gd` the way up to the mountains and `railway.gd` the town there, with `mapinguard.gd`. Each builds an approved layout from `../showcase/` (`railtown.gd`, `village_more.gd`, `tideline.gd`, `seatown.gd`, `uphill.gd`) and adds what is solid, how high the ground is and where you can walk.
- `wild.gd`: `HP` and `BITE` at the top make every wild monster tougher or softer; the level of each one is set where `game.gd` places it.
- `check/` plays the whole game from a script and tests saving; see `AGENTS.md`.
- `world.gd` is the place, with its own simple collision. `fx.gd` holds warnings, trails and numbers. `hud.gd` draws the screen.
- Models, shaders and their licences: see `../showcase/README.md`.
