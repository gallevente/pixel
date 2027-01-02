---
tags: [code]
lines: 1226
---
# garage.gd

`game/garage/garage.gd`, 1226 lines

The driveway: your car on the left, what you can do with it on the right. Drag on the car to look around. All rules live in game.gd; this only shows them.

**Uses:** [[Code - car_sim.gd]] · [[Code - car_view.gd]] · [[Code - game.gd]] · [[Code - hud.gd]] · [[Code - market.gd]] · [[Code - menu.gd]] · [[Code - phone.gd]] · [[Code - photo.gd]] · [[Code - photo_booth.gd]] · [[Code - pixel_view.gd]] · [[Code - talk.gd]] · [[Code - vinyl.gd]]

Nothing else uses it.



## What is in it

| Part | Function | What it does |
|---|---|---|
| World | `_sky_now()` | Race night has its own clock and its own weather. |
| World | `_input()` | A tap skips the job scene, Escape opens the menu. |
| World | `_facing()` | The nose points along +X like in a race, or the other way. |
| World | `_turn_car()` | The camera only sees one side of the car, there are walls on the other. So the car turns. |
| World | `_show_hoist()` | The hoist stands at the nose while an engine is being swapped. Returns the engine that hangs on it. |
| World | `_set_lift()` | Puts the car up: on the lift if you have one, otherwise on four stands. |
| Interface | `say()` | choices: [[text on the button, what it does], ...]. Without them there is an OK button, and nothing waits for it. |
| Pages | `_page_name()` | A name for what the panel shows, so every list can remember its place. |
| Pages | `_turn_page()` | Back where you were on a list. One job, ad, part or container always starts at the top. |
| Pages | `_follow_hint()` | Goes to the place the hint talks about. |
| Pages | `welcome()` | The first car has just been paid for: it stands on the driveway, and the story can begin. |
| Pages | `open_job_for()` | Opens the job that fits this part, with the part already picked. Works for parts you own and new ones. |
| Pages | `fit_text()` | Can this part go on the car now? In words, and in a color: green now, orange not yet, red never. |
| Pages | `_morning()` | What people have to say, and what happened overnight. When Ferdi has found something, he comes first. |
| Pages | `_describe_engine()` | What this engine would do for the car, before you pay for it. |
| Pages | `_stranger_row()` | Somebody who isn't on the Board and doesn't want to be. The picture shows the car. |
| Races for cars | `_offer_keys()` | Both cars next to each other, and a way out. Then the same question again. |
| Races for cars | `_after_bet()` | Back from the harbour. Whatever happened there has to be settled first, also after closing the game in the middle of it. |
| Races for cars | `_fathers_car()` | Dominik is standing at the end of the quay. |
| Doing things | `_work()` | Plays a short scene while the clock runs, then shows how it went. |

Back to [[Architecture]] or [[Code files]].

> [!info]- Made from `game/garage/garage.gd`
> Refreshed by `tools/build_vault.py`. Write below **My notes**, that part is kept.

## My notes
