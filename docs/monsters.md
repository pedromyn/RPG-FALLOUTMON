# New monsters: where they live and how they fight

The looks are approved by the owner (2026-12-22). The first area's monsters are in the game since 22 December 2026. Types, attacks, places and the names Delfang, Candelhart and Reeleon are Claude's picks, open to change in play.
Models: `godot/showcase/<name>.glb`, shown by `godot/showcase/monster.gd` with `species = "<name>"`. `wind` and `strike` drive the attack pose of all of them.

## First area

| Monster | Type | Where | Attack in the wild | Its special beside you |
| --- | --- | --- | --- | --- |
| Atrilebre, takes Kilnip's place since 24 December 2026 | Ember | your first partner; wild only on the test field so far | Up close a kick with both hind legs. From afar it runs past you three times, hotter each time, and is then out of breath | Hot heels: runs through enemies and stuns them, harder the more it ran before |
| Lunaleia, takes Bottlenewt's places since 24 December 2026 | Tide | meadow, crossing, plaza, the road to the sea; Rook's Fizz; Teru's team | Up close she flops down. From afar three drops fall where you are, or, mostly when the water in her is high, a ring of water runs out: roll through it | Small sea: heals 25, and up to 40 when the water in her is high |
| Reeleon, takes Tinhorn's places | Scrap | path, scrapyard (levels 2 and 3) | Spins its film reel out in a line and pulls it back: two chances to be hit. When you stand close it flashes its torch, a circle in front of it that drains your stamina | Spotlight: marks one enemy, which takes more damage for a few seconds |
| Parcoil, takes Brollibat's places outside the plaza | Bloom | meadow, the way into the grove (levels 1 and 2) | Slow. Lobs a parcel that lands on a marked circle and bursts; hides in its shell when hit from the front | Special delivery: heals you a little and refills the roll |
| Candelhart, takes Brollibat's places on the plaza (one is enough) | Volt | plaza (level 4) | Lowers its antlers and charges in a line, leaving a trail of candle flames that burn for 2 seconds | Candlelight: a ring of flames around you that hurts what comes near |
| Delfang | Ember | one only, rare, asleep by the grove's chest (level 4) | Leaps, lands with a ring of blue fire, then leaps once more when angry | Blue blaze: a wave of fire that goes through armour |

Sodger, Filamoth, Cobblekit and Lamperon keep their attacks and places and only look different. Filamoth is now a neon-sign moth.

## Drowned seaside town

In the game since 22 December 2026. Places are set in `game.gd`, in the coordinates of `godot/showcase/seatown.gd`.

| Monster | Type | Attack in the wild |
| --- | --- | --- |
| Beakerbill | Tide | Spits its brew in three lobs that leave slippery green puddles |
| Bellopus | Tide | Sweeps two arms in a wide half circle, then is dizzy for a moment |
| Barbotter | Ember | Flips hot coals from its grill in a fan |
| Boilpup | Scrap | Builds up steam, then a long straight charge that ends in a cloud |
| Flukejaw (rare, large) | Tide | Circles you, then lunges with its jaws open; a miss leaves it stuck for a moment |
| Umisento (large) | Tide | Tips its ladle: a wave rolls out in a straight line and pushes you back. Up close it slams the tub down in a small circle |
| Shenmira (rare) | Tide | Breathes mist and leaves two mirages of herself. Hitting a mirage makes it burst; only the real one casts a shadow |
| Boitawake (rare, dozes among the maples on the way up to the mountains, wakes easily) | Ember | Every eye on its body lights up and shoots a small flame outward: one ring, then a second through the gaps of the first |

Older kinds and a few of these also live along the road to the sea, placed in the coordinates of `godot/showcase/tideline.gd`, and along the way up to the mountains, in those of `godot/showcase/uphill.gd`.

Umisento, Shenmira and Boitawake come from folklore: the Japanese Umibozu, the Chinese Shen and the Brazilian Boitata. Their looks are approved (2026-12-22); the attacks are Claude's picks, open to change in play. The owner wants no more folklore in new designs (22 December 2026): they go back to animals grown together with something people left behind.

## Mountain railway town

The town is not built yet. Until then Ramophone stands under the maples before the tunnel, at the top of the way up.

| Monster | Type | Attack in the wild |
| --- | --- | --- |
| Ramophone, a ram whose horns are the bells of a gramophone, with a record on its chest | Volt | Two waves of sound, left and right horn in turn; up close it butts you with its head |

