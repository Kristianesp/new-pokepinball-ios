# iOS

The game on iPhone and iPad (arm64, iOS 14 or later), built as the Android APK with
`ROM_DATA=import`: it carries none of the game and asks for the player's ROM on its first run.
Touch controls, controllers (Apple's GameController) and the phone's haptics. There is no App
Store version: the app is installed by sideloading an unsigned IPA.

## Building, on a Mac

- Xcode 26, with its iOS SDK and its licence accepted. **Not Xcode 27 or later**: SDL2 has no
  UIScene life cycle, and an app without it built with the iOS 27 SDK does not start
  ([TN3187](https://developer.apple.com/documentation/technotes/tn3187-migrating-to-the-uikit-scene-based-life-cycle));
  `build.sh` refuses that SDK. With more than one Xcode, `DEVELOPER_DIR` picks one
  (`export DEVELOPER_DIR=/Applications/Xcode_26.app/Contents/Developer`, with your Xcode's name);
- from [Homebrew](https://brew.sh/), `brew install cmake make coreutils gnu-sed libpng pkg-config`
  (GNU make is `gmake`; `build.sh` itself puts GNU's `sed` and `sha1sum` first in `PATH`);
- Python 3.11 or later with Pillow and NumPy.

The tree has to be bootstrapped, with the GBA build and the Linux host build made
([docs/BUILDING.md](../docs/BUILDING.md), "How the tree is made" and steps 1 and 2). Those are the
Linux steps: make them on a Linux PC or virtual machine and bring `build/upstream` to the Mac.
Then, in `build/upstream`:

```bash
bash ios_port/scripts/build.sh
```

The first run downloads SDL2 and Khronos' OpenGL ES headers into `ios_port/deps` (checked against
their SHA-256) and builds SDL2. Each run builds `tools/preproc` again, since the one brought from
Linux does not run on a Mac. Output: `ios_port/build/new-pokepinball-ios-unsigned.ipa`.

For the simulator (an Apple silicon Mac):

```bash
IOS_SDK=iphonesimulator bash ios_port/scripts/build.sh
xcrun simctl install booted ios_port/build/iphonesimulator/new-pokepinball.app
xcrun simctl launch booted org.newpokepinball.ios
```

## Building without a Mac, on GitHub

[`.github/workflows/ios.yml`](../.github/workflows/ios.yml) does all of the above on GitHub's machines. In your
own copy of this repository:

1. Settings, Secrets and variables, Actions: make a secret `IOS_BUILD_KEY` with a long random text (32
   characters or more). The build tree goes from the Linux machine to the Mac encrypted with it.
2. Actions, iOS, *Run workflow*. It takes about 40 minutes, most of them for the tables' 3D models.
3. Download `new-pokepinball-ios-unsigned` from the finished run (kept for 7 days).

Another run on the same day can take the first one's tree (*tree_run*, its number): about 6 minutes.

## Installing

With [Sideloadly](https://sideloadly.io/) or [AltStore](https://altstore.io/): give it the IPA and
it signs it with your Apple ID as it installs it. On iOS 16 and later, turn on Developer Mode
(Settings, Privacy & Security) and, the first time, trust your Apple ID (Settings, General, VPN &
Device Management).

With a free Apple ID the signature lasts 7 days: then install the IPA again (AltStore can renew it
by itself). Installing over the old one keeps the saves; removing the app deletes them.

The app's folder shows in Files (On My iPhone): `models.pack` can be copied there instead of
downloading it, as on the other ports.

## Limits

- OpenGL ES 3.0, the newest that Apple has (and deprecated by Apple).
- 60 frames a second, also on 120 Hz screens.
- It does not update itself nor look for new versions: build or get the new IPA and install it.
