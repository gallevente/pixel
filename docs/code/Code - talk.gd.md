---
tags: [code]
lines: 103
---
# talk.gd

`game/talk.gd`, 103 lines

A short scene: one face and one line at a time. Tap or press Space for the next line, or skip it all.

**Uses:** [[Code - game.gd]] · [[Code - hud.gd]] · [[Code - photo_booth.gd]]

**Used by:** [[Code - garage.gd]] · [[Code - race.gd]]



## What is in it

| Part | Function | What it does |
|---|---|---|
|  | `play()` | lines: [[who, text], ...]. Comes back when everything is said or skipped. |
|  | `_input()` | Takes every tap and key while somebody is talking, so nothing behind it reacts. |

Back to [[Architecture]] or [[Code files]].

> [!info]- Made from `game/talk.gd`
> Refreshed by `tools/build_vault.py`. Write below **My notes**, that part is kept.

## My notes
