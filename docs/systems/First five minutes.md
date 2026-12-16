---
tags: [system]
gdd: "13"
---
# First five minutes

The goal: a stranger understands the game without help.

![[title.png]]

1. **Title screen.** START, sound, full screen.
2. **[[Uncle Ferdi]] and [[Mia]]** introduce the car and the [[The Board|Board]] in six lines. SKIP is always there.
3. **The hint line** says *"Next: Dominik. Your car can do it."* Tapping it opens the Board. See [[Hints]].
4. **The first two races are coached.** The start lights wait until the revs are in the green, and then the screen says what to press and when, with a ring round the control.

![[coach.png]]

Somebody who does exactly what the coach says beats [[Dominik]]. That is checked by a scripted playthrough.

The coaching is `_teach()` in [[Code - race.gd]].
