---
tags: [project]
---
# iPhone build

There is no Mac here, and only Xcode on a Mac can build an iPhone app. So GitHub's cloud Mac does it.

**Where:** the repository is github.com/gallevente/pixel. The recipe is `.github/workflows/ios.yml`, the export preset "iOS" is in `game/export_presets.cfg` (bundle `com.projectpixel.game`, iPhone only, landscape).

**Build:** every push to `main` starts a run, or by hand: Actions, *iPhone build*, *Run workflow*. It downloads Godot 4.8 and its iOS template, exports the Xcode project, builds it without signing and keeps **ProjectPixel.ipa** under the run for 14 days. Two to ten minutes, plus the wait for a free Mac.

**Failed after exactly 15 minutes, with no steps:** GitHub had no Mac free, nothing is wrong with the game. Open the run and press *Re-run jobs*. Happened twice on 1 and 2 January 2027.

**Install** (on this PC):

1. Install **iTunes** and **iCloud** from apple.com (not the Microsoft Store versions) and **Sideloadly** from sideloadly.io.
2. Download the .ipa from the finished run (you have to be signed in to GitHub).
3. Plug in the iPhone, open Sideloadly, enter your Apple ID, drop the .ipa in, Start. The first time needs a cable that carries data; there is no way around it.
4. On the iPhone: Settings, Privacy & Security, **Developer Mode** on, restart. Then General, VPN & Device Management, trust your Apple ID.

**Seven days:** with a free Apple ID the app stops working after a week. Install it again the same way. After the first install over a cable, Sideloadly also finds the iPhone over Wi-Fi when both are on the same network. It works offline in between. A paid Apple developer account (€99 a year) would allow TestFlight instead.

**Public or private:** a public repository builds for free without limit, but anybody can see the game. A private one gets about 200 Mac minutes a month on a free account, roughly fifteen builds.

Android: [[Beta]].

## My notes

