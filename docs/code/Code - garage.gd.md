---
tags: [code]
lines: 793
---
# garage.gd

`game/garage/garage.gd`, 793 lines

The driveway: your car on the left, what you can do with it on the right. Drag on the car to look around. All rules live in game.gd; this only shows them.

**Uses:** [[Code - car_view.gd]] · [[Code - game.gd]] · [[Code - market.gd]] · [[Code - menu.gd]] · [[Code - phone.gd]] · [[Code - pixel_view.gd]] · [[Code - talk.gd]]

Nothing else uses it.



## What is in it

| Part | Function | What it does |
|---|---|---|
| World | `_input()` | A tap skips the job scene, Escape opens the menu. |
| World | `_set_lift()` | Puts the car up: on the lift if you have one, otherwise on four stands. |
| Pages | `_follow_hint()` | Goes to the place the hint talks about. |
| Pages | `open_job_for()` | Opens the job that fits this part, with the part already picked. Works for parts you own and new ones. |
| Doing things | `_work()` | Plays a short scene while the clock runs, then shows how it went. |

Back to [[Architecture]] or [[Code files]].

> [!info]- Made from `game/garage/garage.gd`
> Refreshed by `tools/build_vault.py`. Write below **My notes**, that part is kept.

## My notes
