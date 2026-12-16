---
tags: [system, garage]
gdd: "9"
---
# Tuning

Forza-style sliders on the TUNE page. The page always shows what a flawless 1/8 mile would be, so you can see what a change does. AUTO-TUNE finds a good setting for tonight's road.

![[tune.png]]

| Slider | Range | Stock | Unlocked by | What it does |
|---|---|---|---|---|
| Tire pressure | 0.8 to 3 bar | 2.2 | Always there | Softer grips better off the line, but rolls heavier. Too soft is bad for both. |
| Launch control | 1500 to 6000 rpm | 6000 | ECU tune | Holds these revs while you floor the gas at the lights. |
| Ignition timing | -10 to 10 ° | 0 | ECU tune | More gives power until about +6. Past that it knocks and eats the engine. |
| Boost | 0 to 1.5 bar | 0.5 | Turbo kit | More air, more power. Watch what the engine, gearbox and driveshafts can take. |
| Nitrous shot | 25 to 200 hp | 50 | Nitrous kit | How hard it pushes while you hold the button. Wasted on spinning wheels, and it bangs below 3000 rpm. |
| Ride height | -80 to 20 mm | 0 | Coilovers | Lower keeps weight on the front wheels at launch. Too low and it hits the bump stops. |
| Final drive | 3 to 6.5  | 4.2 | Adjustable final drive | Higher pulls harder but runs out of revs sooner. |

Aggressive ignition wears out the engine and can break it, see [[Wear and risk]]. On a wet road softer tires help, see [[Weather]].

Design: [[GDD#9. Tuning]]

> [!info]- Made from `garage.json`
> Refreshed by `tools/build_vault.py`. Write below **My notes**, that part is kept.

## My notes
