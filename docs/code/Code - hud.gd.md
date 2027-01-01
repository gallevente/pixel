---
tags: [code]
lines: 372
---
# hud.gd

`game/race/hud.gd`, 372 lines

Dials, lights, touch controls and the time slip. Draws at full screen resolution.

**Uses:** [[Code - car_sim.gd]]

**Used by:** [[Code - board.gd]] · [[Code - garage.gd]] · [[Code - menu.gd]] · [[Code - phone.gd]] · [[Code - photo.gd]] · [[Code - race.gd]] · [[Code - talk.gd]]



## What is in it

| Part | Function | What it does |
|---|---|---|
|  | `_down_button()` | Next to SHIFT, small and only there from second gear on: a slip of the thumb is expensive. |
|  | `_nitro_button()` | Next to the gas, above the dials, so the thumb that shifts can reach it too. |
|  | `_tires()` | How warm the tires are, before the start. |
|  | `_angle()` | Where a needle points for a share of the whole scale. |
|  | `_zone()` | A coloured band on the scale, between two shares. |
|  | `_marks()` | The marks of one dial: `steps` in all, every `big`th one longer, with a number that goes up by `each`. |
|  | `_up_light()` | Green when it is time for the next gear, red when it is late. |
|  | `_down_light()` | Orange when the engine is far below its power and the gear below would pull harder. |
|  | `_draw_dash()` | Two round dials like in an old hatchback, the gear between them, and a boost gauge on top if there is a turbo. |
|  | `_top_revs()` | The scales of the two big dials. Their marks and their needles both go by these. |
|  | `_draw_needles()` | What moves on the dashboard. |

Back to [[Architecture]] or [[Code files]].

> [!info]- Made from `game/race/hud.gd`
> Refreshed by `tools/build_vault.py`. Write below **My notes**, that part is kept.

## My notes
