---
tags: [system]
gdd: "4"
---
# Weather

| Road | Grip | Chance |
|---|---|---|
| **Dry** | 100% | 6 in 10 |
| **Cold** | 88% | 2 in 10 |
| **Rain** | 77% | 2 in 10 |
| **Heavy rain** | 62% | Only once the Industrial zone is open |

![[street-wet.png]]

- The [[The Board|Board]] shows tonight's **and** tomorrow's road, so waiting a day is a real tactic. A [[Bayern]] can lose to [[Kevin]] in the rain and beat him when it's dry.
- On the driveway, rain makes [[Jobs]] take **half as long again** and costs **10 points** of quality. In the [[Warehouse]] it doesn't matter.
- Wet ground mirrors the cars and lights. See [[Textures and light]].

## The sky changes its mind

Once the Industrial zone is open, a night no longer stays as it starts.

![[zone-rain-starts.png]]

- Every race takes **20 minutes** of the night. The [[The Board|Board]] says what is coming: *Dry. Then heavy rain from 20:50, dry from 22:10.*
- **Wait 20 minutes** lets you choose your moment.
- Rain soaks the road in ten minutes. Drying takes **about an hour**.
- When it turns **during a race**, both cars lose grip at the same time.
- Rain tires beat a faster car on the wrong tires. See [[Tires]] and [[Roads]].

![[zone-storm.png]]

Numbers: `weather` in `game/data/blocks.json` and `industrial.json`. Rules: the Weather part of [[Code - game.gd]].
