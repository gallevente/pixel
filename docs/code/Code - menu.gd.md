---
tags: [code]
lines: 283
---
# menu.gd

`game/garage/menu.gd`, 283 lines

Title screen, settings and the pause menu during a race. Keeps working while the game is paused.

**Uses:** [[Code - game.gd]] · [[Code - hud.gd]]

**Used by:** [[Code - garage.gd]] · [[Code - phone.gd]] · [[Code - photo.gd]] · [[Code - race.gd]] · [[Code - vinyl.gd]]



## What is in it

| Part | Function | What it does |
|---|---|---|
|  | `_chapters()` | For testing: every chapter from a clean start, or on from where you left it. |
|  | `_page()` | An empty page that scrolls, with a way back. |
|  | `_credits()` | Who made it, and the licences that have to come with every copy. Godot knows its own, and those of all it is built from. |
|  | `_flow()` | These texts are cut into lines for a wide screen. Only the empty lines stay. |
|  | `_sound_and_screen()` | redraw: the page to build again after a change. |

Back to [[Architecture]] or [[Code files]].

> [!info]- Made from `game/garage/menu.gd`
> Refreshed by `tools/build_vault.py`. Write below **My notes**, that part is kept.

## My notes
