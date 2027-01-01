---
tags: [look, sound]
gdd: "13"
---
# Sounds and music

Engines and simple signals are **made by scripts**, short effects become **real recordings**.

| Sound | Where it comes from |
|---|---|
| Engines | `game/sounds/engines`, recorded out of our own engine simulator in `art/engines` |
| Tire squeal, [[Kevin]]'s bass | `game/race/sounds.gd` |
| Lift up and down, engine swap, container door, something breaking, turbo, nitrous, crowd, [[Frau Diesel]]'s horn | `game/sounds/*.wav`, real recordings from `art/recordings`, cut by `art/build_recordings.py` |
| Start lights, shifts, cash, phone, spanner | `game/sounds/*.wav`, made by `art/build_sounds.py` |
| Birds, crickets, rain, ticking lamps | The same, as endless loops |

## Real recordings

You picked them by ear on 1 January 2027. Makers and licences are in `LICENSE.md` and on the credits page.

| Sound | What it really is |
|---|---|
| Lift | A two-post lift in a garage. Up: the motor, then the safety catch. Down: it lands on the catch as the car stops |
| Engine swap | A car workshop with air tools |
| Container door | A heavy sliding door, recorded for a film |
| Something breaks, money shift | Heavy metal dropped in a dumpster |
| Turbo, when you shift | The blow-off valve of a tuned car, without its engine |
| Nitrous | A CO2 jet at a festival. It goes on for as long as you spray |
| The crowd, when you win | The stadium in Shanghai as Usain Bolt starts the 200 metres |
| Frau Diesel's horn | A freight train |

False start, gear shift, money and the spanner stay as they were: you liked the old ones better.

## Engines

The sound is calculated from the measurements of the real engine: every cylinder is a volume of gas, every pipe carries pressure waves. Nothing is copied from a recording.

**81 engines**, all judged by ear on the test page. Every real engine family has its own sound, versions of the same engine share one.

| Group | Sounds |
|---|---|
| Threes and fours (26) | Loganov 1.6 8V, Civet 1.6 VTi, Opal 1.0 12V, Opal 1.2 16V, Opal 1.8 16V, Suzumi 1.3 8V, Suzumi 1.3 GTy, Hondo 1.6 16V, Hondo 2.0 Type K, Toyama 1.3 16V, Toyama 1.6 twin cam, Toyama 1.6 20V Blacktop, Toyama 1.8 VVTL-i, Dacha 1.6 16V, Renolt 2.0 Sport, Volkswerk 2.0 8V, Volkswerk 1.8 20V, Alba Twin Flame, Bayern 2.0, Merkedis 2.0 E, Merkedis 2.5-16, Volta 2.3, Nizzan 2.0, Lado 1.5, Skado 1.4 OHV, Subura 2.0 boxer |
| Fours with a turbo (9) | Imprezza WRX 2.0 Turbo, Volkswerk 1.8 Turbo, Opal 2.0 Turbo, Mitsubashi 2.0 Turbo, Nizzan 2.0 Turbo, Volta 2.3 Turbo, Alba 1.4 Turbo, Merkedis 1.8 Kompressor, Brown's 1.5 Turbo |
| Fives and sixes (21) | Bayern 3.0 M six, Skyliner GT-R 2.6 Twin Turbo, Volkswerk 2.3 V5, Volkswerk VR6, Alba 3.2 V6, Audax 2.8 V6, Audax 2.7 Biturbo, Merkedis 3.2 V6, Merkedis 3.2 24V, Bayern 2.8 six, Bayern 3.0 six 272, Bayern 3.0 Twin Turbo, Porsha flat six, Mitsubashi 3.0 V6, Mitsubashi 3.0 V6 Twin Turbo, Nizzan 3.5 V6, Nizzan 3.7 V6, Nizzan 2.5 six, Nizzan 2.5 six Turbo, Toyama 3.0 six, Toyama 3.0 six Twin Turbo |
| Eight cylinders (10) | Audax S 4.2 V8, Audax RS 4.2 V8 Biturbo, Bayern M 4.0 V8, Bayern M 4.9 V8, Bayern 4.4 V8, Merkedis 5.0 V8, Merkedis 5.0 V8 306, Merkedis 5.5 V8 Kompressor, Merkedis 6.2 V8, Volkswerk 4.0 W8 |
| Diesels (12) | Volkswerk 1.9 TD, Volkswerk 1.9 TD 131, Alba 1.9 JTX, Merkedis 2.2 CDT, Merkedis 2.0 D, Merkedis 2.5 D, Merkedis 2.7 CDT, Audax 2.5 V6 TD, Bayern 3.0 D, Merkedis 3.0 D, Merkedis 4.0 V8 CDT, Brunhilde 12.0 |
| The odd ones (3) | RZ-7 1.3 Twin Rotor, Trabent 0.6, Lado 1.3 Rotary |

- **A bolt-on exhaust** has its own recording: the same engine with more bite.
- **A turbo kit** changes the sound where the factory once put a turbo on that same engine, like the Skyliner 2.5 or the Suprema. All others keep their own.
- **Try and change it:** `builds/engine-sound-test.html` is a test page with a gas pedal. Change numbers in `art/engines/sim.js`, then `node art/engines/build.js page` for the page or `node art/engines/build.js` for the game too, which takes a few minutes.
- **Small on purpose:** all recordings together are about 17 MB, because the phone app has little room left.

**Nothing may drone.** A steady low hum sounds like an engine somebody left running, and in the first version it did. So every background goes quiet between its sounds, and `build_sounds.py` refuses to build one that doesn't. Rain is the exception. Engines switch off after the race, see [[Drag race]].

Left on seen has its own sad little tune.

> [!question] Not judged yet
> You approved all 81 engines on the test page on 31 December 2026, but have not heard them in a race yet. You also heard an engine running all the time, and that is fixed. The new backgrounds have only been measured, not listened to. Music is still open, see [[What is missing]] and [[Open questions and risks]].
