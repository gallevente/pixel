---
tags: [project]
---
# Beta

Version 0.12, 2 January 2027: a new editor for [[Liveries]], sharp photos on [[Makobook]] and [[Tunershop]], and a race camera that swings to the right when you are neck and neck, on top of 0.11: fuel caps clear of the wheel arches, three bugs fixed and a quicker TUNE page and restart, on top of 0.10: [[Liveries]] and [[Photo mode]], German (see [[Languages]]), race feel in every race (see [[Drag race]]), and the graphics settings of 0.6, now under SETTINGS on the title screen too. In `builds`, and on GitHub on the branch `android-demo`.

**What to look at on the phone:** the frame rate in the corner during a race, and the word behind it (low, medium or high). 30 or more on the J6 is the goal. "Jobs" is how many things the phone draws for one picture, "ms" how long its processor needs to order them.

**New in 0.10, please try:** JOBS, Stripes and stickers: does a layer follow your thumb, and can you see what you type above the keyboard? Then the camera button: is the photo in the gallery (Android 10 and newer), and does SHARE open? Tried on a virtual phone with Android 16 on 1 January 2027, not on a real one.

## Android

| File in `D:\pixel\builds` | For |
|---|---|
| `project-pixel-beta.apk` | Phones from about 2019 on |
| `project-pixel-beta-old-phones.apk` | Old phones, such as the Samsung Galaxy J6 |

**Install:** copy the file to the phone (USB cable, Drive or mail), tap it in My Files, allow "Install unknown apps" for that app, then INSTALL. If Play Protect warns about an unknown developer, choose "Install anyway".

**"App not installed"** almost always means the wrong one of the two files. The demo of 29 December was only the new kind, which a 32-bit phone like the J6 can't install.

**Nothing downloads from GitHub:** that happens when the project is set to private there. The phone's browser has to be signed in, or copy the file by cable.

## Windows

`Project Pixel.exe` in `D:\pixel\builds` is the whole game in one file, for 64-bit Windows 10 and 11. Nothing to install. `Project Pixel 0.12 Windows.zip` is the same file, packed for sending: 91 MB, and mail and chat apps often refuse a bare .exe. The zip is also on GitHub, on the branch `windows-demo`: [direct download](https://github.com/gallevente/pixel/raw/windows-demo/project-pixel-windows.zip), which works without an account as long as the project is public.

**"Windows protected your PC":** the file isn't signed, a certificate costs money every year. *More info*, then *Run anyway*.

The save is in `%APPDATA%\Godot\app_userdata\Project Pixel`, so a new version keeps it. On the owner's PC that is the same save as the game started from the project. A PC without Vulkan uses Direct3D 12 by itself. Tried on 2 January 2027 on this PC only: title screen, chapters two and three.

## iPhone

See [[iPhone build]].

## When other people should test

| | Costs | Good for | You need |
|---|---|---|---|
| Send the .apk around | Nothing | Friends with Android | A real signing key first |
| Google Play, internal test | Google's developer account, once | Up to 100 people, no waiting | The account, a key |
| Google Play, closed test | The same | Needed before release: a new personal account must have 12 testers for 14 days in a row | 12 people with Android |
| TestFlight | Apple's developer account, 99 dollars a year | Up to 10,000 people by link. Every build works for 90 days | The account. Then GitHub can sign and upload the app by itself |

Google starts checking who made an app in more countries from 2027, also outside the Play Store. A free account for hobby developers covers 20 phones.

Before anybody outside gets it: CHAPTERS is in every test build, only the builds in [[Store release]] don't have it. Look at the names and shapes of the cars once more, see [[Open questions and risks]].

## Pictures and trailer

`D:\5.3\python\bin\python.exe tools\capture.py shots` takes eleven pictures in two sizes, `... capture.py trailer` films the trailer. Both use the real game with an empty save, and put everything in `builds\press`.

## My notes
