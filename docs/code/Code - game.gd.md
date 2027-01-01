---
tags: [code]
lines: 2145
---
# game.gd

`game/game.gd`, 2145 lines

Everything that happens outside a race: money, clock, skills, jobs, wear and saving. Loaded once as the global "Game". No graphics here, so it can be tested on its own.

**Uses:** [[Code - ai_driver.gd]] · [[Code - car_sim.gd]] · [[Code - car_spec.gd]] · [[Code - livery.gd]] · [[Code - market.gd]]

**Used by:** [[Code - board.gd]] · [[Code - car_view.gd]] · [[Code - garage.gd]] · [[Code - market.gd]] · [[Code - menu.gd]] · [[Code - phone.gd]] · [[Code - photo.gd]] · [[Code - photo_booth.gd]] · [[Code - pixel_view.gd]] · [[Code - race.gd]] · [[Code - street.gd]] · [[Code - talk.gd]] · [[Code - vinyl.gd]]

**Reads:** `data/<car>.json`, `data/<car>.tres`, see [[Data files]]

## What is in it

| Part | Function | What it does |
|---|---|---|
|  | `blank_car()` | A car with nothing on it yet. The car you are working on lives directly in `data`, the others wait in data.garage with the same keys. Something new that belongs to a car goes in here, and nowhere else: older saves get it from here too. |
|  | `_read_data()` | Everything in data/, in the language of the game. |
|  | `_in_our_language()` | The data files are in English, and text/de.po knows the German for every line in them. Ids are single words in small letters, so they stay as they are, and a country is the key to its ports. |
|  | `_rename_things()` | What you own got its name in the language you had at the time. Messages and most ads stay as they are, they are gone in a few days. |
|  | `low()` | Small letters, for the middle of a sentence. German nouns keep their capital, and these are the only words that aren't nouns. |
|  | `_add_district()` | One long Board: the next district goes on where the last one stopped. |
|  | `_notification()` | A phone's back button does what Escape does, and a call in the middle of a race pauses it. |
| Sound and settings | `play()` | Plays one of the sounds in game/sounds. |
| Sound and settings | `first_car()` | The car you picked becomes yours, and makobook opens for real. |
| Sound and settings | `skip_choice()` | For tests and for trying things out: the tired Corsetta that everything was tuned with, and €300. |
| Sound and settings | `play_chapter()` | Leaves this game as it is and goes to the test game of a chapter, 1 to 3: a clean start, or where you left it. Each chapter has a file of its own, so your own game is never touched. |
| Sound and settings | `chapter_day()` | The day a chapter's test game is on, 0 if there is none. |
| Sound and settings | `_try_chapter_two()` | The morning after Kevin, with a decent car. Goes on top of a new game. |
| Sound and settings | `_try_chapter_three()` | The same for the Harbour: the morning after Frau Diesel, with a good car and a second one to bet. |
| Sound and settings | `is_fresh()` | Nothing has happened in this game yet. |
| Sound and settings | `start_over()` | A new game. The old one is kept as a copy, under a name that is never used twice. |
| Cars | `_every_car()` | Every car in the save, wherever it stands: yours, in an ad, on the crate, with somebody who won it, or in a container. |
| Cars | `make_car()` | A used car in about this condition. An empty color means as modelled, an empty variant the type in its .tres file. |
| Cars | `_modernize()` | Saves from before tire sizes and fitted body kits. |
| Types | `trim_of()` | The body kit pieces this type left the factory with, see kit_makes() in market.gd. |
| Types | `engine_id()` | The engine this type left the factory with. "" is the one in the car's own .tres file. |
| Types | `car_name()` | "Alba Romera 174 GTX 3.2 V6". Keeps its name when you swap the engine, as in real life. |
| Types | `factory()` | A car of this type as it left the factory. |
| Types | `car_price()` | What it costs in good condition. A stronger type is worth more, but only while that engine is still in it. |
| Types | `_set_drive()` | Some types came with other driven wheels than the rest. |
| Types | `_complete_engine()` | The list holds what you can look up: litres, horsepower and torque with their revs. This works out the rest. Engines that were tuned by hand have a curve of their own and keep it. |
| Types | `colors()` | Material colors for CarView. The dark lines round doors follow the paint. |
| Types | `market_cars()` | Cars you can own and buy at this point. Frau Diesel's truck is not one of them. |
| Types | `unlocked()` | Jobs, parts, tires, cars and weather with a "from" wait until you are that far up the Board. |
| Types | `switch_car()` | Makes data.garage[i] the current car and parks this one in its place. |
| Types | `_for_each_car()` | Runs something for every car you own, whichever one is current. |
| Weather | `_turns()` | In The Blocks a night stays as it starts. Later the sky changes its mind: [{at = minute, to = kind}, ...] |
| Weather | `sky()` | What the sky does at this minute of race night. |
| Weather | `wetness()` | How wet the road is, from 0 to 1. Rain soaks it in ten minutes, drying takes about an hour. |
| Weather | `forecast()` | "Dry. Rain from 21:20, dry from 23:00" |
| Weather | `wait()` | Lets a race go by. The weather may be better after that. |
| Weather | `wet_work()` | Rain only bothers you when you work outside. |
| Roads | `grip_on()` | Share of its best grip a tire has on this road. tire: its effects, with wet and loose. |
| Roads | `grip_tonight()` | Grip against rival i at this minute of the night, for you or for them. |
| Roads | `on_road()` | The car as it drives on the road of rival i. Grip comes separately, because the weather changes it. |
| Roads | `run_time()` | A flawless run of you or of rival i, on the road you race them on. Dry, or as it is now. |
| The Board | `foe()` | Opponent i, from the Board or one of tonight's strangers. Whoever won your car brings it when you race for cars again. |
| The Board | `district_of()` | Where opponent i races. Strangers come to wherever you are on the Board. |
| The Board | `is_open()` | A district opens the morning after you beat the boss before it. |
| The Board | `next_rival()` | The one to beat now. Once everybody is beaten it stays on the boss. |
| The Board | `my_rank()` | Your own place, or 0 while you are not on the Board yet. |
| The Board | `mile()` | "1/8", "1/4" or "1/2" |
| The Board | `prize()` | Full prize for taking somebody's place. One rematch a night pays half, after that it is only for fun. |
| The Board | `tell()` | Lines that were not heard yet. They count as heard from now on. |
| The Board | `lines_of()` | What a racer says. Lines that only make sense with a certain car stand under "special", and the first that is true wins. |
| The Board | `is_so()` | Is this true right now? Used by the dialogue, so nobody talks about a car you don't have. |
| The Board | `fill()` | Puts the name of your car into a line of dialogue. |
| The Board | `hint()` | One sentence on what to do next, so nobody has to guess. Also sets hint_to, the place to do it. |
| The Board | `_idea()` | The cheapest thing that still helps. Looks at today's ads first, because used is cheaper. |
| The Board | `_spin()` | Seconds of wheelspin in a flawless run against racer i, dry. |
| The Board | `_faster_car()` | The best car in today's ads that you can pay for and that is clearly better than yours, or {}. In The Blocks both count as they left the factory. Later it has to beat what you built, on the road of your next rival. |
| The Board | `_find()` | Points at the best affordable ad for this job, or at the job itself when there is none. |
| Skills | `learn()` | Returns how many levels were gained. |
| Skills | `shift_at_ferdis()` | Ferdi doesn't pay. He teaches. |
| Money | `gigs()` | Two people a day who pay for a pair of hands: [{id, done}] |
| Money | `meet()` | Three strangers who race for money tonight. They are as quick as the racers round your place on the Board, whatever you drive, so a better car makes this easier too. |
| Money | `_stranger()` | k: 0 easy, 1 even, 2 hard. |
| Races for cars, and what people think of you | `rep_counts()` | Reputation only counts once there is somewhere to race for cars. |
| Races for cars, and what people think of you | `no_bet()` | Empty when racer i would race you for cars tonight, otherwise the reason why not. |
| Races for cars, and what people think of you | `welsh()` | You won, and they drive off with their own key. Your car stays yours, theirs stays theirs, and their name is worth nothing now. |
| Races for cars, and what people think of you | `give_back()` | Dominik's father's car goes back to him: the one you are in, or garage[i]. |
| Races for cars, and what people think of you | `hand_to_dominik()` | Straight from the crate back to Dominik, without ever driving it home. |
| Races for cars, and what people think of you | `keep_junior()` | People saw you keep it. |
| Races for cars, and what people think of you | `junior_at()` | Where Dominik's father's car is: -1 when you are in it, its place in the garage, or -2 when it isn't yours. |
| Races for cars, and what people think of you | `stake()` | The car racer i puts up: one they won from you, or their own. |
| Races for cars, and what people think of you | `_car_of()` | The car of a racer as a real one, with everything that is on it, ready to change hands. |
| Races for cars, and what people think of you | `spec_of()` | Everything a car of yours can do, also while you are in another one. |
| Races for cars, and what people think of you | `quay_price()` | Here and now, on the quay: everybody knows whose it was. |
| Races for cars, and what people think of you | `bet_gap()` | How many seconds you are behind when both drive well, in the cars that would be on the line. Less than zero is good. |
| Races for cars, and what people think of you | `edge()` | Being just as quick won't do when you get one try and your car is gone if you lose. Measured on Brown's half mile: a good driver loses 1.1 s on a perfect run with rear-wheel drive, a very good one 0.4 s, and with four driven wheels hardly anything. |
| Races for cars, and what people think of you | `put_keys_down()` | Both keys are on the crate. From here on there is no way back, not even by closing the game. |
| Races for cars, and what people think of you | `take_prize()` | You won: the car comes home, or is sold on the quay for half of what it is worth. Returns the money. |
| Races for cars, and what people think of you | `settle()` | You lost: hand over the car you raced in, or keep it and lose your name. |
| Jobs | `_new()` | Something from the shop, described by what market.build() needs to make it. |
| What fits what | `size_of()` | "195/55 R16" -> width in mm, side height in percent, rim in inches and the real outer radius in metres. |
| What fits what | `spare_tires()` | Tires lying around that go on rims of this size, best first. |
| What fits what | `misfit()` | Empty when this part goes on the current car, otherwise why it doesn't. |
| What fits what | `rim()` | A design from the shop, or the wheels a car was born with. |
| What fits what | `style()` | How much people turn their heads, from 0 to about 100. The crowd tips for it. |
| What fits what | `paintwork()` | What racers painted on their own cars. It goes with the car, until you paint over it. |
| What fits what | `my_hours()` | How long it takes you today. Rain on the driveway adds half, a lift takes a third off. |
| What fits what | `needs_mounts()` | This engine only goes in with a kit of mounts: extra money, and half as long again. |
| What fits what | `extra_cost()` | What a job costs on top of the part. |
| What fits what | `missing_tool()` | The tool you still have to buy for this job, or "". A lift does what jack stands do, and a hoist stands in the warehouse. |
| What fits what | `expected_fit()` | Expected fit quality without the luck. |
| What fits what | `blocked()` | Empty when you can do it yourself, otherwise the reason why not. |
| What fits what | `rent_tool()` | For one day. A job that takes longer pays again every morning. |
| What fits what | `work()` | Works until the job is done or the day is over. Returns the result when finished. |
| What fits what | `_peel()` | This panel was painted or changed, so the vinyl on it is gone. |
| What fits what | `new_plate()` | Your own text on the number plates. Nothing: the old ones. |
| What fits what | `_take_off()` | Puts what is fitted now with your other parts. |
| The car | `worn()` | Share of performance lost to wear. |
| The car | `_stock()` | duplicate() alone would share the torque curve with the original, so copy it too. |
| Engines | `engine_of()` | The engine that was swapped in, or {} while it is the one from the factory. |
| Engines | `_put_engine()` | Torque curve, gears, clutch and weight of another engine. |
| Engines | `_boost()` | kit: the effects of a turbo kit. Small ones wake up early, big ones need revs. |
| Engines | `stress()` | The hardest pull there is, with the nitrous on top. That one only counts from 3000 rpm. |
| Engines | `refill_price()` | Filling the bottle up again, in euro. |
| Engines | `strength()` | Newton metres this part can take for a long time. |
| Engines | `stock_gears()` | The ratios the engine's own gearbox has, before anybody touched a slider. |
| Engines | `overload()` | How far you are over that, as a share. 0 is fine. |
| Engines | `spec()` | Your car as it is now, ready for the physics. Pass a tune to try one out. |
| Engines | `_on_the_road()` | Tire and rim size. Wide grips, narrow rolls. A tall side forgives, a low one snaps loose. Big rims look great and are heavy to spin up. |
| Wear and risk | `risks()` | Chance that each part lets go in the next race. as_player leaves out faults you haven't found yet, gassed counts the nitrous. |
| Wear and risk | `ferdi_patch()` | Free, so you can never get stuck. |
| Wear and risk | `roll_failure()` | Picks what fails tonight, if anything: {slot, at} with at as a share of the distance. With nitro it only fails if you press the button. |
| Wear and risk | `after_race()` | Pays out and wears the car. Returns the prize. |
| Predictions | `flawless()` | A flawless run with this car: {launch, finish, spin, limiter}. Times are without reaction. turn: {at, grip} when the road changes on the way, see CarSim. dt: bigger is quicker to work out and a little less exact. The launch is always done in small steps. heat: of the tires, after a burnout Every run is only worked out once: the hint, the TUNE page and the race keep asking about the same ones, and each takes 0.15 s on a PC. |
| Predictions | `auto_tune()` | A safe, good tune. Not the best one: that is left for the player to find. |
| Predictions | `_safe_boost()` | As much as everything behind the turbo can take. |
| Predictions | `_safe_shot()` | The same for the nitrous, with the boost as it is. |

Back to [[Architecture]] or [[Code files]].

> [!info]- Made from `game/game.gd`
> Refreshed by `tools/build_vault.py`. Write below **My notes**, that part is kept.

## My notes
