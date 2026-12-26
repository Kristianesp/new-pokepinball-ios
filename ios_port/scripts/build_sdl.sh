#!/usr/bin/env bash
# Builds SDL2 (ios_port/deps/SDL2, from setup.sh) as static libraries for one
# SDK: ios_port/build/sdl/<sdk>/{include/SDL2,lib/libSDL2.a,lib/libSDL2main.a},
# which ios.mk links. HIDAPI is left out: it would bring CoreBluetooth and a
# permission for it, and iOS's own GameController handles the controllers.
#
#   ios_port/scripts/build_sdl.sh [iphoneos|iphonesimulator]
set -euo pipefail
IOS_SDK="${1:-${IOS_SDK:-iphoneos}}"
. "$(cd "$(dirname "$0")" && pwd)/env.sh"

[ -f "$SDL_SRC/include/SDL.h" ] || { echo "no SDL2 source: run ios_port/scripts/setup.sh" >&2; exit 1; }
OUT="$IOS_PORT/build/sdl/$IOS_SDK"
OBJ="$IOS_PORT/build/sdl/obj-$IOS_SDK"
rm -rf "$OUT" "$OBJ"
cmake -S "$SDL_SRC" -B "$OBJ" \
    -DCMAKE_SYSTEM_NAME=iOS \
    -DCMAKE_OSX_SYSROOT="$IOS_SDK" \
    -DCMAKE_OSX_ARCHITECTURES=arm64 \
    -DCMAKE_OSX_DEPLOYMENT_TARGET="$IOS_MIN" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX="$OUT" \
    -DCMAKE_INSTALL_LIBDIR=lib \
    -DCMAKE_C_FLAGS="-ffile-prefix-map=$SDL_SRC=SDL2" \
    -DSDL_SHARED=OFF \
    -DSDL_STATIC=ON \
    -DSDL_TEST=OFF \
    -DSDL_HIDAPI=OFF
cmake --build "$OBJ" --config Release -j "$JOBS"
cmake --install "$OBJ" --config Release
ls -l "$OUT/lib/libSDL2.a" "$OUT/lib/libSDL2main.a"
