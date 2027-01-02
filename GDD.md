# Game Design Document

Working title: **Project Pixel** (placeholder)
Version 5, 20 December 2026. New in this version: chapter three is finished, with the backstories from the user's own lore document "The Board - backstories" (sections 2, 5, 6, 8, 10, 11, 12, 14 and 16), and a first iPhone build (sections 2 and 13)

**How to read this:** section 2 holds the decisions you made. Everything else is a proposal built on them, so change anything you don't like. All numbers are starting values to be tuned by playing. Open questions are in section 16.

---

## 1. The game in short

You live in a grey European city with no money, no garage and the worst hatchback in the neighbourhood. You buy dodgy parts from strangers on Makobook, bolt them on in the driveway and race whoever shows up at night. Race by race you get better cars, a real garage and a name, until you are the GOAT of street racing.

**What makes it different**

1. **The hunt.** Finding a bargain is as fun as winning a race. Ads lie, sellers ignore you, and one listing in fifty is gold.
2. **Your car is really yours.** Every part is visible, has a weight and a history, and changes how the car drives.
3. **European shitbox culture.** Tired diesels, rusty hatchbacks and apartment block parking lots, instead of supercars and palm trees.
4. **You learn the trade.** Your first wrap looks horrible. Your twentieth looks perfect, and you can see the difference on the car.

**Design rules.** When two ideas compete, the one that fits these rules wins.

- The player always knows *why* they won, lost or broke something.
- Cheap and clever can beat expensive and careless.
- The player can never get permanently stuck.
- No real-time waiting. No energy, no timers, no "come back in 4 hours". Jobs cost in-game hours only.

---

## 2. Decisions made

| Topic | Decision |
|---|---|
| Genre | Drag racing, car building and story. Same genre as Pixel Car Racer, but its own game |
| Camera | 2.5D: side view, tilted down, so you see side, roof and hood |
| Look | Live 3D low-poly models shown with a pixel effect |
| Models | Every 3D model is made in Blender |
| Engine | Godot 4 |
| Platforms | Android and iOS. The game is finished on the PC first and then ported. Beta builds for both exist: Android straight from this PC, in two versions for new and old phones, iPhone through GitHub's cloud Mac (section 13) |
| Cars | Styled closely after real cars, with no badges or logos and changed names |
| Controls | Throttle and shift. Optional expert mode with clutch and gear lever |
| Race types | Classic drag, roll racing, surface and weather, pink slips |
| Setting | European city |
| Story | Climb the rankings CSR-style. Funny with heart, plus some serious events |
| Progression | Start with a shitbox, earn money, move up to better cars |
| Tuning | Forza-style sliders: tire pressure, engine, gearbox |
| Upgrades | Engine swaps, aero, and weight saving both the cheap way (remove the back seats) and the expensive way (carbon fibre) |
| Where parts come from | Used from Makobook, new from Tunershop, plus junkyards and barn finds |
| Used parts | Usually well worn already, with hidden faults and haggling. The only "scam chaos" element: sellers who leave you on seen |
| Garage work | Choose in a menu, then watch an animation. Every job takes in-game time |
| Restarting a race | Free, as often as you like. Only a part that just broke can't be undone. The exception is a race for cars: one try |
| Your place | Start in the driveway, then a closed warehouse with a two-post lift as an upgrade, later your own shop |
| What limits a job | Tools and skill. No engine swap without an engine hoist |
| Skills | Learn by doing, like Project Zomboid. Levels unlock jobs and make you faster and better. Early work looks horrible, later work looks perfect |
| Learning | Some jobs can be done early by watching a video or reading forum threads |
| Mechanic shop | Uncle Ferdi can do any job for money, like a real shop |
| Wear | All parts wear out with use |
| Customization | Livery, wraps, interior, wheels (original or Chinese replica) |
| Money | Free to download, optional reward ads, one remove-ads purchase, cosmetic packs. No pay-to-win |
| Online | Offline first. Leaderboards and ghost races in a later update |
| First version | Small complete slice (section 14) |
| Power in chapter two | Engine swaps **and** turbos. Swaps stay realistic: a car only takes engines people really put in it |
| Races in chapter two | The weather changes during the night, races differ in length as in CSR2, and roads differ in surface |
| Vehicles in chapter two | Frau Diesel's truck and two new cars, the Volta 940 Kombi and the Dacha Loganov |
| More and dearer cars | Thirteen more, with an Eastern European feel: from the Trabent and the Lado to the Bokster, the Neo and the Evo. They open up step by step, so there is always something to save for |
| Money and skill | Ferdi teaches and does not pay. Money comes from racing, also off the ladder, and from regular jobs that take up time |
| First car | The player buys it on Makobook, scripted: the Corsetta, the Swallow or the Loganov |
| Story of chapter two | Ferdi's past, and a zone where somebody from The Blocks is not welcome |
| Races in chapter three | Every racer in the Harbour can be raced for money or for cars, your choice. The boss only races for cars, and Dominik's car can only be won that way |
| Place of chapter three | Modelled on the Szabadkikötő in Csepel, Budapest. Far in the background, on the other side of the Danube: road 6 and the hills of Buda |
| Losing a race for cars | No restart. You hand over the car, or you refuse and lose street reputation |
| Street reputation | Opens and closes doors: races for cars, containers, better sellers and rare cars. The Board itself always stays open |
| New in chapter three | Nitrous, sealed containers, carbon parts and a race gearbox. The equipped workshop is not part of it, so four cars stay the limit |
| Cars of chapter three | Toyota Corolla AE86 and E110, Mitsubishi GTO, Nissan Silvia S14, 350Z, 370Z and Skyline R34, Toyota Supra A80, Mazda RX-7 FD, Mercedes 190E W201, all under changed names |
| Dominik's car | You can give it back or keep it. Keeping it costs reputation and a friend, until you return it |
| Lore | The user's document "The Board - backstories" decides who the racers are. Ondra and Lucille are sisters, "the racer sisters": older Japanese cars, pink and purple |
| Boss of chapter three | **Brown**, not the Importer: a Honda street racer with a golden 1989 Civic sedan, a 1.5 with a turbo that he converted to four driven wheels himself. Overly brave, loves the limiter, unknown past, allegedly built the Gyáli dam. Modelled on the user's own photos |
| Number 29 | **Lucille**, Ondra's big sister, in a pink Karolla with the Japanese twin cam and a turbo. Ines the customs officer is gone |
| Gauges | A factory dashboard: two equal round dials like in an old hatchback, revs left and speed right, the gear between them, and a small boost gauge on top in cars with a turbo |
| Shifting down | A button of its own. Too fast for the lower gear is a **money shift**: it goes in, and the engine pays for it |
| Body kits | The real sport trim of every car plus two aftermarket lines, all with their own bumpers. Pieces mix freely, and sport models come with their trim (section 10). How they look, what they cost and who wears them was filled in without asking: change it freely |
| Trying out chapters | A clean start for every chapter from the title menu, each with its own save |
| iPhone test build | A real app, not a web page, so it works in the countryside. GitHub's cloud Mac builds it, Sideloadly installs it with the player's own Apple ID. A free Apple ID means installing it again every 7 days |

**Assumed, please confirm:**

- **The clock:** job time is in-game time. An 18-hour job takes two in-game days, never two real ones (section 3).

---

## 3. Core loop

```
   find a part or car  -->  haggle and buy  -->  learn how, then fit it
          ^                                              |
          |                                              v
   earn money and rank  <--  race a rival  <--  tune it for the race
```

- **One minute:** one race. Launch, shifts, finish, payout.
- **One session, 5 to 10 minutes:** a few races, check Makobook, fit something, feel the car get faster.
- **One week:** beat a district boss, move to a better garage, start the next build.

**In-game days.** Each day has 12 working hours, 08:00 to 20:00, for jobs, Makobook visits and watching videos. After 20:00 it is race night, and races cost no hours. *Go to sleep* starts the next day with new ads, replies from sellers and new weather.

Long jobs carry over to the next day, but a car in pieces can't race that night. That is the real price of a big job. The clock only moves when the player does something, never in real time.

---

## 4. Racing

### Controls

| | Standard | Expert (optional) |
|---|---|---|
| Right thumb | Hold throttle | Hold throttle |
| Left thumb | Tap to shift up | Hold clutch and move the gear lever |
| Going down a gear | Small DOWN button next to SHIFT, from second gear on. Left arrow or A on a keyboard | With the lever |
| Extra | Nitro button above SHIFT, if fitted. Right arrow or D on a keyboard | The same |
| Reward | Normal payout | Faster possible shifts, plus a 15% cash bonus |

Throttle is analog: sliding the thumb up gives more gas. This is how the player controls wheelspin.

**Shifting down** saves a run after shifting too early: it takes 0.22 s, as long as a perfect shift up. Do it while the car is too fast for that gear and it is a **money shift**. The wheels drag the engine past its limiter, and it loses half a percent of condition for every percent of revs too many: third to second at full revs costs about 25%. A restart can't undo that.

### Gauges

- **Rev counter** (left): red from the limiter on, green where to launch and where to shift.
- **Speedometer** (right): ends where top gear ends, at 300 km/h at most.
- **Gear** (middle): the arrow above it turns green when it is time to shift and red when it is late, and so does the ring of the SHIFT button. The arrow below turns orange when the lower gear would pull harder.
- **Boost gauge** (on top): only in cars with a turbo, from the factory or from a kit. The blue band ends at the most this turbo makes. Closing the throttle shows vacuum, except in a diesel, which has no throttle.

The boost of factory turbos is worked out from their torque per litre, for the gauge only. It changes nothing about how a car drives.

### Anatomy of a drag race

1. **Burnout (optional).** Warms the tires for more grip. Too long overheats them.
2. **Staging.** Hold the revs where you want them while the lights count down.
3. **Launch.** Leaving early is a red light and a loss. Too many revs spin the tires, too few bog the engine down.
4. **Shifts.** Power fades near the redline. Shifting late hits the limiter and shifting early drops out of the power.
5. **Finish.** Time slip with reaction time, 100 m time, finish time, speed, and *where you lost time*.

**After the finish** both cars brake, stop and switch the engine off. There is always road for it: 60 m plus 40% of the race, so 140 m after an eighth, 221 after a quarter and 382 after half a mile. A faster car brakes harder, it never rolls further.

The time slip is the main teaching tool. It turns "I lost" into "I lost 0.4 s to wheelspin, so lower the tire pressure".

### Race feel

In every race. It was tried against Dominik first, and the user said yes.

- **Burnout.** Hold the gas behind the line, let go when the needle is in the green. Warm tires grip 4% better: 0.05 s over an eighth mile in the first car, 0.2 s in a strong one. Cooked ones lose about as much, and wear the tires up to twice as fast. A good burnout costs only 0.3% of their condition: at first it cost much more, and bots needed twice as many races to get up the Board. READY or no gas skips it. Every rival does one too, a bit short, and gains 0.02 to 0.3 s: whoever skips his own gives that away. On gravel it throws up dust. The time slip compares with a flawless run on warm tires and says when yours were cold or cooked.
- **Camera.** Low and close at the noses until the start, then it swings back to the side. **Side by side it swings 18° to the right,** so your car no longer hides the other one: all of it up to 2.5 m apart, none of it from 7 m. Asked for by you on 2 January 2027, after playing chapter two.
- **Perfect shift.** A flame from the exhaust (soot in a diesel), bigger with more power, the camera jumps closer and the phone buzzes. It also buzzes after a start with the revs in the green.
- **Close finish.** Slow motion when both cars cross the line within 0.15 s of each other, then the gap in thousandths. It changes nothing about who wins.
- **The Board.** Taking a place crosses out the old name and sprays YOU over it, before the time slip. A tap skips it.

*Not in it yet:* music, and revving the engine in the garage.

### Race types

| Type | How it works | What it rewards |
|---|---|---|
| 1/8 mile | Standing start, 201 m | Grip and launch |
| 1/4 mile | Standing start, 402 m | Balanced build. The standard race |
| 1/2 mile | Standing start, 805 m | Power and gearing |
| Roll race | Both cars start at 60 or 100 km/h, go on the third horn | Power, aero, right starting gear |
| Race for cars | Any of the above, for the cars themselves. From the Harbour on | Nerves |

### Racing for cars

From the Harbour on. Pink slips, as the Americans say. Here it is simply keys on a crate.

1. **You bet the car you race in.** The game shows what both cars are worth and who is probably quicker, and asks twice.
2. **One try.** No restart. A red light, a breakdown, leaving the race or closing the game all count as lost.
3. **You win:** the car is yours, with the parts that are on it. Take it home, or sell it on the quay for half of what it is worth, because everybody knows whose it was. With a full garage, selling is the only choice.
4. **You lose,** and choose:
   - **Hand over the keys.** The car is gone, with everything on it. People respect that, so your reputation goes up a little. The racer drives your car from now on, and you can win it back.
   - **Refuse.** You keep the car and lose a lot of reputation. That racer never races you for cars again. Only Kostas and Brown do.

**The hint wants a margin.** Being just as quick is enough for money, but not for a race you get one try at. For Brown it only says "Your car can do it" from 0.3 s quicker with four driven wheels and 0.9 s with two. Measured on his half mile: rear-wheel drive costs a very good driver 0.4 s on a perfect run and a good one 1.1 s, four driven wheels cost hardly anything. Below that it names the next upgrade, or a car for sale that would be the safer bet with the same parts on it.

**Safety:** you can never bet your only car. Every racer bets a car once, so nobody can be milked. A race for cars counts for the Board as well, but pays no money.

### Surface and weather

| Surface | Grip | Where |
|---|---|---|
| Prepped strip | 1.30 | Finals, airfield |
| Dry asphalt | 1.00 | Most races |
| Cold asphalt | 0.85 | Night and winter |
| Damp | 0.75 | After rain |
| Wet | 0.60 | Rain |
| Dirt or gravel | 0.50 | Village and barn events |

The forecast is shown before the player commits, so a tire or pressure change is a real choice.

**From chapter two on, the numbers come from two things at once:** what the road is made of, and how wet it is.

| Road | Dry | Soaked | Feels like |
|---|---|---|---|
| Asphalt | 1.00 | 0.62 | What you know |
| Concrete slabs | 0.94 | 0.68 | A little less grip, but water runs off |
| Cobblestones | 0.84 | 0.46 | Rough and slow. Like soap when wet |
| Gravel | 0.60 | 0.56 | Wheels always spin. Rain hardly matters |

**The night moves on.** Race night starts at 20:00 and every race takes 20 minutes. The weather can turn in the meantime: rain starts, gets heavier or stops, and a wet road needs about an hour to dry. The Board says what is coming and when, and *Wait 20 minutes* lets the player choose the moment. When it turns in the middle of a race, the road gets slippery under both cars at the same time.

**Tires to match:** rain tires keep most of their grip in the wet, and gravel tires bite on loose ground. Both are worse than sport tires on a dry road. Semi-slicks are useless in the rain.

### Driving model

A simple real simulation along one axis. It is the same for player and AI, so the AI never cheats.

- Engine torque curve × throttle × boost, through gearbox and final drive, to the wheels.
- Grip limit = tire × pressure × temperature × surface × weight on the driven wheels. Go past it and the tires spin, losing grip.
- Weight moves to the rear under acceleration. Rear-wheel drive gains grip and front-wheel drive loses it, so the first shitbox is honestly terrible at launching.
- Air drag and downforce grow with the square of speed.
- Weight is the sum of the shell and every fitted part.

