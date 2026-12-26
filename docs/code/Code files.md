---
tags: [code]
---
# Code files

22 scripts, 9549 lines. How they fit together: [[Architecture]] and [[Code map.canvas|Code map]].

| Script | Lines | What it is |
|---|---|---|
| [[Code - game.gd]] | 1946 | Everything that happens outside a race: money, clock, skills, jobs, wear and saving. |
| [[Code - test_garage.gd]] | 1097 | Run: godot --headless --path game --script res://test_garage.gd In three parts at the same time, half a minute each: add -- basics, -- types or -- later Checks jobs, skills, wear, tuning and saving. |
| [[Code - garage.gd]] | 1095 | The driveway: your car on the left, what you can do with it on the right. |
| [[Code - market.gd]] | 675 | Buying and selling: Makobook ads, haggling, visits, Tunershop orders and the forum. |
| [[Code - test_harbour.gd]] | 607 | Run: godot --headless --path game --script res://test_harbour.gd Chapter three: nitrous, reputation, races for cars, Dino, Kostas and Dominik, Brown, containers, carbon and the race gearbox. |
| [[Code - phone.gd]] | 584 | Your phone: Makobook, Tunershop, ShitboxForum and your own parts. |
| [[Code - test_play.gd]] | 638 | A bot that plays the whole game with the real screens: it buys a car, follows the hints, works, races and sleeps. |
| [[Code - race.gd]] | 435 | One drag race: the lights, the two cars, the weather and the time slip. |
| [[Code - car_view.gd]] | 339 | Shows a CarSim: model, wheels, body movement, smoke and sound. |
| [[Code - hud.gd]] | 316 | Dials, lights, touch controls and the time slip. |
| [[Code - street.gd]] | 275 | Puts a street together from the models of a district: road, buildings, props, lamps and the crowd. |
| [[Code - photo_booth.gd]] | 198 | Takes pixel photos of parts, cars and people with a tiny camera of its own. |
| [[Code - pixel_view.gd]] | 191 | A 3D world drawn at about 360 lines and scaled up with hard pixels. |
| [[Code - car_sim.gd]] | 208 | Straight-line car physics. |
| [[Code - test_physics.gd]] | 161 | Run: godot --headless --path game --script res://race/test_physics.gd Checks the physics against the targets in GDD.md section 4. |
| [[Code - menu.gd]] | 185 | Title screen, settings and the pause menu during a race. |
| [[Code - test_start.gd]] | 143 | Run: godot --headless --path game --script res://test_start.gd Plays the first day by pressing the real buttons: no car, three ads, haggling, the first race. |
| [[Code - test_pause.gd]] | 178 | Run: godot --headless --path game --script res://test_pause.gd Checks the pause menu in a race with real keys, touches and clicks. |
| [[Code - talk.gd]] | 103 | A short scene: one face and one line at a time. |
| [[Code - sounds.gd]] | 66 | Placeholder sounds made in code. |
| [[Code - car_spec.gd]] | 67 | Everything the physics needs to know about one car. |
| [[Code - ai_driver.gd]] | 42 | Drives a CarSim with human mistakes. |

## Shaders

| Shader | What it does |
|---|---|
| `paint.gdshader` | All car paint. quality 0 = first time with a spray can, 1 = better than factory. |
| `pixel.gdshader` | Pixel look: hard pixels, few colours, light ordered dithering. |
| `shaft.gdshader` | Sunlight in dusty air, below a skylight. Strongest under the roof. |
| `water.gdshader` | The Danube. Everything behind it stands upside down below the surface (see street.gd), and this blurs that into |
| `wet.gdshader` | Wet ground: mirrors what is on the screen, most of all in the puddles. |

See [[Textures and light]].

> [!info]- Made from the scripts in `game`
> Refreshed by `tools/build_vault.py`. Write below **My notes**, that part is kept.

## My notes
