---
tags: [code]
lines: 675
---
# phone.gd

`game/garage/phone.gd`, 675 lines

Your phone: Makobook, Tunershop, ShitboxForum and your own parts. Fills the garage's side panel. The rules are in market.gd.

**Uses:** [[Code - game.gd]] · [[Code - hud.gd]] · [[Code - market.gd]] · [[Code - menu.gd]] · [[Code - photo_booth.gd]]

**Used by:** [[Code - garage.gd]]



## What is in it

| Part | Function | What it does |
|---|---|---|
| Building blocks | `_row()` | A list row with a photo, two lines of text and something on the right. |
| Building blocks | `_picture()` | The photo on the page of one thing. Tap it to see it big, next to the panel. |
| Building blocks | `go()` | Opens Makobook or Tunershop from a job. |
| Pages | `_got()` | Where you already have one of these, or "". |
| Pages | `_too_hard()` | What you still have to learn before you can fit it yourself. |
| Pages | `_choices()` | One toggle button per choice. |

Back to [[Architecture]] or [[Code files]].

> [!info]- Made from `game/garage/phone.gd`
> Refreshed by `tools/build_vault.py`. Write below **My notes**, that part is kept.

## My notes
