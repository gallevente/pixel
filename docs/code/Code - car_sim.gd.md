---
tags: [code]
lines: 246
---
# car_sim.gd

`game/race/car_sim.gd`, 246 lines

Straight-line car physics. The player and the AI use exactly the same code. Call step() at a fixed rate; it never looks at the frame rate.

**Uses:** [[Code - car_spec.gd]]

**Used by:** [[Code - ai_driver.gd]] · [[Code - car_view.gd]] · [[Code - game.gd]] · [[Code - garage.gd]] · [[Code - hud.gd]] · [[Code - race.gd]] · [[Code - test_garage.gd]] · [[Code - test_harbour.gd]] · [[Code - test_pause.gd]] · [[Code - test_physics.gd]]



## What is in it

| Part | Function | What it does |
|---|---|---|
|  | `road_rpm()` | Engine speed the wheels would give at this road speed without any slip. |
|  | `wheel_speed()` | Driven wheels, rad/s |
|  | `warmth()` | What a burnout does to the grip. Without one nothing changes. |
|  | `nitro_floor()` | Nitrous below these revs explodes where it shouldn't. Diesels never rev high, so theirs is lower. |
|  | `half_gas()` | The second gas key. Every car wants different revs on the line, so there it holds exactly those. |
|  | `boost()` | What the boost gauge shows: bar from the turbo, or vacuum when the throttle closes. Diesels have no throttle to close. |
|  | `down_rpm()` | Engine speed one gear down, at the speed the car has now. |
|  | `shift_down()` | One gear down. Nobody stops you when you are too fast for it: then the wheels drag the engine past its limiter. |
|  | `shift_up()` | Launches when staged, otherwise goes one gear up. |
|  | `park()` | The run is over: handbrake, and the key turned back. |

Back to [[Architecture]] or [[Code files]].

> [!info]- Made from `game/race/car_sim.gd`
> Refreshed by `tools/build_vault.py`. Write below **My notes**, that part is kept.

## My notes
