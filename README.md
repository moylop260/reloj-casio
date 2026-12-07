# reloj-casio

A tiny iPhone tally counter that hides in plain sight.

The app shows a picture of a home screen and draws two icons of its own in
the empty bottom row. One of them is a clock: its ring is the counter, which you drive with the hardware volume
buttons.

## Behaviour

- **Volume up** adds 1, **volume down** subtracts 1. The system volume is
  re-centred behind the scenes so there is always room to press either way.
- **Swipe up / swipe down** on the screen does the same.
- Tapping the counter clock, or holding **volume down for 5 seconds**, resets
  the counter.
- Each count above the start tints one more hour of the clock ring clockwise
  from twelve: yellow up to 6, green from 7 on. Each count below the start
  tints one more hour anticlockwise: yellow for the first 4, red from 5 on.
- The middle of the clock shows how far the counter is from the start, in
  the colour of the ring.
- A third icon is a mood face that follows the counter: neutral near the
  start, sadder from 5, 10 and 15 below, happier from 7, 14 and 18 above.
  Under the face, one star per count gone into the current mood.
- Past twelve counts in either direction the ring starts another turn, drawn
  in a darker shade over the full one.
- Two dock icons of the picture, marked by a soft shadow, act as buttons. The
  first one leaves for the real Phone app while the counter keeps running.
  The last one picks another background picture (a long press goes back to
  the bundled one).
- The other icon drawn in the bottom row, a clock with two alarms, is
  decoration.
- It keeps counting in the background or with the phone locked.
- Every change gives a light haptic tap. The app makes no sound.
- The counter value survives closing the app.

## Background picture

The picture is not part of this repository. Add your own home-screen
screenshot as `ClockCasio/Assets.xcassets/Background.imageset/background.jpg`,
with the bottom row of icons empty and four icons in the dock. The positions
of the badges and icons assume a 1320 x 2868 screenshot.

## How it works

- Button presses are read by observing `AVAudioSession.outputVolume`; a hidden
  `MPVolumeView` slider puts the volume back to the middle.
- A silent audio loop plus the `audio` background mode keep the process alive
  in the background.
- The seconds in the Live Activity are a system timer text clipped to its last
  two digits, so they tick without the app pushing an update every second.

## Build

Requires Xcode, [XcodeGen](https://github.com/yonaskolb/XcodeGen) and an
iPhone with iOS 16.2 or later (a Dynamic Island model to see the island).

```sh
brew install xcodegen
xcodegen generate
open ClockCasio.xcodeproj
```

Pick your own team under *Signing & Capabilities* for both targets
(`ClockCasio` and `ClockCasioWidget`), or pass it on the command line:

```sh
xcodebuild -project ClockCasio.xcodeproj -scheme ClockCasio \
  -destination 'generic/platform=iOS' -allowProvisioningUpdates \
  DEVELOPMENT_TEAM=<your team id> build
```

This is a personal side-loaded app. Re-centring the volume and playing silent
audio to stay alive are not App Store friendly.

Not affiliated with or endorsed by Casio.
