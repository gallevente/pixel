---
tags: [code]
lines: 198
---
# photo_booth.gd

`game/garage/photo_booth.gd`, 198 lines

Takes pixel photos of parts, cars and people with a tiny camera of its own.

**Uses:** [[Code - car_view.gd]] · [[Code - game.gd]]

**Used by:** [[Code - phone.gd]] · [[Code - talk.gd]]



## What is in it

| Part | Function | What it does |
|---|---|---|
| Photos | `photo()` | A picture frame that fills itself in once the photo is taken. |
| Photos | `_snap()` | Waits until the little camera has drawn one picture. Gives up when the screen is being left. |
| Photos | `_model_for()` | "tire:195/55 R16", "rim:mesh:17", "kit:gulf:street_lip" or the name of something in parts.glb. |
| Photos | `_shoot_face()` | A portrait against a backdrop in the color of their shirt. |
| Photos | `_dress()` | Worn parts look worn, unless the seller used a picture from the catalogue. |

Back to [[Architecture]] or [[Code files]].

> [!info]- Made from `game/garage/photo_booth.gd`
> Refreshed by `tools/build_vault.py`. Write below **My notes**, that part is kept.

## My notes
