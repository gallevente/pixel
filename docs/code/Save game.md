---
tags: [code]
---
# Save game

One JSON file on the player's device: `%APPDATA%\Godot\app_userdata\Project Pixel\save.json`.

The `-- newgame` try-out has its own, `newgame.json` with `newgame.bak`, in the same folder. It never touches the real one. The `-- chapter2` try-out does not save at all. See [[How to run it]].

- **Saved after everything that matters:** a job, a purchase, a race, a night's sleep.
- **Safe against crashes:** written to a new file first, then swapped. The previous one stays as `save.bak`, and is used when the newest can't be read.
- **Old saves keep working.** Missing things get their new-game value, and renamed things are translated. For example, `garage` became `warehouse`.
- **Starting over** keeps a copy named `save_day<day>_<time>.json`.
- **Settings** (sound, full screen) are in `settings.cfg`.

> [!warning] When testing
> Never let a script play with the real save. Point `APPDATA` at an empty folder and switch `Game.can_save` off.

Code: the Saving part of [[Code - game.gd]].
