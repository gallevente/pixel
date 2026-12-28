---
tags: [look]
gdd: "13"
---
# Textures and light

- **Surfaces** are grey patterns (asphalt, brick, grass, roof tiles and so on), multiplied by the colour of their material. Which material gets which is listed at the top of [[Code - pixel_view.gd]].
- **Sky** changes with the hour and the [[Weather]], and is reflected in the car paint.
- **Car paint** is one shader: reflections, road dirt along the sills, and how good the paint job was. See [[Paint jobs]].
- **Carbon weave** is drawn by the same shader, on the hood, the doors and the boot lid. See [[Carbon and the race gearbox]].
- **[[Kasia]]'s flames** come from `flames.png`, made by `build_textures.py`. The shader gives them their colours.
- **Wet ground** mirrors what is on the screen, most of all in the puddles.
- **Skylights** in the [[Warehouse]] throw real sunlight, with a little dust in the air.

![[driveway-rain.png]]
