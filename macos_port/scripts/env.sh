# Sourced by the macOS scripts: where things are. Versions, pins and the
# downloads are iOS's (ios_port/scripts/env.sh). macOS's bash is 3.2: nothing
# newer in these scripts.
. "$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)/ios_port/scripts/env.sh"

MACOS_PORT="$ROOT/macos_port"
MAC_MIN=11.0
DEPS="$MACOS_PORT/deps"
SDL_SRC="$DEPS/SDL2"
KHRONOS_DIR="$DEPS/khronos"
