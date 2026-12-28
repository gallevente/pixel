---
tags: [look, sound]
gdd: "13"
---
# Sounds and music

Everything is **made by scripts for now**.

| Sound | Where it comes from |
|---|---|
| Engines, tire squeal, [[Kevin]]'s bass | `game/race/sounds.gd`, one voice per engine type |
| Start lights, shifts, cash, phone, wrench, crowd, lift | `game/sounds/*.wav`, made by `art/build_sounds.py` |
| Birds, crickets, rain, ticking lamps | The same, as endless loops |

**Nothing may drone.** A steady low hum sounds like an engine somebody left running, and in the first version it did. So every background goes quiet between its sounds, and `build_sounds.py` refuses to build one that doesn't. Rain is the exception. Engines switch off after the race, see [[Drag race]].

Replace any of the WAV files with a real recording of the same name, and the game uses it. Left on seen has its own sad little tune.

> [!question] Not judged yet
> You heard an engine running all the time, and that is fixed. The new backgrounds have only been measured, not listened to. Real recordings and music are still open, see [[What is missing]] and [[Open questions and risks]].
