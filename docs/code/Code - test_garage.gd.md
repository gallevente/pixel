---
tags: [code]
lines: 1121
---
# test_garage.gd

`game/test_garage.gd`, 1121 lines

Run: godot --headless --path game --script res://test_garage.gd In three parts at the same time, half a minute each: add -- basics, -- types or -- later Checks jobs, skills, wear, tuning and saving. Never touches the real save.

**Uses:** [[Code - ai_driver.gd]] · [[Code - car_sim.gd]] · [[Code - car_spec.gd]] · [[Code - market.gd]]

Nothing else uses it.



## What is in it

| Part | Function | What it does |
|---|---|---|
|  | `get_part()` | A fresh part in your hands. option picks the product, or the tire line. |
|  | `finish()` | Does a job to the end, sleeping when the day runs out. |
|  | `cars()` | Every car a player can own, also the ones that come later. |
|  | `take()` | Another car with every part in this condition, straight into your hands. |
|  | `types()` | The factory types of every car. |
|  | `later()` | Everything from chapter two on, money, hints and saving. |
|  | `kits()` | Two bumpers and three more kits for every car. |
|  | `trims()` | Sport models come with their trim, and it changes none of their figures. |

Back to [[Architecture]] or [[Code files]].

> [!info]- Made from `game/test_garage.gd`
> Refreshed by `tools/build_vault.py`. Write below **My notes**, that part is kept.

## My notes
