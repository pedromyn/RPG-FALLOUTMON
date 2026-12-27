# Instructions for coding agents

This is a real-time, creature-catching action RPG in Godot 4.3. Several agents work on it at the same time, so read "Working beside other agents" before you edit anything.

Read `docs/design.md` first. It separates what is built, decided, waiting for approval and open. Do not change a decision or settle an open question yourself; ask the owner.

## Which code is the game

| Path | What it is | Status |
|---|---|---|
| `godot/action/` | The real-time demo, in GDScript | **The game. Active** |
| `godot/showcase/` | Characters, monsters, animation and shaders the demo uses | Active |
| `tools/sculpt/` | Python scripts that generate the models | Active |
| `godot/assets/audio/` | Sounds. The demo and the grid fight both use them | Active |
| `godot/src/`, `godot/scenes/`, `godot/tests/`, rest of `godot/assets/` | Turn-based 3D grid fight, in C# | Parked |
| `src/`, `index.html` | The same grid fight in 2D, in TypeScript | Parked |

Parked means: keep it working, add nothing unless the owner asks. `docs/architecture.md` describes only the C# grid fight.

**Use the `action-prototype` branch, not `main`.** `main` is older and has no `godot/action/`.

## Working beside other agents

The agent building the demo works on `action-prototype` and is changing most files in the first row below. As of 22 December 2026:

| Area | Can you take it? |
|---|---|
| `godot/action/`, `godot/showcase/`, `tools/sculpt/` | **No**, unless the owner gives you that specific task. The next part of the game is built there |
| `docs/design.md`, `AGENTS.md`, `CLAUDE.md`, `README.md` | Only to correct something your own change made untrue |
| `godot/assets/audio/`: new sounds and music | Yes. Add new files; wiring them into the demo touches `godot/action/`, so say in your summary what should play when |
| Written content: quest ideas, dialogue, monster concepts | Yes, as new files in `docs/ideas/`. Mark them as proposals |
| The parked grid fights | Yes, for bug fixes the owner asked for |

If your task needs a file from a "No" row, stop and tell the owner which file and why. Do not make a second copy of it to work around this.

Steps for every task:

1. Run `git fetch`, then `git status`. If there are changes you did not make, leave them alone and use a separate worktree.
2. Branch from the latest `origin/action-prototype`. Put your name first: `grok/village-music`.
3. If another agent uses the same computer, work in your own folder: `git worktree add ../rpg-falloutmon-grok -b grok/village-music origin/action-prototype`. Two agents in one folder will overwrite each other.
4. Make small commits, limited to your task. Do not reformat, rename or tidy other code.
5. Before you finish, fetch again and rebase your own branch on `origin/action-prototype`. If a conflict is in code you did not write, stop and ask.
6. Push your branch and tell the owner what changed, what you ran and what you did not check. Do not push to `main`, and never force-push a branch that is not yours. Only Claude pushes to `action-prototype`: when a task is finished, it merges the newest `action-prototype`, runs the checks and moves the branch forward (owner, 26 December 2026).

## Commands

Run these from the repository root. `godot` stands for your Godot **4.3 .NET** executable; it may not be on the PATH. Do not commit files that a newer Godot version converted.

The demo:

- `godot --headless --path godot --import` imports the assets. Needed once after cloning and after adding assets. It takes about a minute.
- `godot --path godot res://action/action.tscn` plays the demo. In the editor, open `action/action.tscn` and press F6. **F5 starts the parked grid fight instead.**
- `godot --headless --path godot res://action/action.tscn --quit-after 120` is a quick check that the scripts load and run. Look for `SCRIPT ERROR` or `Parse Error`. Repeated `Parameter "m" is null` errors are normal without a screen.

