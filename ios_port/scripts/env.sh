# Sourced by the iOS scripts: where things are, versions and pins. macOS's bash
# is 3.2: nothing newer in these scripts.
IOS_PORT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ROOT="$(cd "$IOS_PORT/.." && pwd)"

export IOS_SDK="${IOS_SDK:-iphoneos}"
case "$IOS_SDK" in
    iphoneos) IOS_PLATFORM=iPhoneOS ;;
    iphonesimulator) IOS_PLATFORM=iPhoneSimulator ;;
    *) echo "IOS_SDK is iphoneos or iphonesimulator, not $IOS_SDK" >&2; exit 1 ;;
esac
IOS_MIN=14.0

DEPS="$IOS_PORT/deps"
SDL_VERSION=2.32.10
SDL_SHA256=5f5993c530f084535c65a6879e9b26ad441169b3e25d789d83287040a9ca5165
SDL_SRC="$DEPS/SDL2"
# Khronos' registries, at one commit each.
GL_REGISTRY=6af574a14089ccfee87efe230ebcdd8742859813
EGL_REGISTRY=aa39a34729e6d20b0b982e279c351976a5c91075
KHRONOS_DIR="$DEPS/khronos"

JOBS="${JOBS:-$(sysctl -n hw.ncpu 2>/dev/null || echo 4)}"
