---
tags: [look, code]
---
# Build scripts

Every model, texture, sound and letter is made by a script in `art`. Run it, and the game has the new version. Drawn in [[Build pipeline.canvas|Build pipeline]].

| Script | Makes | About |
|---|---|---|
| `build_blocks.py` | The street of The Blocks | The Blocks: street, apartment buildings and props for district 1. |
| `build_cars.py` | All cars you can own | The seven starter cars, and the two that come with the Industrial zone. The thirteen in more_cars.py and the ten in harbour_cars.py are built here too. |
| `build_font.py` | The pixel font | Draws the game's own pixel font and writes game/font/pixel.ttf. |
| `build_harbour.py` | The Harbour: quay, ships, granary, road 6 and Buda | The Harbour, district 3, modelled on the Szabadkikoto in Csepel, Budapest: quay, cranes, barges, the mole with the |
| `build_home.py` | The driveway | Where you start: your parents' driveway. |
| `build_industrial.py` | The Industrial zone, with its four roads | The Industrial zone: four kinds of road, a railway track, factories and props for district 2. |
| `build_kits.py` | Four body kits per car, with bumpers.py | A fitted body kit for each car: lip, side skirts, diffuser and spoiler. bumpers.py adds the sport trim and the aftermarket. |
| `build_parts.py` | Loose parts for shops and ads | The loose parts you can fit, pull out or see in shops and ads. |
| `build_people.py` | Portraits | Portraits of everyone in the story, built from the descriptions in game/data/blocks.json, industrial.json and harbour.json. |
| `build_sounds.py` | Short sounds and background noise | Makes every short sound and background noise, and writes them to game/sounds. |
| `build_textures.py` | Surface textures | Surface textures for walls, roads, grass and so on, written to game/textures. |
| `build_truck.py` | Frau Diesel's truck | Brunhilde, Frau Diesel's truck: a cab-over tractor without its trailer. 5.9 m long, 2.5 m wide. |
| `build_warehouse.py` | The warehouse and the lift | The rented warehouse, closed on all sides, and the two-post lift you can buy for it. |
| `build_wheels.py` | Tires and rims | Every tire size in game/data/tires.json at its true size, and every rim design. |
| `harbour_cars.py` | The ten cars of the Harbour and Brown's Civet '89, used by build_cars.py | The ten cars of the Harbour, from a Toyota you never notice to the one on every bedroom wall. Built by build_cars.py. |
| `more_cars.py` | The thirteen newer ones, used by build_cars.py | Thirteen more cars, from a two-stroke to a rally legend. Built by build_cars.py, like the first nine. |

Shared toolboxes: `build_recordings.py`, `build_stickers.py`, `bumpers.py`, `carkit.py`, `kit.py`, `scenery.py`.

```powershell
& D:\blender.exe --background --factory-startup --python D:\pixel\art\build_cars.py
```

For one car only, add its name: `-- gulf`. Changed a car? Run `build_kits.py` as well, so its kit fits again.

> [!warning] Hand edits
> Running a script overwrites the `.blend` file of the same name. Save your own version under another name.

Related: [[Car shapes]], [[Textures and light]], [[Pixel font]], [[Sounds and music]].

> [!info]- Made from the scripts in `art`
> Refreshed by `tools/build_vault.py`. Write below **My notes**, that part is kept.

## My notes