**AI rivals** use the same car physics with human errors: reaction time, launch quality and shift timing. Each has a style, such as great launcher but sloppy shifter. There is no rubber-banding.

### Performance targets

Estimates for a clean quarter-mile with enough grip, from the common rule of thumb `ET = 5.825 × ∛(lb ÷ hp)` with a 75 kg driver included. They also serve as an automatic check that the physics is sane.

| Class | Example build | 1/4 mile | Finish speed |
|---|---|---|---|
| E | 55 hp, 900 kg | 19.8 s | 111 km/h |
| D | 150 hp, 1100 kg | 15.1 s | 146 km/h |
| C | 300 hp, 1150 kg | 12.1 s | 181 km/h |
| B | 600 hp, 1200 kg | 9.7 s | 225 km/h |
| A | 1000 hp, 1050 kg | 7.9 s | 278 km/h |

Almost 20 seconds is too long for a first race, so class E starts on the 1/8 mile and moves to the 1/4 mile once the car gets quicker.

---

## 5. Cars

Style rule: keep the overall look of the real car, leave off every badge and logo, and change the name.

**The seven starter cars.** You begin with a Corsetta, a Swallow or a Loganov, your choice (section 13). All others turn up on Makobook. All times are a flawless 1/8 mile on worn tires.

| Working name | Looks like | Drive | Power and weight | 1/8 mile | Character |
|---|---|---|---|---|---|
| **Opal Corsetta 1.0** | Round small hatch, early 2000s | Front | 58 hp, 890 kg | 13.96 s | Slow, loyal, rusty. One blue door, one lost hubcap |
| **Suzumi Swallow 1.3** | Small 90s hatch | Front | 69 hp, 800 kg | 12.81 s | Weighs nothing |
| **Alba Romera 174** | Italian hatch with a shield grille | Front | 105 hp, 1210 kg | 12.89 s | Beautiful and cheap for what it is |
| **Volkswerk Gulf 1.9 TD** | Upright late 90s hatch | Front | 90 hp diesel, 1250 kg | 13.15 s | Huge torque, black smoke, short revs |
| **Hondo Civet 1.6** | Low 90s sedan | Front | 115 hp, 1080 kg | 12.39 s | Wakes up at 5000 rpm |
| **Audax 4A 1.9 TD quattra** | Early 2000s sedan | All | 130 hp diesel, 1490 kg | 11.97 s | Best launch, heavy |
| **Bayern 320 Coupe** | 90s coupe with two nostrils | Rear | 150 hp, 1340 kg | 12.31 s | Six cylinders. Punishes too much gas the hardest |

**Every car comes in its factory types.** The real counterparts were sold with up to nineteen different engines, so the cars on Makobook are too: 281 types in total. A Romera can be a 105 hp 1.6, one of seven diesels, or the GTX with a 250 hp V6.

- **Rare is rare.** How often each type turns up is an estimate of what you would see in a European parking lot, not a count. Over 30 days in The Blocks there is about a 40% chance of seeing anything with 200 hp or more.
- **The price follows the engine,** but sellers have moods. Nearly one time in five, one of those can be had for under €2,500. Finding it is the hunt from section 1.
- **Looks differ too:** the real sport models have their own bumpers, skirts and wing (section 10). The rest look the same.
- **Drive differs too:** a plain Audax has front-wheel drive, the R version of the Gulf has four.
- **Real figures.** Horsepower, torque and revs are those of the real engines (section 17). Types that differ by one or two horsepower are counted once. Only types sold with this body count, so no diesel Bayern Coupe.
- All types look the same for now.

**New in chapter two**

| Working name | Looks like | Drive | Power and weight | Character |
|---|---|---|---|---|
| **Dacha Loganov 1.4** | Plain Romanian sedan, 2004 | Front | 75 hp, 980 kg | The cheapest big car there is. Nothing to break |
| **Volta 940 Kombi** | Swedish brick of a wagon, early 90s | Rear | 116 hp, 1400 kg | Carries a fridge. Takes a lot of boost |
| **Brunhilde** | Cab-over truck without its trailer | Rear | About 1,300 hp, 5.3 t, like a real racing truck | Frau Diesel's. Not for sale |

The Volta turns up on Makobook once the Industrial zone is open. The Loganov is there from the start, because it can be your first car.

**Thirteen more, step by step**

| Working name | Looks like | On Makobook | Drive | Base and strongest type | In good condition |
|---|---|---|---|---|---|
| **Trabent 601** | The East German one | From the start | Front | 26 hp, up to 40 | €600 |
| **Lado Semyorka** | Boxy Soviet sedan with a chrome grille | From the start | Rear | 72 hp, up to the 140 hp rotary | €800 |
| **Merkedis Klassik** | The sedan that never dies, late 80s | From the start | Rear | 94 hp diesel, up to a 326 hp V8 | €1,600 |
| **Skado Oktavia** | Czech family car, opens like a hatchback | From the start | Front | 90 hp diesel, up to the 180 hp RS | €1,800 |
| **Volkswerk Passage** | Every company car of 2002 | From the start | Front or all | 131 hp diesel, up to a 275 hp W8 | €2,100 |
| **Audax 6A** | Big brother of the 4A, round roof | After Kevin | Front or all | 150 hp diesel, up to the 450 hp RS | €3,200 |
| **Bayern Fiver** | Late 90s business sedan | After Kevin | Rear | 150 hp, up to a 400 hp V8 | €3,600 |
| **Merkedis Avantgard** | Four oval eyes | After Kevin | Rear | 150 hp diesel, up to 514 hp | €5,200 |
| **Alba Julietta** | Younger sister of the 174 | After Kevin | Front | 120 hp, up to 235 | €5,800 |
| **Subura Imprezza** | Round eyes, hood scoop | After Pavel | All | 125 hp, up to the 280 hp STX | €5,500 |
| **Porsha Bokster** | Mid-engined roadster, cloth roof | After Birgit | Rear | 204 hp, up to 260 | €9,500 |
| **Bayern Neo** | Coupe from 2006 | After Tarek | Rear or all | 170 hp, up to a 420 hp V8 | €9,000 |
| **Mitsubashi Lanser Evo** | Rally car with a number plate | After Zofia | All | 265 to 286 hp | €14,000 |

- **When exactly** each one opens is the number behind `from` in `cars.json`: the place on the Board you have to reach.
- Cars that open later turn up three times as often as the old ones, and three in ten ads are whole cars. Otherwise you would never see what you are saving for.
- **What they are for:** around Viktor, and after him. An Evo, an M Coupe or a 335 with the usual bolt-on parts beats him. A cheap car with a big engine does it too.
- The Evo comes with its wing. In the Bokster the new engine goes in from behind.

**New in chapter three: eleven cars, ten of them off the ship**

| Working name | Looks like | Real counterpart | On Makobook | Drive | Base and strongest type | In good condition |
|---|---|---|---|---|---|---|
| **Toyama Karolla** | Round-eyed 3-door hatch that outlives its owners | Corolla E110 | From the start | Front | 69 hp diesel, up to the 110 hp 1.6 | €1,100 |
| **Merkedis Junior** | The small one built like the big ones, late 80s | 190E W201 | From the start | Rear | 75 hp diesel, up to the 235 hp 2.5-16 Evolution II | €1,500 |
| **Toyama Hachi** | Light 80s hatch coupe with pop-up lights | Corolla AE86 Trueno | After Frau Diesel | Rear | 75 hp, up to 130 hp | €8,500 |
| **Nizzan Sylvie** | Low 90s coupe | Silvia S14 | After Frau Diesel | Rear | 155 hp, up to the 220 hp turbo | €8,000 |
| **Mitsubashi GT-Zero** | Wide, heavy, pop-up lights | GTO, first series | After Kasia | Front or all | 166 hp, up to 324 hp with two turbos | €7,500 |
| **Nizzan 350 Zett** | Short, round and muscular | 350Z | After Yusuf | Rear | 280 hp, up to 313 hp | €9,500 |
| **Mazdo RZ-7** | A drop of water with a rotary in it | RX-7 FD | After Kostas | Rear | 239 hp, up to 280 hp | €19,000 |
| **Nizzan 370 Zett** | The same idea with sharper teeth | 370Z | After Linh | Rear | 331 hp, up to the 344 hp Nizmo | €15,000 |
| **Nizzan Skyliner** | Square coupe with four round tail lights | Skyline R34 coupe | After Balti | Rear or all | 155 hp, up to the GT-X with 280 hp on paper | €14,000, a GT-X two and a half times that |
| **Toyama Suprema** | Long nose, round back, the hoop wing | Supra A80 | After Noor | Rear | 220 hp, up to 330 hp with two turbos | €18,000 |
| **Hondo Civet '89** | The four-door everybody's uncle had: long low hood, thin pillars, black rubber bands round both ends | Civic sedan, 4th generation (ED) | From the start | Front, or all as the 1.6i 4WD | 75 hp, up to 109 hp | €1,400 |

- **Built, with 48 factory types and 36 new engines.** The figures come from German and English Wikipedia (section 17). Where a page gave no torque or rpm, they are from memory, and section 17 says which.
- **Only engines sold in that body.** The Japanese 165 hp twin cam was never in the Karolla hatch, so it is a swap that bolts in, not a type. Versions that appeared only in summaries and never on a page, such as the Japanese 280 hp Suprema, were left out.
- **Collectors pay more** for some types: the GT-X two and a half times, the Suprema twin turbo 1.6 times, the 2.5-16 Evolution II four times. `value` in `variants.json`.
- Each car opens just before you meet the racer who drives one, so you see what it can do and what it costs at the same time.
- The Karolla and the Junior belong on every street from the first day, so they also turn up in The Blocks. The bot has to play chapter one again after that (section 14).
- **The rotary** gets its own engine sound, and wears twice as fast as other engines.
- **The Civet '89 is Brown's car.** Built from the user's own photos of a Hungarian one: 4.20 m, champagne gold, a sunroof, rain visors and mud flaps. The factory sold a 4WD sedan with the 1.6 in Japan, the Alps and Scandinavia, so that type exists too. Brown's own is one of one: his 1.5 turbo makes 430 hp and is in no other car. Whoever wins it gets that engine and his deep-dish wheels.
- The Toyama 3.0 six that is already sold for the Volta is the engine of the Suprema. It needs mounts in the Sylvie.
- The RZ-7 takes no other engine. The rotary is the point of the car, and the swaps people do were hardly quicker in the game.

**Later cars (ideas):** Pujo 205 Rallye, Audax Quattra coupe, Porsha 964 and the final boss car.

**Legal note:** names and shapes this close to real cars need a professional check before release, because car makers can protect designs as well as names. The same goes for the tire, rim and kit names. Lang Lang is also the name of a famous pianist. Changing a grille or headlight in `art/build_cars.py` is quick if that turns out to be necessary.

**Owning cars:** the driveway holds two. You can race one while the other is at Ferdi's. Cars are sold on Makobook, and you always keep at least one. Tires, wheels and body kits only go where they fit. Engine, clutch and other mechanical parts fit every car for now.
---

## 6. Getting parts and cars

Each source has its own app on the in-game phone or a place on the map.

| Source | Price vs. new | Condition | Choice | Catch |
|---|---|---|---|---|
| **Makobook** (used, private sellers) | 20 to 70% | 10 to 75%, may be lied about | Random, changes daily | Hidden faults, left on seen |
| **Tunershop** (new, online) | 100% | 100%, warranty | Everything for your class | Expensive |
| **Junkyard** | 5 to 25% | 5 to 50% | Whatever cars are there | You remove it yourself, no returns |
| **Barn find** | Very low for what it is | Incomplete and rusty | One rare car at a time | Needs a tip and a full restoration |
| **AliBargain** (Chinese replicas, new) | 25 to 40% | 100%, lower quality | Wheels, aero, some turbos | Heavier and weaker when pushed |
| **Sealed containers** (Harbour) | Whatever you bid | Anything | Three every third day | You only see what is inside after you paid |

Most used parts sit between 30 and 60% condition, so they are cheap now and need replacing sooner. Anything above 75% on Makobook is a lucky find.

### How Makobook works

1. **Browse** ads with a photo, a price and a badly written description. The photos are as sharp as the screen, here and at Tunershop: you have to see what you buy, so they are the one thing that is not pixelated. A tap on a photo makes it big. Filter them by cars, engines, parts, tires, wheels or body. Every button says how many there are, and *look for a used one* on a job opens the right filter.
2. **Message** the seller: ask about the condition, or make an offer.
3. **The seller answers** according to personality, or leaves you on seen.
4. **Meet and inspect.** A visit takes 1 hour. Your tools decide what you can discover.
5. **Buy, haggle again or walk away.**

**Ferdi's tip.** Brown only races for cars, and a car that can beat him is rare: without help the wait was usually 15 days and up to 99. So when Brown is next and nothing you own can ever win, Ferdi asks around, and **within a week** one is for sale.

- Only cars that were measured to beat Brown fully built: Evo VII, VIII MR and IX, GT-Zero Twin Turbo, Imprezza STX, Audax with the 4.2 V8, RS Biturbo, Skyliner GT-X. The ordinary Evo VIII just misses it. The list is `beaten_by` in `harbour.json`, and `test_harbour.gd` checks every car on it.
- It costs less than 60% of your money if there is one like that, so something is left for building it up. Ferdi looked under it, so it has no hidden fault.
- He tells you in the morning, with a button that goes there. The phone button and the hint say it too, and on Makobook it stands on top in a gold frame, whatever the filter says.
- It waits for you, and the seller always answers. You still haggle, pay and build it up yourself.

**Left on seen.** Some sellers read your message and never reply. The chat shows *Seen ✓✓* and nothing more. You never lose money by it. Next day the ad may be gone, the seller may answer as if nothing happened, or the price may have dropped because nobody else wanted it. Very low offers make it much more likely.

**Seller types**

| Type | Honest? | Haggling | Typical line |
|---|---|---|---|
| Grandpa | Very | Offended by low offers | "Only driven to church." |
| Flipper | Rarely | Expects it | "I know what I have." |
| Desperate student | Mostly | Accepts almost anything | "Need gone today pls" |
| Car guy | Yes, at length | Fair price for respect | "Full history, 40 photos in album." |
| Mystery man | No | Suspiciously flexible | "Runs good. No test drive." |

**Reading the photos.** Honest people photograph the real, worn part. Flippers use a shiny catalogue picture, and the shady ones take it in the dark.

**Haggling:** up to three offers. Each seller has a hidden lowest price and a patience level. Pointing out a fault you found lowers the price.

**Hidden faults and how to find them**

| Fault | Effect | Found with |
|---|---|---|
| Surface rust, missing bolts | Cosmetic, small repair cost | Eyes (free) |
| Worn clutch, tired tires | Slower shifts, less grip | Test drive |
| Low compression | 10 to 25% less power | Compression tester |
| Sensor or wiring fault | Random power cuts | OBD scanner |
| Blown head gasket | Engine breaks quickly under load | Compression tester |
| Twisted frame | Car pulls, less launch grip | Lift |

Every ad with a hidden fault contains at least one honest clue, such as a photo of blue smoke or the phrase "small leak, easy fix". Careful players can spot trouble without any tool.

**Selling.** The player can list their own parts and cars, and gets "Is this still available?" messages from people who then leave *them* on seen.

### Sealed containers

From the Harbour on. Containers nobody picked up are auctioned on the quay, every third day, three at a time. Going there takes 2 hours.

