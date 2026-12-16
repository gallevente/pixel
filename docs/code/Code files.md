---
tags: [code]
---
# Code files

18 scripts, 5163 lines. How they fit together: [[Architecture]] and [[Code map.canvas|Code map]].

| Script | Lines | What it is |
|---|---|---|
| [[Code - game.gd]] | 880 | Everything that happens outside a race: money, clock, skills, jobs, wear and saving. |
| [[Code - garage.gd]] | 793 | The driveway: your car on the left, what you can do with it on the right. |
| [[Code - test_garage.gd]] | 488 | Run: godot --headless --path game --script res://test_garage.gd Checks jobs, skills, wear, tuning and saving. |
| [[Code - phone.gd]] | 432 | Your phone: Makobook, Tunershop, ShitboxForum and your own parts. |
| [[Code - market.gd]] | 445 | Buying and selling: Makobook ads, haggling, visits, Tunershop orders and the forum. |
| [[Code - race.gd]] | 439 | One drag race: builds the street, runs the lights, the two cars and the time slip. |
| [[Code - car_view.gd]] | 265 | Shows a CarSim: model, wheels, body movement, smoke and sound. |
| [[Code - photo_booth.gd]] | 197 | Takes pixel photos of parts, cars and people with a tiny camera of its own. |
| [[Code - hud.gd]] | 203 | Dials, lights, touch controls and the time slip. |
| [[Code - pixel_view.gd]] | 184 | A 3D world drawn at about 360 lines and scaled up with hard pixels. |
| [[Code - menu.gd]] | 159 | Title screen, settings and the pause menu during a race. |
| [[Code - car_sim.gd]] | 162 | Straight-line car physics. |
| [[Code - test_physics.gd]] | 115 | Run: godot --headless --path game --script res://race/test_physics.gd Checks the physics against the targets in GDD.md section 4. |
| [[Code - test_pause.gd]] | 145 | Run: godot --headless --path game --script res://test_pause.gd Checks the pause menu in a race with real keys, touches and clicks. |
| [[Code - talk.gd]] | 103 | A short scene: one face and one line at a time. |
| [[Code - sounds.gd]] | 65 | Placeholder sounds made in code. |
| [[Code - car_spec.gd]] | 48 | Everything the physics needs to know about one car. |
| [[Code - ai_driver.gd]] | 40 | Drives a CarSim with human mistakes. |

## Shaders

| Shader | What it does |
|---|---|
| `paint.gdshader` | All car paint. quality 0 = first time with a spray can, 1 = better than factory. |
| `pixel.gdshader` | Pixel look: hard pixels, few colours, light ordered dithering. |
| `shaft.gdshader` | Sunlight in dusty air, below a skylight. Strongest under the roof. |
| `wet.gdshader` | Wet ground: mirrors what is on the screen, most of all in the puddles. |

See [[Textures and light]].

> [!info]- Made from the scripts in `game`
> Refreshed by `tools/build_vault.py`. Write below **My notes**, that part is kept.

## My notes
