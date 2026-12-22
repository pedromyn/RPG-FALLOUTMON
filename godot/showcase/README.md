# Look test

The two anime characters, the hero and Rook, and the five monsters with anime shading. It is separate from the combat demo and changes nothing in it.
Open `showcase.tscn` in Godot and press F6.

| File | Source | Licence |
| --- | --- | --- |
| `rook_body.glb` | VRoid sample "Sakurada Fumiriya" by pixiv, from [madjin/vrm-samples](https://github.com/madjin/vrm-samples); also on [BOOTH](https://booth.pm/en/items/3094418) | CC0 |
| `rook_*.png` | The sample's clothes and eyes, repainted by `tools/sculpt/rook.py` | CC0 source |
| `rook_gear.glb` | Made for this project by `tools/sculpt/rook.py` | Project |
| `kilnip.glb`, `kilnip_face.png` | Made for this project by `tools/sculpt/kilnip.py` | Project |
| `filamoth`, `bottlenewt`, `sodger`, `tinhorn` (`.glb`, `_face.png`, `tinhorn_label.png`) | Made for this project by `tools/sculpt/monsters.py` | Project |
| `hero_body.glb` | VRoid sample "HairSample_Male" by pixiv, from [madjin/vrm-samples](https://github.com/madjin/vrm-samples) | CC0 |
| `hero_*.png` | The sample's clothes and eyes, repainted by `tools/sculpt/hero.py` | CC0 source |
| `hero_gear.glb` | Made for this project by `tools/sculpt/hero.py` | Project |
| `brollibat`, `cobblekit`, `lamperon`, `basinback` (`.glb`, `_face.png`) | Made for this project by `tools/sculpt/newcomers.py` | Project |
| `letterbill`, `bellopus`, `barbotter`, `boilpup`, `terracoil`, `flukejaw` (`.glb`, `_face.png`) | Made for this project by `tools/sculpt/seaside.py` | Project |
| `tinhorn_ruined`, `sodger_ruined`, `cobblekit_ruined` (`.glb`, `_face.png`, `tinhorn_ruined_label.png`) | Made for this project by `tools/sculpt/ruined.py` | Project |
| The eyes in every `_face.png`, and `hero`, `rook`, `olla`, `tamsin`, `wenna` (`_iris.png`, `_line.png`, `_lash.png`) | Drawn for this project by `tools/sculpt/eyes.py` | Project |
| `olla_body.glb`, `tamsin_body.glb`, `wenna_body.glb` | VRoid samples "Vivi", "Sendagaya Shibu" and "Sendagaya Shino" by pixiv, from [madjin/vrm-samples](https://github.com/madjin/vrm-samples) | CC0 |
| `olla_*.png`, `tamsin_*.png`, `wenna_*.png` | The samples' clothes and eyes, repainted by `tools/sculpt/villagers.py` | CC0 source |
| `olla_gear.glb`, `tamsin_gear.glb`, `wenna_gear.glb` | Made for this project by `tools/sculpt/villagers.py` | Project |
| `hall.glb`, `houses.glb`, `things.glb` (the village) | Made for this project by `tools/sculpt/village.py` | Project |
| `weapons.glb`, `plates.glb` | Made for this project by `tools/sculpt/wardrobe.py` and `tools/sculpt/plates.py` | Project |
| `props.glb` (scenery, chest, camp) | Made for this project by `tools/sculpt/props.py` | Project |
| `ruins.glb` | Made for this project by `tools/sculpt/ruins.py` | Project |
| `AnimationLibrary_Godot_Standard.*` | [Universal Animation Library](https://quaternius.itch.io/universal-animation-library) by Quaternius | CC0 |

The sculpting scripts need Python with `numpy` and `pillow`; the village the villagers, the seaside monsters and the ruined monsters also need `fast-simplification`.