1. **Read the paper.** Each container has a customs form: weight, country, port, and one sentence somebody typed in a hurry. "Garden tools, 1,400 kg" is a lot of garden tools.
2. **Bid against three regulars.** Watching them is half the game, because each has a habit:
   - **The scrap dealer** only looks at the weight.
   - **The collector** hardly ever bids. When he does, he knows something.
   - **The flipper** bids on everything and gives up early.
3. **Open it.** Doors, dust, a lamp, and then you know.

| Inside | How often | What |
|---|---|---|
| Junk | 4 in 10 | Worth a fraction of what you paid. Often funny |
| Parts | 4 in 10 | Tires, rims, seats, a turbo, a race gearbox |
| An engine | 3 in 20 | Complete, with the usual risk of hidden faults |
| A whole car | 1 in 20 | Any car of the Harbour, dusty, sometimes with a fault |

- **The clues are always true.** Who reads them and stops in time makes money in the long run, who bids blind loses some. The bot checks that.
- Once Dominik is your friend again, he works on the quay and gives you a second clue.
- **Only for in-game money, for ever.** Selling sealed boxes for real money would be gambling, and this game doesn't do that.

**How it is built.** Every third day from the second win in the Harbour, on the phone app *Quay Auctions*. The form is made from what is really inside: junk has an honest sentence, a car or an engine may hide behind "Garden tools" or "Household goods", but weight, country and port never lie. The scrap dealer pays 30 cents a kilo, the flipper €200 to €800 (and nearly what parts are worth), the collector bids on three in four cars and engines, at 55 to 85% of their value. The bids go up by a tenth. A car with no room at home goes to the scrap dealer for half. Over 1,500 containers, reading the form earns about €167 each, bidding blind up to €900 loses about €4 each (`test_harbour.gd`).

---

## 7. Garage, skills and jobs

Three things decide whether you can do a job: the right **tools**, enough **skill**, and for the biggest jobs the right **place**. How good the result is depends on you.

### Places

| Tier | Place | Cars | What it means for your work |
|---|---|---|---|
| 1 | **Driveway** at home | 2 | Enough for most jobs, even an engine swap if you have a hoist. In the rain, jobs take half as long again and look worse. Later: a car in pieces for more than 3 days brings angry letters, then a small fine |
| 2 | **Old warehouse**, €2,000 | 4 | Dry, so everything turns out better. Closed on all sides with the camera inside. Upgrade: the **Butterfly two-post lift**, €900, takes a third off jobs under the car and replaces jack stands |
| 3 | **Equipped workshop** | 6 | Welding, roll cages and cutting |
| 4 | **Industrial unit** | 8 | Room for a paint booth and dyno |
| 5 | **Your own tuning shop** | 15 | Everything, at the best quality. The story's end goal |

### Tools

Small tools are bought once. Big ones can be bought or **rented by the day**. An engine hoist is €25 a day or €200 to keep. Renting is cheap if you work fast, and a beginner doesn't.

### Skills

Five skills, each from level 0 to 10. You gain experience by doing the work.

| Skill | Covers |
|---|---|
| **Mechanics** | Wheels, exhaust, suspension, clutch, gearbox, differential |
| **Engines** | Service, intake, belts, gaskets, turbo, swaps, rebuilds |
| **Fabrication** | Rust repair, welding, custom mounts, roll cages |
| **Body and paint** | Stickers, wraps, paint, panels, aero |
| **Electronics and tuning** | Wiring, gauges, fault finding, ECU tuning |