- `godot --headless --path godot --script action/check/play.gd -- ending=calmed` plays the whole game with a scripted player. The endings are `calmed`, `caught` and `beaten`. `sea=freed` or `sea=beaten` chooses how the seaside ends. `from=gate` skips to the village, `from=tram` plays only the side quest at the station and the ride to the bridge, `from=sea` to the road to the sea, `from=hill` plays only the way up to the mountains, `from=city` only the soldiers' city, and `from=town` only the mountain town (`rail=kindled` or `rail=beaten`); from the start it can take two minutes. Look for `WON`.
- `godot --headless --path godot --script action/check/save.gd` saves and loads a game for each ending.

- `godot --headless --path godot --script action/check/side.gd` tries every side quest, trainer, den, chest and item, and saves them. It ends with the number of failed checks.
- `godot --headless --path godot --script action/check/bouts.gd -- only=nilo_ruins runs=3 skill=0.65` lets the scripted player battle the trainers, to balance them. Leave out `only` for all of them, which takes some minutes.

- `godot --path godot --script action/check/look.gd -- out=before` takes the same pictures of five places each time and counts triangles, to compare the look before and after a change. `light=1` shows the light mode. It needs a screen.
- `godot --path godot --script action/check/strokes.gd -- out=C:/pictures/fight` takes pictures of a fight step by step: a cut, two blades that meet, and the blows of monsters. `only=cut,clash,beasts` picks a part, `who=sodger` a monster, `light=1` shows the light mode. Without a screen it only tries whether the monsters' blows hit before them and not behind.
- `godot --path godot --script action/check/icons.gd` draws the monsters' small pictures again (`godot/action/icons/`). Run it after a monster's model changed. It needs a screen.

