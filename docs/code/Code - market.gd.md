---
tags: [code]
lines: 729
---
# market.gd

`game/market.gd`, 729 lines

Buying and selling: Makobook ads, haggling, visits, Tunershop orders and the forum. Works on the save game in Game.data. No graphics here. 

**Uses:** [[Code - game.gd]]

**Used by:** [[Code - game.gd]] · [[Code - garage.gd]] · [[Code - phone.gd]] · [[Code - test_garage.gd]] · [[Code - test_harbour.gd]]

**Reads:** `data/makobook.json`, see [[Data files]]

## What is in it

| Part | Function | What it does |
|---|---|---|
| Items | `build()` | Makes a part from a short description: {job, line, size}, {job, style, inch}, {job, model}, {job, engine} or {job, product}. |
| Items | `kit_price()` | Bumpers cost twice what goes under them. |
| Items | `kit_makes()` | "wing" or "street_wing", as in the kit's model, to what build() needs. "sport" alone is every piece of it. |
| Items | `_any_kit()` | Any kit that has this piece. The plain ones are everywhere, the wild ones are rare. |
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
| Sealed containers | `lots()` | Three containers on the quay every third day, once the Harbour knows you. [] on other days. |
| Sealed containers | `next_lots()` | Days until the next auction, 0 when it is today. |
| Sealed containers | `make_lot()` | What is inside decides the form, never the other way round: weight, country and port are always true. The sentence is honest about rubbish, and a valuable load may hide behind a dull one. |
| Sealed containers | `_container_part()` | A used part worth taking home: good tires, wheels, a kit, carbon or a race gearbox. |
| Sealed containers | `_rivals_bid()` | The regulars bid against each other from this price on. Whoever wants it most holds it, at one step over the second. |
| Sealed containers | `bid()` | You bid. The regulars answer, or it is yours. |
| Sealed containers | `open_lot()` | Pay, open the doors, and take what is inside. A car with no room at home goes to the scrap dealer for half. Returns what happened. |
| Overnight | `new_day()` | Moves everything on by a day. Returns the news for the morning. |
| Ferdi's tip | `tip()` | The ad Ferdi found for you, or {}. |
| Ferdi's tip | `can_win()` | Can this car, fully built, beat the next one who only races for cars? The list was measured, test_harbour.gd checks it. |
| Ferdi's tip | `_stuck()` | Next is somebody who only races for cars, and nothing you own will ever be quick enough. |
| Ferdi's tip | `_look_around()` | Without luck a car like that took up to 99 days to turn up. So Ferdi asks around, and within a week there is one. He looked under it: nothing is wrong with it, and it waits for you. Returns the news. |

Back to [[Architecture]] or [[Code files]].

> [!info]- Made from `game/market.gd`
> Refreshed by `tools/build_vault.py`. Write below **My notes**, that part is kept.

## My notes
