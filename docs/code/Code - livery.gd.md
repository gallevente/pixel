---
tags: [code]
lines: 411
---
# livery.gd

`game/livery.gd`, 411 lines

Vinyl on a car: up to twelve layers, drawn into one picture that paint.gdshader lays round the body. Upper strip: the side with the nose to the left. Middle: the other side, same design, but with readable text. Below: from above. 

Stands on its own.

**Used by:** [[Code - car_view.gd]] · [[Code - game.gd]] · [[Code - vinyl.gd]]



## What is in it

| Part | Function | What it does |
|---|---|---|
|  | `picture()` | The finished picture for a car. It is empty until the next frame has been drawn. |
| Rules | `tidy()` | Only what the editor could have made, whatever a save file says. |
| Rules | `shade()` | One of SHADES of a colour. |
| Rules | `unfit()` | Do the texts on the sides, or those seen from above, say something forbidden? |
| Rules | `letters()` | What is left of a text when only letters, digits and a few signs count. Dashes and bars would be building blocks. |
| Rules | `forbidden()` | Would anybody have to be ashamed of these texts, one by one or side by side? |
| Rules | `_plain()` | Capitals only. swap: digits that stand for letters become those letters. |
| Rules | `_single()` | Without doubled letters: NNAAZZII |
| Rules | `none()` | What a car without vinyl has. |
| Rules | `stuck_on()` | The same design after somebody has put it on by hand. fit: how good they are, 0 to 100. |
| Drawing | `_draw_row()` | row 0: a side with the nose to the left, 1: with the nose to the right, 2: from above, nose to the right. |
| Drawing | `small()` | For a button: one layer in the middle, as big as it fits. |
| Drawing | `under()` | The uppermost layer at this spot of the car, or -1. |
| Drawing | `_big()` | Font size for capitals this many dots high: 7 of the 10 dots of a line. |
| Drawing | `_band()` | The nose is to the right. t: how thick. |

Back to [[Architecture]] or [[Code files]].

> [!info]- Made from `game/livery.gd`
> Refreshed by `tools/build_vault.py`. Write below **My notes**, that part is kept.

## My notes
