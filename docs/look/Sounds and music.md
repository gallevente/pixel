---
tags: [look, sound]
gdd: "13"
---
# Sounds and music

Everything is **made by scripts for now**.

| Sound | Where it comes from |
|---|---|
| Engines | `game/sounds/engines`, recorded out of our own engine simulator in `art/engines` |
| Tire squeal, [[Kevin]]'s bass | `game/race/sounds.gd` |
| Start lights, shifts, cash, phone, wrench, crowd, lift | `game/sounds/*.wav`, made by `art/build_sounds.py` |
| Birds, crickets, rain, ticking lamps | The same, as endless loops |

## Engines

The sound is calculated from the measurements of the real engine: every cylinder is a volume of gas, every pipe carries pressure waves. Nothing is copied from a recording.

| Sound | Which engines use it |
|---|---|
| Loganov 1.6 8V | Petrol fours that stop below 6750 rpm, and the [[Trabent]] |
| Civet 1.6 VTi | Petrol fours that rev higher, the [[Evo]] too |
| Bayern 3.0 M six | Fives and sixes without a turbo |
| Skyliner 2.6 Twin Turbo | Fives and sixes with a turbo, also one you fitted yourself |
| Audax S 4.2 V8 | Everything with eight cylinders that burns petrol |
| Imprezza WRX | Every Subura boxer |
| Volkswerk 1.9 TD | All diesels |
| RZ-7 1.3 | All rotaries |

An engine with more or fewer cylinders than its sound gets the right beat anyway. A bolt-on exhaust has its own recording: the same engine with more bite.

- **Try and change it:** `builds/engine-sound-test.html` is a test page with a gas pedal. Change numbers in `art/engines/sim.js`, then `node art/engines/build.js page` for the page or `node art/engines/build.js` for the game too, which takes half a minute.
- **Not yet:** turbo fours, fives and V6s have no sound of their own.

**Nothing may drone.** A steady low hum sounds like an engine somebody left running, and in the first version it did. So every background goes quiet between its sounds, and `build_sounds.py` refuses to build one that doesn't. Rain is the exception. Engines switch off after the race, see [[Drag race]].

Replace any of the WAV files with a real recording of the same name, and the game uses it. Left on seen has its own sad little tune.

> [!question] Not judged yet
> You approved the engines on the test page on 29 December 2026, but have not heard them in a race yet. You also heard an engine running all the time, and that is fixed. The new backgrounds have only been measured, not listened to. Music and better recordings of the short sounds are still open, see [[What is missing]] and [[Open questions and risks]].
