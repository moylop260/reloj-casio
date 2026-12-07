# reloj-casio

A tiny iPhone tally counter that hides in plain sight.

The app shows a picture of a home screen and draws a simulated Dynamic Island
on top of it. The island reads like a clock (`18:30:07 h`): the first four
digits are a counter you drive with the hardware volume buttons, and the last
two are a free-running seconds hand.

## Behaviour

- **Volume up** adds 1, **volume down** subtracts 1. The system volume is
  re-centred behind the scenes so there is always room to press either way.
- **Swipe up / swipe down** on the screen does the same.
- Holding **volume down for 5 seconds** resets the counter to `18:30`.
- The seconds run `01` to `59` and wrap back to `01`. They never carry into
  the counter.
- The last two counter digits are red up to 25, yellow from 26 to 36, green
  from 37 up, and plain white at the default 30.
- Dock icons of the picture act as buttons. The first one leaves for the
  real Phone app while the counter keeps running. Another carries a small
  badge and resets the counter. The Photos icon picks another background
  picture (a long press goes back to the bundled one).
- Three extra icons are drawn in the empty bottom row of the picture: two
  alarm clocks and a MIN / MAX temperature reading. They are decoration.
- When you leave the app the value moves to the real **Dynamic Island** and
  the lock screen through a Live Activity, and it keeps counting in the
  background or with the phone locked.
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
