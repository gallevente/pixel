---
tags: [code]
lines: 265
---
# car_view.gd

`game/race/car_view.gd`, 265 lines

Shows a CarSim: model, wheels, body movement, smoke and sound.

**Uses:** [[Code - car_sim.gd]] · [[Code - car_spec.gd]] · [[Code - game.gd]] · [[Code - sounds.gd]]

**Used by:** [[Code - garage.gd]] · [[Code - photo_booth.gd]] · [[Code - race.gd]]



## What is in it

| Part | Function | What it does |
|---|---|---|
|  | `_init()` | id: the car model. colors: material name -> Color, to repaint it. state: the car from the save game: {parts, paint, tune}. Volume 0 = parked, no sound or lights. |
|  | `_fit_wheels()` | Puts the right tires on the right rims at their real size. The outside stays flush with the bodywork, so wider tires grow inwards and never stick out of the arches. |
|  | `_show_off()` | Underglow and a sound system: {glow: color, bass: true}. |
|  | `_fit_parts()` | Body kit and exhaust. Every kit is made for its car and shares the car's origin. |

Back to [[Architecture]] or [[Code files]].

> [!info]- Made from `game/race/car_view.gd`
> Refreshed by `tools/build_vault.py`. Write below **My notes**, that part is kept.

## My notes
