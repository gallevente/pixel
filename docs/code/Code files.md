---
tags: [code]
---
# Code files

29 scripts, 12598 lines. How they fit together: [[Architecture]] and [[Code map.canvas|Code map]].

| Script | Lines | What it is |
|---|---|---|
| [[Code - game.gd]] | 2112 | Everything that happens outside a race: money, clock, skills, jobs, wear and saving. |
| [[Code - test_garage.gd]] | 1097 | Run: godot --headless --path game --script res://test_garage.gd In three parts at the same time, half a minute each: add -- basics, -- types or -- later Checks jobs, skills, wear, tuning and saving. |
| [[Code - garage.gd]] | 1220 | The driveway: your car on the left, what you can do with it on the right. |
| [[Code - test_harbour.gd]] | 833 | Run: godot --headless --path game --script res://test_harbour.gd Chapter three: nitrous, reputation, races for cars, Dino, Kostas and Dominik, Brown, containers, carbon and the race gearbox. |
| [[Code - market.gd]] | 729 | Buying and selling: Makobook ads, haggling, visits, Tunershop orders and the forum. |
| [[Code - phone.gd]] | 643 | Your phone: Makobook, Tunershop, ShitboxForum and your own parts. |
| [[Code - test_play.gd]] | 644 | A bot that plays the whole game with the real screens: it buys a car, follows the hints, works, races and sleeps. |
| [[Code - race.gd]] | 577 | One drag race: the lights, the two cars, the weather and the time slip. |
| [[Code - car_view.gd]] | 514 | Shows a CarSim: model, wheels, body movement, smoke and sound. |
| [[Code - livery.gd]] | 343 | Vinyl on a car: up to twelve layers, drawn into one picture that paint.gdshader lays round the body. |
| [[Code - pixel_view.gd]] | 369 | A 3D world drawn at about 360 lines and scaled up with hard pixels. |
| [[Code - hud.gd]] | 364 | Dials, lights, touch controls and the time slip. |
| [[Code - test_texts.gd]] | 369 | Run: godot --headless --path game --language de --script res://test_texts.gd Opens every screen and looks for text without enough room, and for English that was forgotten. |
| [[Code - street.gd]] | 303 | Puts a street together from the models of a district: road, buildings, props, lamps and the crowd. |
| [[Code - test_pause.gd]] | 321 | Run: godot --headless --path game --script res://test_pause.gd Checks the pause menu in a race and the credits with real keys, touches and clicks. |
| [[Code - test_livery.gd]] | 273 | Vinyl: what may be on a car, the editor with a real finger, the job, and what happens to it later. |
| [[Code - menu.gd]] | 283 | Title screen, settings and the pause menu during a race. |
| [[Code - vinyl.gd]] | 241 | The vinyl shop inside the job page: stripes, stickers, numbers and text, put together right on the car. |
| [[Code - photo.gd]] | 227 | Photo mode, in the garage and in a paused race: the world stands still, the buttons go, and you walk round your car. |
| [[Code - photo_booth.gd]] | 198 | Takes pixel photos of parts, cars and people with a tiny camera of its own. |
| [[Code - car_sim.gd]] | 238 | Straight-line car physics. |
| [[Code - test_physics.gd]] | 161 | Run: godot --headless --path game --script res://race/test_physics.gd Checks the physics against the targets in GDD.md section 4. |
| [[Code - test_start.gd]] | 143 | Run: godot --headless --path game --script res://test_start.gd Plays the first day by pressing the real buttons: no car, three ads, haggling, the first race. |
| [[Code - board.gd]] | 85 | The moment after you take somebody's place: his name gets crossed out, and yours is sprayed over it. |
| [[Code - talk.gd]] | 103 | A short scene: one face and one line at a time. |
| [[Code - car_spec.gd]] | 76 | Everything the physics needs to know about one car. |
| [[Code - engine_sound.gd]] | 47 | An engine you can rev. |
| [[Code - ai_driver.gd]] | 42 | Drives a CarSim with human mistakes. |
| [[Code - sounds.gd]] | 43 | Sounds made in code. |

## Shaders

| Shader | What it does |
|---|---|
| `paint.gdshader` | All car paint. quality 0 = first time with a spray can, 1 = better than factory. |
| `paint_light.gdshader` | For weak phones: cars that are painted well anyway. The work of a beginner keeps its clouds and orange peel. |
| `pixel.gdshader` | Pixel look: hard pixels, few colours, light ordered dithering. |
| `shaft.gdshader` | Sunlight in dusty air, below a skylight. Strongest under the roof. |
| `water.gdshader` | The Danube. Everything behind it stands upside down below the surface (see street.gd), and this blurs that into |
| `wet.gdshader` | Wet ground: mirrors what is on the screen, most of all in the puddles. |

See [[Textures and light]].

> [!info]- Made from the scripts in `game`
> Refreshed by `tools/build_vault.py`. Write below **My notes**, that part is kept.

## My notes
