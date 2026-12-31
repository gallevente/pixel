---
tags: [code]
---
# Tests

| Test | What it checks |
|---|---|
| `race/test_physics.gd` | Every car against believable times, launch zones, frame rate independence |
| `test_garage.gd` | Jobs, skills, wear, tuning, trading, the Board, weather, places, the lift, hints, saving. For chapter two: every engine in every car, turbos, roads, turning weather, the second district |
| `test_start.gd` | The first day, with the real buttons: no car, three ads, haggling, up to the first race |
| `test_play.gd` | A bot that plays the whole game with the real buttons, see [[Game test]]. Takes about ten minutes |
| `test_harbour.gd` | [[Nitrous]], [[Street reputation]] and [[Races for cars]]: first the rules, then the same with the real buttons, also with the game closed in the middle |
| `test_pause.gd` | The [[Pause menu]] and the credits, with real keys, touches and clicks |

They run without a window in about three minutes and end with **ALL OK**, or **FINISHED** for the bot. Commands are in [[How to run it]].

## Other checks

- Body kits are tested against **every wheel size at the highest and lowest ride height**: no contact with wheels, exhaust or ground.
- A standing scene must not change a single pixel from one frame to the next.
- A bot finishes both districts with every first car, to keep the [[Economy]] honest.

What no test can tell: whether it sounds good, whether a stranger understands it, and how it runs on a phone.
