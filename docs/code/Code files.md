---
tags: [code]
---
# Code files

23 scripts, 10202 lines. How they fit together: [[Architecture]] and [[Code map.canvas|Code map]].

| Script | Lines | What it is |
|---|---|---|
| [[Code - game.gd]] | 1995 | Everything that happens outside a race: money, clock, skills, jobs, wear and saving. |
| [[Code - test_garage.gd]] | 1097 | Run: godot --headless --path game --script res://test_garage.gd In three parts at the same time, half a minute each: add -- basics, -- types or -- later Checks jobs, skills, wear, tuning and saving. |
| [[Code - garage.gd]] | 1170 | The driveway: your car on the left, what you can do with it on the right. |
| [[Code - test_harbour.gd]] | 828 | Run: godot --headless --path game --script res://test_harbour.gd Chapter three: nitrous, reputation, races for cars, Dino, Kostas and Dominik, Brown, containers, carbon and the race gearbox. |
| [[Code - market.gd]] | 729 | Buying and selling: Makobook ads, haggling, visits, Tunershop orders and the forum. |
| [[Code - phone.gd]] | 636 | Your phone: Makobook, Tunershop, ShitboxForum and your own parts. |
| [[Code - test_play.gd]] | 641 | A bot that plays the whole game with the real screens: it buys a car, follows the hints, works, races and sleeps. |
| [[Code - race.gd]] | 445 | One drag race: the lights, the two cars, the weather and the time slip. |
| [[Code - car_view.gd]] | 345 | Shows a CarSim: model, wheels, body movement, smoke and sound. |
| [[Code - hud.gd]] | 316 | Dials, lights, touch controls and the time slip. |
| [[Code - street.gd]] | 281 | Puts a street together from the models of a district: road, buildings, props, lamps and the crowd. |
| [[Code - menu.gd]] | 269 | Title screen, settings and the pause menu during a race. |
| [[Code - test_pause.gd]] | 225 | Run: godot --headless --path game --script res://test_pause.gd Checks the pause menu in a race and the credits with real keys, touches and clicks. |
| [[Code - photo_booth.gd]] | 198 | Takes pixel photos of parts, cars and people with a tiny camera of its own. |
| [[Code - pixel_view.gd]] | 191 | A 3D world drawn at about 360 lines and scaled up with hard pixels. |
| [[Code - car_sim.gd]] | 225 | Straight-line car physics. |
| [[Code - test_physics.gd]] | 161 | Run: godot --headless --path game --script res://race/test_physics.gd Checks the physics against the targets in GDD.md section 4. |
| [[Code - test_start.gd]] | 143 | Run: godot --headless --path game --script res://test_start.gd Plays the first day by pressing the real buttons: no car, three ads, haggling, the first race. |
| [[Code - talk.gd]] | 103 | A short scene: one face and one line at a time. |
| [[Code - car_spec.gd]] | 76 | Everything the physics needs to know about one car. |
| [[Code - engine_sound.gd]] | 43 | An engine you can rev. |
| [[Code - ai_driver.gd]] | 42 | Drives a CarSim with human mistakes. |
| [[Code - sounds.gd]] | 43 | Sounds made in code. |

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