The owner's word on its look (22 December 2026): "kind of decent", the only one kept of that batch. Name, type and attack are Claude's picks. The owner paused new characters the same day.

## Ruined kinds

Ruined Sodger, Cobblekit and Lamperon (`sodger_ruined`, `cobblekit_ruined`, `lamperon_ruined`) can be caught and have another type than the healthy ones. The soldiers make them (owner, 22 December 2026). They stand at the soldiers' camp and guard the two posts that hold Pharnacle, and fight like the healthy ones.

## Soldiers

People, not monsters: they cannot be caught, and no type is strong or weak against them. They hold the seaside town (square, grove, market, bathhouse), at levels 5 to 7, and their camp by the ferry. Their looks are approved (owner, 22 December 2026); names, attacks and places are Claude's picks.

| Soldier | Up close | From further away |
| --- | --- | --- |
| Conductor | A giant ticket punch snaps shut in front | Throws three tickets in a fan |
| Postman | Three postmarks in a row with the hammer, each further ahead | Three parcels come down around you |
| Crossing guard | A wide swipe with the stop sign, which also stops blows from the front | Charges behind the sign; a wall stuns the guard |

`soldier.gd` lets a person answer like a monster's body, so `wild.gd` runs them.

## Pharnacle

The guardian of the seaside, in `pharnacle.gd`. It cannot be caught. At the pier it slams its claw (which then sticks in the planks: hit it), sends a wave along the pier, and throws burning lamp oil.

Tinhorn and Brollibat left the game. A save that has them gets Reeleon and Parcoil instead (`NOW` in `dex.gd`).

## Act 2

The owner's rule (23 December 2026): monsters and trainers are not based on countries or regions, and all of them share one look. Names and types are Claude's picks. None of these has a home in the game yet: you can fight and lead them on a test field (V on the title; V again there goes on to the next city). What they do in a fight is in `godot/action/tricks.gd` (the first nine) and `godot/action/city_tricks.gd` (the seventeen of the four cities). Models: `tools/sculpt/workers.py`, `tools/sculpt/household.py`, `tools/sculpt/citizens.py`, `tools/sculpt/trades.py` and `tools/sculpt/marvels.py`.

