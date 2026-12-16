---
tags: [project]
---
# How to run it

In PowerShell.

**Play**

```powershell
& D:\pixel\tools\godot\Godot_v4.8-stable_win64.exe --path D:\pixel\game
```

**Look at chapter two straight away.** Starts the morning after Kevin with a decent Bayern and €3,500. It never saves, so your own game is safe.

```powershell
& D:\pixel\tools\godot\Godot_v4.8-stable_win64.exe --path D:\pixel\game -- chapter2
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

**Let a bot play the whole game.** It has a save of its own, so yours is safe. `car` is the first car, 0 to 2. See [[Game test]].

```powershell
& D:\pixel\tools\godot\Godot_v4.8-stable_win64_console.exe --headless --path D:\pixel\game --script res://test_play.gd -- car=0 seed=1 days=150
```

**Rebuild a model**, for example the cars. See [[Build scripts]].

```powershell
& D:\blender.exe --background --factory-startup --python D:\pixel\art\build_cars.py
```

More commands: [[GDD#Working on it]]
