---
tags: [code]
---
# Tests

| Test | What it checks |
|---|---|
| `race/test_physics.gd` | Every car against believable times, launch zones, frame rate independence |
| `test_garage.gd` | Jobs, skills, wear, tuning, trading, the Board, weather, places, the lift, hints, saving. For chapter two: every engine in every car, turbos, roads, turning weather, the second district |
| `test_start.gd` | The first day, with the real buttons: no car, three ads, haggling, up to the first race |
| `test_pause.gd` | The [[Pause menu]], with real keys, touches and clicks |

They run without a window in about two minutes and end with **ALL OK**. Commands are in [[How to run it]].

## Other checks

- Body kits are tested against **every wheel size at the highest and lowest ride height**: no contact with wheels, exhaust or ground.
- A standing scene must not change a single pixel from one frame to the next.
- Scripted players finish the whole district, to keep the [[Economy]] honest.

What no test can tell: whether it sounds good, whether a stranger understands it, and how it runs on a phone.
