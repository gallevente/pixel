---
tags: [code]
lines: 275
---
# street.gd

`game/race/street.gd`, 275 lines

Puts a street together from the models of a district: road, buildings, props, lamps and the crowd.

**Uses:** [[Code - car_view.gd]] · [[Code - game.gd]] · [[Code - pixel_view.gd]]

**Used by:** [[Code - race.gd]]



## What is in it

| Part | Function | What it does |
|---|---|---|
|  | `_init()` | district: "blocks", "industrial" or "harbour". road: asphalt, concrete, cobbles or gravel. |
|  | `_row()` | The same piece again and again, from behind the start to well past the finish. |
| The Harbour | `_harbour()` | The Szabadkikoto in Csepel: quay, basin, the mole with the granary, the Danube, and road 6 on the other side. |
| The Harbour | `_river()` | What lies behind the quay. Everything there also stands upside down below the water, and the water blurs it. |
| The Harbour | `update()` | Called every frame. Far away things stay behind less than they should, which makes them look further away than they are. |

Back to [[Architecture]] or [[Code files]].

> [!info]- Made from `game/race/street.gd`
> Refreshed by `tools/build_vault.py`. Write below **My notes**, that part is kept.

## My notes
