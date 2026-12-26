#!/usr/bin/env bash
# Downloads what the iOS build needs and Xcode does not bring, into
# ios_port/deps (not in git): SDL2's source and Khronos' OpenGL ES headers
# (Apple's own stop at OpenGL ES 3.0 and lay them out otherwise). Each file is
# checked against its SHA-256. build.sh runs it.
#
#   ios_port/scripts/setup.sh
set -euo pipefail
. "$(cd "$(dirname "$0")" && pwd)/env.sh"

sum_of() { # file
    if command -v shasum >/dev/null; then shasum -a 256 "$1"; else sha256sum "$1"; fi | cut -d' ' -f1
}

fetch() { # file sha256 url
    if [ -f "$1" ] && [ "$(sum_of "$1")" = "$2" ]; then
        return 0
    fi
    mkdir -p "$(dirname "$1")"
    curl -fL --retry 3 -o "$1.part" "$3" || { echo "download failed: $3" >&2; exit 1; }
    if [ "$(sum_of "$1.part")" != "$2" ]; then
        rm -f "$1.part"
        echo "wrong checksum: $3" >&2
        exit 1
    fi
    mv -f "$1.part" "$1"
}

SDL_TAR="$DEPS/dl/SDL2-$SDL_VERSION.tar.gz"
fetch "$SDL_TAR" "$SDL_SHA256" \
    "https://github.com/libsdl-org/SDL/releases/download/release-$SDL_VERSION/SDL2-$SDL_VERSION.tar.gz"
if [ ! -f "$SDL_SRC/include/SDL.h" ]; then
    rm -rf "$SDL_SRC"
    mkdir -p "$SDL_SRC"
    tar -xzf "$SDL_TAR" -C "$SDL_SRC" --strip-components=1
fi

GL=https://raw.githubusercontent.com/KhronosGroup/OpenGL-Registry/$GL_REGISTRY/api
EGL=https://raw.githubusercontent.com/KhronosGroup/EGL-Registry/$EGL_REGISTRY/api
fetch "$KHRONOS_DIR/GLES3/gl32.h" f203257863a7de3fce851efa61490907171db82082381d05f86f5d9bd39e8e17 "$GL/GLES3/gl32.h"
fetch "$KHRONOS_DIR/GLES3/gl3platform.h" a9e060dae5a2b11c5a889b679692b7089a10a7e03ebfbb6cf28217f6e322fb08 \
    "$GL/GLES3/gl3platform.h"
fetch "$KHRONOS_DIR/GLES2/gl2ext.h" 9afc725e9dda7c8b476e7337e75b22fa660ed462c169e203ec28c10e62f91f4c \
    "$GL/GLES2/gl2ext.h"
fetch "$KHRONOS_DIR/GLES2/gl2platform.h" f5da0747540a50be5f44aad264aae45bdf157a192c40f17487dd9a2f99c71b6c \
    "$GL/GLES2/gl2platform.h"
fetch "$KHRONOS_DIR/KHR/khrplatform.h" 7b1e01aaa7ad8f6fc34b5c7bdf79ebf5189bb09e2c4d2e79fc5d350623d11e83 \
    "$EGL/KHR/khrplatform.h"
