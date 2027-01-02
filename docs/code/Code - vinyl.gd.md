---
tags: [code]
lines: 531
---
# vinyl.gd

`game/garage/vinyl.gd`, 531 lines

The vinyl shop inside the job page: stripes, stickers, numbers and text, put together right on the car. DESIGN IT opens the desk: the car fills the screen, the tools are a bar below it. One finger drags a layer, also over the edge onto the roof, two fingers size and turn it. Trying out is free. What is allowed is decided in livery.gd.

**Uses:** [[Code - game.gd]] · [[Code - livery.gd]] · [[Code - menu.gd]]

**Used by:** [[Code - garage.gd]]



## What is in it

| Part | Function | What it does |
|---|---|---|
|  | `build()` | The job page. |
|  | `plates()` | The number plate, on the page about the car. |
| The desk | `_fill()` | Builds all buttons again. |
| The desk | `_tab_colour()` | The shades of the colour it has, then all the others. |
| The desk | `_type_here()` | At the top, or the keyboard of a phone would cover it. |
| Changing things | `_step()` | Remembers how it is now, for UNDO. What follows belongs to the same step until _same_step is false again. |
| Changing things | `change()` | false when the rules don't allow it. Then the layer stays as it was. |
| Changing things | `_look()` | The camera goes up to see the roof, or down again. |
| Fingers | `touch()` | Your fingers on the car. true: they work on a layer, so the view doesn't turn. |
| Fingers | `_resize()` | turn: degrees against the clock, as you see it on the screen. |
| Building blocks | `field()` | A line to type in. checked: gets the text and gives back what is left of it. |
| Building blocks | `_chip()` | A button with a picture of a layer on it, or only its colour. |

Back to [[Architecture]] or [[Code files]].

> [!info]- Made from `game/garage/vinyl.gd`
> Refreshed by `tools/build_vault.py`. Write below **My notes**, that part is kept.

## My notes