| Monster | Type | What it is | Status |
| --- | --- | --- | --- |
| Tabuleira | Ember | A cavy cook with a tray of fritters and a pot of boiling oil on her head | Approved |
| Varalti | Tide | A coati that does the washing; its tail holds up one end of the line, and the clothes never dry | Approved |
| Mordogosta | Tide | A lobster butler. The dish of the day is small lobsters in bow ties, and they look pleased about it | Approved |
| Postigo (Aberration) | Stone | A door that wears an aye-aye doorman: what lives behind it holds up the head from behind and reaches out. Its steps do not touch each other | Approved |
| Acendelume | Volt | A firefly lamplighter who never lands: his scarf is his wings, and light blue goggles cover his eyes | Approved |
| Fotocorvo (Aberration) | Volt | A crow under a photographer's cloth, with a camera for a face and a tripod for legs. Everyone in its pictures has lost their eyes, except you, so far | Approved |
| Guaxinistro | Bloom | A flying raccoon mobster with an eyepatch who deals in poisons; his overcoat is his wings, and its lining is full of vials | Approved |
| Ratola | Volt | A rat conjurer under a magic hat far too tall for him, in which a rabbit and a helping hand live | Approved |
| Raposiris | Tide | A fox on four legs in a plain short mantle; the pastel rainbow is in the lining and the tip of the tail | Approved for now (third version) |
| Sapatuba | Bloom | City of flowers: a toad bandsman whose tuba is a giant flower. His throat is the bellows, and the notes are seeds | Approved |
| Louvanoiva (Aberration) | Bloom | City of flowers: a mantis in a wedding dress of petals. The thorns of her arms hold the rings of everyone who said yes, and it is the dress that eats | Approved |
| Coruronda | Volt | Torn city: an owl on night watch who stood right in the middle; one half of him is feathers and wool, the other is riveted iron with a small boiler | Approved |
| Camaleobo | Ember | Village under the castle: a chameleon jester who juggles stolen crowns that still burn. Each eye looks where it likes | Approved |
| Morsorvete | Tide | Village in the violet ice: a walrus on whose back the ice goes on growing, so he sells it. The lollies have fish in them | Approved |
| Abeluz | Bloom | City of flowers: a pink bee who is a magical girl. Striped curls, a sailor bow, wings of honeycomb, a sceptre with a heart, and a heart for a sting | Approved |
| Morcelata | Volt | Torn city: a wind-up robot bat. Radar ears, headlights with shutters, a fan in the chest, wings of sheet metal on pistons | Approved |
| Abutrono (Aberration) | Ember | Village under the castle: a vulture king who would not get up, until his throne grew legs. Embers burn behind his bare ribs, and his neck is much too long | Approved |
| Naufraguim | Tide | Village in the violet ice: the ghost of a penguin captain. The ship stayed on the sea floor, the coat came back: he floats in it, with a sabre of cold light and a hook that no hand holds. Mud runs from his eyes | Approved |
| Cabadalo (Aberration) | Volt | Village in the violet ice: the church tower fell on the choir, and a goat kept the time. Its head is in the bell, its tongue is the clapper, and it pulls its own rope | Approved |
| Jacorte | Scrap | Torn city: a crocodile that lay across the street when the sky tore. Its body drifts about in six pieces, two of them from the age of steel, its feet are cut off as well, and each cut shows the sky of the other side. The pieces line up to bite | Approved |
| Leossada | Bloom | City of flowers: the bones of a lion, walked by vines. The mane is one flower, and the heart that still beats has taken root | Approved |
| Medulustre | Ember | Village under the castle: a jellyfish that was a chandelier and let go of the ceiling. Eight eyes, tentacles of wax, and it still wears a piece of the plaster | Approved |
| Trilobo | Tide | Village in the violet ice: a big wolf with two other moments of its howl frozen on either side of it, as heads, legs and tails. The living one in the middle has six red eyes | Approved |
| Hipojardim | Bloom | City of flowers: a hippo that opened its mouth in spring and has not closed it since. A garden grows in it, the tongue is the path, and deep in the throat a little window is lit | Approved |
| Elefenda | Scrap | Torn city: an elephant that put its trunk into a tear in the sky. It comes out of another one, and the eye looks out of a third | Approved |
| Renaufragio | Tide | Village in the violet ice: a ship and a reindeer went down, and one thing got up, three and a half metres tall. A skull with fangs, masts for antlers, and a hull whose holes have grown teeth | Approved |

### Attacks of the city monsters

Names, numbers and catch chances are Claude's picks (24 December 2026); the owner has not judged the fights yet. The special is what the monster does as your partner. An Aberration has a third attack that rolling does not answer, and is caught at a 20% chance.

| Monster | Attacks | Special |
| --- | --- | --- |
| Sapatuba | Stamps out a blast of sound; sends three rings along the ground | Encore |
| Louvanoiva (Aberration) | Two swipes of thorns; a bouquet that grows into brambles; a ribbon that ties you to her until you hit her | Until death |
| Abeluz | A twirl of her skirt; a comb of light with one safe cell | Honey |
| Leossada | A pounce that brings out a second heart; three lines of roots | Second heart |
| Hipojardim | Closes his gate on you; breathes you in, so run | Garden gate |
| Coruronda | A sweep of the halberd; a watch light that turns round | Wool and iron |
| Morcelata | A clap of wings; a swoop there and back | Full throttle |
| Jacorte | A long bite; five pieces of him that bite one after another | Five bites |
| Elefenda | A stamp; a trunk that comes out of three tears in the air | Long arm |
| Camaleobo | A tongue that pulls you in; juggled crowns that come back | Stolen crown |
| Abutrono (Aberration) | A peck; a burning carpet; an order to kneel (crouch with C) | Kneel! |
| Medulustre | A ring of burning tentacles; rises to the ceiling and falls where her shadow follows you | Candelabra |
| Morsorvete | A belly flop; scoops that leave slippery ice | Ice lolly |
| Naufraguim | Two cuts of his sabre; a hook that comes from behind | All hands |
| Cabadalo (Aberration) | A butt; a bell that rings near and then far; a silence in which you must not move | Funeral bell |
| Trilobo | Three bites; a leap that two frozen echoes repeat | Three howls |
| Renaufragio | Hooves; a charge that leaves him stuck if you dodge it | Shipwreck |
### From the Act 3 and 4 cities

