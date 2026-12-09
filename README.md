# reloj-casio

A tiny iPhone tally counter that hides in plain sight.

The app shows a picture of a home screen and draws two icons of its own in
the empty bottom row. One of them is a clock whose seconds hand is the counter, which
you drive by swiping on the screen.

## Behaviour

- **Swipe down** adds 1, **swipe up** subtracts 1. A swipe to the left or
  to the right leaves the counter alone and only spends the budget of swipes
  described below.
- The factor is the distance of the counter from the start divided by a
  divisor, rounded to the nearest whole number (an exact half rounds towards
  zero). The divisor starts at 6 on every reset and loses one for every 52
  points of a budget of swipes, down to 1.
- The second icon, named Clima, is a weather icon that follows the factor.
  At zero it is a plain yellow sun. Above zero the sun grows five rays for
  each point and turns from yellow to orange to red, fully red from 5 up.
  Below zero it is a moon at night with one large crater for each point, up
  to seven. The factor is also written small in its corner, as a
  temperature. Tapping it opens a screen in the style of a weather app, where
  the temperature in degrees Celsius is the distance of the counter from
  the start, the "feels like" temperature is the factor and the UV index is
  the divisor. A tap anywhere closes it, and swipes keep counting while
  it is open.
- The second dock icon resets the counter, and a red badge that always
  reads 0 marks it as the one that does.
- Two dock icons of the picture, marked by a soft shadow, act as buttons. The
  first one leaves for the real Phone app.
  The last one picks another background picture (a long press goes back to
  the bundled one).
- The budget of swipes is not shown anywhere: 52 for each unit of the
  divisor, so 312 after a reset. Every swipe in any direction takes one
  from it, plus one more for every five swipes.
- The red badge on the third dock icon is the divisor. Tapping that icon
  opens a conversation in the style of the text messages app of the phone,
  like a satisfaction survey: whatever number is sent there becomes the
  divisor, without touching the counter, and is answered with a thank-you.
- The first icon drawn in the bottom row is a clock showing the time of
  day, except for its seconds hand, which shows the counter instead: it
  rests on 12 at zero and moves two seconds for each count, so +5 is on
  the 2 and -5 on the 10, and it is back on 12 after thirty counts. The
  hand is green above the start, red below it and orange at the start.
  Tapping it opens a list of alarms in the style of the clock app of the
  phone, with one alarm at 10:01 a.m. named Wake-UP and turned off, and one at
  2:06 p.m. named Lie-DN and turned on. Its switches can be flipped but nothing is saved, and a tap anywhere
  else closes it.
- Every swipe up or down gives one haptic tap and every sideways swipe
  three soft ones, as long as the system haptics of the
  phone are turned on. The app makes no sound.
- The counter value survives closing the app.

## Background picture

The picture is not part of this repository. Add your own home-screen
screenshot as `ClockCasio/Assets.xcassets/Background.imageset/background.jpg`,
with the bottom row of icons empty and four icons in the dock. The positions
of the badges and icons assume a 1320 x 2868 screenshot.

## Build

Requires Xcode, [XcodeGen](https://github.com/yonaskolb/XcodeGen) and an
iPhone with iOS 16.2 or later.

```sh
brew install xcodegen
xcodegen generate
open ClockCasio.xcodeproj
```

Pick your own team under *Signing & Capabilities*, or pass it on the command
line:

```sh
xcodebuild -project ClockCasio.xcodeproj -scheme ClockCasio \
  -destination 'generic/platform=iOS' -allowProvisioningUpdates \
  DEVELOPMENT_TEAM=<your team id> build
```

## Android

The `android` directory holds the same app for Android, drawn on a plain
`View` with no libraries. It behaves like the iPhone app, except that the
first dock icon opens the dialer through the public `ACTION_DIAL` intent.

Add your own home-screen screenshot as
`android/app/src/main/assets/background.jpg`; it is not part of this
repository either. The positions of the icons, as fractions of the picture,
are constants at the end of `HomeView.kt`.

Requires the Android SDK (platform 36) and a JDK 17 or later; Android 10 or
later on the phone.

```sh
cd android
./gradlew assembleDebug
adb install -r app/build/outputs/apk/debug/app-debug.apk
```

To hand the app to someone else, build it signed with your own key instead.
Create a keystore with `keytool -genkeypair`, describe it in
`android/keystore.properties` (`storeFile`, `storePassword`, `keyAlias`,
`keyPassword`; the file is not part of this repository) and run
`./gradlew assembleRelease`. The signed package is
`app/build/outputs/apk/release/app-release.apk`.

## User manual

The user manual is written in Markdown: [`docs/manual.md`](docs/manual.md),
with a Spanish translation in [`docs/manual.es.md`](docs/manual.es.md). To
print it as a PDF, with [pandoc](https://pandoc.org) and Chrome installed:

```sh
docs/build-manual.sh      # every language, or `docs/build-manual.sh es`
```

The PDFs are written to `build/`.

## Releases

Both apps share one version number, kept in `project.yml` for iOS and in
`android/app/build.gradle.kts` for Android. The Android version code is
derived from it (1.2.3 becomes 10203). To release the next version, with
[bump2version](https://github.com/c4urself/bump2version) installed:

```sh
bump2version patch   # or minor, or major
git push origin main --tags
```

That rewrites the version in both places, commits it and tags it as
`vX.Y.Z`. Then build and install each app as described above.

This is a personal side-loaded app. Opening the Phone app relies on a private
system call, which is not App Store friendly.

Not affiliated with or endorsed by Casio.
