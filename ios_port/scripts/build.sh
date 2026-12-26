#!/usr/bin/env bash
# Builds the iOS app, on a Mac with Xcode: SDL2, the game (switch_port/Makefile,
# PLATFORM=ios, ROM_DATA=import) and its bundle, with the packs, icons,
# Info.plist and licence notices. The tree must have the GBA build and the host
# build already, as for the Android APK (docs/BUILDING.md, steps 1 and 2).
#
#   ios_port/scripts/build.sh                           an unsigned IPA for a device
#   IOS_SDK=iphonesimulator ios_port/scripts/build.sh   the simulator's app, signed ad hoc
#
# Output: ios_port/build/new-pokepinball-ios-unsigned.ipa (iphoneos)
#         ios_port/build/iphonesimulator/new-pokepinball.app
set -euo pipefail
. "$(cd "$(dirname "$0")" && pwd)/env.sh"

[ "$(uname -s)" = Darwin ] || { echo "the iOS app is built on macOS, with Xcode" >&2; exit 1; }
# ios.mk needs GNU sed and sha1sum: Homebrew keeps their usual names out of PATH.
if command -v brew >/dev/null; then
    BREW="$(brew --prefix)"
    PATH="$BREW/opt/coreutils/libexec/gnubin:$BREW/opt/gnu-sed/libexec/gnubin:$PATH"
fi
for tool in xcrun cmake gmake python3 zip sha1sum pkg-config; do
    command -v "$tool" >/dev/null || { echo "missing $tool (see ios_port/README.md)" >&2; exit 1; }
done
case "$(sed --version 2>/dev/null)" in
    *"GNU sed"*) ;;
    *) echo "missing GNU sed (see ios_port/README.md)" >&2; exit 1 ;;
esac
# (For the terrain's packer, a program of this Mac.)
pkg-config --exists libpng || { echo "missing libpng (see ios_port/README.md)" >&2; exit 1; }
python3 -c 'import numpy, PIL' || { echo "missing Python's Pillow or NumPy" >&2; exit 1; }
# SDL2 has no UIScene life cycle, and an app without it built with the iOS 27 SDK or later does not
# start (Apple's TN3187).
SDK_VERSION="$(xcrun --sdk "$IOS_SDK" --show-sdk-version)"
[ "${SDK_VERSION%%.*}" -lt 27 ] || {
    echo "the $IOS_SDK $SDK_VERSION SDK is too new, its app would not start: use Xcode 26 (ios_port/README.md)" >&2
    exit 1
}

bash "$IOS_PORT/scripts/setup.sh"
# SDL2, once per SDK, and again when build_sdl.sh changes.
SDL_LIB="$IOS_PORT/build/sdl/$IOS_SDK/lib/libSDL2.a"
[ "$SDL_LIB" -nt "$IOS_PORT/scripts/build_sdl.sh" ] || bash "$IOS_PORT/scripts/build_sdl.sh" "$IOS_SDK"

# The game's compilation runs preproc, and the tree's may be Linux's (from steps 1 and 2), up to date
# to make: built again, for this Mac.
gmake -C "$ROOT/tools/preproc" -B
gmake -C "$ROOT/switch_port" PLATFORM=ios ROM_DATA=import IOS_SDK="$IOS_SDK" -j"$JOBS" all

APP="$IOS_PORT/build/$IOS_SDK/new-pokepinball.app"
rm -rf "$APP"
mkdir -p "$APP/licenses"
cp "$ROOT/switch_port/build/ios-$IOS_SDK-import/pinballnx" "$APP/pinballnx"
# Without the debugger's map, which has this Mac's paths (the functions' names stay, for crash reports).
xcrun strip -S "$APP/pinballnx"
# What the game carries (NxPlatform_OpenCarried reads it beside the program).
cp "$IOS_PORT/build/assets-import/"*.pack "$APP/"

ICONS="$IOS_PORT/build/icons"
rm -rf "$ICONS"
python3 "$ROOT/switch_port/scripts/make_icons.py" ios "$ICONS"
rm "$ICONS/AppIcon1024x1024.png" # (a store's: nothing in the bundle reads it)
cp "$ICONS"/*.png "$APP/"

python3 - "$ROOT/switch_port/product.mk" "$IOS_PORT/Info.plist.in" "$APP/Info.plist" "$IOS_PLATFORM" "$IOS_MIN" <<'PY'
import plistlib
import re
import sys
from xml.sax.saxutils import escape

product, template, out, platform, minimum = sys.argv[1:]
with open(product, encoding='utf-8') as f:
    values = dict(re.findall(r'^([A-Z_]+) := (.*)$', f.read(), re.M))
values.update(SUPPORTED_PLATFORM=platform, IOS_MIN=minimum, EXECUTABLE='pinballnx')
with open(template, encoding='utf-8') as f:
    text = re.sub(r'@([A-Z_]+)@', lambda m: escape(values[m[1]]), f.read())
plistlib.loads(text.encode('utf-8'))  # (a broken one stops here)
with open(out, 'w', encoding='utf-8', newline='\n') as f:
    f.write(text)
PY
plutil -lint "$APP/Info.plist"

cp "$ROOT/NOTICE.md" "$ROOT/LICENSE-PORT.md" "$ROOT/MODELS.md" "$ROOT/licenses/"* "$APP/licenses/"

if [ "$IOS_SDK" = iphonesimulator ]; then
    codesign --force --sign - --timestamp=none "$APP"
    echo "$APP"
else
    # Unsigned: whoever installs it signs it with their own Apple ID
    # (Sideloadly, AltStore).
    IPA="$IOS_PORT/build/new-pokepinball-ios-unsigned.ipa"
    STAGE="$IOS_PORT/build/ipa"
    rm -rf "$STAGE" "$IPA"
    mkdir -p "$STAGE/Payload"
    cp -R "$APP" "$STAGE/Payload/"
    (cd "$STAGE" && zip -qry -X "$IPA" Payload)
    rm -rf "$STAGE"
    ls -l "$IPA"
fi