The owner's rule (24 December 2026): "quero que eles façam parte do habitat, não que sejam iguais aos lugares de onde eles vieram". A creature is an animal that lives in the city and has been shaped by it. It does not look like the city: no houses, windows or roofs on its body. The first versions, which did, were not liked (last in 6647d19; Gorilaje and Esquinaconda in da066e1); Tubalanca and Cavaluto were kept.

Looks only: no attacks, not in the game. `tools/sculpt/dwellers.py`, Tubalanca in `scales.py`, Cavaluto in `shroud.py`. Names, types and stories are Claude's picks. The owner had Ursotao, Tatoca, Escorpredio, Polvielas and Hienareia removed (last in commit 55d47af).

| Monster | Type | Where it lives and how | Verdict |
| --- | --- | --- | --- |
| Tubalanca | Scrap | Town of the judge: a hammerhead whose head is a pair of scales. A town lies in one pan and nothing in the other, and the empty one is heavier | Approved |
| Cacotouro | Bloom | Town mended with gold: lies down among the maples and is one. Its hide has the lines of the raked gravel, its wounds close with golden sap | Approved |
| Cavaluto | Volt | Grey temple: the sheet over the old world got up in the shape of a horse. There is a city under it, no horse. The first version, kept beside Cavabreu | Approved |
| Cavabreu | Volt | Grey temple: a horse from vaults without light. It has no eyes and feels its way with hair and whiskers; the moths follow the glow in its mouth | Approved |
| Salguelote | Tide | Lake of Mercy: gathers the drops of light that fall into the lake and broods them on its back until they look back | Approved |
| Salguelote of the willow (variation) | Bloom | Lake of Mercy: the first Salguelote, with boughs of the willow for gills and an island in its belly. Its toothy grin is now a small closed mouth, as the owner asked (`tools/sculpt/boughs.py`) | Approved, new mouth waiting |
| Lumeboi | Tide | Lake of Mercy: a manatee that grazes on the drops of light caught in its weed and broods the rest on its back. | Approved |

## From forms of energy

Asked for by the owner on 24 December 2026, to replace the first two, Kilnip and Bottlenewt. Eight were made; the owner kept these five and had Represano (pelican), Explosouro (beetle) and Toupeiser (mole) removed (last in commit d845e53). Atrilebre and Lunaleia are in the game (see the first area above); the other three have no attacks yet. An old save turns Kilnip into Atrilebre and Bottlenewt into Lunaleia. `tools/sculpt/energies.py`.

| Name | Type | What it is | Verdict |
|---|---|---|---|
| Atrilebre | Ember | Motion: a hare that burns by friction. The faster it runs the more it burns, and standing still it nearly goes out | Approved (second version, cute like the first monsters) |
| Estalamar | Tide | Pressure: a pistol shrimp whose claw snaps so fast that the bubble lights up like a star | Approved |
| Lunaleia | Tide | Tides: a whale calf with a sea inside, and a small moon that pulls it | Approved |
| Heleao | Ember | Fusion: a lion cub with a small sun in its chest, which its mane tries to hide | Approved (second version, cute like the first monsters) |
| Fissenguia | Tide | Fission: an eel that comes apart into two halves when hit, and joins again | Approved |

## The guardian of the Seed

| Name | Type | What it is | Verdict |
|---|---|---|---|
| Garredoma | Bloom | Greenhouses: a marsh bird on four legs. A gardener's bell jar fell over its head when it was a chick, and it grew on inside it. It took the Seed for its egg, and the breast that kept it warm is hollow and glows | Approved (26 December 2026). In the game as the guardian of the Seed; cannot be caught |

## The two omens

First drawn as final bosses. The owner, 26 December 2026: they "servem perfeitamente como novos monstros comuns no jogo". In the game, on the late ways of the journey. Names, types, attacks and numbers are Claude's picks. `tools/sculpt/unissono.py`, `tools/sculpt/alvorada.py`, movement in `godot/showcase/omens.gd`.

| Name | Type | What it is | Attacks | Special |
|---|---|---|---|---|
| Unissono | Stone | A sleeping porcelain face in a halo of sleeping children, with six hands and no arms | Closes all its hands on you; two hands clap where you stand, three times; three rings of sound, one after the other | Applause |
| Alvorada | Ember | A white moth with the last sunrise on her wings | A gust all round her; seven rays, one after the other from one side to the other; the eyes on her wings open and blind whoever looks (turn your back) | First light |
