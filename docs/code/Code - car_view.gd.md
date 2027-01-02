---
tags: [code]
lines: 514
---
# car_view.gd

`game/race/car_view.gd`, 514 lines

Shows a CarSim: model, wheels, body movement, smoke and sound.

**Uses:** [[Code - car_sim.gd]] · [[Code - car_spec.gd]] · [[Code - engine_sound.gd]] · [[Code - game.gd]] · [[Code - livery.gd]] · [[Code - pixel_view.gd]] · [[Code - sounds.gd]]

**Used by:** [[Code - garage.gd]] · [[Code - photo.gd]] · [[Code - photo_booth.gd]] · [[Code - race.gd]] · [[Code - street.gd]]



## What is in it

| Part | Function | What it does |
|---|---|---|
|  | `_init()` | id: the car model. colors: material name -> Color, to repaint it. state: the car from the save game: {parts, paint, tune}. Volume 0 = parked, no sound or lights. |
|  | `tire_model()` | One tire out of wheels.glb. The premium brands have their name on it in white, all others are plain black. |
|  | `_fit_wheels()` | Puts the right tires on the right rims at their real size. The outside stays flush with the bodywork, so wider tires grow inwards and never stick out of the arches. |
|  | `_show_off()` | Underglow and a sound system: {glow: color, bass: true}. |
|  | `_fit_parts()` | Body kit and exhaust. Every kit is made for its car and shares the car's origin. |
|  | `_panel()` | Whose paint this piece wears. |
|  | `cover()` | Lays the picture of a livery on the paint. neat: 0 to 1. off: panels that were painted or changed since. |
|  | `touched()` | The spot of the bodywork a ray hits, as livery.gd counts: {at = metres to the nose and up, or to the left from above, top, normal}. {} next to it. |
|  | `_number_plate()` | Real letters over the plates, which are modelled with a few dark bars. |
|  | `glue()` | Glues the bodywork into one piece, and every wheel into another. For the road: in the garage panels can still change. still: wheels and all in a single piece, for a parked car. |
|  | `dusty()` | On loose ground the tires throw up dust instead of smoke. |
|  | `_gas_up()` | Blue flames while the nitrous burns, and the white hiss at the line that gives it away. |
|  | `_burn()` | A lot more smoke than wheelspin makes, and it hangs around. |
|  | `pop()` | A lick of flame from the exhaust. A diesel spits soot. size: 0 to 1, what the engine has to burn. |

Back to [[Architecture]] or [[Code files]].

> [!info]- Made from `game/race/car_view.gd`
> Refreshed by `tools/build_vault.py`. Write below **My notes**, that part is kept.

## My notes
