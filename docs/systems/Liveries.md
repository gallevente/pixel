---
tags: [system, looks]
gdd: "10"
---
# Liveries

Stripes, stickers, numbers and text on your car. On the JOBS page under LOOKS: **Stripes and stickers**.

1. **DESIGN IT** opens the editor: the car fills the screen, the tools are a bar below it.
2. Add a layer, or take one of the 14 ready designs and change it.
3. Drag it on the car, also over the edge onto the roof and back. From low down the roof is only a line: pull past it, and the layer lands in the middle while the camera goes up. Next to the car you turn the view, TURN CAR shows the other side.
4. Two fingers make it bigger and turn it. On a PC that is the mouse wheel, with Shift it turns. SIZE has sliders for both.
5. 18 stripes, 24 stickers, 16 colours with seven shades each. UNDO takes back up to 40 steps.
6. DONE, or the back button, goes back to the job. Trying out is free. Putting it on costs €15 and €5 per layer, and 5 hours.

How it looks then depends on your Body level, see [[Skills]]: bubbles, creases and crooked numbers at first, like printed at level 10. [[Uncle Ferdi]] does it decently.

- Both sides get the same design. Text is readable on both.
- Paint or swap a panel, and the vinyl on it is gone. Your design stays in the editor, so you can put it on again.
- Up to 9 points of [[Style and crowd|style]].
- It works on every car you can own, also on carbon, and it goes with the car when you lose it.

**Number plates:** your own text on the CAR page, €25, up to 8 letters. You read it best in [[Photo mode]].

## No banned symbols

The pieces are chosen so that one can't be put together. That is safer than recognising it afterwards.

| Rule | Why |
|---|---|
| Stripes run right across the car and lean 15° at most | Hooked crosses and runes need short bars that end |
| 24 compact stickers, none smaller than 12 cm | No crosses, stars, bolts, arrows, skulls or eagles, no suns, moons, frogs, pigs or ghosts, and nothing to draw with |
| 12 layers, 4 of them texts | Fifty, as planned before, would be enough for a mosaic |
| Stripes below stickers below text | Nothing can be cut out by covering it |
| No dashes, bars or slashes in texts | They are little building blocks |
| A list of words, codes and numbers | Also finds them with spaces, doubled letters, digits for letters, and spread over two texts |

88 is not possible as a race number, 1988 is. Ordinary swearing is allowed. **It stops what people usually try, not everybody.** Somebody who spends an evening on it finds a word the list doesn't know. The list is at the top of `livery.gd`. Online racing would also need a button to report a car.

## How it works

`livery.gd` draws the layers into one picture: both sides, and from above. The paint shader lays it round the body, because all panels of a car share one origin. So no car needs a map of its own. The editor is `garage/vinyl.gd`. Stickers are drawn by `art/build_stickers.py`. Checked by `test_livery.gd`, with a real finger on the car.
