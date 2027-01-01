---
tags: [code]
lines: 227
---
# photo.gd

`game/photo.gd`, 227 lines

Photo mode, in the garage and in a paused race: the world stands still, the buttons go, and you walk round your car. PC and Android: the picture goes to the pictures of the device. iPhone: to the folder of the game in the Files app. The game itself never sends one anywhere. SHARE opens the menu of the phone, and you choose.

**Uses:** [[Code - car_view.gd]] · [[Code - game.gd]] · [[Code - hud.gd]] · [[Code - menu.gd]] · [[Code - pixel_view.gd]]

**Used by:** [[Code - garage.gd]] · [[Code - race.gd]]



## What is in it

| Part | Function | What it does |
|---|---|---|
| The picture | `save()` | Puts it where you find it again. Returns the path, or "" when there is no room. |
| The picture | `_to_gallery()` | Android only takes a picture into the gallery through its own list, a plain file is refused. Before Android 10 that needs a permission, so there SHARE has to do. |
| The picture | `_show()` | The print in your hand. |
| The picture | `_share()` | Android's own menu: send it, post it, print it. Needs no permission. |

Back to [[Architecture]] or [[Code files]].

> [!info]- Made from `game/photo.gd`
> Refreshed by `tools/build_vault.py`. Write below **My notes**, that part is kept.

## My notes
