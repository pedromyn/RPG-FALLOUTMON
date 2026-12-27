# Battle VFX

Approved 3D battle effects for Godot 4. These files sit beside the parked grid fight's type folders (`ember/`, `tide/`, `bloom/`, `volt/`, `stone/`, `scrap/`) and its runtime shaders in `shaders/`. Nothing in the current game loads them yet.

| Path | What it is |
| --- | --- |
| `*.glb` | 49 battle VFX meshes |
| `toon/*_toon.json` | Toon look for each mesh: shade, line, rim, and how colour is taken from the model's tint |
| `reference/aura_energy.gdshader` | Reference translucent shader for `aura_flames.glb` only |

## `aura_energy.gdshader`

`toon/aura_flames_toon.json` names this shader for every part of `aura_flames.glb`. The file lives in `reference/` so it stays a documented look reference. It is not wired into the game, and the existing shaders in `shaders/` and `godot/showcase/` are unchanged.

The comment at the top of the shader still mentions `_tools/aura_flames_toon.json` from the pack it came from. In this repository the matching metadata is `toon/aura_flames_toon.json`.

Source: owner-approved project assets. Licence: project.
