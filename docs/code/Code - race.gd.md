---
tags: [code]
lines: 439
---
# race.gd

`game/race/race.gd`, 439 lines

One drag race: builds the street, runs the lights, the two cars and the time slip. Touch: right thumb = gas (slide up for more), left thumb = GO / shift. Keyboard: Up or W = full gas, Down or S = launch revs on the line and half gas after that, Space = GO / shift, Enter = again, Escape = pause.

**Uses:** [[Code - ai_driver.gd]] · [[Code - car_sim.gd]] · [[Code - car_view.gd]] · [[Code - game.gd]] · [[Code - hud.gd]] · [[Code - menu.gd]] · [[Code - pixel_view.gd]] · [[Code - talk.gd]]

Nothing else uses it.



## What is in it

| Part | Function | What it does |
|---|---|---|
|  | `_pause()` | Stopping early is free, until something breaks: from then on the race counts as lost. |
|  | `_teach()` | One step at a time. The lights wait until a beginner holds good revs. |
|  | `_break()` | The weakest part gives up, and the car has to deal with it. |
|  | `_drive()` | Steps one car and records its splits. |
|  | `_after_words()` | What they have to say about it, once per person and result. |

Back to [[Architecture]] or [[Code files]].

> [!info]- Made from `game/race/race.gd`
> Refreshed by `tools/build_vault.py`. Write below **My notes**, that part is kept.

## My notes
