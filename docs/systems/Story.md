---
tags: [system, story]
gdd: "11"
---
# Story

Funny with a heart. Told in short scenes of one face and one line at a time, always skippable, and each plays only once.

| When | Scene |
|---|---|
| Start | [[Uncle Ferdi]] inspects the car, [[Mia]] explains the Board |
| After 1 win | Your name is on the wall, possibly misspelled |
| After 4 | Ferdi: a [[Corsetta]] won't be enough any more |
| After 7 | People ask about you. And [[Dominik]] is *in the area. A lot* |
| After 10 | Ferdi was on that Board once, a lot higher up |
| After [[Kevin]] | It's finally quiet in The Blocks. The industrial zone has heard of you |

## Chapter two: not welcome, until you are

| When | Scene |
|---|---|
| The morning after Kevin | [[Mia]] shows you the Industrial zone. Your name goes up in chalk |
| After 2 | GO HOME, in the dust on your car. Ferdi explains [[Engine swaps]] |
| After 4 | [[Viktor]] saw Ferdi's wires under your hood, and went white |
| After 7 | A photo in the canteen: Ferdi with a trophy, and somebody cut out with scissors |
| After 9 | The airfield? Ferdi hears a kettle |
| After [[Frau Diesel]] | She writes your name herself, in truck paint. Ferdi says one sentence |

Every racer also has lines before the race, when you beat them and when they win. They are in the note of each racer, see [[The Board]]. The climbs are drawn in [[The Blocks.canvas|The Blocks]] and [[The Industrial zone.canvas|The Industrial zone]].

## Loose threads for later

- Who was cut out of the photo? *My best friend, and he's still number one.*
- Why does nobody talk about the airfield?
- Dominik wants to belong somewhere.
- In the Harbour they don't race for money. They race for cars.

## Lines that know your car

You can arrive in any car, so nobody may assume which one it is. `test_garage.gd` checks every line for that.

- Write `{car}` where the name of your car belongs: *"that {car} won't be enough"*.
- Lines that are only true sometimes stand under `special`, with a condition: `seats in`, `gravel tires`, `nice paint`, `swapped`, `more cars`, `quick`, `drives corsetta`, `bought swallow`. The first one that is true replaces the usual lines. `a|b` means either of them.

Write or change lines in `game/data/blocks.json` and `industrial.json`. Scenes are played by [[Code - talk.gd]]. Design: [[GDD#11. Story and progression]]
