---
tags: [code]
lines: 880
---
# game.gd

`game/game.gd`, 880 lines

Everything that happens outside a race: money, clock, skills, jobs, wear and saving. Loaded once as the global "Game". No graphics here, so it can be tested on its own.

**Uses:** [[Code - ai_driver.gd]] · [[Code - car_sim.gd]] · [[Code - car_spec.gd]] · [[Code - market.gd]]

**Used by:** [[Code - car_view.gd]] · [[Code - garage.gd]] · [[Code - market.gd]] · [[Code - menu.gd]] · [[Code - phone.gd]] · [[Code - photo_booth.gd]] · [[Code - race.gd]] · [[Code - talk.gd]]

**Reads:** `data/<car>.tres`, `data/blocks.json`, `data/cars.json`, `data/garage.json`, `data/tires.json`, see [[Data files]]

## What is in it

| Part | Function | What it does |
|---|---|---|
| Sound and settings | `play()` | Plays one of the sounds in game/sounds. |
| Sound and settings | `is_fresh()` | Nothing has happened in this game yet. |
| Sound and settings | `start_over()` | A new game. The old one is kept as a copy, under a name that is never used twice. |
| Cars | `make_car()` | A used car in about this condition. An empty color means as modelled. |
| Cars | `_modernize()` | Saves from before tire sizes and fitted body kits. |
| Cars | `colors()` | Material colors for CarView. The dark lines round doors follow the paint. |
| Cars | `switch_car()` | Makes data.garage[i] the current car and parks this one in its place. |
| Cars | `_for_each_car()` | Runs something for every car you own, whichever one is current. |
| Weather | `surface()` | Grip of tonight's road. |
| Weather | `wet_work()` | Rain only bothers you when you work outside. |
| The Board | `next_rival()` | The one to beat now. Once everybody is beaten it stays on the boss. |
| The Board | `my_rank()` | Your own place, or 0 while you are not on the Board yet. |
| The Board | `prize()` | Full prize for taking somebody's place, half for beating them again. |
| The Board | `tell()` | Lines that were not heard yet. They count as heard from now on. |
| The Board | `hint()` | One sentence on what to do next, so nobody has to guess. Also sets hint_to, the place to do it. |
| The Board | `_idea()` | The cheapest thing that still helps. Looks at today's ads first, because used is cheaper. |
| The Board | `_find()` | Points at the best affordable ad for this job, or at the job itself when there is none. |
| Skills | `learn()` | Returns how many levels were gained. |
| Jobs | `_new()` | Something from the shop, described by what market.build() needs to make it. |
| What fits what | `size_of()` | "195/55 R16" -> width in mm, side height in percent, rim in inches and the real outer radius in metres. |
| What fits what | `spare_tires()` | Tires lying around that go on rims of this size, best first. |
| What fits what | `misfit()` | Empty when this part goes on the current car, otherwise why it doesn't. |
| What fits what | `style()` | How much people turn their heads, from 0 to about 100. The crowd tips for it. |
| What fits what | `my_hours()` | How long it takes you today. Rain on the driveway adds half, a lift takes a third off. |
| What fits what | `missing_tool()` | The tool you still have to buy for this job, or "". A lift does what jack stands do. |
| What fits what | `expected_fit()` | Expected fit quality without the luck. |
| What fits what | `blocked()` | Empty when you can do it yourself, otherwise the reason why not. |
| What fits what | `work()` | Works until the job is done or the day is over. Returns the result when finished. |
| What fits what | `_take_off()` | Puts what is fitted now with your other parts. |
| The car | `worn()` | Share of performance lost to wear. |
| The car | `_stock()` | duplicate() alone would share the torque curve with the original, so copy it too. |
| The car | `spec()` | Your car as it is now, ready for the physics. Pass a tune to try one out. |
| The car | `_on_the_road()` | Tire and rim size. Wide grips, narrow rolls. A tall side forgives, a low one snaps loose. Big rims look great and are heavy to spin up. |
| Wear and risk | `risks()` | Chance that each part lets go in the next race. as_player leaves out faults you haven't found yet. |
| Wear and risk | `ferdi_patch()` | Free, so you can never get stuck. |
| Wear and risk | `roll_failure()` | Picks what fails tonight, if anything: {slot, at} with at as a share of the distance. |
| Wear and risk | `after_race()` | Pays out and wears the car. Returns the prize. |
| Predictions | `flawless()` | A flawless run with this car: {launch, finish, spin, limiter}. Times are without reaction. |
| Predictions | `auto_tune()` | A safe, good tune. Not the best one: that is left for the player to find. |

Back to [[Architecture]] or [[Code files]].

> [!info]- Made from `game/game.gd`
> Refreshed by `tools/build_vault.py`. Write below **My notes**, that part is kept.

## My notes
