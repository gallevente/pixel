---
tags: [project]
---
# Game test

**1 January 2027: as hard as before, with the burnout.** Every rival does one now and gains 0.02 to 0.3 s, and so do you. In the same races with the same mistakes the bot wins exactly as often as before. The first version did make the game slower: a burnout wore the tires so much that they were gone after 7 races instead of 10. Now a good one costs almost nothing. Six bots with the burnout beat [[Giulia]] on day 10 on average, seven without its effects too. All 31 racers were raced with and without a burnout, no errors.

**28 December 2026: nobody waits 58 days for a car any more.** Three bots played all three chapters after the six fixes. No errors, but one got stuck.

| First car | Result |
|---|---|
| [[Corsetta]] | Finished on day 97, 189 races, in an [[Evo]] IX |
| [[Swallow]] | Beat 30 of 31, then stood in front of [[Brown]] until day 201 in a turbo 350 Zett, with €41,840. For 58 days nothing better was for sale |
| [[Loganov]] | Finished on day 107, 140 races, in an [[Evo]] VII |

**Measured over 1,000 days of ads:** with a fully built rear-drive car the usual wait was 15 days, one in ten took more than 71, the longest 99. Now [[Uncle Ferdi]] finds one within a week: 6 days at most in 25 tries. See [[Makobook]].

**And the bots again, with the tip.** No errors.

| First car | Result |
|---|---|
| [[Swallow]] | Finished on day 88, 108 races, in a turbo [[GT-Zero]] it had bought long before. It never needed the tip |
| [[Loganov]] | Beat [[Noor]] on day 94 in a turbo 370 Zett. On day 100 it bought the [[Audax]] 4.2 V8 that Ferdi had found, on day 104 it beat [[Brown]] |
| [[Corsetta]] | Finished on day 129, 136 races. Waited longest in front of [[Dino]], 26 days. Beat [[Brown]] two days after [[Noor]] in a [[Neo]] 330 D X with the M 4.0 V8 and a turbo, without the tip |

**26 December 2026: Brown is no longer a wall.** Two bots had stood in front of [[Brown]] for about 145 days. The hint told them "Your car can do it" while their car was only just as quick, which is no reason to bet it, and it named no upgrade any more. Now the hint asks for a safe margin, names what helps, and compares cars for sale with your own parts on them. Brown does 20.3 s instead of 19.8. The bot itself also had a mistake: with a spare car at home it switched to the spare instead of the car it had just bought.

| First car | Finished | Beat Brown with |
|---|---|---|
| [[Corsetta]] | day 66, 91 races | [[Audax 6A]] 4.2 V8 with a turbo, first try |
| [[Swallow]] | day 107, 124 races | [[Evo]] VIII with a turbo, first try |
| [[Loganov]] | day 88, 136 races | [[Audax 6A]] with the RS 4.2 biturbo, first try |

No errors in any of them. All three won with four driven wheels. With rear-wheel drive he is still hard: in tries that started right in front of him, a [[Neo]] won one of two, and a 370 Zett had to wait until a car with four driven wheels was for sale.

**20 December 2026: all three chapters.** The bot now plays from the empty driveway to [[Brown]]: it keeps a spare car for him, races him for cars only when it is clearly quicker with the cars really on the crate, hands over the keys when it loses, gives Dominik's car back, and bids on [[Containers]] it can read.

| Run | Result |
|---|---|
| Corsetta start, the first Harbour balance | Finished on day 189 in a turbo 370 Zett, after losing two cars to Brown. 90 days in front of him |
| Gulf start, Brown 19.8 s | Finished on day 218 in a Fiver M with a turbo V8: Noor and Brown on the same night, one try at Brown |
| Three more runs | Stopped after 240 to 260 days in front of Noor or Brown, in heavy rear-drive V8 sedans that only spun their wheels on cobbles |

What changed because of it: Kostas 9.1 → 9.3 s, Noor on concrete in 13.4 s instead of cobbles in 13.3 s, Brown 19.6 → 19.8 s. The bot no longer bets on Brown when it is only a little quicker on paper. Hints that said "turn it down" when turning down wasn't enough now ask for a stronger part, and in the Harbour a hint says when the wheels spin and more power won't help. No run found a crash or a broken text. A last round with all of this was stopped before the end, so the new balance has not been played through by the bot yet.

**16 December 2026.** Everything new since chapter two, tested as a player would use it.

## How

- **A bot that plays the real game** with the real buttons, from the empty driveway to [[Frau Diesel]]: it follows the hints, buys, haggles, wrenches, races, works, sells and sleeps. Every few days it opens every page and reads it, and saves and loads.
- **Real mouse clicks** through every new screen, in a real window, with pictures.
- **Trying to cheat:** spamming, restarting, broken saves, racing without stopping.

## What was wrong, and is fixed

| Found | Now |
|---|---|
| Rematches paid without end: €5,100 in one night at number 48, €150,000 at number 30. Losing on purpose paid too | One rematch and one lost race a night pay. The rest is for fun |
| Every start of the game filled [[Makobook]] up with new ads | Only ads that can't be read any more are replaced |
| **Engine swap** crashed once you had the strongest engine | It tells you so |
| The old, broken part was on top of the list and picked already. One tap, and Ferdi put it back in | Good parts first, then new ones, worn ones last |
| [[Hints]] ended at "semi-slicks, or a faster car", with €12,000 in the bank | They name what is left, the biggest step first: an engine, semi-slicks, or another car |
| The hint said "Your car can do it" when something was about to break | It warns you first, and leads to the repair |
| "Look for a faster one on makobook", and then you had to find it | When there is one you can pay for, the hint opens that ad. Otherwise it names the next upgrade |
| With gravel tires on gravel the hint wanted road tires, and then gravel tires again | Gravel tires stay on |
| A turbo did nothing if you had used AUTO-TUNE before you had one: the boost stayed at zero | It starts at what the rest of the car can take |
| Some strangers were up to 0.9 seconds quicker or slower than the Board said | Nearly all within 2%, the worst about half a second |
| After START OVER, photos showed cars from the old game | Every car gets its own photo |

## How long it takes

Six games with the final version. All of them finished, with no errors.

| First car | Driver | The Blocks | Both districts | Ended in |
|---|---|---|---|---|
| [[Corsetta]] | good | 40 days, 65 races | 61 days, 98 races | [[Civet]] with a 2.0 Type K and turbo |
| [[Swallow]] | good | 20 days, 46 races | 45 days, 91 races | [[Alba]] with the 3.2 V6 and turbo |
| [[Loganov]] | good | 43 days, 74 races | 72 days, 131 races | a real [[Alba]] GTX 3.2 V6, found on makobook |
| [[Corsetta]] | average | 108 days, 245 races | 139 days, 318 races | [[Bayern]] with the M 3.2 |
| [[Swallow]] | good | 24 days, 52 races | 40 days, 85 races | [[Alba]] with the 3.2 V6 |
| [[Loganov]] | good | 35 days, 58 races | 93 days, 124 races | [[Corsetta]] with the 2.0 Turbo |

About 80% of the prize money came from the Board, the rest from races against strangers. Regular jobs brought €0 to €420 in a whole game: they are what you do when you are broke, and that is what they are for.

## Open

- **The middle of the Industrial zone is the easy part.** With the strongest engine for your car, the racers from 39 to 32 lose by one to two seconds. [[Viktor]] is the first real step.
- **An average driver** needs about three times as many races as a good one. The bot doesn't get better with practice, a person does.

What no bot can tell: whether it is fun.

Run it yourself: [[How to run it]].
