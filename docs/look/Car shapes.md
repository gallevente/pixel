---
tags: [look, car]
gdd: "13"
---
# Car shapes

![[lineup.png]]

The thirteen that came later, as they stand in Blender:

![[lineup-new.png]]

The ten of the Harbour: [[Karolla]], [[Junior]], [[Hachi]], [[Sylvie]], [[GT-Zero]], [[350 Zett]], [[RZ-7]], [[370 Zett]], [[Skyliner]] and [[Suprema]]. Each note has them from three sides.

![[car-suprema.png]]

Cars are measured, not guessed. Length, width, height and wheelbase follow the real car, and the side view decides the rest.

- **Hatchbacks** ([[Corsetta]], [[Swallow]], [[Gulf]], [[Alba]], [[Julietta]]): the roof runs flat until just above the rear axle, then drops steeply.
- **Three-box cars** ([[Civet]], [[Audax]], [[Bayern]] and most of the newer ones): a real boot lid, 45 to 75 cm long.
- **The odd ones:** the [[Oktavia]] looks like a sedan and opens like a hatchback, the [[Hachi]], the [[GT-Zero]] and the [[RZ-7]] sleep with their headlights shut, the [[Bokster]] has a roof made of cloth and its engine behind the seats, and the [[Evo]] comes with its wing.
- **All:** wide, almost upright tail, rounded bumper corners, bumpers that run to the wheel arch, tall side windows. The fuel cap finds its own place, on the right, behind and above the rear wheel (`flap_spot` in `art/carkit.py`).

> [!tip] Before a new car goes in
> Compare it with photos from the side **and from behind**. The first versions were only checked from the front, and it showed.

Every car is a side profile plus features that are laid onto its skin. The toolkit is `art/carkit.py`, the cars are in `art/build_cars.py`, `art/more_cars.py` and, for the ten of the Harbour, `art/harbour_cars.py`. See [[Build scripts]] and [[Car line-up.canvas|Car line-up]].
