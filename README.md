# clock-casio

A tiny iPhone tally counter dressed up as a retro digital watch.

The display reads like a clock (`18:30:07`), but the first four digits are a
counter you drive with the hardware volume buttons, and the last two are a
free-running seconds hand.

## Behaviour

- **Volume up** adds 1, **volume down** subtracts 1. The system volume is
  re-centred behind the scenes so there is always room to press either way.
- **Swipe up / swipe down** on the screen does the same.
- Holding **volume down for 5 seconds** resets the counter to `18:30`. So does
  the reset button.
- The seconds run `01` to `59` and wrap back to `01`. They never carry into
  the counter.
- The value is shown in the **Dynamic Island** and on the lock screen through
  a Live Activity, and keeps counting while the app is in the background or
  the phone is locked.
- Every change gives a light haptic tap. The app makes no sound.
- The counter value survives closing the app.
- The power button removes the Live Activity and quits the app.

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
