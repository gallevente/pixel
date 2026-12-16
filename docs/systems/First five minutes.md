---
tags: [system]
gdd: "13"
---
# First five minutes

The goal: a stranger understands the game without help.

![[title.png]]

1. **Title screen.** START, sound, full screen.
2. **An empty driveway.** [[Uncle Ferdi]] has found three cars on [[Makobook]], and you have €1,000.
3. **You buy your first car,** the way you will buy everything later: ask, go and look, haggle.
4. **Ferdi and [[Mia]]** introduce the car and the [[The Board|Board]]. SKIP is always there.
5. **The hint line** says *"Next: Dominik. Your car can do it."* Tapping it opens the Board. See [[Hints]].
6. **The first two races are coached.** The start lights wait until the revs are in the green, and then the screen says what to press and when, with a ring round the control.

![[coach.png]]

## The three cars

![[first-car-ads.png]]

| | [[Corsetta]] 1.0 | [[Swallow]] 1.0 | [[Loganov]] 1.4 |
|---|---|---|---|
| Asks | €700 | €600 | €800 |
| Goes down to about | €620 | €520 | €700 |
| Power and weight | 58 hp, 890 kg | 53 hp, 810 kg | 75 hp, 980 kg |
| 1/8 mile as bought | 13.87 s | 13.94 s | 13.68 s |
| Character | A bit of everything | Light, and the most money left | Strong, heavy, worn out |
| Flaw | One blue door | A red hood | Four kinds of white |
| Seller | Aunt Vera | Lena | Goran, retired taxi driver |

- The three are **fair**: all of them can beat [[Dominik]] (13.96 s at his best) straight away.
- The ads are scripted: no faults, nobody leaves you on seen, and no offer is an insult. The haggling is real.
- Until you have a car, only Makobook works. After that it fills up with ordinary ads.
- Dominik and Ferdi each have something to say about the car you picked.

![[first-car-haggle.png]]

![[first-car-home.png]]

Change them in `first` at the top of `game/data/makobook.json`. To see it without touching your own game: [[How to run it]].

Somebody who does exactly what the coach says beats [[Dominik]]. The way there is checked by `test_start.gd`, which presses the real buttons for all three cars.

The coaching is `_teach()` in [[Code - race.gd]].
