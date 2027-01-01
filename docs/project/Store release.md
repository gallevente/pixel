---
tags: [project]
---
# Store release

Checked against Apple's and Google's own pages on 1 January 2027. Rules change: look again before sending the game in. People review it at both stores, so nobody can promise a yes the first time. This page removes every reason for a no that we know of.

## What is done

| Rule | How the game meets it |
|---|---|
| Google: made for Android 16 (API 36) | Yes, and it runs from Android 7 on |
| Google: 16 KB memory pages, a must for updates from 1 February 2027 | Measured in the 64-bit app: yes |
| Google: 64-bit code | Yes |
| Apple: built with Xcode 26 | GitHub's Mac has it. **From April 2027 it has to be the iOS 27 SDK** and iOS 15 or newer. The second half is set already |
| Apple: privacy manifest, encryption, a reason for the microphone code in the engine | In the preset *App Store*, checked in the exported project |
| Both: a privacy policy in the game and on the web | In the title menu. The text for the web is `PRIVACY.md`, a test keeps them the same |
| Apple 2.2: no betas or demos | The store builds are called 1.0 and have no CHAPTERS and no test files. The builds for friends still have them |
| Google: new games come as `.aab` | `builds/store/project-pixel.aab`, 105 MB. Google's own tool finds no mistake in it. A phone downloads about 80 MB |
| Both: no crash, no odd behaviour | The back button of a phone opens the menu instead of closing the game, and a call pauses the race. Tried on the test phone with Android 16 |
| Both: no real brands | AMG, WRX, GT-R, Type R, VVT-i, VVTL-i, D-4D and one Toyota were left in the texts. They are gone, and a test watches the texts |
| Both: rights to everything in it | Own models, font and engines. Free recordings with their makers in the credits |
| Apple 1.4.4: don't encourage dangerous driving | The credits ask to keep racing in the game. Say it in the store text too |
| Google: banner and small icon | `builds/press/google` |

## Not done yet

- [ ] The store file is signed with the test key. Google only takes it with your own key, see below
- [ ] A try on a real Android phone and a real iPhone: start, a race, a phone call, the back button. An old phone like the J6 has to draw with OpenGL, which the computer can't show

## Still a risk

1. **The names of the makers.** Porsha, Merkedis, Subura, Mitsubashi and the others are one letter away from real ones, on cars that look like the real ones. Both stores forbid names that can be *confused* with a brand, not only exact copies. This is the most likely reason for a no, or for a letter from a lawyer later on. **Decided on 1 January 2027: the names stay.** If a store refuses them, rename then: the names are only texts in `game/data`, no save breaks. See [[Open questions and risks]].
2. **ShitboxForum.** Allowed, but it is swearing, so it has to be declared, and it must not be in a store picture.
3. **Races for cars** are a bet without real money. Apple calls that *simulated gambling*: 13+ in most countries, and **18+ in Australia**.
4. **The story stops after [[Brown]]** with Mia talking about the Ring Road. Fine, as long as the store text doesn't promise more than is there.

## What to answer

| Question | Answer |
|---|---|
| Does the app collect or share data? (Google: Data safety, Apple: App privacy) | No. "Data not collected". Photos of the car stay on the device, and sharing one is up to the player |
| Can players make or share content? | They can write on their own car and share a photo of it outside the game. Other players never see it in the game, so it isn't "user-generated content" that needs moderation. **Changes with online racing** |
| Ads? In-app purchases? | No. **Both change as soon as they are built**, and so does the privacy policy |
| Account or login needed? | No, everything is open from the start |
| Target age (Google) | 16 and up. In some countries 13 to 15 still counts as children, and then the Families rules apply as well |
| Violence, sex, drugs | None |
| Alcohol | Once, two crates of beer in a joke: *infrequent* |
| Swearing | Yes, mild: ShitboxForum. *Infrequent* |
| Gambling with real money | No |
| Simulated gambling | Yes, *infrequent*: you can bet your car on a race |
| Contests | Yes, *frequent*: racing for a place on the Board |
| Loot boxes | Containers are bought with game money only, and that money can't be bought. Apple asks about boxes "for purchase", so: no. Explain it in the review notes |
| Encryption | None |
| Category | Games, Racing. Second: Simulation |

