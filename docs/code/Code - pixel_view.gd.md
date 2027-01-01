---
tags: [code]
lines: 369
---
# pixel_view.gd

`game/pixel_view.gd`, 369 lines

A 3D world drawn at about 360 lines and scaled up with hard pixels. Add 3D things to `world`.

**Uses:** [[Code - game.gd]]

**Used by:** [[Code - car_view.gd]] · [[Code - garage.gd]] · [[Code - photo.gd]] · [[Code - race.gd]] · [[Code - street.gd]]



## What is in it

| Part | Function | What it does |
|---|---|---|
|  | `detail()` | What this device can take. HIGH is the full picture. On MEDIUM only cars throw a shadow. LOW has painted light and shadow on the ground instead of real ones, and no glow. Wet ground, water and car paint follow with the next place you go to. |
|  | `_old()` | Is this the renderer for old phones? |
|  | `_count()` | Counts pictures. AUTO goes down a step when most of them are late for three seconds in a row. A single long wait doesn't count, every phone has those the first time it shows something. It never goes up again by itself, or it would swing. |
|  | `weld()` | Makes one mesh out of many surfaces: [[mesh, surface, material, where], ...]. Every material is a job of its own for the processor, and on a weak phone those jobs are what makes the game lag. Plain and textured materials go together. |
|  | `dress()` | Lays the textures on everything below this node, and glues every thing into one piece. Done once per model. |
|  | `wet()` | Turns the ground below this node into wet ground that mirrors its surroundings, or dry again. Call it after mood(). |
|  | `spots()` | Painted light or shadow for LOW: soft round spots, all drawn at once. Every spot is [where, colour, how wide, how long]. |
|  | `mood()` | `sky` is the color near the horizon. Fog takes the same color, so far away things fade into it. |
|  | `hum()` | Background noise of this place: one of the loops in game/sounds. |
|  | `rain()` | Rain in front of the camera, wherever it goes. |
|  | `ray()` | What lies under a point of the screen: [where the camera looks from, in which direction]. |
|  | `_fit()` | Every pixel of the picture becomes a block of exactly 2 by 2, 3 by 3 or more. Uneven blocks shimmer when things move. |

Back to [[Architecture]] or [[Code files]].

> [!info]- Made from `game/pixel_view.gd`
> Refreshed by `tools/build_vault.py`. Write below **My notes**, that part is kept.

## My notes
