---
tags: [code]
lines: 381
---
# test_texts.gd

`game/test_texts.gd`, 381 lines

Run: godot --headless --path game --language de --script res://test_texts.gd Opens every screen and looks for text without enough room, and for English that was forgotten. Works in English too. With `-- <folder>` and without --headless it also saves a picture of every screen.

Stands on its own.

Nothing else uses it.



## What is in it

| Part | Function | What it does |
|---|---|---|
|  | `sideways()` | On a strip that scrolls sideways it may stick out, like the tools of the vinyl editor. |
|  | `look()` | Checks everything that is on the screen now. legal: licences stay in English. |
| Every line of the story, and everything in a race | `said()` | Every [who, text] in a file. |
| Every screen | `looks()` | The vinyl editor with one of everything, and photo mode. |

Back to [[Architecture]] or [[Code files]].

> [!info]- Made from `game/test_texts.gd`
> Refreshed by `tools/build_vault.py`. Write below **My notes**, that part is kept.

## My notes
