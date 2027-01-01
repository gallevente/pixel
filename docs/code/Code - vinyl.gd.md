---
tags: [code]
lines: 241
---
# vinyl.gd

`game/garage/vinyl.gd`, 241 lines

The vinyl shop inside the job page: stripes, stickers, numbers and text, put together right on the car. Trying out is free. What is allowed is decided in livery.gd.

**Uses:** [[Code - game.gd]] · [[Code - livery.gd]]

**Used by:** [[Code - garage.gd]]



## What is in it

| Part | Function | What it does |
|---|---|---|
|  | `plates()` | The number plate, on the page about the car. |
| Changing things | `change()` | false when the rules don't allow it. Then the layer stays as it was. |
| Changing things | `touch()` | Your finger on the car. true: it holds a layer, so the view doesn't turn. |
| Building blocks | `field()` | A line to type in. checked: gets the text and gives back what is left of it. |
| Building blocks | `_chip()` | A button with a picture of a layer on it, or only its colour. |

Back to [[Architecture]] or [[Code files]].

> [!info]- Made from `game/garage/vinyl.gd`
> Refreshed by `tools/build_vault.py`. Write below **My notes**, that part is kept.

## My notes
