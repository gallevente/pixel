---
tags: [code]
---
# Data files

Everything you can change without programming. All in `game/data`.

| File | What is in it | Notes made from it |
|---|---|---|
| `blocks.json`, `industrial.json` | One district each: racers, boss, dialogue, story, weather | [[The Board]] and every racer |
| `variants.json` | The types every car was sold as, and how rare each one is | [[Factory types]] |
| `engines.json` | All engines. Litres, horsepower and torque are enough, the game works out the rest | [[Engine swaps]] |
| `cars.json` | Prices, colours, tire sizes and engines that fit, body kits | [[Cars]] |
| `<car>.tres` | Engine, gears, weight, drive, grip | [[Cars]] |
| `tires.json` | Sizes, brands, tire lines, rims | [[Tires]], [[Wheels]] |
| `garage.json` | Skills, tools, jobs, roads, paint colours, tuning sliders | [[Jobs]], [[Tools]], [[Tuning]], [[Roads]] |
| `makobook.json` | Sellers, ad texts, faults, forum threads, buyers | [[Sellers]], [[Hidden faults]] |

Anything with `"from": 11` waits until that many racers are beaten. 11 is the Industrial zone.

After changing something:

1. Run the [[Tests]].
2. Refresh these notes, see [[How to use this vault]].

New faces, tire sizes or car shapes also need their Blender script. See [[Build scripts]].
