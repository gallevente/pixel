---
tags: [system]
gdd: "4"
---
# Driving physics

Runs 120 times a second, apart from the graphics, so frame rate never changes a result. Player and rival use exactly the same code.

| Part | What it models |
|---|---|
| **Engine** | A torque curve per car, idle, limiter, inertia |
| **Clutch** | Slips at launch, and gives way when its torque is too low |
| **Gears** | Five ratios and a final drive. A perfect shift costs 0.22 s, a bad one up to 0.45 s |
| **Tires** | Grip peaks at about 12% slip and drops when they spin |
| **Weight** | Moves backwards when you accelerate: good for the [[Bayern]], bad for front-wheel drive |
| **Air and rolling** | Drag grows with speed, soft tires roll heavier |

## What you can change

[[Jobs]], [[Tires]], [[Wheels]], [[Tuning]] and wear all change the same list of numbers in [[Code - car_spec.gd]]. Nothing is faked on top.

Code: [[Code - car_sim.gd]]. Checked by [[Tests]] against the targets in [[GDD#Performance targets]].
