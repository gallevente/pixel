---
tags: [project]
---
# Beta

Version 0.5, 1 January 2027: chapters one to three, all 81 engine sounds, real recordings in the workshop. The phone's back button opens the menu, and a call pauses the race. The same two files are on GitHub, on the branch `android-demo`.

## Android

| File in `D:\pixel\builds` | For |
|---|---|
| `project-pixel-beta.apk` | Phones from about 2019 on |
| `project-pixel-beta-old-phones.apk` | Old phones, such as the Samsung Galaxy J6 |

**Install:** copy the file to the phone (USB cable, Drive or mail), tap it in My Files, allow "Install unknown apps" for that app, then INSTALL. If Play Protect warns about an unknown developer, choose "Install anyway".

**"App not installed"** almost always means the wrong one of the two files. The demo of 29 December was only the new kind, which a 32-bit phone like the J6 can't install.

**Nothing downloads from GitHub:** the project is private there. The phone's browser has to be signed in, or copy the file by cable.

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
