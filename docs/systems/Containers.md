---
tags: [system]
gdd: "6"
---
# Containers

Sealed containers nobody picked up, sold on the quay of [[The Harbour]]. Every third day, three at a time, from the second win in the Harbour on. On your phone: **Quay Auctions**.

1. **Read the customs form.** Weight, country, port and one sentence somebody typed in a hurry. The weight, the country and the port are always true. Rubbish is described honestly. Something valuable may hide behind "Garden tools" or "Household goods": 1,300 kg of garden tools from Yokohama is a car.
2. **Go to the quay,** 2 hours, during the day. From the phone you can only read.
3. **Bid against the regulars.** Watching them is half the game:
   - **The scrap dealer** only looks at the weight: 30 cents a kilo.
   - **The collector** hardly ever bids. When he does, it is a car or an engine, and he knows it.
   - **The flipper** bids on everything and gives up early, except on parts, which he can price.
4. **Pay and open it.** Doors, dust, a lamp, and then you know.

| Inside | How often | What |
|---|---|---|
| Junk | 4 in 10 | Garden gnomes, an anchor, two thousand umbrellas. Sell it on [[Makobook]] for what it's worth |
| Parts | 4 in 10 | Good tires, wheels, a kit, turbo, nitrous, carbon, a bucket seat, sometimes a race gearbox |
| An engine | 3 in 20 | Complete, from Japan or Germany, sometimes with a hidden fault |
| A whole car | 1 in 20 | Any car of the Harbour, under a centimetre of dust. With no room at home the scrap dealer takes it for half |

- **Measured:** over 1,500 containers, reading the form earns about €167 each, bidding blind loses about €4 each. `test_harbour.gd` checks it.
- [[Street reputation]]: a rat may not bid.
- Once [[Dominik]] is your friend again, he works on the quay and tells you one more true thing about each container.
- Only for in-game money, for ever. Selling sealed boxes for real money would be gambling.

Rules: `game/market.gd`, the lists in `game/data/makobook.json` under `containers`. Design: [[GDD#Sealed containers]].

## My notes

