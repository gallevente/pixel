---
tags: [code]
lines: 66
---
# engine_sound.gd

`game/race/engine_sound.gd`, 66 lines

An engine you can rev. Plays the loops from sounds/engines, which art/engines/build.js records out of our own simulator. All loops of an engine turn in step all the time, only their volumes change.

**Uses:** [[Code - car_spec.gd]]

**Used by:** [[Code - car_view.gd]] · [[Code - test_harbour.gd]]



## What is in it

| Part | Function | What it does |
|---|---|---|
|  | `voice()` | Which of the recorded engines comes closest to this one. |
|  | `ratio()` | The beat has to be right: with more cylinders than the recording, the recording has to turn faster. |
|  | `shares()` | How loud every rev point is at these revs: one, or two next to each other. |
|  | `rev()` | work: how hard the engine pulls, from 0 with the pedal up to 1 on full gas. |

Back to [[Architecture]] or [[Code files]].

> [!info]- Made from `game/race/engine_sound.gd`
> Refreshed by `tools/build_vault.py`. Write below **My notes**, that part is kept.

## My notes
