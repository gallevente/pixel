---
tags: [system]
---
# Languages

English and German. A German phone starts in German. **LANGUAGE** on the title screen changes it at any time, and the names of the parts you own change along. Ads and messages that are already on your phone keep their language until they are gone.

**Not read by a native speaker yet.** The jokes need it most.

## How it works

- The English text in the code and in `game/data` is the key. The German is in `game/text/de.po`, 2,499 texts. Any translator's program can open that file, Poedit for example.
- `tools/texts.py` collects the English texts and keeps the file up to date. It says what has no German yet.
- A text without German shows in English, so nothing breaks.
- Saves hold English keys. Only the names of parts are stored as text, and `Game.set_language()` turns them around.

## Long words

German is about a fifth longer. The rules, in this order:

1. A shorter word: the tab says SKILLS, not FÄHIGKEITEN. The button says HANDY: NEUES.
2. A second line. Rows with a photo grow with their text, also in English: the cars of the racers on [[The Board]] used to be cut off.
3. Never a smaller font, see [[Pixel font]].

`game/test_texts.gd` opens about 290 screens, reads every line of the [[Story]] and every text of a race, and finds what doesn't fit, what is cut off and what is still English. Run it after every new text, in both languages.

## What stays English

The licences, the credits of the recordings, and the signs in the street. Prices stay €1000, seconds stay 13.95.

## Another language

Copy `de.po`, translate it, add it to the list in `project.godot` and to the LANGUAGE button. Polish, Czech and Hungarian also need letters in the [[Pixel font]].
