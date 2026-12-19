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

## Chapter three: what is it worth?

| When | Scene |
|---|---|
| The morning after Frau Diesel | Nobody says hello in the Harbour. [[Mia]] explains the crate: two keys, one goes home with both |
| After 2 | The first containers on the quay. Ferdi gives advice over the phone, but won't come. *Not since.* See [[Containers]] |
| After 4 | [[Dominik]] turns up in his father's Junior, washed, with his father's gloves. The next morning he comes on foot: [[Kostas]] has a new key on his belt |
| After [[Dino]] | Race him for cars and win, and he drives off with his own key. The next morning his name has a line through it |
| After [[Kostas]] | Won for money: Dominik says it's your money, not your car. Won the Junior for cars: Dominik waits at the end of the quay. Give it back, or keep it |
| After 8 | [[Linh]] shows you a delivery note: one crate a month to the old airfield, signed like the trophy in the canteen photo |
| After [[Noor]] | Ferdi comes to the harbour after all. [[Brown]] takes off his hat: *Ferdinand.* *You still drive that thing.* *You still walk.* |
| After [[Brown]] | The keys and real papers on the crate. *A man who doesn't pay is nobody. Ferdi paid. That night he walked home.* The car number one drives was Ferdi's |

Who they all are comes from the user's own lore document, "The Board - backstories": [[Lucille]] is [[Ondra]]'s big sister, and Brown is the boss, with the golden '89 Civic from the user's photos.

Every racer also has lines before the race, when you beat them and when they win. They are in the note of each racer, see [[The Board]]. The climbs are drawn in [[The Blocks.canvas|The Blocks]] and [[The Industrial zone.canvas|The Industrial zone]].

## Loose threads for later

- Who was cut out of the photo? *My best friend, and he's still number one.* And he drives Ferdi's old car.
- Why did Ferdi and the GOAT race for that car, and what happened at the airfield that night? Rudi offered him a lift, and Ferdi walked.
- Who signs for the crate that goes to the airfield every month?
- The Ring Road is next: roll races, rain, and the police.

## Lines that know your car

You can arrive in any car, so nobody may assume which one it is. `test_garage.gd` checks every line for that.

- Write `{car}` where the name of your car belongs: *"that {car} won't be enough"*.
- Lines that are only true sometimes stand under `special`, with a condition: `seats in`, `gravel tires`, `nice paint`, `swapped`, `more cars`, `quick`, `drives corsetta`, `bought swallow`. The first one that is true replaces the usual lines. `a|b` means either of them.

Write or change lines in `game/data/blocks.json` and `industrial.json`. Scenes are played by [[Code - talk.gd]]. Design: [[GDD#11. Story and progression]]
