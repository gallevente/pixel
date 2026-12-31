---
tags: [project]
---
# How to run it

In PowerShell.

**Play**

```powershell
& D:\pixel\tools\godot\Godot_v4.8-stable_win64.exe --path D:\pixel\game
```

**Start any chapter clean:** in the game, MENU, then **CHAPTERS**. CLEAN START begins that chapter from its first morning, GO ON continues where you left it. Every chapter has its own save, your real game stays as it is, and BACK TO MY OWN GAME returns to it. Works on the phone too.

**Look at chapter two straight away.** Starts the morning after Kevin with a decent Bayern and €3,500. It never saves, so your own game is safe.

```powershell
& D:\pixel\tools\godot\Godot_v4.8-stable_win64.exe --path D:\pixel\game -- chapter2
```

**Look at the Harbour,** chapter three. Starts the morning after [[Frau Diesel]] with a fast Bayern Neo, a spare car and €9,000. It never saves. In the normal game the Harbour opens the morning after Frau Diesel.

```powershell
& D:\pixel\tools\godot\Godot_v4.8-stable_win64.exe --path D:\pixel\game -- chapter3
```

**A second game next to your own,** starting with the empty driveway and the choice of three cars. It saves in its own file and goes on where you left it. Choose START OVER in its menu for a fresh one.

```powershell
& D:\pixel\tools\godot\Godot_v4.8-stable_win64.exe --path D:\pixel\game -- newgame
```

**Check physics, garage and pause menu**

```powershell
& D:\pixel\tools\godot\Godot_v4.8-stable_win64_console.exe --headless --path D:\pixel\game --script res://race/test_physics.gd
```

```powershell
& D:\pixel\tools\godot\Godot_v4.8-stable_win64_console.exe --headless --path D:\pixel\game --quit-after 3 --script res://test_garage.gd
```

```powershell
& D:\pixel\tools\godot\Godot_v4.8-stable_win64_console.exe --headless --path D:\pixel\game --script res://test_pause.gd
```

```powershell
& D:\pixel\tools\godot\Godot_v4.8-stable_win64_console.exe --headless --path D:\pixel\game --script res://test_start.gd
```

```powershell
& D:\pixel\tools\godot\Godot_v4.8-stable_win64_console.exe --headless --path D:\pixel\game --script res://test_harbour.gd
```

In a hurry: run the last one four times at once, with `-- rules`, `-- tip`, `-- screens` and `-- finish` behind it.

**Let a bot play the whole game,** all three chapters, Brown included. It has a save of its own, so yours is safe. `car` is the first car, 0 to 2. See [[Game test]].

```powershell
& D:\pixel\tools\godot\Godot_v4.8-stable_win64_console.exe --headless --path D:\pixel\game --script res://test_play.gd -- car=0 seed=1 days=220 until=31
```

**Put it on a phone.** Android: [[Beta]]. iPhone: [[iPhone build]].

**Take new pictures or film the trailer again.** See [[Beta]].

**Rebuild a model**, for example the cars. See [[Build scripts]].

```powershell
& D:\blender.exe --background --factory-startup --python D:\pixel\art\build_cars.py
```

More commands: [[GDD#Working on it]]
