---
tags: [code]
lines: 191
---
# pixel_view.gd

`game/pixel_view.gd`, 191 lines

A 3D world drawn at about 360 lines and scaled up with hard pixels. Add 3D things to `world`.

Stands on its own.

**Used by:** [[Code - garage.gd]] · [[Code - race.gd]] · [[Code - street.gd]]



## What is in it

| Part | Function | What it does |
|---|---|---|
|  | `dress()` | Lays the textures on everything below this node. Materials are shared, so each one is done once. |
|  | `wet()` | Turns the ground below this node into wet ground that mirrors its surroundings, or dry again. Call it after mood(). |
|  | `mood()` | `sky` is the color near the horizon. Fog takes the same color, so far away things fade into it. |
|  | `hum()` | Background noise of this place: one of the loops in game/sounds. |
|  | `rain()` | Rain in front of the camera, wherever it goes. |
|  | `_fit()` | Every pixel of the picture becomes a block of exactly 2 by 2, 3 by 3 or more. Uneven blocks shimmer when things move. |

Back to [[Architecture]] or [[Code files]].

> [!info]- Made from `game/pixel_view.gd`
> Refreshed by `tools/build_vault.py`. Write below **My notes**, that part is kept.

## My notes