Every level makes you **faster** (6% less time per level, so level 10 needs 40% of a beginner's time) and **better**:

| Skill level | Typical result | What it looks like |
|---|---|---|
| 0 to 2 | **Horrible** | Bubbles in the wrap, crooked bumper, orange peel and runs in the paint, welds like chewing gum, hanging wires |
| 3 to 5 | **Decent** | Small gaps and a few bubbles. Fine from three metres away |
| 6 to 8 | **Clean** | Straight lines, tidy engine bay. Rivals start to compliment it |
| 9 to 10 | **Perfect** | Looks factory or better. Other people ask who did it |

The result is stored on the part as **fit quality**. It is visible on the car and it matters: the worst fit costs 10% of the part's benefit and makes it wear twice as fast. Simple jobs, such as removing seats or changing oil, always turn out fine.

Any job can be **redone** later at a higher level, so the same car gets better as you do.

### Can you do it by watching a video?

Every job has a required level. Being short of it doesn't always stop you:

- **Yes:** study it first and you can try up to 2 levels early.
- **Partly:** study it first and you can try 1 level early.
- **No:** you need the full level. No video replaces the practice.

Each missing level adds a 20% chance of damaging the part, and makes the result uglier.

| Job | Skill needed | Main tools | Smallest place | Video enough? | Hours at that level | Hours at level 10 |
|---|---|---|---|---|---|---|
| Remove seats, carpet, spare wheel | Mechanics 0 | Basic set | Driveway | Not needed | 1 | 0.5 |
| Swap wheels | Mechanics 0 | Jack | Driveway | Not needed | 1 | 0.5 |
| Oil and spark plugs | Engines 0 | Basic set | Driveway | Not needed | 1 | 0.5 |
| Intake | Engines 1 | Basic set | Driveway | Yes | 2 | 1 |
| Bolt-on exhaust | Mechanics 1 | Jack stands | Driveway | Yes | 3 | 1 |
| Bolt-on bumper, splitter, wing | Body 1 | Basic set | Driveway | Yes | 2 | 1 |
| Gauges and wiring | Electronics 1 | Crimper, multimeter | Driveway | Yes | 3 | 1 |
| Small rust patch | Fabrication 1 | Welder, grinder | Driveway | Yes, but ugly | 5.5 | 2.5 |
| Spray can paint job | Body 2 | Cans, sandpaper | Driveway | Yes, but ugly | 12 | 5.5 |
| Full wrap | Body 3 | Heat gun, squeegee | Driveway | Yes, but ugly | 24.5 | 12 |
| Coilovers | Mechanics 3 | Jack stands, spring compressor | Driveway | Partly | 8 | 4 |
| Timing belt | Engines 3 | Torque wrench, locking tool | Driveway | Partly | 6.5 | 3 |
| ECU tune | Electronics 3 | Laptop, cable, wideband sensor | Driveway | Partly | 4 | 2 |
| Clutch | Mechanics 4 | Jack stands, gearbox jack | Driveway | Partly | 12 | 6.5 |
| Head gasket | Engines 4 | Torque wrench, shop to skim the head | Driveway | Partly | 15 | 8 |
| **Engine swap, direct fit** | Engines 4 | **Engine hoist** | Driveway | Partly | 18 | 9.5 |
| Turbo kit | Engines 5 | Jack stands, then an ECU tune | Driveway | Partly | 11 | 6.5 |
| Plastic windows | Body 3 | Basic set | Driveway | Yes | 5 | 2.5 |
| Carbon hood, boot lid or doors | Body 4 | Basic set | Driveway | Partly | 3 | 1.5 |
| Nitrous kit | Engines 4 | Torque wrench, then an ECU tune | Driveway | Partly | 8.5 | 4.5 |
| Race gearbox | Mechanics 6 | Workshop press | Driveway | No | 16 | 10 |
| Gearbox or differential rebuild | Mechanics 6 | Press, bearing puller | Warehouse | No | 13 | 8 |
| Professional paint | Body 6 | Paint booth, spray gun | Industrial unit | No | 19 | 12 |
| Engine swap with cutting | Fabrication 6, Engines 5 | Hoist, welder, grinder | Workshop | No | 38.5 | 24 |
| Roll cage | Fabrication 7 | Tube bender, welder | Workshop | No | 23 | 16 |
| Engine rebuild | Engines 8 | Engine stand, measuring tools | Workshop | No | 26 | 20 |

The order and hours lean on what real people report (section 17).

### Ways to learn

| Source | Cost | What you get |
|---|---|---|
| **WrenchTube** videos | 1 hour | Lets you try a job early, and double experience on your next attempt. Some start with "first, put the car on your lift" |
| **ShitboxForum** threads | 1 hour | Teaches you to spot one kind of fault on every visit from then on. Later also half the chance of nasty surprises. Some threads are dead: the photos are gone and the last post says "fixed it, thanks" |
| **Workshop manual** | €30 per car model | Better results on that car forever |
| **A lesson at Ferdi's** | 6 hours | Experience in a skill you choose. He does not pay |
| **Practice parts** | Cheap scrap | Wrap a junk door or weld old sheet metal before touching your own car |
| **Failing** | Your pride | A quarter of the normal experience |

Doing the same job on the same car earns experience only once per day, so removing one seat forty times doesn't make you a mechanic.

### Nasty surprises

Long jobs can throw up a problem. The player picks an answer, so it is a decision and not just bad luck.

| Problem | Choices |
|---|---|
| Seized bolt | Heat and patience (+2 hours), or brute force (might snap) |
| Wrong part in the box | Wait until tomorrow, or make it fit (worse quality) |
| The 10 mm socket is gone | Search (+1 hour), or buy another one (€3) |
| Hoist wheel cracks the driveway | Put plywood down next time, and explain it to the landlord |

### Or pay a mechanic

**Uncle Ferdi's Workshop** does any job in the table, whatever your skill, tools or place. He works like a real shop:

- **Price:** parts plus labour, at €20 per hour using the level 10 hours. An intake is €20 of labour, a direct-fit engine swap €190, an engine rebuild €400.
- **Parts:** bring your own or let him order new ones from Tunershop. He fits your Makobook junk too, but makes no promises about it.
- **Time:** jobs up to 12 hours are ready the next morning, longer ones a day later. The car can't race while it is there.
- **Result:** always clean, never perfect. Only you can build a perfect car.
- **Experience:** none. Paying is quick and safe, doing it yourself is cheap and teaches you.

Wheel alignment always needs his shop until you own a lift.

### Which part fits, and what is on its way

- **The JOBS page starts with your parts:** how many you can fit, and how many arrive tomorrow. Jobs you have a part for say PART HERE, ordered ones COMING TOMORROW.
- **Your parts** (phone) is sorted: on the way, fits this car, came off a car, doesn't fit this car, only good for selling, for sale. Each one says *Fits, 2 h of work*, or what is missing (a skill, a tool, another part), or which car it is made for.
- **Tunershop** says what you already have, and which skill a part needs before you buy it.
- **Every list keeps its place** when you go back. A single job, ad or part starts at the top. Tap the tab you are on to go to the top. A new day starts at the top.

### How work looks

Choose the job in a menu, then a 2 to 4 second animation plays and the clock jumps forward. A tap skips it. Engine swaps get a longer one, because they should feel special.

### Starting formulas

- **Time** = beginner hours × (1 − 0.06 × level)
- **Fit quality** = 10 × level, +10 if studied, +10 in a dry garage, −15 per missing level, ±10 luck. Below 35 is horrible, below 65 decent, below 90 clean, the rest perfect
- **Experience** = 10 per beginner hour of the job. Reaching level *n* costs 50 × *n*, so level 4 takes about 50 beginner hours, or half that with videos

---

## 8. Upgrades

### Part categories

| Group | Parts |
|---|---|
| Engine | Intake, exhaust, camshaft, pistons and rods, head gasket, injectors, ECU |
| Boost | Turbo, supercharger, intercooler, wastegate, nitrous |
| Drivetrain | Clutch, gearbox, differential, driveshafts |
| Chassis | Tires, wheels, springs, dampers, brakes |
| Body and aero | Bumpers, splitter, skirts, hood, wing, wide arches |
| Interior | Seats, steering wheel, gauges, roll cage, trim |

Each part has **performance effect, weight, strength (power it can take), condition, fit quality and price**.

### Engine swaps

Arrives in chapter two, when bolt-on parts stop being enough.

- **Realistic only.** Every car has a short list of engines that people really fit in it: a stronger one from its own family, or a swap that is known to work. Everything else doesn't fit, and the game says so. No V12 in a hatchback.
- **Bolts in:** the engine came in this car or its sister from the factory. Engines 4.
- **Needs mounts:** it fits with a kit of mounts and a wiring loom, €240 extra and half as long again.
- **Sold complete.** An engine comes with its own gearbox and clutch, the way people really sell them. So a swap also gives you other gear ratios.
- **You need an engine hoist:** €25 a day or €200 to keep. The warehouse has one standing in the corner.
- **Where from:** used on Makobook with the usual hidden faults, or rebuilt through Ferdi's cousin at the full price, so nobody has to wait for luck.
- The old engine is yours to sell or to put back.

| Car | Bolts in | Needs mounts |
|---|---|---|
| Corsetta | Opal 1.8 16V, 125 hp | Opal 2.0 Turbo, 190 hp |
| Swallow | Suzumi 1.3 GTy, 101 hp | Suzumi 1.6 16V, 107 hp |
| Alba | Alba 2.0 Twin Flame, 150 hp | Alba 3.2 V6, 250 hp |
| Gulf | Volkswerk 1.9 TD Sport, 150 hp diesel. Volkswerk 1.8 Turbo, 180 hp | Volkswerk 2.8 VR, 204 hp |
| Civet | Hondo 1.6 VTi, 160 hp | Hondo 2.0 Type K, 200 hp |
| Audax | Volkswerk 1.8 Turbo, 180 hp | Audax 2.7 Biturbo, 250 hp |
| Bayern | Bayern 2.8 six, 193 hp. Bayern 3.0 M six, 240 hp | |
| Volta | Volta 2.3 Turbo, 165 hp | Toyama 3.0 six, 220 hp |
| Loganov | Dacha 1.6 16V, 105 hp | Renolt 2.0 Sport, 172 hp |
| Karolla | Toyama 1.6 20V Blacktop, 165 hp | Toyama 1.8 VTTL-i, 192 hp |
| Hachi | | Toyama 1.6 20V, 165 hp. Nizzan 2.0 Turbo, 200 hp |
| Sylvie | | Nizzan 2.5 six Turbo, 280 hp. Toyama 3.0 six, 220 hp |
| 350 Zett | | Nizzan 3.7 V6, 331 hp |
| Junior | | Merkedis 3.2 24V, 220 hp |
| Civet '89 | | Hondo 1.6 VTi, 160 hp. Hondo 2.0 Type K, 200 hp |

### Turbos

- **Needs an ECU tune first**, and Engines 5. Small kit up to 0.8 bar, big kit up to 1.5 bar.
- **The boost slider** sets how much of it you use. The small one wakes up early, the big one waits until the revs are high.
- **Every engine can only take so much torque.** Past that, it wears faster and can blow. So can the gearbox and the driveshafts. The risk meter says which part goes first.
- A car that already has a turbo gains less from a kit, because it replaces the old one.
- The clutch has to hold the torque too, otherwise it slips and the extra power is lost. A racing clutch holds 220 Nm more than standard.

### Nitrous

Arrives in the Harbour. A bottle in the boot and a button under your thumb.

- **You choose when.** Hold the NITRO button and the bottle empties. The small one lasts about 4 seconds, the big one about 7, so it never lasts the whole race.
- **The shot slider** sets how hard it pushes: 25 to 100 hp with the small kit, up to 200 hp with the big one.
- **Too early is wasted.** In the first gears the wheels spin anyway. The physics already shows it: 75 hp more gain 0.8 seconds over a quarter mile in a car with grip to spare, and nothing at all in a 600 hp car with rear-wheel drive.
- **Below 3,000 rpm it bangs.** Half the power is gone for that moment, and the engine loses 10% of its condition per second. Diesels rev lower, so their limit is lower too.
- It adds torque like a turbo does, so the risk meter counts it and names the part that goes first.
- **Rivals have it too,** from Dino on. You can tell: they let off a white hiss at the start line.
- Kits cost €700 and €1,400. A refill is up to €35, one button on the RACE page, and you only pay for what you used.

### Race gearbox and carbon

The expensive way to get faster, when the cheap way is used up.

| Part | Costs | What it does | Downside |
|---|---|---|---|
| **Race gearbox** | €3,400 | Shifts take half the time, holds 80% more torque, every gear gets its own slider | Whines like a tram. You will love it |
| **Carbon hood** | €650 | −11 kg, black weave you can see | The price |
| **Carbon boot lid** | €450 | −8 kg | The price |
| **Carbon doors** | €950 a pair | −26 kg | No window handles, no armrest, no mercy |
| **Plastic windows** | €380 | −15 kg | Scratched after a week, and it looks like it |
| **Bucket seat** | €220 | −13 kg | Nobody over forty gets out alone |

Carbon stays black unless you paint it, and gives style either way. A bad fit leaves gaps, like every panel.

**Built:** all six, from Tunershop and out of containers. The carbon hood, doors and boot lid show as black weave on the car, plastic windows go milky. The boot is part of the body model, so the paint draws the weave between the lines of the lid, which `build_cars.py` measures into `game\data\lids.json`. On a hatchback that is the whole tailgate. PAINT THE WHOLE CAR covers it. The race gearbox needs Mechanics 6 and the press, keeps its place when you swap the engine, and puts a slider under every gear. *Not yet:* the tram whine, and gaps for a bad carbon fit.

### Weight saving

| Method | Saves | Cost | Downside |
|---|---|---|---|
| Remove back seats | 15 to 25 kg | Free | None. The classic first mod |
| Remove spare wheel and jack | 15 to 20 kg | Free | None |
| Remove carpet and sound deadening | 15 to 30 kg | Free | Louder car |
| Remove air conditioning | 10 to 15 kg | Free | Story characters complain |
| Race seat | 10 to 15 kg | Low | Comfort jokes |
| Plastic windows | 10 to 20 kg | Medium | Scratched look |
| Fibreglass panels | 5 to 15 kg each | Medium | Fitment gaps |
| Carbon panels | 8 to 20 kg each | High | Price |

Free weight saving is limited, so it is a strong start and money takes over later.

### Wear

Every part has a **condition** from 100% to 0%, and every race uses some of it. New parts start at 100%. Used ones usually start at 30 to 60%.

| Condition | What happens |
|---|---|
| 100 to 60% | Works like new |
| 60 to 30% | Slowly loses up to 10% of its performance |
| 30 to 1% | Loses up to 25%, and may fail during a race |
| 0% | Broken |

| Part | Normal wear per race | What makes it worse |
|---|---|---|
| Tires | 2% | Burnouts and wheelspin, up to 3× |
| Oil | 3% | Old oil doubles engine wear |
| Clutch | 1% | Launching at high revs, up to 3× |
| Timing belt | 0.5% | Age and high revs. **If it snaps, it usually takes the engine with it** |
| Turbo | 0.5% | High boost |
| Driveshafts | 0.5% | Hard launches on sticky tires |
| Gearbox | 0.4% | Missed shifts |
| Engine internals | 0.4% | Rev limiter, lean mixture, too much boost, old oil |
| Paint and body | Very slow | Rain, winter and sleeping outdoors |

- **Pushing too hard** still does the real damage. More power than a part can take, an aggressive tune or an over-rev multiplies wear and can break it on the spot.
- **Risk meter** (safe, spicy, stupid): names the weakest part *before* every race. A fault that hasn't been found yet shows as "unknown history", so the player still knows it is a gamble.
- **Repairing** restores condition, but each repair lowers the highest condition the part can reach. A better mechanic loses less. Sooner or later it needs replacing.
- **Not a chore:** one *Service* button handles oil and routine swaps. Upkeep should cost 10 to 20% of race income and never more.

---

## 9. Tuning

Sliders like Forza, each with a one-line explanation and a live preview of the effect. A slider unlocks when the part that makes it adjustable is fitted.

| Slider | Range | More does this | Needs |
|---|---|---|---|
| Tire pressure, front and rear | 0.8 to 3.0 bar | Less launch grip, less rolling drag | Nothing |
| Boost | 0 to 2.5 bar | More power, more heat and risk | Turbo and boost controller |
| Ignition timing | −10 to +10° | More power until it knocks | ECU |
| Fuel mixture | Rich to lean | Leaner gives more power and more risk | ECU and injectors |
| Rev limiter | Stock to +1500 rpm | Longer gears, more engine stress | ECU and camshafts. Useless on the stock engine, so it arrives with camshafts |
| Launch revs | 1500 to 7000 rpm | Harder launch, more wheelspin | Launch control |
| Final drive | 3.0 to 6.5 | Faster acceleration, lower top speed | Adjustable gearbox |
| Single gear ratios | Per gear | Same as above, one gear at a time | Race gearbox |
| Differential lock | 0 to 100% | More even grip off the line | Limited slip differential |
| Ride height, front and rear | −80 to +20 mm | Higher gives more weight transfer and more drag | Coilovers |
| Damper stiffness | Soft to stiff | Stiffer gives less weight transfer | Coilovers |
| Wing angle | 0 to 15° | More high-speed grip, more drag | Adjustable wing |
| Nitrous shot | 25 to 200 hp | More power, more risk | Nitrous kit |

- **Presets:** save several tunes per car, such as *Dry 1/4* or *Wet roll*.
- **Auto-tune:** one button gives a safe tune at about 90% of the car's potential. Nobody is forced to tune, but tuning is rewarded.
- **Test run:** solo runs to compare changes. They cost a quarter of a race's wear.
- **Skill matters:** the Electronics and tuning level decides how exact the risk preview is. A beginner only sees "probably fine".

---

## 10. Customization

| Area | Options |
|---|---|
| **Paint** | Solid, metallic, matte, pearl, primer, rust |
| **Wraps** | Full patterns. Bubbles and creases depend on your skill |
| **Livery** | **Built.** Stripes, stickers, numbers and text, dragged right on the car. Up to 12 layers, in an editor that fills the screen, see below |
| **Wheels** | Style, size, width, colour |
| **Body** | Bumpers, skirts, hoods, wings, wide arches, lights, window tint |
| **Interior** | Seats, steering wheel, shift knob, gauges, roll cage, dashboard junk such as air fresheners and a bobblehead dog |
| **Extras** | Number plate text (**built**, €25, on the CAR page), exhaust tips, underglow, exhaust flame colour |

**Liveries.** Decided by you on 1 January 2027: put it together from layers or start from a ready design, and nobody can make a banned symbol with it. Trying out is free. Putting it on costs €15 and €5 for every layer, takes 5 hours and trains Body, and your Body level decides how it looks: bubbles, creases and crooked numbers as a beginner, like printed at level 10. Ferdi does it decently. Both sides get the same design, and text stays readable on both. A panel that is painted or swapped loses its vinyl. Worth up to 9 points of style, like one piece of a body kit.

**The editor.** The car fills the screen and the tools are one bar below it: ADD, DESIGNS, LAYERS, SHAPE, COLOUR, SIZE. One finger drags a layer, also **over the edge from the doors onto the roof and back**, and the camera follows when you let go. Two fingers make it bigger and turn it, on a PC the mouse wheel and Shift. UNDO takes back up to 40 steps, a whole drag is one. 18 stripes, 24 stickers, 14 ready designs, and seven shades of each of the 16 colours. Offered and not wanted for now: a different design on each side, and saving your own designs.

**No banned symbols.** The pieces are chosen so that one can't be put together, which is safer than trying to recognise it afterwards:

- Stripes always run right across the car and never end on it. They lean up to 15° and never stand upright next to a lying one. Hooked crosses and runes need short bars that end.
- 24 stickers of our own, all compact and harmless: a gnome, a dog, a duck, a snail, a pizza, a donut and so on. No crosses, stars, bolts, arrows, skulls or eagles, and no suns, moons, frogs, apes, pigs or ghosts either. The smallest is 12 cm.
- **12 layers instead of the 50 planned before,** four of them texts. Fifty would be enough to draw with.
- Stripes lie below stickers, and stickers below text, always.
- Texts have up to 12 letters, and no dashes, bars or slashes. Forbidden words, codes and numbers don't get on the car, also with spaces, doubled letters or digits for letters, and also when two texts next to each other spell one. 88 is not possible as a number, 1988 is. Number plates follow the same rules.
- Ordinary swearing is allowed. Nothing is sent anywhere, so nobody sees a car unless its owner shows it.

It stops what people usually try. Somebody who spends an evening on it will always find a word the list doesn't know; the list is at the top of `game/livery.gd`. **Online racing would need more:** a button to report a car, and somebody who looks.

**Photo mode.** The camera button in the garage, or TAKE A PHOTO in the pause menu of a race. Everything stands still, a finger walks round the car, two fingers or the slider go closer. In the garage you choose the light: morning, noon, evening or night. The name of the car is on the picture if you like. It is saved with the pictures of the device, on an iPhone in the Files app. SHARE opens Android's own menu. Before Android 10 the gallery would need a permission, there SHARE is the way to keep a picture.

**Body kits.** Every car has four kits, built from that car's own bodywork: 19 pieces per car, 627 in total. Pieces fit only their own car and share its paint, and every piece fits with every other, so people mix them.

| Kit | Pieces | Price next to its own kit | What it is |
|---|---|---|---|
| Its own | Lip, skirts, diffuser, wing | 1 | One tuner per car. Bolts onto the bumpers it has |
| **Sport trim** | Front and rear bumper, skirts, wing | 1.6 | What the real fast version looks like: M, RS, TI and so on |
| Street | Front and rear bumper, lip, skirts, wing | 1.1 | The aftermarket of 2003: Riegel for European cars, BM Sports for Japanese ones, Garazs Design for whatever was built behind the Iron Curtain, and the Volta |
| Race | All six | 1.4 | Rocket Rabbit (riveted wide arches), Gruppe R (rally, with spare lamps and mud flaps) or DTW Cup (touring car) |

A bumper costs twice what the lip or the diffuser under it costs. Fitting one is a job for Body 1 and 3 hours. It counts 6 points of style, the other pieces 9.

**Sport models come with their trim.** An M Coupe has the M bumper, a 316 does not, on Makobook, on the Board and in your garage. The figures of those types were measured on the real cars with that trim on, so it changes nothing about how they drive. Fast types that never had it (the S-type Audaxes, a Civet VTi, the W8) look like the rest.

| Car | Its own kit | Sport trim | After the real | How you recognise it | Types that have it | Street and race |
|---|---|---|---|---|---|---|
| Corsetta | GSY Dream | **GSX** | Corsa GSi | Wide mouth, round fog lamps | 1.8 GSX | Riegel, Gruppe R |
| Swallow | Suzi Sport | **GTy** | Swift GTi | Deeper bumpers with red lines | GTy | BM Sports, Gruppe R |
| Romera | Autodelirio | **TI** | 147 Ti, with the wing of the GTA | Square intakes beside the shield, roof wing | GTX 3.2 V6 | Riegel, DTW Cup |
| Gulf | Votek R | **R** | Golf R32 | Three intakes side by side | R 3.2 | Riegel, Rocket Rabbit |
| Civet | Mugel | **Tipe R** | Civic Type R | One open mouth, a hoop on the boot | - | BM Sports, DTW Cup |
| Audax | S-Lime | **RS** | A4 RS4 | Honeycombs in a bright frame, wider arches | - | Riegel, DTW Cup |
| Bayern | B-Paket | **M** | E36 M3 | Wide mouth, fog lamps in the ducts, a thin lip on the boot | M Coupe 3.0, M Coupe 3.2, M Coupe GT | Riegel, Rocket Rabbit |
| Loganov | Cupa | **Sport** | Dacia Sport, and the Logan cup cars | No black belt, one honest hole, a blue line | - | Garazs Design, Gruppe R |
| Volta | R-Elk | **R** | 850 T-5R and R, no 940 was ever a real R | Low chin with three square holes | - | Garazs Design, DTW Cup |
| Trabent | Pappe Sport | **RS** | P 800 RS, the rally car from Zwickau | Spare lamps and wide arches | - | Garazs Design, Gruppe R |
| Lado | Boyevoy | **VFTZ** | Lada VFTS from Vilnius | An air dam, and arches you can sit on | - | Garazs Design, Gruppe R |
| Merkedis | Lorinzer | **AMX** | W124 AMG, with the arches of the 500 E | Square, deep and in one colour | 500 E | Riegel, DTW Cup |
| Oktavia | RS Look | **RS** | Octavia RS | Slatted mouth, a small wing | RS 1.8 Turbo | Riegel, Gruppe R |
| Passage | Highline | **R-Lime** | Passat R-Line | Low and wide, with a bright line | - | Riegel, DTW Cup |
| Fiver | B-Technik | **M** | E39 M5 | A mouth right across, oval lamps, fins at the back | M 4.9 V8 | Riegel, DTW Cup |
| 6A | S-Lime Plus | **RS** | C5 RS6 | Two huge honeycombs, a sharp edge on the boot, wide arches | RS Biturbo quattra | Riegel, Rocket Rabbit |
| Avantgard | AMX Line | **AMX** | W211 E 55 AMG | Wide mouth, round lamps | 55 AMX Kompressor, 63 AMX | Riegel, Rocket Rabbit |
| Julietta | Novitek | **Quadri** | Giulietta Quadrifoglio Verde | Satin blades under both ends | Quadri 1.75 Turbo | Riegel, DTW Cup |
| Imprezza | Prodrift | **STX** | WRX STI | Covers where the fog lamps were, the tall wing | WRZ STX 2.0, WRZ STX 2.5 | BM Sports, Gruppe R |
| Bokster | Aerokit | **S** | Boxster S | The third intake in the middle | S 3.2, S 3.2 260 | Riegel, Rocket Rabbit |
| Neo | Performanz | **M** | E92 M3 | Three great holes, no fog lamps | M 4.0 V8 | Riegel, Rocket Rabbit |
| Evo | Ralliwerk | **MR** | Evo VIII MR | Everything open, everything cooled | VIII MR | BM Sports, Gruppe R |
| Karolla | TTO Rally | **G6R** | Corolla G6R | A lip and fog lamps | - | BM Sports, Gruppe R |
| Hachi | Tofu Works | **GT-Apex** | AE86 GT-Apex | Black plastic, square | GT-Apex (Japan) | BM Sports, Rocket Rabbit |
| Sylvie | Vertix | **K's Aero** | Silvia K's Aero | Deeper all round, a wing on two posts | 2.0 Turbo K's | BM Sports, Rocket Rabbit |
| GT-Zero | Aero Active | **VR-Four** | 3000GT VR-4 | A black air dam and the arched wing | Twin Turbo, Twin Turbo (Japan), Twin Turbo (America) | BM Sports, Rocket Rabbit |
| 350 Zett | Nizmo Look | **Nizmo** | 350Z Nismo | Longer nose, a red line round it | - | BM Sports, Rocket Rabbit |
| 370 Zett | Version N | **Nizmo** | 370Z Nismo | The same with teeth | Nizmo | BM Sports, Rocket Rabbit |
| RZ-7 | RE Ameyama | **Ghost R** | RX-7 Spirit R | Small chin, big cooling holes, adjustable wing | Type RS | BM Sports, Rocket Rabbit |
| Skyliner | Zet-Tune | **GT-X** | R34 GT-R | A mouth as wide as the car, wide arches | GT-X | BM Sports, Rocket Rabbit |
| Suprema | TDR 3000 | **RZ** | Supra RZ | Round holes, and the hoop | 3.0 Twin Turbo | BM Sports, Rocket Rabbit |
| Junior | Evo Zwei | **16V** | 190 E 2.3-16 | Skirts, arches and a small wing in one colour | 190 E 2.3-16, 190 E 2.5-16, 190 E 3.2 AMX, 2.5-16 Evolution II | Riegel, DTW Cup |
| Civet '89 | Kanjo Line | **SiX** | Civic SiR | Black below, red letters, nothing else | - | BM Sports, Gruppe R |

**Nothing may clip.** `art/build_kits.py` checks every piece against every wheel that fits, from slammed to raised, and against the ground and the exhaust. Wider tires grow inwards, so they never poke out of the arches.

**Tire sizes.** Sizes are real: 195/55 R16 is 195 mm wide, its side is 55% of that, on a 16 inch rim. A size fits a car when its outer radius is close to the factory one.

| More of this | Good | Bad |
|---|---|---|
| Width (205 instead of 195) | Grip | Rolls heavier, costs more |
| Side height (55 instead of 45) | Forgives wheelspin | Looks plain |
| Rim size (17 instead of 16) | Looks, more style | Heavier to spin up, costs more |

Rims and tires must match. New rims in another size need a set of tires in that size, and the two are swapped together.

**Tire brands**

| Brand | Known for |
|---|---|
| Lang Lang | Cheapest. Little grip, lets go without warning |
| Dunloop | Average at everything |
| Contigental | Rolls easily |
| Mochalen | Lasts longest, expensive |
| Hankoff | Best value |
| Vkedesteion | Most forgiving |
| Badyear | Grip for less than Mochalen, wears faster |
| Toya | Semi-slicks for the street |
| Pirello | Most grip, gone in no time |

**Only the premium brands show it:** Mochalen, Badyear, Toya and Pirello have their name on the sidewall in white, on the car and in the shop. All other tires are plain black.

**New wheels from the Harbour on:** ten-spoke alloys, flat disc wheels, and Brown's deep dish fives with a polished, riveted lip.

**Style and the crowd.** Rims, kit pieces, a good paint job and a low car give style. The crowd tips up to 30% on top of the prize, so looks pay without making the car faster.

**Original or Chinese wheels**

| | Original | Chinese replica |
|---|---|---|
| Price | 100% | 25 to 35% |
| Weight | Light | 2 to 3 kg heavier each |
| Strength | Takes hard launches | Can crack under hard launches on prepped strips |
| Resale | Holds its value | Nearly nothing |
| Looks | Same | Same. Only car guys notice, and they will say so |

**Later:** style could also earn a little reputation (section 11).

---

## 11. Story and progression

**City:** Graustadt, a fictional European city (working name).

You climb **the Board**, a ranking of 50 street racers sprayed on a wall under the ring road bridge. Each district has ordinary racers, a few named rivals and a boss.

| # | District | Class | New here | Boss (proposal) |
|---|---|---|---|---|
| 1 | **The Blocks**, apartment parking lots (playable) | E | 1/8 and 1/4 mile, cold and damp roads | **Kevin**, 19, whose car is mostly subwoofer |
| 2 | **Industrial zone** | D | Engine swaps, turbos, 1/2 mile, four kinds of road, weather that turns | **Frau Diesel**, a trucker who rolls coal |
| 3 | **The Harbour** (playable) | C | Races for cars, reputation, nitrous, containers, carbon | **Brown**, golden '89 Civic, four driven wheels he put there himself |
| 4 | **The Ring Road** | B | Roll racing | **Dr. Novak**, a surgeon with too much money |
| 5 | **The Old Airfield** | A | Prepped strip, all race types | **The GOAT**, number 1 for eleven years |

### The Blocks, racer by racer

| Number | Racer | Car | Race | First win |
|---|---|---|---|---|
| 50 | Dominik | Corsetta, stock | 1/8 | €90 |
| 49 | Rudi | Merkedis Klassik 300 D, 900,000 km as a taxi | 1/8 | €130 |
| 48 | Petra | Swallow | 1/8 | €170 |
| 47 | Big Steve | Corsetta, fully built | 1/8 | €230 |
| 46 | Giulia | Alba on good tires | 1/8 | €290 |
| 45 | Ondra | Her big sister's purple Civet. Lucille's sister | 1/4 | €350 |
| 44 | Uwe | Audax | 1/8 | €420 |
| 43 | Nadia | Oktavia 1.8 Turbo, chipped by herself | 1/8 | €500 |
| 42 | Lars | Trabent with a supercharged 1.3 and nothing left inside | 1/4 | €600 |
| 41 | Toni | Bayern | 1/8 | €700 |
| **40** | **Kevin** | Gulf "Bassline", all turbo and subwoofer | 1/4 | €1,500 and his subwoofer |

- **The higher, the better the car.** Stock cheap cars at the bottom, tuned ones in the middle, a Bokster, an Evo and an M car near the top. Every car is tuned so its driver, mistakes included, is exactly as quick as the climb needs.
- Racers fall in order. One rematch a night pays half and costs nobody their place. Losing never costs you yours, and pays a little once a night. More races are for fun: nothing in this game pays better the more often you repeat it.
- **Pace:** a bot that plays the real game needs about 45 to 75 races and 20 to 45 in-game days for The Blocks, and 85 to 130 races and 40 to 95 days for both districts. An average driver needs three times as many races.
- **Hints:** one line under the clock always says who is next, how much time you are missing and the cheapest thing that helps. It warns first when something is about to break, and never runs out of ideas.
- **Weather:** tonight's and tomorrow's road are on the Board. Dry 60%, cold 20% (12% less grip), rain 20% (23% less grip). Waiting for a better night is a valid tactic.
- Scenes play once and can be skipped.

### Chapter two: the Industrial zone, racer by racer

Factories, container yards and railway tracks on the other side of the ring road. The people here work nights, and race in their breaks.

**It opens** the morning after Kevin. The Board simply goes on, from 39 to 30. The Blocks stays open for rematches.

| Number | Racer | Who | Car | Race | First win |
|---|---|---|---|---|---|
| 39 | Jana | Crane operator | Loganov 1.6 16V | 1/4, concrete | €800 |
| 38 | Pavel | Night watchman | Volta 2.3 Turbo | 1/8, gravel | €950 |
| 37 | Miro | Runs the scrapyard | Lado Semyorka with an Alba engine from his pile | 1/8, cobbles | €1,100 |
| 36 | Birgit | Plans the trucks | Merkedis Avantgard 320 CDT | 1/2, asphalt | €1,300 |
| 35 | Tarek | Welder | Gulf 1.9 TD Sport | 1/4, concrete | €1,500 |
| 34 | Olli and Ulli | Twins. Nobody knows who is driving | Lanser Evo VIII | 1/4, cobbles | €1,750 |
| 33 | Zofia | Paint shop | Bokster S 3.2 | 1/2, asphalt | €2,000 |
| 32 | Henk | Trucker from the harbour | Volta with a Toyama six | 1/4, gravel | €2,300 |
| 31 | Viktor | Foreman, thirty years on the Board | Bayern Fiver M | 1/2, concrete | €2,700 |
| **30** | **Frau Diesel** | Owns eleven trucks | Her truck, "Brunhilde" | 1/2, asphalt | €5,000 and her air horn |

**Story: not welcome, until you are**

1. **Arrival.** Mia brings you, and leaves quickly. Your name goes on the wall in chalk: "Paint is for people who stay."
2. **After 2 wins.** Somebody wrote *GO HOME* in the dust on your car. Ferdi: with bolt-on parts you won't get far here. He shows you the hoist.
3. **After 4.** Viktor looks under your hood and goes quiet. Only one man ties his wires like that.
4. **After 7.** There is a photo in the canteen: a young Ferdi, a trophy, and somebody cut out of the picture with scissors.
5. **After 9.** Viktor: "Ask him about the airfield." Ferdi changes the subject, badly.
6. **After Frau Diesel.** She sprays your name on the wall herself, in truck paint. Ferdi says one sentence about the man who was cut out, and no more. The rest is for the Airfield.

Ferdi's whole story stays secret here. Chapter two only shows that there is one.

### Chapter three: the Harbour, racer by racer

**The place is the Szabadkikötő in Csepel,** built from photos (section 17). From front to back: the road, the quay with its crane rails, scrap barges and grain barges, the basin, the mole with scrap, containers and the granary of 1928, the Danube, and on the other side road 6 with its lamps and cars, the railway to Pécs, the flats, and the hills of Buda. The old name hangs over the gate.

Container stacks, cranes, a ferry that is always late, and black water right next to the road. Everything here came from somewhere else, and nobody asks how. They don't look at you, they look at your car and work out the price.

**It opens** the morning after Frau Diesel. The Board goes on from 29 to 20.

| Number | Racer | Who | Car | Race | Flawless, dry | First win |
|---|---|---|---|---|---|---|
| 29 | Lucille | Ondra's big sister. Blond, and she knows where third gear is | Karolla, the Japanese twin cam with a turbo, pink | 1/4, asphalt | 14.3 s | €3,200 |
| 28 | Captain Piet | Drives the ferry. That is why it is late | Hachi, nothing left inside | 1/8, cobbles | 10.4 s | €3,600 |
| 27 | Kasia | Tattoos sailors | Sylvie turbo, black with flames down the sides, her own work | 1/4, concrete | 14.0 s | €4,000 |
| 26 | Yusuf | Fish market, awake since three | GT-Zero with two turbos, smells of work | 1/2, asphalt | 21.4 s | €4,500 |
| 25 | Dino | Sells watches that are almost original | 350 Zett, nitrous, wrong badges | 1/4, asphalt | 13.6 s | €5,000 |
| 24 | Kostas | Collects other people's keys on his belt | Junior 2.5-16. It was Dominik's father's | 1/8, concrete | 9.3 s | €5,600 |
| 23 | Linh | Scans the containers, knows what is in all of them | RZ-7, nitrous | 1/2, concrete | 20.6 s | €6,300 |
| 22 | Balti | Ship's cook. Leaves on Thursday, every Thursday | 370 Zett, nitrous | 1/4, asphalt | 13.1 s | €7,000 |
| 21 | Noor | Does Brown's papers | Skyliner GT-X | 1/4, concrete | 13.4 s | €8,000 |
| **20** | **Brown** | Racing since the day he got his licence, tunes and fixes everything himself. Unknown past. Allegedly built the Gyáli dam | Civet '89, golden, 1.5 turbo, four driven wheels, lowered, deep dish wheels | 1/2, concrete | 20.3 s | His car |

- **The times are targets.** Frau Diesel's truck does the half mile in 22.2 s, so the Harbour starts about there and ends 1.9 seconds quicker.
- **What it takes at the end:** about 400 hp with all-wheel drive, or 500 with rear-wheel drive, plus nitrous and a light car. Not one certain car.
- **Brown races anybody,** whatever their reputation: "I don't care what they say about you. I care what you drive." You only need a second car at home, and any Trabent will do.
- **Built and measured.** Every racer's flawless dry time is within 0.05 s of the table (`test_harbour.gd` checks it). The quick ones need grip as much as power: from Lucille on they run what semi-slicks give a player.
- **Who can win.** Fully built, a four-wheel drive car (Evo VII, VIII MR or IX, GT-Zero Twin Turbo, Imprezza STX, the Audax V8s, Skyliner GT-X) beats everybody, Brown by 0.4 to 1.8 s with parts at 90%. The Evo VIII and the Gulf R32 stay just under the margin the hint asks for. Ferdi finds you one of the good ones (section 6, *Ferdi's tip*). A fully built rear-drive car (Neo, Suprema, RZ-7) gets as far as Noor easily; Brown takes a rear-drive car with more power, like the bot's turbo 370 Zett. Kostas was 9.1 s, Noor 13.3 s on cobbles and Brown 19.6 s on paper. Bots that drive like a good player got stuck for months, so Kostas does 9.3 s, Noor races on concrete in 13.4 s, and Brown went to 19.8 s and then to 20.3 s: at 19.8 s only the best Evo had a real chance. When the wheels spin for more than 0.8 s, the hint says so and points at grip or a car that suits the road, instead of more power.
- Races for money can be restarted as always. So can every race in the first two districts.

### Street reputation

A number from 0 to 100, shown on the Board as a word. It starts at 50 when the Harbour opens.

| What you do | Reputation |
|---|---|
| Win on the Board / against a stranger / a rematch | +3 / +2 / +1 |
| Win a race for cars | +8 |
| Lose a race for cars and hand over the keys | +5 |
| Lose it and **refuse** | −35 |
| Give Dominik his father's car / keep it | +20 / −30 |
| Lose a race for money | Nothing. Losing is no shame here |

| Reputation | They call you | Doors |
|---|---|---|
| 70 to 100 | **Solid** | Rare types turn up twice as often on Makobook, sellers ask 10% less and answer more |
| 40 to 69 | **Known** | Everything normal |
| 25 to 39 | **Careful with that one** | Nobody races you for cars. Sellers ignore you more often |
| 0 to 24 | **Rat** | The same, sellers ask 10% more, and no bidding on containers |

**Never stuck:** the Board, races for money, jobs, Ferdi and the shops never close. Somebody who refuses once falls from 50 to 15, and needs 25 points to be Known again: about fifteen wins, or four nights.

**Story: what is it worth?**

1. **Arrival.** Nobody greets you. Somebody walks round your car and says a price. Mia explains the crate: two keys on it, and only one person takes them home.
2. **After 2 wins.** The first containers. Ferdi gives advice over the phone, but he won't come. "Not to the harbour. Not since."
3. **After 4.** Dominik turns up in his father's Junior, washed, with his father's gloves. He wants to belong somewhere. The next morning he comes on foot.
4. **After Dino.** If you race him for cars and win, he won't hand over the keys. Everybody sees it. The next day nobody stands next to him any more, and his name on the wall has a line through it. Now you know what refusing looks like from the other side.
5. **Kostas** has the Junior. Race him for money to climb, or for the car. He stays there until you do, and he is the one racer who forgives a refusal: as soon as you are Known again, he puts the Junior back on the crate. So the car is never out of reach.
6. **The Junior is yours,** and Dominik is standing at the end of the quay. **Give it back,** and you have a friend for the rest of the game. **Keep it,** and he nods and walks home. You can still return it later, as long as you own it. If you sell it, he finds out on Makobook.
7. **After 8.** Linh shows you a delivery note. Every month, one crate for the old airfield. The signature is the same as the one on Ferdi's trophy in the canteen photo.
8. **After Noor.** Ferdi comes to the harbour after all, in his work jacket. Brown takes off his hat. "Ferdinand." "Brown. You still drive that thing." "You still walk." They know each other.
9. **After Brown.** He puts the keys on the crate without a word, with papers, the first real ones that car ever had. "A man who doesn't pay is nobody. Ferdi paid. That night he walked home." The car that number one drives was Ferdi's.

Why they raced for it, and what happened that night, stays secret until the Airfield.

**Main characters**

- **You:** silent, named by the player.
- **Uncle Ferdi:** mechanic and mentor, with a past on the Board.
- **Mia:** runs the races, knows everyone and hands out the events.
- **Dominik:** your rival from the first race. Starts out insufferable, slowly becomes a friend. Whether he stays one is decided in the Harbour.

**Serious moments** (proposal, one in each of the last three districts so they carry weight)

1. **Harbour:** Dominik loses his father's car in a race for cars. You can win it back for him or keep it. Written out above.
2. **Ring Road:** a friend crashes badly in the rain. Racing stops for a while, and the city blames the scene.
3. **Airfield:** you learn that Ferdi was number 2, and why he stopped the night the GOAT took first place.

Dialogue is short: a few chat bubbles before and after a race, always skippable.

---

## 12. Economy

**Currencies:** cash (€), and from the Harbour on street reputation, which can't be bought (section 11). No premium currency.

| Item | Starting value |
|---|---|
| Starting cash | €1,000, for the first car. About €300 to €450 is left after that |
| Class E win / rematch / loss | €90 to €700 / half, once a night / about a tenth, once a night |
| Class E boss | €1,500 |
| Used bolt-on part | €20 to €80 |
| Second car on Makobook | €900 to €1,500 |
| Warehouse / two-post lift | €2,000 / €900 |
| Engine hoist, rent / buy | €25 a day / €200 |
| Ferdi's labour | €20 per hour, plus parts |
| Lesson at Ferdi's, 6 hours | Experience, no money |
| Races for money, three a night | 25, 40 and 60% of what a racer of that level pays |
| Regular jobs, two a day | About €8 an hour, €60 a day together |
| Upkeep | 10 to 20% of race income |
| Payout growth per class | About ×3 |
| The Harbour | €3,200 to €8,000 a win, €47,200 together, plus Brown's car |
| A car won in a race | Yours, or half its value on the spot |
| Container | Usually €300 to €3,000. Read the form and they earn about €170 each, bid blind and you lose a little |

**Goals:** something affordable every 2 to 3 races, and a big purchase (car, garage or engine) every 15 to 35 races.

**Skill or money.** A day has twelve hours, and the player chooses what they are for. Ferdi's lessons give skill, regular jobs give a little money, and the night is for racing.

- **Races for money.** Every night three strangers turn up who are not on the Board. They are as quick as the racers around the player's place, whatever the player drives, so a better car always pays off. All or nothing: losing pays nothing, but they stay until they are beaten.
- **Regular jobs.** Two a day, each once: delivering pizza, carrying a piano, counting screws. Safe, never as good as racing, and impossible to spam.

**Never stuck, guaranteed:**

- there is always a race without an entry fee
- the last car can't be sold, lost or bet
- there are two paid jobs on your phone every day
- Ferdi will always get a broken car running again, badly, for free

**What you can pay for with real money**

| Item | What it does |
|---|---|
| Reward ad, player's choice (free) | Doubles one race payout, up to 5 times a day |
| Remove ads, one-time purchase | Gives that same daily bonus without watching anything |
| Cosmetic packs | Stickers, wheel styles, dashboard junk |

There are no forced ads. The economy is balanced as if nobody watches any, and no purchase makes a car faster, shortens a job or sells skill levels.

---

## 13. Look, sound and technology

### Pixel look

- The 3D world renders at **about 360 lines** and is enlarged by a whole number, so every pixel is exactly 2 by 2, 3 by 3 or more. Uneven pixels shimmer.
- Edges are smoothed before the enlargement, so thin lines fade instead of flickering. A screen effect then reduces the colours a little, with light dithering. Cars have dark outlines.
- **Nothing may move by less than a pixel.** No idle shake, no slowly drifting cameras. When nothing happens, zero pixels change. The one exception is the river: it moves six times a second, in whole steps.
- Surfaces get grey textures from `art/build_textures.py`, multiplied by the colour of their material. Which material gets which texture is listed at the top of `game/pixel_view.gd`.
- Car paint is one shader with reflections of the sky, road dirt and the quality of the paint job. Wet ground mirrors what is on the screen.
- Menus, chats and numbers render at full resolution in our own pixel font, so Makobook stays readable. It is drawn letter by letter in `art/build_font.py`. Use sizes 20, 30, 40 and 60 only, because those keep the dots sharp.
- Our own identity: overcast European light, sodium street lamps, wet asphalt reflections and concrete. Not neon.

### Screen and camera

Landscape only. The race camera follows the player, tilted down about 16°, with slight zoom-out at speed. It starts low, see "Race feel". (25° was tried first, but it hid the buildings.) In the Harbour it is 10°: at 16° the top of the screen is exactly the horizon, so there would be no river and no Buda. Things kilometres away are built half as big and travel along for a part of the way, which makes them look far. The garage camera swings from the nose to the tail along one side of the car, 78° each way; behind the other side there are walls. **TURN CAR** turns the car, so you see that side too, and a job at the back (exhaust, rear bumper, diffuser, wing, boot lid) shows you the back by itself. *Not yet:* close-ups for engine bay and interior.

### The first five minutes

The goal is that a stranger understands the game without help.

- **You buy your first car yourself.** The game opens on an empty driveway. Ferdi has found three cars on Makobook, and the player picks one with €1,000 in savings:

| Car | Asks | As bought, 1/8 mile | Character | Flaw |
|---|---|---|---|---|
| Corsetta 1.0 | €700 | 13.87 s | A bit of everything | One blue door |
| Swallow 1.0 | €600 | 13.94 s | Weighs nothing, leaves the most money | A red hood |
| Loganov 1.4, an old taxi | €800 | 13.68 s | The strongest, the heaviest and the most worn | Four kinds of white |

  This teaches asking, looking and haggling before anything else. The ads are scripted: no hidden faults, nobody leaves you on seen, and a cheeky offer is never an insult. All three can beat Dominik as bought.
- **Title screen:** start or continue, credits, language, settings. It is also the menu during the game, without the language. CREDITS holds the short usage policy and every licence that has to come with the game: Godot's and those of the 104 parts it is built from. Godot supplies these texts itself, so they stay right after an update. Starting over keeps a copy of the old save.
- **Languages:** English and German. A German phone starts in German, LANGUAGE on the title screen changes it, also in the middle of a game: the names of your parts change along. Long German words never get a smaller font. They get a shorter word (the tab says SKILLS, not FÄHIGKEITEN) or a second line. Licences and the credits of recordings stay in English.
- **First two races are coached.** The start lights wait until the revs are in the green. After that the screen says what to do at each moment, with a ring around the control to press. Somebody who does only what it says beats Dominik.
- **The hint line is a button.** It says who is next, how much time is missing and what helps, and a tap goes there: the Board, a job, or a fitting ad on Makobook that you can afford.
- **The phone lights up** while there are ads you have not seen today.

### Pausing a race

The button at the top left, or Escape, freezes the race: resume, restart, back to garage, settings. Restarting and leaving cost nothing, wear nothing and don't count as a race. The exception is when a part has just broken: then the only way out is giving up, which counts as a loss, so a restart can't undo the damage.

### Car shapes

Cars are measured, not guessed. Length, width, height and wheelbase are those of the real car, and the side view decides the rest:

- **Hatchbacks:** the roof runs flat until just above the rear axle, then drops steeply. The tailgate below the glass is almost upright.
- **Sedans and coupes:** three boxes, with a boot lid of 45 to 75 cm.
- **Every car:** tail almost full width, rounded bumper corners, a bumper that sticks out and runs to the wheel arch, and a window line about 5 cm below the line from hood to boot.
- Compare every new car with photos from the side **and from behind** before it goes into the game. For reference photos, use the user's own or free ones such as Wikimedia Commons.

### Blender rules

Every model follows these, so any part fits any car that supports it.

| Rule | Value |
|---|---|
| Scale | 1 unit = 1 metre, car faces −Y in Blender |
| Whole car | Up to 12,000 triangles, body panels as separate objects |
| Wheel / engine / small part | Up to 500 / 1,500 / 300 triangles |
| Attachment points | Empties named `mount_wheel_fl`, `mount_engine`, `mount_wing` and so on |
| Texture | One 512 px texture per car, with a second UV map for livery |
| Export | `.glb` into the Godot project, `.blend` source kept in `art/` |

**Good and bad work use the same models.** Fit quality is shown with small offsets and overlays: a panel sits crooked or leaves a gap, and bubbles, orange peel, weld seams or loose wires are added on top. This way each part is modelled once, not four times.

At this resolution the silhouette is everything. Check each model at 360 lines before adding detail.

### Sound

- **Engine sounds are calculated, not recorded.** `art/engines/sim.js` works out the pressure in every cylinder and pipe from the real measurements (bore, stroke, firing order, cams, exhaust), so nothing is copied from anybody. `node art/engines/build.js` records it into `game/sounds/engines`: short loops at eight or nine rev points, with the pedal down and up, for the stock and the sport exhaust. The game blends them by revs and load.
- **81 engines, judged by ear one by one.** Every real engine family has its own sound: threes, fours with and without a turbo, fives, sixes, V8s, a W8, diesels, a two-stroke, rotaries and Frau Diesel's truck. Versions of the same engine share one. `use` in `sim.js` says which of the 216 engines and 34 cars a sound is for, and `build.js` refuses to work if one is missing.
- A turbo kit changes the sound where the factory once put a turbo on that same engine, like the Skyliner 2.5. All others keep their own.
- The sport exhaust is the same engine with more bite, never a different one.
- Turbo flutter, gear whine, tire squeal, limiter, shift clunk.
- Phone sounds for Makobook, including a special one for being left on seen.
- Places have their own background: birds by day, crickets and the ring road at night, rain, ticking lamps and a dripping roof in the warehouse.
- **No background may drone.** A steady low hum sounds like an engine somebody left running, so `build_sounds.py` refuses to build a background that never gets quiet below 400 Hz. Rain is the exception.
- Engines only run during a race. After the finish they are switched off.
- **Short effects are real recordings where a calculated one sounds cheap**, picked by ear by the user on a listening page: the lift going up and down, the container door, something breaking, the turbo, nitrous, an engine swap, the crowd and Frau Diesel's horn (a freight train). Only recordings that are free to use: CC0, or CC BY with the maker on the credits page. They are in `art/recordings`, `build_recordings.py` cuts them.
- The other short sounds are made by `build_sounds.py`: lights, shift, money, phone, spanner, clicks. Squeal and Kevin's bass come from `game/race/sounds.gd`, engines from the simulator above.
- Music: original or licensed tracks only.

### Technical base

- **Godot 4**, latest stable version, GDScript, Mobile renderer.
- **Target:** 60 frames per second on a mid-range Android phone, a steady 30 on old ones such as the Galaxy J6.
- **Graphics:** MENU, GRAPHICS. Everything that stands still is glued into big pieces (`PixelView.weld`), on every level, and looks the same as before.

  | Level | What it means |
  |---|---|
  | HIGH | The full picture |
  | MEDIUM | Only cars throw a shadow, less smoothing |
  | LOW | Light and shadow are painted on the ground, no glow, no smoothing, wet ground shines but doesn't mirror |
  | AUTO (normal) | Starts on HIGH, on 32-bit phones on LOW. Goes down a step when most pictures are late for three seconds, never up by itself |

  Test builds show the frame rate in the corner. MENU, FRAME RATE switches it off.
- **Physics:** fixed time step, separate from graphics, so frame rate never changes a result. Ghosts store a recorded run rather than re-simulating it, so they look the same on every phone.
- **Content as data:** each car, part, seller type and rival is its own data file. New content needs no new code.
- **Saves:** on the device, with a version number and a backup copy so an update or crash can't destroy progress.
- **Touch:** minimum button size 48 dp, respects notches and rounded corners.

```
pixel/
  GDD.md
  art/        Blender source files
  game/       Godot project
    data/     cars, parts, engines, rivals, sellers
    models/   exported .glb files
    race/     driving physics, AI, race screen
    garage/   garage, jobs, tuning, customization
    phone/    Makobook, Tunershop, messages
  docs/       Obsidian notes and maps, start at Home.md
```

### What this PC still needs

Checked on 15 December 2026. **Installed:** Blender 5.3, Node, Godot 4.8 (in `tools/godot`). **Not found:** Android SDK and a current JDK (only Java 8 is present). Git was added on 16 December 2026.

### Working on it

| To do this | Run this in `D:\pixel` |
|---|---|
| Play | `tools\godot\Godot_v4.8-stable_win64.exe --path game` |
| Start any chapter clean, with its own save | Play, then MENU, CHAPTERS. Also works on the phone. The builds for the stores don't have it |
| Look at chapter two straight away, without saving | `tools\godot\Godot_v4.8-stable_win64.exe --path game -- chapter2` |
| Look at the Harbour, without saving | `tools\godot\Godot_v4.8-stable_win64.exe --path game -- chapter3` |
| Check chapter three: nitrous, reputation, races for cars, Dino, Kostas and Dominik, Brown, containers, carbon, race gearbox, the parts pages, the end of a race. In a hurry: run it four times at once, with `-- rules`, `-- tip`, `-- screens` and `-- finish` | `tools\godot\Godot_v4.8-stable_win64_console.exe --headless --path game --script res://test_harbour.gd` |
| Check the physics | `tools\godot\Godot_v4.8-stable_win64_console.exe --headless --path game --script res://race/test_physics.gd` |
| Check jobs, wear and tuning | `tools\godot\Godot_v4.8-stable_win64_console.exe --headless --path game --quit-after 3 --script res://test_garage.gd`. In a hurry: run it three times at once, with `-- basics`, `-- types` and `-- later` at the end |
| Refresh the Obsidian notes in `docs` | `D:\5.3\python\bin\python.exe tools\build_vault.py`, with `--facts` for new times and pictures |
| Play a second game with its own save, from the first day | `tools\godot\Godot_v4.8-stable_win64.exe --path game -- newgame` |
| Check the first day | `tools\godot\Godot_v4.8-stable_win64_console.exe --headless --path game --script res://test_start.gd` |
| Let a bot play the whole game, all three chapters | `tools\godot\Godot_v4.8-stable_win64_console.exe --headless --path game --script res://test_play.gd -- car=0 seed=1 days=220 until=31` |
| Build the Android app | `tools\godot\Godot_v4.8-stable_win64_console.exe --headless --path game --export-release "Android" ..\builds\project-pixel-beta.apk`, and the same with `"Android old phones"` and `project-pixel-beta-old-phones.apk`. Needs the key, see section 13, Android |
| Take the store pictures again | `D:\5.3\python\bin\python.exe tools\capture.py shots`. About a minute, into `builds\press` |
| Film the trailer again | `D:\5.3\python\bin\python.exe tools\capture.py trailer`. A few minutes. The scenes are in `tools\capture.gd` |
| Build the Windows app, one .exe to send to friends | `tools\godot\Godot_v4.8-stable_win64_console.exe --headless --path game --export-release "Windows" "..\builds\Project Pixel.exe"`. Its template `tools\godot\windows_release_x86_64.exe` comes out of Godot's export templates |
| Build the iPhone app | Push to GitHub, or on github.com/gallevente/pixel: Actions, "iPhone build", "Run workflow". The .ipa is under the finished run, for 14 days. Install it with Sideloadly (section 13, iPhone) |
| Check that every text has room, in German | `tools\godot\Godot_v4.8-stable_win64_console.exe --headless --path game --language de --script res://test_texts.gd`. With `--language en` for English. Opens about 290 screens in half a minute |
| Check liveries, the forbidden words, photo mode and the fuel caps | `tools\godot\Godot_v4.8-stable_win64_console.exe --headless --path game --script res://test_livery.gd` |
| Check the pause menu and the credits | `tools\godot\Godot_v4.8-stable_win64_console.exe --headless --path game --script res://test_pause.gd` |
| Rebuild a model | `D:\blender.exe --background --factory-startup --python art\build_cars.py -- gulf` (or `build_kits.py`, `build_wheels.py`, `build_blocks.py`, `build_industrial.py`, `build_harbour.py`, `build_truck.py`, `build_home.py`, `build_warehouse.py`, `build_parts.py`). Trees, people, windows and signs are shared in `scenery.py` |
| Change tire sizes, brands or rims | Edit `game\data\tires.json`. New sizes also need `build_wheels.py` |
| Change car prices, colors or how often they are for sale | Edit `game\data\cars.json` |
| Change how a car drives | Edit its file in `game\data`, such as `bayern.tres`, then run the physics check |
| Change jobs, parts, prices, rivals or sliders | Edit `game\data\garage.json`, then run the check above |
| Change which engine fits where, and how strong it is | Edit `swaps` in `game\data\cars.json` and `game\data\engines.json` |
| Change which types a car is sold as, and how rare they are | Edit `game\data\variants.json` |
| Change racers, the boss, dialogue, story or weather | Edit `game\data\blocks.json`, `industrial.json` or `harbour.json`. New faces also need `build_people.py` |
| Change how a surface looks, or Kasia's flames | Edit `art\build_textures.py` and run it like a model script |
| Forbid a word on cars and number plates, or change a ready design | The lists at the top of `game\livery.gd`, then run its check |
| Draw a sticker, or add one | `art\build_stickers.py`, run it with Python, and add the name to `STICKERS` in `game\livery.gd` |
| Change a German text | Edit `game\text\de.po`: `msgid` is the English, `msgstr` the German. Keep every `%s` and `%d` |
| After changing an English text | `D:\5.3\python\bin\python.exe tools\texts.py`. It puts new texts into `de.po`, throws old ones out and lists what has no German yet |
| Redraw a letter of the font, or add one | Edit `art\build_font.py`, then run it like a model script |
| Change a short sound | Edit `art\build_sounds.py` and run it the same way. For a recording: put it in `art\recordings`, say in `art\build_recordings.py` which seconds to take, and name its maker in `LICENSE.md` |
| Change sellers, ad texts, faults or forum threads | Edit `game\data\makobook.json`, then run the check above |

Models are built by scripts in `art/`. Rebuilding overwrites the `.blend` file, so save hand edits under another name.

### Android

Two apps, because one with everything in it would be over 100 MB:

| File in `builds` | For | Size |
|---|---|---|
| `project-pixel-beta.apk` | Phones from about 2019 on (64-bit) | 80 MB |
| `project-pixel-beta-old-phones.apk` | Old phones with a 32-bit Android, such as the Galaxy J6. Draws with the simpler OpenGL renderer, because the Vulkan drivers of such phones are weak, and starts on LOW graphics | 82 MB |

Android 7 or newer. The wrong one doesn't install: Android only says "App not installed" or that the package is damaged. Both are the presets "Android" and "Android old phones" in `game/export_presets.cfg`. `version/code` has to go up with every beta that is handed out.

They are signed with the test key in `tools/android/debug.keystore`. **Before strangers get the app** it needs a real key that only the owner has. Android refuses an update signed with another key, so a later change means uninstalling, and that deletes the save.

### The stores

Every rule, answer and text is in `docs\project\Store release.md`. In short: the game goes online for nothing, collects nothing and asks for one permission, to make the phone vibrate (Android grants it without a question). Its privacy policy is in the title menu, and `PRIVACY.md` is the same text for the web. The presets *Google Play* and *App Store* in `game/export_presets.cfg` switch the feature `store` on, which takes CHAPTERS out, and leave the test files out. Ads and purchases change the privacy policy, the store answers and the age rating, so they come after the first release. `tools\store_build.ps1` builds the file for Google with the owner's own key.

### Who may use it

Nobody without asking: all rights reserved, see `LICENSE.md`. Players may play it and show it in videos. Commits carry a GitHub no-reply address, never a real one.

### iPhone

There is no Mac here, and only Xcode on a Mac can build an iPhone app. So `.github/workflows/ios.yml` lets GitHub's cloud Mac do it: it downloads Godot 4.8 and its iOS template, exports the Xcode project (preset "iOS" in `game/export_presets.cfg`, bundle `com.projectpixel.game`, iPhone only) and builds it without signing.

To put it on the phone: download the .ipa from the run, open **Sideloadly** on this PC (it needs iTunes and iCloud from apple.com, not the Microsoft Store versions), plug in the iPhone, sign in with your Apple ID, and drop the .ipa in. On the iPhone: Settings, Privacy & Security, Developer Mode on, then trust your Apple ID under General, VPN & Device Management. With a free Apple ID the app stops after 7 days: install it again the same way. A paid developer account (€99 a year) would allow TestFlight instead.

---

## 14. Roadmap

Each step ends in something playable. Don't start the next one until its test is passed.

**Status, 20 December 2026:** chapter three is finished and part of the normal game: the Harbour opens the morning after Frau Diesel. Ten racers with faces and backstories from the user's lore document, Brown and his golden Civic, the story of Dominik's father's car, containers, carbon, plastic windows, the bucket seat and the race gearbox. Test builds run on Android and on the iPhone. Step 1 is approved. Steps 2 and 3 are playable: driveway, jobs, skills, wear, tuning, Makobook, Tunershop, ShitboxForum, seven cars with their own body kits, tires in real sizes from nine brands. Step 4 is playable and polished once: the Board with ten racers and Kevin, story scenes, weather, the warehouse with its lift, a title screen with settings, coached first races, hints that lead somewhere, our own pixel font, sky, rain and sounds, a pause menu, and a detailed street, driveway and warehouse. Step 5 has started: the Industrial zone is playable with ten racers and Frau Diesel, realistic engine swaps, turbos, four kinds of road, weather that turns during the night, half mile races and two new cars. **Still open in step 4:** wraps, real sound recordings, and the real test, strangers finishing the district without help. Not in yet: nasty surprises during jobs, saved tune presets, burnout, nitro and expert mode. The phone port waits for step 6.

| Step | Build | Done when |
|---|---|---|
| **0. Setup** | Install Godot, empty project running on the PC | A Blender model shows up with the pixel look |
| **1. Race feel** | Car 1, one road, one AI rival, standard controls, time slip | You want "one more run" with no money or story involved |
| **2. Garage** | Driveway, jobs that take hours, skills, wear, weight saving, tuning sliders, risk meter | A tuned car clearly beats the same car untuned, and your fifth job visibly looks better than your first |
| **3. Parts hunt** | Makobook, Tunershop, haggling, faults, left on seen, WrenchTube and ShitboxForum, the seven starter cars | Finding a bargain feels as good as winning |
| **4. First version** | The Blocks district with 10 racers and the boss, warehouse, spray can paint and simple wraps, wheels, sound, saving | Strangers finish the district without help |
| **5. Full game** | Other districts, expert mode, junkyard, barn finds, pink slips, roll racing, livery editor, more cars | Story playable from start to finish |
| **6. Port and release** | Phone builds, checks of thumb controls, text size and speed, then ads and purchases, store pages, Android launch, and iOS through a cloud Mac | Live in both stores |
| **7. Online** | Leaderboards and ghost races | Added as an update |

**Building the Harbour,** in this order. Every step is playable and gets its own commit and backup.

| Step | Build | Done when |
|---|---|---|
| **3a** (built) | Races for cars, reputation, nitrous, and the place. Tried out with four guests from the Industrial zone | Losing a car hurts, refusing hurts differently, and nobody gets stuck |
| **3b** (built) | The ten cars, with body kits and all factory types | Every car passes the clipping check and has a checked engine list |
| **3c** (built) | Ten faces, the racers and the story. Then the Harbour opens in the normal game | You can play from Lucille to Brown |
| **3d** (built) | Containers, carbon, plastic windows, race gearbox | Reading the paper pays off, bidding blind doesn't |
| **3e** (built) | The bot plays all three chapters, then fixes and notes | It finishes every time, and chapters one and two are as hard as before |

**First version contains:** 7 cars, 2 places (driveway and warehouse), about 40 parts, the Mechanics, Engines and Body skills up to level 5 (Ferdi does the rest), 1 direct-fit engine swap, 10 racers, 1 boss, and dry, cold and damp roads.

**Not in the first version:** everything listed in steps 5 to 7.

---

## 15. Biggest risks

| Risk | Plan |
|---|---|
| **Too much content.** Cars × parts × liveries grows quickly | Shared wheels and engines, strict Blender rules, no more cars than the first seven until the game is proven fun |
| **Racing gets boring.** Driving in a straight line has limited variety | Step 1 is only about feel. Weather, race types and rival styles add variety |
| **Tuning scares people off** | Auto-tune, plain explanations, and a time slip that suggests what to change |
| **Somebody puts a banned symbol on a car** and shows the picture around | The pieces can't make one, and words are checked, see section 10. Checked by `test_livery.gd` |
| **Losing a car feels unfair** | It is always your own choice, both cars are compared first, the last car is safe, refusing is allowed, and a lost car can be won back |
| **Won cars flood the player with money** | Every racer bets once, and a won car sells for half. The bot measures it |
| **Containers look like loot boxes** to stores and parents | Never for real money, clues are always true, and it is an auction with a price you choose |
| **Wear and job time feel like chores** | Upkeep is capped, service is one button, animations can be skipped, and nothing ever waits in real time |
| **Cars too close to real ones.** They copy the overall styling on purpose | No badges, changed names, no exact trademarks (a test watches the texts). Decided on 1 January 2027: the makers keep their names, also for the stores. Names and shapes can still be changed quickly if a store says no |
| **Phone surprises late,** because the game is finished on the PC first | Touch controls, big buttons and few triangles from day one. Step 6 starts with a phone test, before any store work |
| **Store rules** for ads, consent, testing and age ratings change | Checked on 1 January 2027, see section 13, The stores. Check again before sending it in |

---

## 16. Open questions

1. **Name** of the game.
2. **The clock:** is 12 working hours a day plus race night right?
3. **The German:** written on 1 January 2027, not read by a native speaker yet. The jokes need it most. Which language is next?
4. **Swearing:** does the game literally say "shitbox"? It can raise the age rating.
5. **City, characters and bosses:** keep the proposals in section 11, or do you have your own?
6. **Music style:** for example Eurodance, techno, phonk or hip-hop.
7. **Test phone:** a Samsung Galaxy J6 (2018, 32-bit Android) and an iPhone 11. The J6 is about the weakest phone the game should run on. Is it quick enough there?
8. **Ideas from the lore document, not built yet:** Pavel runs the yard at night and could hand out better paying races. Miro buys your old parts by the kilo, for more than makobook, and once beaten sells better used parts. A few free shifts at Zofia's paint shop could give a better finish than Ferdi's (and maybe more: "love interest??"). Olli and Ulli: one is quick off the line, the other shifts like a killer, so which twin drives changes the race. Say which of these you want.

---

## 17. Real-life examples behind the jobs

Looked up on 15 December 2026. **Read** means the page itself was opened. **Summary** means only a search engine's summary was seen, often because the site blocks automated reading, so treat those as rough. Jobs not listed here are estimates without a source.

| Job | What people report | How it is used | Source |
|---|---|---|---|
| Intake | 1 to 2 hours with sockets and screwdrivers | A good first job, video is enough | Read: [Pedal Commander](https://pedalcommander.com/blogs/garage/diy-performance-parts-installation-difficulty) (a shop) |
| Bolt-on exhaust | 1.5 to 3 hours on stands. Rusty bolts and rubber hangers are the hard part | Seized bolt surprise | Read: same page |
| Coilovers | 4 to 6 hours, a full day the first time. Needs a professional alignment afterwards | Partly learnable, alignment at a shop | Read: [SpringRates](https://www.springrates.com/blogs/blog/how-to-install-coilovers-the-complete-diy-guide) (a shop) |
| Full wrap | 2 to 3 days or more for a beginner. Dirt, bubbles, overstretching and misalignment | Two days of work, ugly first results | Read: [YesWrap](https://yeswrap.com/blogs/news/how-hard-is-it-to-vinyl-wrap-a-car-yourself) (a shop) |
| Timing belt | 2 to 5 hours, rated advanced. A broken belt typically destroys the engine | Belt wear is the scariest item in the game | Read: [eBay Motors](https://www.ebay.com/motors/diy/change-timing-belt) |
| Clutch on jack stands | 4 to 6 hours to get the gearbox out the first time, about the same to refit | 12 hours at the required level | Summary: [StangNet](https://stangnet.com/mustang-forums/threads/can-one-guy-and-4-jackstands-replace-a-transmission-and-clutch.726338/page-2?amp=1) |
| Engine swap in a driveway | About 8 hours out and 6 back in for one owner. Others say one to three days | Possible at home with a hoist, 18 hours at the required level | Summary: [Audizine](https://www.audizine.com/threads/engine-replacement-tips.911575/post-14341450) |
| Engine swap without a hoist | Some lower the car over an engine lying on plywood | Not in the game, following the "no hoist, no swap" rule | Summary: [Honda-Tech](https://honda-tech.com/forums/hybrid-engine-swaps-18/hoistless-engine-swap-1074474) |
| Hoist in the driveway | Renting is a common tip, plywood protects the paving, and one person was reported to the authorities | Hoist rental, cracked driveway, angry letters | Summary: several forum posts |
| Welding car panels | Thin sheet is easy to burn through. Beginners should start on thicker scrap | Practice parts, chewing gum welds | Summary: [MIG Welding Forum](https://www.mig-welding.co.uk/learning-mig.htm) |
| Spray can paint | Possible at home, but not show quality. Orange peel and runs are typical | Ugly at first, limited without a booth | Summary: [Hagerty](https://www.hagerty.com/media/?p=5088) |

**Engine swaps,** looked up on 16 December 2026. All of these are summaries of search results, mostly forum posts. The horsepower figures of the other engines are the usual factory numbers, from memory and not looked up.

| Car | What people report | Source |
|---|---|---|
| Civet | The 1.6 VTi type makes 160 hp and is the easy, well-known swap. The 2.0 K type needs its own mounts and other front parts | [Honda-Tech](https://honda-tech.com/articles/k-swapping-an-ek-hatch-step-by-step), [Exoracing](https://exoracing.co.uk/blog/the-ultimate-kswap-installation-guide) |
| Bayern | The 2.5 and 2.8 sixes are the practical swaps, about 190 hp. The M car's 3.0 makes about 240 hp, but nothing found confirms that it bolts straight in | [BMWBlog](https://www.bmwblog.com/2025/02/03/best-bmw-engine-swaps-classic-cars), [Garagistic](https://www.garagistic.com/pages/e30-dohc-swap-basics-m50-m52-m52-and-s50) |
| Audax | The 2.7 biturbo is a documented swap, and needs its own ECU and wiring | [Audizine guide](https://audizine.com/forum/showthread.php/486284-The-Official-B6-2-7T-DIY-Swap-Guide) |
| Volta | The factory turbo engine makes 165 hp and is the standard choice. Somebody built a 940 with a Japanese 3.0 six and over 700 hp | [carxplorer](https://carxplorer.com/which-volvo-maine-redblock-can-i-use-in-a-car/), [TopGear NL](https://topgear.nl/autonieuws/volvo-940-met-supra-motor/) |
| Loganov | A hillclimb car exists with the 2.0 Sport engine. The 1.6 16V came from the factory | [Engine Swap Depot](https://engineswapdepot.com/?p=88041), [ClioSport](https://cliosport.net/threads/the-blue-sleeper-dacia-renault-logan.769419/) |
| Swallow | Opinions differ on the 1.6. People had to move a mount and change the oil pickup | [Grassroots Motorsports](https://grassrootsmotorsports.com/forum/grm/i-have-a-geo-metro-question/45344/page1), [BigJimny](https://bigjimny.com/forum/6-jimny-chat/64492-g16b-1999-baleno-engine-in-a-1999-jimny?start=0) |
| Alba | The V6 was built into this car by the factory, with 250 hp. Retrofitting one is a huge job, mostly because of the wiring | [Wikipedia](https://www.wikipedia.com/wiki/Alfa_147), [Alfa Club Victoria](https://www.alfaclubvic.org.au/forum/index.php?msg=100874) |
| Corsetta, Gulf | Conversion mounts are sold for the 2.0 turbo in the Corsetta. Nothing solid was found for the Gulf, so its list is an estimate | [Z22SE forum](https://z22se.co.uk/threads/corsa-c-z22se-fitting-guide.28952/page-2) |

**Factory engines,** looked up on 16 December 2026. **Read** means the tables on the page itself. Weight, gearing and price of these engines are worked out by the game, not looked up.

| Car | Real counterpart | Source |
|---|---|---|
| Corsetta | Opel Corsa C | Read: [Wikipedia](https://de.wikipedia.org/wiki/Opel_Corsa_C) |
| Swallow | Suzuki Swift, second generation | Read: [Wikipedia](https://de.wikipedia.org/wiki/Suzuki_Swift), [G engines](https://en.wikipedia.org/wiki/Suzuki_G_engine). Torque of the 1.0: summary from [Autogidas](https://autogidas.lt/en/auto-katalogas/suzuki/swift/ii-1.0-ga-1989-1995-k5357). Torque of the 1.3 16V is an estimate within the range given |
| Alba | Alfa Romeo 147 | Read: [Wikipedia](https://de.wikipedia.org/wiki/Alfa_Romeo_147) |
| Gulf | VW Golf IV | Read: [Wikipedia](https://de.wikipedia.org/wiki/VW_Golf_IV) |
| Civet | Honda Civic sedan, sixth generation | Read: [Wikipedia](https://en.wikipedia.org/wiki/Honda_Civic_(sixth_generation)), [D engines](https://en.wikipedia.org/wiki/Honda_D_engine). The 1.5: summary from [auto-data](https://www.auto-data.net/en/honda-civic-vi-fastback-1.5-16v-vtec-e-114hp-12243). Torque of the two diesels and the Japanese 1.6 is from memory |
| Audax | Audi A4 B6 sedan | Read: [Wikipedia](https://de.wikipedia.org/wiki/Audi_A4_B6) |
| Bayern | BMW E36 coupe | Read: [Wikipedia](https://de.wikipedia.org/wiki/BMW_E36) |
| Trabent | Trabant 601 | Read: [Wikipedia](https://de.wikipedia.org/wiki/Trabant_601). The 1.1: from memory |
| Semyorka | Lada 2107 | Summary: [auto-data](https://www.auto-data.net/en/lada-21074-1.6-79hp-13248), [VAZBook](https://www.vazbook.ru/en/07). Sources differ by a few horsepower. Torque of the 1.3 and the rotary: from memory |
| Klassik | Mercedes-Benz W124 | Read: [Wikipedia](https://de.wikipedia.org/wiki/Mercedes-Benz_Baureihe_124) |
| Oktavia | Skoda Octavia I | Read: [Wikipedia](https://de.wikipedia.org/wiki/%C5%A0koda_Octavia_I) |
| Passage | VW Passat B5 | Read: [Wikipedia](https://de.wikipedia.org/wiki/VW_Passat_B5). The W8: summary from [auto-data](https://www.auto-data.net/en/volkswagen-passat-b5.5-4.0-w8-32v-275hp-4motion-8928) |
| Fiver | BMW E39 | Read: [Wikipedia](https://de.wikipedia.org/wiki/BMW_E39) |
| Audax 6A | Audi A6 C5 | Read: [Wikipedia](https://de.wikipedia.org/wiki/Audi_A6_C5) |
| Avantgard | Mercedes-Benz W211 | Read: [Wikipedia](https://de.wikipedia.org/wiki/Mercedes-Benz_Baureihe_211) |
| Julietta | Alfa Romeo Giulietta, type 940 | Read: [Wikipedia](https://de.wikipedia.org/wiki/Alfa_Romeo_Giulietta_(Typ_940)). Torque with overboost |
| Imprezza | Subaru Impreza, 2000 to 2007 | Summary: [Ultimate Specs](https://www.ultimatespecs.com/car-specs/Subaru/M396/Impreza-(GD)), [cars-data](https://cars-data.com/en/subaru/impreza/gd-2000-sedan/engines). The 1.5, the 2.0 R and the 2.5 STI: from memory |
| Bokster | Porsche Boxster 986 | Read: [Wikipedia](https://de.wikipedia.org/wiki/Porsche_986) |
| Neo | BMW E92 coupe | Read: [Wikipedia](https://de.wikipedia.org/wiki/BMW_E90) |
| Evo | Mitsubishi Lancer Evolution VII to IX | Summary: [Wikipedia](https://www.wikipedia.org/wiki/LanEvo), [supercars.net](https://www.supercars.net/blog/all-brands/mitsubishi/mitsubishi-lancer-evo-guide/). Japanese and European cars differ, and the GT-A is from memory |

**Swaps in the newer cars** (bigger engines in the Oktavia, the Lado, the Trabent, the Passage and the Fiver, and the 3.4 in the Bokster) are things people are known to do, from memory and not looked up. The same goes for the swaps of the ten Harbour cars.

**The ten cars of the Harbour,** looked up on 17 December 2026. Read means the tables on the page itself.

| Car | Real counterpart | Source | From memory |
|---|---|---|---|
| Karolla | Toyota Corolla E110, 3-door Compact | Read: [Wikipedia](https://de.wikipedia.org/wiki/Toyota_Corolla), section E11, and [Wikipedia](https://en.wikipedia.org/wiki/Toyota_Corolla_(E110)) for size | Kerb weight of the 1.3. Rpm and torque of the 20V Blacktop, and all of the 1.8 VVTL-i |
| Hachi | Toyota Corolla AE86 Sprinter Trueno | Read: [Wikipedia](https://de.wikipedia.org/wiki/Toyota_Corolla), section AE85/AE86, and [Wikipedia](https://en.wikipedia.org/wiki/Toyota_AE86) | Rpm of the European and Japanese twin cam, torque of the 1.5 |
| Sylvie | Nissan Silvia S14 | Read: [Wikipedia](https://de.wikipedia.org/wiki/Nissan_200SX) | Tire size |
| GT-Zero | Mitsubishi GTO / 3000 GT, first series | Read: [Wikipedia](https://de.wikipedia.org/wiki/Mitsubishi_3000_GT) and [Wikipedia](https://en.wikipedia.org/wiki/Mitsubishi_3000GT) | Track |
| 350 Zett | Nissan 350Z | Read: [Wikipedia](https://de.wikipedia.org/wiki/Nissan_350Z) and [Wikipedia](https://en.wikipedia.org/wiki/Nissan_350Z). They disagree on the HR engine; the German figures are used | Tire size |
| 370 Zett | Nissan 370Z | Read: [Wikipedia](https://de.wikipedia.org/wiki/Nissan_370Z) and [Wikipedia](https://en.wikipedia.org/wiki/Nissan_370Z). The Nizmo has 344 hp, as in the German table | |
| RZ-7 | Mazda RX-7 FD | Read: [Wikipedia](https://de.wikipedia.org/wiki/Mazda_RX-7) and [Wikipedia](https://en.wikipedia.org/wiki/Mazda_RX-7) | Track, and the rpm of the 255 and 265 hp versions |
| Skyliner | Nissan Skyline R34 coupe | Read: [Wikipedia](https://de.wikipedia.org/wiki/Nissan_Skyline), section R34, technical data | Tire size |
| Suprema | Toyota Supra A80 | Read: [Wikipedia](https://de.wikipedia.org/wiki/Toyota_Supra), the A80 tables | Track |
| Junior | Mercedes-Benz W201 | Read: [Wikipedia](https://de.wikipedia.org/wiki/Mercedes-Benz_W_201) | Tire size and track. The 190 D, 190 E, 2.3, 2.6 and 2.5 Turbo share their engines with the Klassik, as the real cars did |
| Loganov | Dacia Logan, first generation | Read: [Wikipedia](https://de.wikipedia.org/wiki/Dacia_Logan), [torque](https://en.wikipedia.org/wiki/Dacia_Logan) |
| Volta | Volvo 940 estate | Read: [Wikipedia](https://de.wikipedia.org/wiki/Volvo_940), [torque](https://en.wikipedia.org/wiki/Volvo_900_Series) |

**The Civet '89,** looked up on 20 December 2026.

| What | Source | From memory |
|---|---|---|
| Sedan engines: 1.3 (75 PS), 1.4 (90 PS), 1.5 (90 PS, from 1989), 1.6 (109 PS), and the 4WD sedan with the 1.6 only, sold in Japan, the Alps and Scandinavia | Read: [Wikipedia](https://de.wikipedia.org/wiki/Honda_Civic_4._Generation), section Viertürer | All rpm and torque except the 1.6 |
| Wheelbase 2,500 mm, US sedan 4,229 mm long, 1,674 mm wide, 1,359 mm high, 136 Nm for the 1.6 | Read: [Wikipedia](https://en.wikipedia.org/wiki/Honda_Civic_(fourth_generation)) | Track. The game's car is 4.20 m, between the European and the American bumpers |
| Shape, colour, details | The user's own photos of a champagne gold Hungarian sedan | |

**The Harbour,** looked up on 17 December 2026.

| What | Used for | Source |
|---|---|---|
| The granary of 1928: 95.8 m long, 36.3 m wide, 43.6 m high, tower 52.5 m. Photos with the yellow and the blue crane | The granary and the cranes | Read: [Industrial Heritage Hungary](https://industrialheritagehungary.com/02-Industrial-Heritages/01-Food/csepel-freeport-granary.html) |
| The whole harbour from the roof of the granary, by day and by night | Quay wall, barges, scrap, containers, the brick warehouses, the light, the view of Buda | Read: [We Love Budapest](https://welovebudapest.com/cikk/2014/02/24/csepeli-szabadkikoto-gigaepitmenyek-titkai/) |
| Road 6 runs between the Danube and the railway to Murakeresztúr | The order of things on the other side | Read: [Wikipedia](https://hu.wikipedia.org/wiki/6-os_f%C5%91%C3%BAt_(Magyarorsz%C3%A1g)) |

No photo of Buda as seen from the quay was found, so which house stands where on the other side is made up. Company names on containers, shops and the granary are changed like everywhere else. Only the name over the gate is real.

**Sport trims, looked up on 26 December 2026.** All from summaries of search results, so treat them as rough.

| Trim | What was used | Source |
|---|---|---|
| E36 M | The M package has its own bumpers, skirts and boot lip | [M-Flight](https://m-flight-europe.com/en/all-about-the-bmw-e36/bmw-e36-m-aerodynamics-package-worth-knowing-what-are-the-differences) |
| E39 M5, E92 M3 | One wide mouth with oval lamps, and three big holes without lamps | [Hagerty](https://hagerty.com/media/?p=6362), [JL Motoring](https://www.jl-motoring.com/blogs/news/bmw-e92-front-bumper-options) |
| RS4, RS6 | Honeycombs in a frame, wider arches, a sharp edge on the boot of the sedan | [AudiWorld](https://www.audiworld.com/forums/a4-b7-platform-discussion-69/exterior-differences-between-rs4-a4sline-2671444/), [Audi](https://www.audi-mediacenter.com/en/press-releases/for-me-the-current-rs-6-is-the-crowning-achievement-of-two-decades-of-rs-history-14760) |
| 147 GTA and Ti, Giulietta QV | Deeper bumpers and a roof wing, satin details | [Supercar Nostalgia](https://supercarnostalgia.com/blog/alfa-romeo-147-gta), [Alfa Club Victoria](https://alfaclubvic.org.au/forum/index.php?msg=111272), [Stellantis](https://www.media.stellantis.com/nl-nl/alfa-romeo/press/alfa-romeo-mito-en-giulietta-met-pack-qv-sportiva-hebben-de-looks-zonder-de-lasten) |
| Golf R32, Octavia RS | Three intakes with bars, a slatted mouth and a small wing | [Mecatechnic](https://www.mecatechnic.com/en-GB/p/front-bumper-r32-look-for-volkswagen-golf-4-honeycomb_GK44214), [Auto Express](https://www.autoexpress.co.uk/skoda/octavia/359578/skoda-octavia-vrs-mk1-2000-2006-icon-review) |
| W124, W211 and 190 E | AMG bumpers, the arches of the 500 E, the Evo II kit | [500Eboard](https://www.500eboard.co/forums/goto/post?id=124389), [MBWorld](https://mbworld.org/forums/e-class-w211/147638-given-choice-4-rear-bumper-amg-4-pipes-amg-sport-2-pipes.html), [Evo](https://www.evo.co.uk/features/202841/the-art-of-speed-the-great-performance-car-design-details/the-mercedes-190e-25-16-evo-iis-bodykit-art-of-speed) |
| Swift GTi, Civic Type R, Corolla G6R | Bumpers and spoiler, a hoop and red badges, a lip and fog lamps | [CarExpert](https://www.carexpert.com.au/suzuki/swift/1996/gti/exterior-and-dimensions), [Wikipedia](https://www.Wikipedia.org/wiki/EK9), [Car Throttle](https://www.carthrottle.com/post/m8mdk7k) |
| Silvia K's Aero, 3000GT VR-4, R34 GT-R, Supra | Deeper all round, active air dam, wide arches, the widebody of TRD | [Car Throttle](https://www.carthrottle.com/news/ultimate-s14-guide-everything-you-will-ever-need-distinguishing-models-lot-text-and-pictures), [3SWiki](https://www.3swiki.org/Mitsubishi_3000GT/Dodge_Stealth), [Project Auto](https://medium.com/project-auto/the-difference-between-the-r34-gt-r-z-tune-and-other-r34-gt-rs-439df3aed65b), [Speedhunters](https://www.speedhunters.com/?p=393298) |
| Boxster, Lada VFTS, Volvo 940 | The aerokit, an air dam with wide arches, a Sports Edition | [Suncoast](https://www.suncoastparts.com/product/SKU9862AEROKIT.html), [Rising Tuning](https://risingtuning.com/tuning-parts-for-ussr-lada-cars/exterior/product-526), [Car & Classic](https://www.carandclassic.com/car/C905925) |

From memory, no source found: the Trabant P 800 RS, Passat R-Line, Dacia Sport, the details of the Corsa GSi, 350Z and 370Z Nismo, AE86 GT-Apex, RX-7 Spirit R, WRX STI, Evo VIII MR and Civic SiR.

**One exception:** games started before 16 December 2026 have a Corsetta 1.2 with 59 hp, which never existed. New games sell you the real 1.0.

**Borrowed from Project Zomboid** (all from summaries of player guides, since its wiki blocks automated reading):

- Wooden walls look better and get stronger at set carpentry levels, 2, 4 and 6 according to [one guide](https://pzfans.com/how-to-build-a-wooden-wall-in-project-zomboid/). Here: four visible quality stages.
- You can try car parts above your level. It may fail and damage the part, and failing [still teaches you something](https://gamerempire.net/project-zomboid-how-to-level-up-mechanics/). Here: the same.
- The same part on the same car gives experience once every 24 hours. Here: once per in-game day.
- [Books multiply experience](https://www.bisecthosting.com/blog/project-zomboid-carpentry-guide-level-xp-skill-books-life-living-tv), and TV shows and tapes teach too. Here: videos, forum threads and manuals.
