---
tags: [code]
lines: 554
---
# test_play.gd

`game/test_play.gd`, 554 lines

A bot that plays the whole game with the real screens: it buys a car, follows the hints, works, races and sleeps. Run: godot --headless --path game --script res://test_play.gd -- car=0 seed=1 days=90 until=21 car: which of the three first cars, 0 to 2.   until: stop at this many places on the Board, 21 is everybody.   skill: how well it drives.

**Uses:** [[Code - ai_driver.gd]]

Nothing else uses it.



## What is in it

| Part | Function | What it does |
|---|---|---|
| Hands and eyes | `settle()` | Waits until nobody talks, no job is playing and no message is open. |
| Hands and eyes | `tour()` | Opens every page there is and reads it, with a few odd things in the parts pile. |
| Hands and eyes | `reload()` | Saves, forgets everything, loads, and compares. |
| Hands and eyes | `difference()` | Where two saves differ first, or "". |
| Working | `do_job()` | Does it with your own hands if you can, otherwise lets Ferdi do it. Returns false when neither works. |
| Working | `get_part()` | Buys and fits the best one that can be paid for. |
| Working | `tires_for()` | The set that grips best on this road, from everything you own. |
| Working | `shop_for_car()` | Looks for something clearly faster that can be paid for. |
| Working | `service()` | What keeps the car alive. |
| Working | `clear_out()` | Puts the old stuff on makobook. |
| Working | `follow_hint()` | Goes where the orange line points. Returns false when there is nothing left to do with it today. |

Back to [[Architecture]] or [[Code files]].

> [!info]- Made from `game/test_play.gd`
> Refreshed by `tools/build_vault.py`. Write below **My notes**, that part is kept.

## My notes
