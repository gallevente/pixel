---
tags: [code]
lines: 161
---
# test_physics.gd

`game/race/test_physics.gd`, 161 lines

Run: godot --headless --path game --script res://race/test_physics.gd Checks the physics against the targets in GDD.md section 4.

**Uses:** [[Code - ai_driver.gd]] · [[Code - car_sim.gd]] · [[Code - car_spec.gd]]

Nothing else uses it.

**Reads:** `data/<car>.tres`, `data/corsetta.tres`, `data/evo.tres`, see [[Data files]]

## What is in it

| Part | Function | What it does |
|---|---|---|
|  | `run()` | Drives with the AI and returns {t60, t201, t402, trap, sim} thumb: 0 = let the AI work the throttle, 1 = floor it and never lift |
|  | `build()` | A generic well-geared rear/all-wheel drive car for checking the class table. |

Back to [[Architecture]] or [[Code files]].

> [!info]- Made from `game/race/test_physics.gd`
> Refreshed by `tools/build_vault.py`. Write below **My notes**, that part is kept.

## My notes
