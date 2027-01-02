---
tags: [code]
lines: 580
---
# race.gd

`game/race/race.gd`, 580 lines

One drag race: the lights, the two cars, the weather and the time slip. The street comes from street.gd. Touch: right thumb = gas (slide up for more), left thumb = GO / shift, and the small button next to it = one gear down. Keyboard: Up or W = full gas, Down or S = launch revs on the line and half gas after that, Space = GO / shift, Left or A = one gear down, Right or D = nitrous, Enter = again, Escape = pause.

**Uses:** [[Code - ai_driver.gd]] · [[Code - board.gd]] · [[Code - car_sim.gd]] · [[Code - car_view.gd]] · [[Code - game.gd]] · [[Code - hud.gd]] · [[Code - menu.gd]] · [[Code - photo.gd]] · [[Code - pixel_view.gd]] · [[Code - street.gd]] · [[Code - talk.gd]]

Nothing else uses it.



## What is in it

| Part | Function | What it does |
|---|---|---|
|  | `_pause()` | Stopping early is free, until something breaks: from then on the race counts as lost. |
|  | `_take_photo()` | The menu has just closed. It comes back when you have your picture. |
|  | `_speed()` | 1 = as always. The sound gets deeper with it. |
|  | `_burn()` | Warm tires grip better, cooked ones worse. Who doesn't want to just doesn't touch the gas. |
|  | `_stage()` | On to the line, and the lights. |
|  | `_teach()` | One step at a time. The lights wait until a beginner holds good revs. |
|  | `_turn_weather()` | Rain starts, gets worse or stops, for both cars at the same time. |
|  | `_mood()` | Light, rain, puddles and sound for this sky. |
|  | `_break()` | The weakest part gives up, and the car has to deal with it. |
|  | `_drive()` | Steps one car and records its splits. |
|  | `_shift_down()` | Saves a run after shifting too early. At the wrong speed it is a money shift, and the engine pays for it. |
|  | `_spray()` | The new name on the Board, before the time slip. |
|  | `_after_words()` | What they have to say about it, once per person and result. |
|  | `_close_finish()` | Both cars get to the line within a blink of each other, and the first one is almost there. |

Back to [[Architecture]] or [[Code files]].

> [!info]- Made from `game/race/race.gd`
> Refreshed by `tools/build_vault.py`. Write below **My notes**, that part is kept.

## My notes