Answer honestly, even where a lower age would be nicer. A wrong rating is itself a reason to take a game down.

## Text for the stores

**Short (Google, 80 characters):** Buy a wreck, fix it yourself and race your way up the Board.

**Subtitle (Apple, 30 characters):** Fix it. Tune it. Race it.

**Long:**

> Fifty names on a wall. Yours isn't one of them.
>
> You have €1,000, a driveway and no car. Find one on makobook, where every ad leaves something out. Learn to fix it, one job at a time. Then drive to the edge of town at night and find out how quick it really is.
>
> - Drag races with your own thumb on the gas and your own timing on every shift
> - 33 cars, each with its own factory types, and 81 engines that all sound different
> - Real jobs: brakes, clutch, turbo, gearbox, a whole engine swap
> - Three districts and a story, from the apartment blocks to the harbour
> - Rain, cold nights and bad tarmac change every race
> - No ads, nothing to buy, no internet needed
>
> Racing on real roads kills people. Keep it in the game.

**Review notes (Apple):**

> The game works offline and needs no account. Everything can be reached by playing. Races for cars and container auctions start in the third district and only use money earned in the game. That money can't be bought and has no value outside the game. All cars, makers and people are made up.

**Don't use the trailer on the App Store as it is.** Apple allows 30 seconds and no mention of Android, and ours is 48 seconds long and ends with "for Android and iPhone". On Google Play it is fine, as a YouTube link.

## What only the owner can do

### Both

- [ ] Decide on the **name** of the game. "Project Pixel" isn't taken as far as a search shows
- [ ] Decide on the app's id, now `com.projectpixel.game`. It can never be changed after the first upload
- [ ] An **e-mail address only for the game**. Google shows it to everybody
- [ ] Put `PRIVACY.md` on a **public** web page. This project is private, so a link to it doesn't work
- [ ] Trader or not (a European law). A trader's address and phone number are shown in the store

> [!warning] Your real name will be public
> Google shows the legal name and the country of a personal account, and the full address once the game earns money. Apple shows the legal name as the seller. Only a registered company hides it.

### Google Play

- [ ] A developer account: 25 dollars once, with proof of who you are. You have to be 18
- [ ] Your own signing key, and two copies of it in safe places, see below
- [ ] A closed test with **12 people for 14 days in a row**. Every new personal account has to
- [ ] Then ask for access to production, and answer how the test went

**The key.** Make it once. It asks for a password that you choose, and nobody else should know it. Without the key you can't send in updates until Google has given you a new one.

```powershell
& D:\pixel\tools\android\jdk-17\bin\keytool.exe -genkeypair -keystore "$HOME\project-pixel-upload.jks" -alias upload -keyalg RSA -keysize 4096 -validity 10000 -dname "CN=Project Pixel"
```

**The file for Google,** signed with that key. It asks for the password again and writes it down nowhere. For every upload, first raise `version/code` under *Google Play* in `game/export_presets.cfg`.

```powershell
powershell -ExecutionPolicy Bypass -File D:\pixel\tools\store_build.ps1
```

After an update of Godot, run `D:\5.3\python\bin\python.exe tools\unpack_android.py` first.

### App Store

- [ ] A developer account: 99 dollars a year. You have to be of legal age
- [ ] Then GitHub can sign the app and send it to TestFlight. That part isn't built yet, it needs the account
- [ ] Countries: mainland China and Vietnam have rules of their own for games. Simplest is to leave them out at first

Sources: [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/), [Apple's upcoming requirements](https://developer.apple.com/news/upcoming-requirements/), [Apple's age ratings](https://developer.apple.com/help/app-store-connect/reference/app-information/age-ratings-values-and-definitions), [Google: target API](https://support.google.com/googleplay/android-developer/answer/11926878), [Google: testing](https://support.google.com/googleplay/android-developer/answer/14151465), [Google: user data](https://support.google.com/googleplay/android-developer/answer/10144311), [Android: 16 KB pages](https://developer.android.com/guide/practices/page-sizes), [Google: what is shown about you](https://support.google.com/googleplay/android-developer/answer/13628312).
