---
tags: [code]
lines: 480
---
# market.gd

`game/market.gd`, 480 lines

Buying and selling: Makobook ads, haggling, visits, Tunershop orders and the forum. Works on the save game in Game.data. No graphics here. 

**Uses:** [[Code - game.gd]]

**Used by:** [[Code - game.gd]] · [[Code - garage.gd]] · [[Code - phone.gd]]

**Reads:** `data/makobook.json`, see [[Data files]]

## What is in it

| Part | Function | What it does |
|---|---|---|
| Items | `build()` | Makes a part from a short description: {job, line, size}, {job, style, inch}, {job, model}, {job, engine} or {job, product}. |
| Items | `tire_price()` | Bigger and wider costs more, as everywhere. |
| Items | `modernize()` | Saves from before tire sizes and fitted body kits: old style parts are swapped for what they would be now. |
| Items | `value()` | What an honest person would pay for it used. |
| Items | `_plain()` | Parts read better in lower case, cars keep their name. |
| Ads | `car_item()` | Wraps a car you own, or one that is for sale, as an item. |
| Ads | `_random_part()` | A used part somebody might sell. Two out of three are for a car you own. |
| Ads | `first_ad()` | One of the three cars you can start with. The sellers are real, but the dice are not: no faults, and they always answer. |
| Ads | `_left_on_seen()` | True when the seller reads the message and simply never answers. |
| Ads | `offers()` | Three sensible offers below the current price. |
| Ads | `expert()` | Knowing the subject: a forum thread or some experience. |
| Ads | `subject()` | What you need to know about to judge this ad. |
| Ads | `point_out()` | Show the seller what is wrong with it. |
| Ads | `room_for_car()` | Cars you put up for sale stay on the driveway until somebody collects them. |
| Tunershop | `order()` | make: see build(). |
| Selling | `sell_car()` | Puts data.garage[i] up for sale. The car you are using can't be sold, so you always keep one. |
| Overnight | `new_day()` | Moves everything on by a day. Returns the news for the morning. |

Back to [[Architecture]] or [[Code files]].

> [!info]- Made from `game/market.gd`
> Refreshed by `tools/build_vault.py`. Write below **My notes**, that part is kept.

## My notes
