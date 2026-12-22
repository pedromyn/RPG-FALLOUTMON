# New monsters: where they live and how they fight

The looks are approved by the owner (2026-12-22). The first area's monsters are in the game since 22 December 2026. Types, attacks, places and the names Delfang, Candelhart and Reeleon are Claude's picks, open to change in play.
Models: `godot/showcase/<name>.glb`, shown by `godot/showcase/monster.gd` with `species = "<name>"`. `wind` and `strike` drive the attack pose of all of them.

## First area

| Monster | Type | Where | Attack in the wild | Its special beside you |
| --- | --- | --- | --- | --- |
| Kilnip (new model) | Ember | your first partner | as before | Big cinder, as before |
| Reeleon, takes Tinhorn's places | Scrap | path, scrapyard (levels 2 and 3) | Spins its film reel out in a line and pulls it back: two chances to be hit. When you stand close it flashes its torch, a circle in front of it that drains your stamina | Spotlight: marks one enemy, which takes more damage for a few seconds |
| Parcoil, takes Brollibat's places outside the plaza | Bloom | meadow, the way into the grove (levels 1 and 2) | Slow. Lobs a parcel that lands on a marked circle and bursts; hides in its shell when hit from the front | Special delivery: heals you a little and refills the roll |
| Candelhart, takes Brollibat's places on the plaza (one is enough) | Volt | plaza (level 4) | Lowers its antlers and charges in a line, leaving a trail of candle flames that burn for 2 seconds | Candlelight: a ring of flames around you that hurts what comes near |
| Delfang | Ember | one only, rare, asleep by the grove's chest (level 4) | Leaps, lands with a ring of blue fire, then leaps once more when angry | Blue blaze: a wave of fire that goes through armour |

Sodger, Bottlenewt, Filamoth, Cobblekit and Lamperon keep their attacks and places and only look different. Filamoth is now a neon-sign moth.

## Drowned seaside town (the next region; not built yet)

| Monster | Type | Attack in the wild |
| --- | --- | --- |
| Beakerbill | Tide | Spits its brew in three lobs that leave slippery green puddles |
| Bellopus | Tide | Sweeps two arms in a wide half circle, then is dizzy for a moment |
| Barbotter | Ember | Flips hot coals from its grill in a fan |
| Boilpup | Scrap | Builds up steam, then a long straight charge that ends in a cloud |
| Flukejaw (rare, large) | Tide | Circles you, then lunges with its jaws open; a miss leaves it stuck for a moment |
| Umisento (large) | Tide | Tips its ladle: a wave rolls out in a straight line and pushes you back. Up close it slams the tub down in a small circle |
| Shenmira (rare) | Tide | Breathes mist and leaves two mirages of herself. Hitting a mirage makes it burst; only the real one casts a shadow |
| Boitawake (rare, only at night if the game gets one) | Ember | Nods off, then jerks awake: every eye on its body lights up and shoots a small flame outward in a ring |

Umisento, Shenmira and Boitawake come from folklore: the Japanese Umibozu, the Chinese Shen and the Brazilian Boitata. Their looks are approved (2026-12-22); the attacks are proposals from Claude. New monsters follow the same idea: a creature from folklore with a job or a problem of its own.

## Proposed: two for each region, and two ideas from the owner

**Waiting for the owner's yes.** Models and movement only, on the branch `region-monsters`; none of them is in the game. Names, types and attacks are Claude's proposals. The first eight come from folklore, made by `tools/sculpt/regions.py`.

| Monster | From | Region | Type | Idea | Attack in the wild |
| --- | --- | --- | --- | --- | --- |
| Penghewn | Penghou, China | First village | Bloom | The spirit of a camphor tree that was cut down, so it became a carpenter. It has no tail and ties on a saw instead | Hammers the ground: a line of roots comes up towards you |
| Cucalma | Cuca, Brazil | First village | Volt | She sleeps one night in seven years, so she took the night shift with the children | Swings the moon lamp in a half circle, then throws hot coffee that leaves a puddle |
| Curumico | Curupira, Brazil | Road to the seaside | Ember | A trail guide with his boots on backwards, his map upside down and a signpost that contradicts itself | Points one way and dashes the other, leaving burning footprints |
| Dorotaro | Dorotabo, Japan | Road to the seaside | Stone | He got his rice field back and talks of nothing else | Spins his carrying pole, the baskets hit all around him; the mud he throws slows you |
| Botolero | Boto, Brazil | Seaside town | Tide | A crooner whose hat floats on his blowhole's jet | Sings rings of sound that travel outward; roll through them |
| Amabrella | Amabie, Japan | Seaside town | Volt | A weather forecaster who is always right and never believed | Predicts where lightning falls, marked circles light up in order, and it does |
| Mulanterna | Mula sem cabeca, Brazil | Railway town | Ember | Runs the lost property office and found everything but her own head | Gallops in a line with fire behind her, then swings the suitcase |
| Semafang | Bifang, China | Railway town | Scrap | A one-legged crane, blamed for every fire, now a signalman with a fire bucket | One wing up: a fast peck in a line. Both wings down: sand in a fan |
| Smilastic | Owner's idea | Open | Open | A yellow blob with a smiley face | Stretches its arm and punches from far away |
| Cubanana | Owner's idea | Open | Open | A white cube with a "-" face and a banana in its hand | Throws the banana at you. The banana has its own bone, so the game can hide it when it leaves the hand |

## Ruined kinds

Ruined Sodger, Cobblekit and Lamperon (`sodger_ruined`, `cobblekit_ruined`, `lamperon_ruined`) can be caught and have another type than the healthy ones. Where they come from is still an open question for the owner, so they are not placed yet.

Tinhorn and Brollibat left the game. A save that has them gets Reeleon and Parcoil instead (`NOW` in `dex.gd`).
