---
tags: [project]
---
# How to use this vault

Start at [[Home]]. `Ctrl+O` jumps to any note, `Ctrl+G` opens the graph. Its colours: cars red, people yellow, game systems blue, code green, look purple, project grey.

## Two kinds of notes

| | Written notes | Notes from the game |
|---|---|---|
| Examples | [[Makobook]], [[Story]], [[Art style]] | [[Cars]], racers, [[Jobs]], [[Tires]], code files |
| Who changes them | You and Claude, freely | A script, from the game's own files |
| Safe to edit? | Everything | Only below **My notes**. That part is always kept |

## Refreshing the notes from the game

After changing the game's data or code:

```powershell
& D:\5.3\python\bin\python.exe D:\pixel\tools\build_vault.py
```

It rewrites the second kind, and checks every link in the whole vault. It never touches written notes or maps you have moved around. Two extras:

- `--facts` also runs the game once, for new horsepower numbers, times and pictures.
- `--maps` draws the maps again from scratch. Your own changes to them are lost.

## Where the truth is

- **What the game should become:** [[GDD]].
- **What it is today:** these notes.
- **Exact numbers:** the files in [[Data files]].
