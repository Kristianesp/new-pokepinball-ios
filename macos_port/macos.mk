# macOS settings for switch_port/Makefile (PLATFORM=mac), included by it: the
# desktop game (window, keyboard, controllers, options), its platform code and
# macos_port/src as an arm64 program for macOS 11 or later, built by Apple's
# clang against SDL2 (macos_port/scripts/build_sdl.sh) and OpenGL 4.1 core,
# the last one macOS has. Only ROM_DATA=import: the program carries none of the
# game.
#
#   make -C switch_port PLATFORM=mac ROM_DATA=import -j8    build/mac-import/pinballnx
#
# On macOS with GNU make 4.3 or later, and Homebrew's coreutils and gnu-sed
# first in PATH, as for iOS. What every Mach-O build does otherwise than with
# GNU ld is in ios_port/macho.mk. scripts and tools can be given on the command
# line (CC, MAC_CC, MAC_SYSROOT, ELF_CC).

MAC_MIN ?= 11.0
ifneq ($(ROM_DATA),import)
$(error PLATFORM=mac is built with ROM_DATA=import only: the program carries none of the game's data)
endif

MAC_TRIPLE := arm64-apple-macos$(MAC_MIN)
MAC_CC ?= xcrun -sdk macosx clang
ifndef MAC_SYSROOT
MAC_SYSROOT := $(shell xcrun -sdk macosx --show-sdk-path 2>/dev/null)
endif
CC := $(MAC_CC) -target $(MAC_TRIPLE) $(if $(MAC_SYSROOT),-isysroot $(MAC_SYSROOT))

SDL_DIR := $(MACOS_PORT)/build/sdl
ifeq ($(wildcard $(SDL_DIR)/lib/libSDL2.a),)
$(warning no SDL2 in $(SDL_DIR): run macos_port/scripts/build_sdl.sh)
endif

PRELUDE_BY := macos_port/macos.mk
include $(IOS_PORT)/macho.mk

# NX_GL41: the GL backend on OpenGL 4.1 core.
PLATFORM_DEFS := -DNX_MACOS -DNX_GL41
# (deps/khronos: GL/glcorearb.h, which Apple's SDK has none of.)
SDL_CFLAGS := -I$(SDL_DIR)/include/SDL2 -I$(SDL_DIR)/include -I$(MACOS_PORT)/include -isystem $(MACOS_PORT)/deps/khronos
# No SDL2main: macOS needs none. The frameworks are the ones SDL 2.32.10's
# static library asks for (its CMakeLists.txt; the weak ones are newer than
# macOS 11's oldest Macs or unused), and CoreFoundation for mGBA's config.c,
# which asks for the app's bundle. No OpenGL framework: SDL loads it itself.
SDL_LIBS := $(SDL_DIR)/lib/libSDL2.a
MAC_FRAMEWORKS := Cocoa Carbon IOKit ForceFeedback CoreAudio AudioToolbox AVFoundation CoreVideo CoreGraphics \
	Foundation CoreFoundation
MAC_WEAK_FRAMEWORKS := GameController CoreHaptics Metal QuartzCore
LIBS := $(SDL_LIBS) -lz -lm -liconv -lobjc $(MAC_FRAMEWORKS:%=-framework %) \
	$(MAC_WEAK_FRAMEWORKS:%=-weak_framework %)
# (The SDK's libcurl: src/nx_http.c.)
CURL_LIBS := -lcurl
TARGET := $(BUILD)/pinballnx
LINK_FLAGS = -Wl,-map,$(BUILD)/pinballnx.map -Wl,-dead_strip

SHADER_LANG := gl41
GFX_EXCLUDE := src/nx_gfx_dk.c

# The files the .app carries.
BUNDLE_DIR := $(MACOS_PORT)/build/assets$(IMPORT:%=-%)
EXTRA_PLATFORM_OBJC_SRCS := $(wildcard $(MACOS_PORT)/src/*.m)
