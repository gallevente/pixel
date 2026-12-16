---
tags: [code]
---
# Architecture

Godot 4.8, GDScript, Mobile renderer. See it drawn in [[Code map.canvas|Code map]].

## The one rule

**Rules don't know about graphics, graphics don't decide rules.** [[Code - game.gd]] and [[Code - market.gd]] hold everything that counts and can run without a window. The screens only show it and pass on what you press. That is why almost everything can be tested in seconds.

| Layer | Files | Job |
|---|---|---|
| **Data** | `game/data/*.json`, `*.tres` | All content. See [[Data files]] |
| **Rules** | [[Code - game.gd]], [[Code - market.gd]] | Money, clock, jobs, wear, trading, saving |
| **Physics** | [[Code - car_sim.gd]], [[Code - car_spec.gd]], [[Code - ai_driver.gd]] | One race, without pictures |
| **Screens** | [[Code - garage.gd]], [[Code - phone.gd]], [[Code - race.gd]], [[Code - menu.gd]], [[Code - hud.gd]], [[Code - talk.gd]] | What you see and press |
| **Drawing** | [[Code - pixel_view.gd]], [[Code - car_view.gd]], [[Code - photo_booth.gd]], shaders | The pixel world |

## Two scenes

There are only two: the garage (also title screen and phone) and the race. Both build their world in code from the Blender models.

## Good to know

- `Game` is loaded once and lives through every scene change. It holds the save in `Game.data`.
- Cars are always drawn by [[Code - car_view.gd]], in the garage, the race and on photos, so they look the same everywhere.
- Content needs no new code: a racer, a seller or a job is a line in a data file.
