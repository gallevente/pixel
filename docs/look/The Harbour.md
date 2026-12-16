---
tags: [look]
gdd: "11"
---
# The Harbour

Chapter three is the **Szabadkikötő in Csepel, Budapest**. Far away, on the other side of the Danube: road 6 and the hills of Buda.

![[harbour-start.png]]
![[harbour-river.png]]
![[harbour-crane.png]]
![[harbour-storm.png]]

## From front to back

| What | Made after |
|---|---|
| The quay with crane rails, bollards and old setts | Photos from the roof of the granary |
| Yellow crane on pale blue legs, scrap heaps, containers, a brick warehouse | The same |
| Barges: one full of scrap, one with grain and blue light along its side | The same |
| The mole, with a stone slope that is green at the bottom | The same |
| The granary of 1928, with its tower and faded letters on the roof | Real measurements, at 0.30 of the size |
| The Danube, with a pusher on its way | |
| **Road 6:** orange lamps, cars both ways, a green sign with a 6. Behind it the railway | The order is real, the houses are made up |
| Flats, a church, chimneys, the television tower, hills full of lights | |

## How it works

- The camera is tilted **10°** here instead of 16°. Otherwise the top of the screen would be the horizon.
- Everything behind the water stands there **twice, once upside down** below the surface. `water.gdshader` blurs that into the streaks lamps draw on a river.
- Far away things **travel along** with the camera for a part of the way: Buda 75%, the granary 45%, the mole 25%. That makes them look further away than they are.
- The models come from `art/build_harbour.py`, the order from `_harbour()` and `_river()` in [[Code - street.gd]].

Never measured on a phone: on a quarter mile everything behind the quay, with its mirror image, is roughly 180,000 triangles.

Sources: [[GDD#17. Real-life examples behind the jobs]]
