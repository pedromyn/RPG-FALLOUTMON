# New monsters: where they live and how they fight

The looks are approved by the owner (2026-12-22). Types, attacks, places and the names Delfang, Candelhart and Reeleon are proposals from Claude, open to change in play.
Models: `godot/showcase/<name>.glb`, shown by `godot/showcase/monster.gd` with `species = "<name>"`. `wind` and `strike` drive the attack pose of all of them.

## First area

| Monster | Type | Where | Attack in the wild | Its special beside you |
| --- | --- | --- | --- | --- |
| Kilnip (new model) | Ember | your first partner | as before | Big cinder, as before |
| Reeleon, takes Tinhorn's places | Scrap | path, scrapyard (levels 2 and 3) | Spins its film reel out in a line and pulls it back: two chances to be hit. When you stand close it flashes its torch, a short cone that stuns | Spotlight: marks one enemy, which takes more damage for a few seconds |
| Parcoil, takes Brollibat's places outside the plaza | Bloom | meadow, grove (levels 1 and 2) | Slow. Lobs a parcel that lands on a marked circle and bursts; hides in its shell when hit from the front | Special delivery: heals you a little and refills the roll |
| Candelhart, takes Brollibat's places on the plaza (one is enough) | Volt | plaza (level 4) | Lowers its antlers and charges in a line, leaving a trail of candle flames that burn for 2 seconds | Candlelight: a ring of flames around you that hurts what comes near |
| Delfang | Ember | one only, rare, by the grove's chest (level 4) | Leaps, lands with a ring of blue fire, then leaps once more when angry | Blue blaze: a wave of fire that goes through armour |

Sodger, Bottlenewt, Filamoth, Cobblekit and Lamperon keep their attacks and places and only look different. Filamoth is now a neon-sign moth.

## Drowned seaside town (the next region; not built yet)

| Monster | Type | Attack in the wild |
| --- | --- | --- |
| Beakerbill | Tide | Spits its brew in three lobs that leave slippery green puddles |
| Bellopus | Tide | Sweeps two arms in a wide half circle, then is dizzy for a moment |
| Barbotter | Ember | Flips hot coals from its grill in a fan |
| Boilpup | Scrap | Builds up steam, then a long straight charge that ends in a cloud |
| Flukejaw (rare, large) | Tide | Circles you, then lunges with its jaws open; a miss leaves it stuck for a moment |

## Ruined kinds

Ruined Sodger, Cobblekit and Lamperon (`sodger_ruined`, `cobblekit_ruined`, `lamperon_ruined`) can be caught and have another type than the healthy ones. Where they come from is still an open question for the owner, so they are not placed yet.

Tinhorn and Brollibat leave the game. Once nothing in `godot/action` uses them, delete their `.glb`, face and label files and their cases in `monster.gd`.
