#!/usr/bin/env bash
# Tries the Simulator's app (IOS_SDK=iphonesimulator ios_port/scripts/build.sh):
# imports a ROM, plays recorded games and compares the game's own pictures with
# the other platforms' (switch_port/scripts/check_frames.sha256). The pictures
# are the game's art: OUT is for whoever has the ROM, not to be published.
#
#   ios_port/tests/simulator.sh ROM MODELS_PACK OUT
set -euo pipefail
. "$(cd "$(dirname "$0")/../scripts" && pwd)/env.sh"
[ $# -eq 3 ] || { echo "usage: simulator.sh ROM MODELS_PACK OUT" >&2; exit 2; }
ROM="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
MODELS="$2"
mkdir -p "$3"
OUT="$(cd "$3" && pwd)"
APP="$IOS_PORT/build/iphonesimulator/new-pokepinball.app"
ID="$(sed -n 's/^IOS_ID := //p' "$ROOT/switch_port/product.mk")"
FRAMES=1000,1700,2400

DEVICE="$(xcrun simctl list devices available -j | python3 -c '
import json, sys
found = [d for r, ds in sorted(json.load(sys.stdin)["devices"].items()) if ".iOS-" in r for d in ds
         if d["name"].startswith("iPhone")]
print(([d for d in found if "Pro" in d["name"]] or found)[-1]["udid"])')"
xcrun simctl boot "$DEVICE" 2>/dev/null || true
xcrun simctl bootstatus "$DEVICE" -b
trap 'xcrun simctl shutdown "$DEVICE" || true' EXIT
xcrun simctl install "$DEVICE" "$APP"
DATA="$(xcrun simctl get_app_container "$DEVICE" "$ID" data)/Documents"
mkdir -p "$DATA"
cp "$MODELS" "$DATA/models.pack"

FAILED=0

# One run of the app, until it ends by itself, with the screen's picture now and then.
run() { # name seconds argument...
    local name="$1" limit="$2" pid t=0
    shift 2
    mkdir -p "$OUT/$name"
    pid="$(xcrun simctl launch --terminate-running-process --stdout="$OUT/$name/out.txt" \
        --stderr="$OUT/$name/err.txt" "$DEVICE" "$ID" "$@" | sed 's/.*: //')"
    echo "$name: process $pid"
    while kill -0 "$pid" 2>/dev/null && [ "$t" -lt "$limit" ]; do
        sleep 5
        t=$((t + 5))
        [ $((t % 20)) -ne 0 ] || xcrun simctl io "$DEVICE" screenshot "$OUT/$name/seen_$(printf %04d "$t").png" >/dev/null 2>&1 || true
    done
    if kill -0 "$pid" 2>/dev/null; then
        echo "$name: still running after $limit s"
        FAILED=1
        xcrun simctl terminate "$DEVICE" "$ID" || true
    fi
    echo "$name: $t s"
    cp "$DATA/log.txt" "$OUT/$name/" 2>/dev/null || echo "$name: no log"
    if grep -h '^\[error\]' "$OUT/$name/log.txt" 2>/dev/null; then FAILED=1; fi
}

play() { # script
    local n
    rm -f "$DATA"/*.bmp
    run "$1" 900 save=0 gameboy_asked=1 "script=@$1" "dump=$FRAMES" exit=2401
    mv "$DATA"/*.bmp "$OUT/$1/" 2>/dev/null || true
    for n in 01000 01700 02400; do
        if [ "$(grep " $1/frame_$n.bmp" "$ROOT/switch_port/scripts/check_frames.sha256" | cut -d' ' -f1)" = \
             "$(shasum -a 256 "$OUT/$1/frame_$n.bmp" 2>/dev/null | cut -d' ' -f1)" ]; then
            echo "$1: frame $n is the reference's"
        else
            echo "$1: frame $n is NOT the reference's"
            FAILED=1
        fi
    done
}

run import 600 save=0 language=0 "rom=$ROM" exit=1
[ -s "$DATA/game.pack" ] || { echo "the ROM was not imported"; FAILED=1; }
play soak_ruby
play play_sapphire
# What iOS says of a program that crashed.
find ~/Library/Logs/DiagnosticReports -name 'pinballnx*' -newer "$APP/Info.plist" -exec cp {} "$OUT/" \; 2>/dev/null || true
exit "$FAILED"