- `godot --headless --path godot --script action/check/aura.gd` tries the aura meter. With a screen, add `-- out=C:/pictures/aura` for pictures.
- `godot --headless --path godot --script action/check/giant.gd -- skill=0.6 seed=1 runs=2` lets the scripted player fight Ladeira, the first giant; `who=vao` the second; `city=salvador` in its city. The other eight need a city: `who=penumbra city=castle`, with a team of the level of that place. For the last fights use `who=alfim`, `pranto` or `ocaso` with `city=temple`. You reach those fights from the title with B and G; nothing of them is saved.
- `godot --headless --path godot --script action/check/gifts.gd` tries the six moves that the beings of the two stories leave you. Their fights: `check/giant.gd -- who=olvido city=temple`, and so `afa`, `yh`, `alvor`, `oco`, `depois`, `zenite` and `sachi`.
- `godot --headless --path godot --script action/check/tricks.gd` tries every attack and special of the nine workers and the seventeen city monsters of Act 2. Add `-- only=wild`, `only=help` (the nine), `only=city`, `only=cityhelp` (the seventeen, Atrilebre and Lunaleia) `only=yard` or `only=ranks` (the grunts of the three factions) for a part.
- `godot --headless --path godot --script action/check/mercy.gd` walks through the city of Mercy (`only=walk`: which places you can reach and how high the steps are) and tries what is in it (`only=rest`, `only=post` for the Restorers' post).
- `godot --headless --path godot --script action/check/fellows.gd -- only=cael skill=0.65` lets the scripted player battle a trainer of Act 2. Leave out `only` for all eight. It ends with the number of failed checks.
- `godot --headless --path godot --script action/check/journey.gd -- only=salvador,castle` walks through places of the journey and tries chests, a fight and going on. Leave out `only` for all of them. With a screen, `out=C:/pictures` takes pictures and counts triangles, `light=1` in the light mode.
- `godot --headless --path godot --script action/check/world.gd` tries that the game is one whole: out of the dome, saved in a city, loaded there, back home. `giants=all` tries the giants in their cities, `walk=salvador,kyoto` lets a scripted player walk through places and prints who attacked it.
- `godot --headless --path godot --script action/check/lost.gd -- only=calls` goes through the side quest of the lost brother; `sleeps` and `gone` are its other ends. Leave out `only` for all three, which takes some minutes.
- `godot --headless --path godot --script action/check/court.gd -- only=svalbard` tries the square of a faction leader and each of its attacks (`svalbard` the Champion, `severity` the General, `cairo` the Archmage). `fight=cairo runs=1 seed=11 skill=0.65` lets the scripted player fight. With a screen, `out=C:/pictures/court` takes pictures, `light=1` in the light mode.
- `godot --headless --path godot --script action/check/sound.gd` tries which music plays where and that every monster has its voices.
- `godot --headless --path godot --script action/check/opening.gd -- part=day` plays the opening up to the Seed, `part=guard` fights Garredoma (`runs=3 skill=0.65` to balance it), `part=night` the way home and the banishment, and saves and loads in between. It ends with the number of failed checks. With a screen, `out=C:/pictures` takes pictures.
- `godot --headless --path godot --script action/check/words.gd` lists every text that has no Portuguese yet. Run it after you added any. With `words=1` after the `--`, every other script in `check/` also prints what it drew without a translation.
- `godot --headless --path godot --script action/check/desk.gd` tries the pause, the settings and the map with keys and clicks; `part=journey places=all` opens the map in every city and way. With a screen, `out=C:/pictures/desk` takes pictures.
- `godot --headless --path godot --script action/check/maps.gd` draws the ground of the places before the journey again for the map.
- `godot --headless --path godot --script action/check/tree.gd` tries the Tree of skills, its ten spells, what the factions think of you, the two stories beside the journey (`vows`, `fires`), the last fight before an ending (`boss`) and the five endings. `-- only=skills`, `spells`, `screen` or `ends` runs a part; with a screen, `out=C:/pictures/tree` takes pictures.
- `godot --headless --path godot --script action/check/arms.gd` tries what each axe, magic weapon and Act 2 weapon does and prints its damage. `-- only=act1`, `only=act2` or `only=tricks` runs a part of it, so that you can run them side by side.

These show that the game can be finished, not that it is fun or looks right. Do not claim that you played a change if you only ran them.

The parked fights:

- `dotnet test godot/tests/Falloutmon.Core.Tests/Falloutmon.Core.Tests.csproj` needs the .NET 8 SDK.
- `npm install`, then `npm test`, `npm run build` and `npm run dev`. Vitest does not check types, so run the build as well.

The owner is on Windows. Keep npm scripts and instructions free of Bash-only syntax.

## How the demo fits together

- `game.gd` owns the world and runs everything from one `step(dt)`: input, hero, partner, wild monsters, shots, camera. It also holds the duel, chests, camps and winning or losing.
- Input becomes an `intent` dictionary once per step. The hero reads the intent, never the keyboard. To play from a script, set `game.bot` to a function that takes the game and returns an intent, set `game.started` to true, turn off its own loop with `set_process(false)`, and call `step(dt)`.
- `dex.gd` is the content the player reads about: type chart, monsters, specials, weapons, outfits. Wild monsters' health, speed and range are in `KINDS` in `wild.gd`.
- `quest.gd` holds the village's quest, what everyone says and the goal shown on screen. `guardian.gd` is the quest's monster, a wild monster with its own attacks. `pharnacle.gd` is the crab of the seaside. `soldier.gd` is the body of the soldiers and the masked raiders, who are wild monsters to `wild.gd`. `raid.gd` is the raiders' attack on the soldiers' camp: those in it have a `band`, fight their `foe` or you, and `game.after_you(w)` tells whether one fights you. It also keeps what each side thinks of you (`trust`). `village.gd` places the village, its people and the gate, `outskirts.gd` what lies around it, `towers.gd` the apartment towers by the plaza, `road.gd` the way to the sea, `seaside.gd` the drowned town, `hill.gd` the way up to the mountains, and `railway.gd` the mountain town behind the tunnel. That town lies far from everything (z above 450), is built when you first go there, and has its own `height`; `mapinguard.gd` is its guardian. `game.travel` moves you while the screen is dark.
- Whom an enemy goes after is `foe` (empty means you); `wild._pick` chooses it and `game.targets(w)` says whom its blows can hit. Your monster is a target too, so it answers `alive`, `knock`, `position` and `velocity`. A beaten monster is in the state `down` until your line holds, breaks, or its time is up. Call `game.impact` when a blow of the player lands.
- `people.gd` lists the trainers (look, place, team, prize, lines) and `trainer.gd` runs a battle, in which the trainer is a wild one as well (`fighter`); `game.bout` is the trainer you battle now. Their monsters are ordinary wild ones with `trainer` set. `side.gd` holds the side quests and the dens for swapping monsters: a new town adds its den to `DENS` and its quest to `QUESTS`. `station.gd` is the side quest at the tram station behind the spring, with its fight of three sides (its monsters have a `band` that `raid.gd` passes on to it) and what lies at the end of the bridge. `pack.gd` holds food, tonics and what monsters leave behind.
- `fellows.gd` is the test field of the eight trainers of Act 2 (T on the title; V goes on to the other four). They are `ACT2` in `people.gd`, without a place, because the roads of Act 2 are not built. To put one into the world, give the entry `at` and `turn` and call `game._place_trainer`. Models: `tools/sculpt/act2_trainers.py`.
- Chests, camps and trainers are saved by number or name. Add new chests and camps at the end of their lists.
- Saving is at the bottom of `game.gd` (`save`, `_load`). Anything new that must last goes into both, and into `check/save.gd`. Nothing is saved while `bot` is set.
- `trim.gd` keeps the game light: models of figures far away leave the video memory, and the light mode (F2; by itself on weak graphics and always with OpenGL) draws less. How far you see is `world.sight`; nothing is drawn beyond it, and the fog ends there. The owner's laptop is weak: before adding a place or figures, compare `RenderingServer.get_rendering_info` with what it was. The densest view should stay under 6 million triangles in full and 1 million in the light mode.
- `aura.gd` is the aura meter and aura mode. Call `game.aura.gain()` or `lose()` for anything stylish or clumsy; `might()` and `luck()` are what it multiplies weapon damage and catching by.
- `arms.gd` holds what the axes and magic weapons do beyond a plain swing; `hero.gd` asks it at each swing. The numbers are in `Dex.WEAPONS`; one with a `cost` is magic. Models: `tools/sculpt/arms.py`.
- `styles.gd` holds the ten Act 2 weapons: the swings of each (`ALL`), the way the arms go in them (`PATHS`) and what they do beyond cutting. `arms.gd` passes the hero's questions on to it, so a new weapon of this kind needs an entry there, in `Dex.WEAPONS` and in `Person.ACT2`, and no change in `hero.gd`. `showcase/hands.gd` bends the arms to where a swing wants them, `showcase/held.gd` is the weapon in the hands (string, arrow, chain and ball too) and loads only the one in use. Models: `tools/sculpt/arms_act2.py`. They lie on a rack at the village gate (`village.RACK`) until the towns of Act 2 are built.
- `tricks.gd` holds how the nine workers of Act 2 fight, against you and beside you, and what their attacks leave behind (poison, puddles, small lobsters, hats, your copy). `wild.gd` and `partner.gd` hand over to it for the species in `Tricks.ALL`. `city_tricks.gd`, its child, does the same for the seventeen monsters of the four Act 2 cities and for the first two of the game, Atrilebre and Lunaleia. It also holds the two omens, Uníssono and Alvorada, whose looks and movement are in `showcase/omens.gd`. `yard.gd` is the field where you try them (V on the title, V again for the next city); it stands in for `game.giant` and answers the same calls.
- `vows.gd` holds the two stories beside the journey that open an ending each: the Knot with Alvor ("Make something new") and the five fires with Sachi ("Destroy everything"). What becomes of a beaten faction leader is chosen in `grove.gd` (`judge`), kept in `vows.judged` and asked for by `court.gd`; for older saves `tree.gd` asks. Leaders must stay optional. The eight fights of the two stories are in `BOSSES`: add one to `game.Giants` under that key and it is fought from then on, in the city you came from; `game.giant_down` hands it to `vows.felled`. While a key is missing the fight counts as won. **The last boss before an ending goes into `BOSS` in `ending.gd`**, as its key of `game.Giants`: the fight starts in the impossible city by itself, and its `game.giant_down()` leads on to the ending.
- `moves.gd` holds the moves the guardians teach. Which ones you know follows from `quest.ending` and `quest.sea_ending`.
- `tree.gd` is the hero's magic, the Tree of skills (H): the points, the 36 skills (`SKILLS`), what became of each aspect (`fates`), what each side thinks of you (`stands`) and which endings are open. `grove.gd` draws its screen and the two choices. **A new giant in a city needs a line in `GIANTS`**: once it is in `Journey.settled`, the player is asked by itself whether to plant or destroy its aspect, and its branch opens. For an aspect without a giant call `game.tree.ask("malkuth", then)`. `game.tree.sway("restorers", 1)` changes trust. A quest or boss that should give points needs an entry in `DEEDS`. Fights tried from the title teach nothing (`testing`).
- `spells.gd` holds what the ten spells of the Tree do; their names, waits and costs are in `Moves.ALL`, because they share the guardians' button. `ending.gd` shows the five endings at the end of the last place of the journey, and puts you back before the choice afterwards.
- `capital.gd` is the soldiers' city, the end of the demo, built when you first ride there. `stationmaster.gd` is who you fight in it, and `finale.gd` the scene after him, in which the dome breaks. `quest.settled()` says which guardians are settled; the gate's clocks and doors follow from it.
- `afar.gd` makes a town light to draw: beyond some metres all its parts become one mesh for each piece of the town. It needs its parts as MultiMeshes in square cells. The soldiers' city and Mercy use it.
- `willow.gd` is the city of Mercy as a place in the game (x below -1600), made from the design scene `showcase/willow_town.gd`: several floors above each other, so your height says where you stand. `mercy.gd` is the visit from the title (M), built on `yard.gd`: wild monsters, light drops, chests and the exchange. Nothing of it is saved, and it has no place in the story yet.
- `hero.gd`, `partner.gd`, `wild.gd` and `rival.gd` are small state machines with a `state` and a `timer`. The rival is in `game.wilds` too, so he must answer the same calls as a wild monster (`alive`, `fighting`, `catchable`, `hurt` and so on).
- `world.gd` places the scenery from tables and does its own collision through `settle`, `clear` and `on_land`. It does not use Godot physics, so adding a physics body does nothing. `settle` also sets the height: 0 almost everywhere, the land in `road.gd`, boardwalks and rooftops in `seaside.gd`, the treehouse in `outskirts.gd`, the old railway bridge in `road.gd`, the slopes in `hill.gd`, and several floors above each other in `towers.gd`, where your height says which floor you are on (warnings in `fx.gd` and shots follow the ground there).
- `opening.gd` is how a new game begins: the hero's village, the greenhouses, the Seed and the banishment. It is built on `yard.gd` and, like the journey, stands in for `game.giant` while `game.abroad` is true. `Opening.chapter` says how far you are (`home`, `told`, `greens`, `night`, `judged`, `done`) and is saved under `opening`; an older save without it counts as done. Its three places are `Places.FIRST`, their scenes `showcase/home_town.gd`, `home_night.gd` and `green_town.gd`; walkable ground comes from `check/ground.gd` like that of the cities. `game.begin(true)` skips the opening and starts in the ruins; the scripts in `check/` use it. `tree.before_seed()` keeps the Tree away from the hero until the opening is over.
- `garredoma.gd` is the guardian of the Seed, a wild one with `boss` set, which keeps it out of the loot and gives it the bar at the top. After its last peck its head is a `limb.gd` you can hit. `Opening.quiet` says that it has let you pass, and is saved with the opening.
- The game is one whole. After the finale (or from the gate of the soldiers' city, once you have won) `game.set_out` leads into the cities and the ways between them, one after the other: `journey.gd` goes through every place in `places.gd`, with your own monsters and gear. `game.abroad` is true out there, and `game.giant` is then the place you are in. `game.come_home` leads back. C on the title goes there for a try, and nothing of that is saved. `place.gd` shows the scene from `showcase/` at x 3000, only the one you are in. Where you can walk is worked out from the scene's own triangles by `check/ground.gd` with the small program in `tools/ground`, and kept in `action/ground/`: run it again after a place changed. Progress is in the saved game under `journey` (`Journey.kept`, `Journey.load_from`): anything new that must last out there goes into both. Mercy (`willow.gd`, `mercy.gd`) is linked in between.
- `garrison.gd` is the post of one of the three factions in ten of those cities (nobody holds the impossible city): huts, flags and four guards who fight you together. `showcase/outposts.gd` says who holds which city and where (`HELD`). Once all guards are beaten the flags come down for good (`Garrison.fallen`, in the saved game). `ranks.gd` holds the attacks of the ten grunts, two each; `tricks.gd` hands over to it. Those of one `side` in `wild.KINDS` do not fight each other, and people and machines cannot be caught.
- The three faction leaders wait in squares of their own (`COURTS` in `places.gd`): `court.gd` (built on `yard.gd`) is the square with its people and lines, `leader.gd` what the three share (marks, second half below 50%, rays and walls of light through `glare.gdshader`), `champion.gd`, `general.gd` and `archmage.gd` their attacks. The way there opens at a faction's post once it has fallen (`journey.summons`). Nobody has to go. Who is beaten is in `Journey.led` ("asc", "res", "con"), saved with the journey; `court._won` also tells `game.vows`, when there is one. A new attack needs its seconds of warning in `LEADS_`, its marks in `_show`, its blow in `_strike` and a place in `_choose`.
- Monsters out there live along `ways.gd` (the way through each place, made by `check/ways.gd`: run it again after a place or its ground changed). `journey._homes` puts them beside it: rivals within sight of each other, a pair, a lone one, a sleeper. `Wild.temper` says how one starts a fight: `bold` ones come at you, `wary` ones growl first. `Wild.quarrel` sets two against each other (`feud`); such a fight does not count as yours (`game.after_you`). The level of a place is `level` in `places.gd`; past level 10 everything grows more slowly (`Dex.grown`), and the hero with the strongest monster you carry (`hero.hardened`).
- A giant is fought in its city: `arena.gd` moves the whole city until the middle of the giant's ground lies at `Field.AT`, height 0, so a giant's script reckons as on the field. A new one needs: a script on top of `giant.gd` that calls `_ground()` in `_ready` where it would have built its field, and `_won()` when it is beaten; an entry in `game.Giants`; `giant` in its place in `places.gd` (the keys are explained in `arena.gd`); its sleeping model in `Arena.Model` and `Arena.asleep`; its name in `Journey.NAMED`; its aspect in `game.giant_down`. Use `Field.AT` and `roam`, never a number for where it stands.
- `music.gd` plays the piece of the place, of a fight or of a giant, and the monsters' voices (`Wild.voice`, `giant.roar`). The files come from `tools/sound/music.py` and `tools/sound/voices.py` (Python with numpy, and ffmpeg). The music is provisional: a better file of the same name in `godot/assets/audio/music/` takes its place. A new monster gets its voice by running `voices.py <species>`.
- `giant.gd` is the fight with Ladeira, from the title on a field of its own (`field.gd`, x below -450). The parts of it you can hit are `limb.gd`, which are in `game.wilds`; all the rest of it is not solid. `game.giant` is only set during that fight. `vao.gd` is the fight with the second giant and builds on it: its hands go where `hold` says, and `field.torn` gives the field its chasm.
- The game is shown in Portuguese (Brazil) first, and in English if the player picks it. Write every text in English in the scripts, as before: `words.gd` translates it when `hud.say`, `tell`, `speak`, `talk`, `hud._strip`, `bag._wrap` or `fx.number` draws it, from the table in `words_pt.gd`. So nothing in the game may compare a text with what is on the screen, and **a new text needs a line in `words_pt.gd`** (without one it shows in English). If you draw with `draw_string` or measure a text yourself, pass it through `Words.t` first.
- `desk.gd` draws the pause, the settings (O) and the map (M); the game waits while one is open. `options.gd` keeps the settings: a new one needs an entry in its `FIRST` and a row in `desk.gd`. Sounds go to the bus "Effects", "Music" or "Ambience", so that the settings reach them.
- `map.gd` says what is on the map. The cities and ways of `places.gd` get theirs from `action/ground/` by themselves; the places before them are pictures made by `check/maps.gd`, to be made again after one of those changed. A new place before the journey needs an entry in `AREAS`.
- `colossus.gd` is what the eight giants from Hod to Keter share; each has a file in `aspects/`. A giant says who it is (`who`), what it does (`moves`), puts threats on the ground (`begin`: `circle`, `lane`, `fan`, `flood`, `ripple`) and sets its body's pose (`pose`). A threat is both the drawing and the blow, and `check/giant.gd` reads them to get out of the way, so a new attack needs no line there. `aims` in `showcase/aspect.gd` leads a hand or a beak to a place. Regaço's square is in Mercy, which `arena.gd` treats on its own (`ASIDE`). What is within `clear` metres of the middle goes, also from the meshes of `afar.gd`.
- `last.gd` is what the three last fights share: Alfim (Restore, Rule, Live together), Pranto (Make something new) and Ocaso (Destroy everything), each in `aspects/`. They are on the brink (`brink.gd`), which stands in for the field (`field.stage`) and has its own sky and floor in three moods (`showcase/brink.gdshaderinc`). They stand far behind the floor, so only what they strike with comes down to it, and `pillars` says what the camera must not go behind. L on the title tries them, V goes on to the next; nothing of that is saved.
- `pocket.gd`, built on `last.gd`, is what the eight fights of the two stories in `vows.gd` share: Olvido, Afã, YH and Alvor on the way to "Make something new", Oco, Depois, Zênite and Sachi on the way to "Destroy everything", each in `aspects/`. Each has its own mood of the brink and stands close behind the floor: `strike` leads a limb down to a `blow`, `friend` brings somebody who helps, `bare` says whether a seal can be hit now, and `pull` in `who()` lets the core come out instead of the whole body falling. L on the title and then V goes through them after the three last fights.
- `gifts.gd` holds the six moves those beings leave you. Which ones you know follows from `vows.slain`; names, waits and costs are in `Moves.ALL`. After "Make something new" the hero wears the coat of shrouds (`shroud` in `Dex.OUTFITS`), which stays theirs.
- `lost.gd` is the side quest of the lost brother: a kite in Hong Kong, three scales (one there, one on the way before it, one after), the nest of lost clouds and Nimbo. `journey.gd` makes one in each place and asks it first. The nest is in `Places.APART`: a place that is entered like the others but is not on the way, so use `Places.of(key)`, not `Places.ALL[key]`. What Nimbo says at the end follows from what became of Trovoada (`fate`).
- `fx.gd` draws warnings, trails and numbers. `hud.gd` and `bag.gd` draw the screen by hand.
- `strokes.gd` is what a blow looks like beyond numbers: the victim trembles during the pause, faces get a lamp of their own, and the heaviest blows leave thin streaks at the rim of the screen for a moment (`frame`, `streaks.gdshader`). Keep them subtle: the owner rejected pictures that cover the screen. F3 (`trim.calm`) turns them off. After a pause `game.gd` runs a little faster until the lost time (`owed`) is made up. Camera shake is smooth noise (`tremor`).
- `claws.gd` holds the blows of monsters and people in `wild.gd`. `_hit_circle` and `tricks._struck` start one (`strike`): by the name of the move it cuts across, comes down or goes round, passes through its mark in about a tenth of a second and hits only whom its edge reaches, so what else shall happen to them goes into a callable. A new move that comes down or goes round needs its name in `DOWN` or `ROUND`; one that cuts in `ACROSS`, or it lands a little after its mark is full. It also draws their trails, the light that gathers before a blow (`gather`), and what you feel when hit (`land`, called by `hero.hurt`). `monster.gd` throws the whole body with a spring (`throw`).
- A sword's cut hits only what its blade passes: `hero.gd` follows the edge in small steps (`_sweep`, `_touches`). Swings marked `bare`, whirls, blows on a giant and the anchor's heavy blow do not ask the blade. When your blade meets a fighter's while both strike (`striking()`, `parried()`), they clash and neither is hurt. Animations are eased by setting the player's speed each step, not by moving bones.
- The country of Act 1 has a low sun (`SUN` and `EVENING` in `world.gd`, `showcase/dusk_sky.gdshader`). The cities and ways of the journey, the soldiers' city, the mountain town and Mercy keep their own light.
- Outlines: `Looks.toon` is for scenery and has no line of its own. `ink.gdshader`, on a sheet before the camera (`Looks.lens`), draws the scenery's lines and the shade in corners for the whole picture from its depth. `Looks.figure`, for people and monsters, adds a line around the model, which draws it twice. Read the depth texture only inside `fragment()`, or OpenGL refuses the shader. `shade.gdshaderinc` holds the cloud shadows.
- `showcase/person.gd` and `showcase/monster.gd` show and animate the models. The game sets values such as `walk`, `wind` and `strike`; it does not move bones.

Things that already went wrong once:

- `bag.gd` draws nothing when closed, so it needs `queue_redraw()` on closing or its last picture stays on screen. Check screens that open and close by looking at them, not only at the game state.
- Hard armour made from guessed cylinders sank into the clothes. `tools/sculpt/fitted.py` measures the dressed body instead and gives the plates its bone weights; use it for new outfits, and look at them running, rolling and swinging.
- Moving the camera closer at walls looked bad. Ruins that block the view are hidden instead, in `world.see_through`.
- Hits pause the game for a moment (`freeze`). Key presses during the pause are kept on purpose; keep that when adding an action.

## Rules for content

- New characters, monsters and places need the owner's yes **before** they go into the game. Show pictures first.
- A new monster is an animal grown together with something people left behind, not a creature from folklore (owner, 22 December 2026). The owner has paused new monsters for now. See `docs/monsters.md`.
- Everything is original. Do not copy characters, names or assets from Pokémon, Fallout or other games.
- Record the source and licence of every outside asset in `godot/showcase/README.md`, or beside the file for audio.
- The playable copy is built from slim copies of the models, made by `tools/sculpt/slim.py`, with compressed textures. Parts of one material in one mesh are joined there, so do not count on surface numbers. Test on those too.
- Shaders must also work with OpenGL (the light copy): no depth or normal textures without a branch on `OUTPUT_IS_SRGB`.
- Models in `godot/showcase/` are generated. Change the script in `tools/sculpt/`, not the `.glb`.
- This repository is public. Commit no secrets, personal details or paths from the owner's computer.

## Rules for the parked fights

- Rules live in `src/battle.ts` and `godot/src/Core`, both free of graphics and input. Keep the two in agreement.
- Hit chance and damage are worked out in one place only: `preview()` in TypeScript, `CombatQueries.Preview` in C#.
- Every rule change needs a test with a fixed random source. If the 200-fight balance test fails, fix the balance, not the limits.

## The owner's playable copy

The owner plays an exported copy kept in a `Falloutmon` folder next to the repository. It is not part of the repository. The agent building the demo updates it, so do not write to it unless the owner asks you to.
