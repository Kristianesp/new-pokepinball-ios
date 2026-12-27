# macOS

The desktop game (window, keyboard, controllers, options) on Apple Silicon Macs (arm64, macOS 11
or later), on OpenGL 4.1 core, built as the Android APK with `ROM_DATA=import`: it carries none of
the game and asks for the player's ROM on its first run. It comes as a disk image with the app,
signed ad hoc and **not notarized** (that takes a paid Apple developer account).

**State: beta.** Tried briefly, and worked, on a Mac mini M6 with macOS 27.0.1. Other Macs and
versions of macOS have not been tried.

## Building, on a Mac

- Xcode, or its command line tools;
- from [Homebrew](https://brew.sh/), `brew install cmake make coreutils gnu-sed libpng pkg-config`
  (GNU make is `gmake`; `build.sh` itself puts GNU's `sed` and `sha1sum` first in `PATH`);
- Python 3.11 or later with Pillow and NumPy.

The tree has to be bootstrapped, with the GBA build and the Linux host build made
([docs/BUILDING.md](../docs/BUILDING.md), "How the tree is made" and steps 1 and 2). Those are the
Linux steps: make them on a Linux PC or virtual machine and bring `build/upstream` to the Mac.
Then, in `build/upstream`:

```bash
bash macos_port/scripts/build.sh
```

The first run downloads SDL2 and Khronos' OpenGL headers into `macos_port/deps` (checked against
their SHA-256) and builds SDL2. Output: `macos_port/build/New Pokepinball.app` and
`macos_port/build/new-pokepinball-macos-arm64.dmg`.

To try it with a ROM and the models' pack (`switch_port/models.lock` says which): recorded games
without a window, compared picture by picture with the other platforms', and a short run with one.

```bash
bash macos_port/tests/play.sh pokepinballrs.gba models.pack /tmp/seen
```

## Building without a Mac, on GitHub

[`.github/workflows/ios.yml`](../.github/workflows/ios.yml) also builds the Mac's: set up as for
iOS ([`ios_port/README.md`](../ios_port/README.md#building-without-a-mac-on-github)), then Actions,
iOS, *Run workflow* with *system* `macos`. Download `new-pokepinball-macos-arm64` from the finished
run (kept for 7 days). The recorded games' pictures are the game's art: they are kept only
encrypted with your key (`seen-encrypted`, one day).

## Installing

Open the disk image and drag the app to Applications. The first time macOS refuses to open it, as
it is not notarized: try once, then System Settings, Privacy & Security, *Open Anyway* (on macOS 11
and 12: System Preferences, Security & Privacy, General).

The save, settings, log and what is made from the ROM are in
`~/Library/Application Support/new-pokepinball` (Finder: Go, Go to Folder). `models.pack` can be
copied there instead of downloading it, as on the other ports.

Full screen: the option in the game, the window's green button or Ctrl+Cmd+F.

## Limits

- Apple Silicon only, not Intel Macs.
- OpenGL 4.1, the newest that Apple has (and deprecated by Apple).
- It does not update itself nor look for new versions: build or get the new disk image.
