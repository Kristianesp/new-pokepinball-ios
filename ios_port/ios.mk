# iOS settings for switch_port/Makefile (PLATFORM=ios), included by it: the
# game, its platform code and ios_port/src as an arm64 program for iOS 14 or
# later, built by Apple's clang against SDL2 (ios_port/scripts/build_sdl.sh)
# and OpenGL ES 3.0. Only ROM_DATA=import: the program carries none of the game.
#
#   make -C switch_port PLATFORM=ios ROM_DATA=import -j8                    build/ios-iphoneos-import/pinballnx
#   make -C switch_port PLATFORM=ios ROM_DATA=import IOS_SDK=iphonesimulator -j8
#
# On macOS with GNU make 4.3 or later, and Homebrew's coreutils and gnu-sed
# first in PATH (sha1sum, sed). The modelled tables are the ones in
# build/tables, as for Windows: Blender is not needed.
#
# Apple's linker has none of the three things the other builds use GNU ld and
# objcopy for, so the build does them otherwise:
#  - --wrap: the compiler renames (ios_port/scripts/macho_wrap.py).
#  - game_ram.py's marks in the objects: the game's variables go to sections of
#    their own (macho_wrap.py --ram, gen_ram_symbols64.py) and a table is made
#    of them (macho_ram.py).
#  - rom_split.py's ELF output: the data is assembled as ELF (ELF_CC), split as
#    always and then converted (macho_data.py).
# scripts and tools can be given on the command line (CC, IOS_CC, IOS_SYSROOT,
# ELF_CC): ios_port/tests/check_macho.py was tried on Linux that way.

IOS_SDK ?= iphoneos
IOS_MIN ?= 14.0
ifeq ($(filter iphoneos iphonesimulator,$(IOS_SDK)),)
$(error IOS_SDK must be iphoneos or iphonesimulator)
endif
ifneq ($(ROM_DATA),import)
$(error PLATFORM=ios is built with ROM_DATA=import only: the program carries none of the game's data)
endif

IOS_TRIPLE := arm64-apple-ios$(IOS_MIN)$(if $(filter iphonesimulator,$(IOS_SDK)),-simulator)
IOS_CC ?= xcrun -sdk $(IOS_SDK) clang
ifndef IOS_SYSROOT
IOS_SYSROOT := $(shell xcrun -sdk $(IOS_SDK) --show-sdk-path 2>/dev/null)
endif
CC := $(IOS_CC) -target $(IOS_TRIPLE) $(if $(IOS_SYSROOT),-isysroot $(IOS_SYSROOT))
# The game's data only: no code, and nothing of a Linux system is needed.
ELF_CC ?= xcrun clang --target=aarch64-linux-gnu
DATA_CC = $(ELF_CC)
ARCH :=
PIC :=
BUILD := build/ios-$(IOS_SDK)$(IMPORT:%=-%)$(ONLINE_SUFFIX)

SDL_DIR := $(IOS_PORT)/build/sdl/$(IOS_SDK)
ifeq ($(wildcard $(SDL_DIR)/lib/libSDL2.a),)
$(warning no SDL2 in $(SDL_DIR): run ios_port/scripts/build_sdl.sh)
endif

# NX_GLES, NX_GLES30: the GL backend on OpenGL ES 3.0. NX_PHONE: shared with
# Android.
PLATFORM_DEFS := -DNX_GLES -DNX_GLES30 -DNX_PHONE -DNX_IOS
# (deps/khronos: GLES3/gl32.h and the other headers iOS has none of.)
SDL_CFLAGS := -I$(SDL_DIR)/include/SDL2 -I$(SDL_DIR)/include -I$(IOS_PORT)/include -isystem $(IOS_PORT)/deps/khronos
SDL_LIBS := $(SDL_DIR)/lib/libSDL2main.a $(SDL_DIR)/lib/libSDL2.a
# (CoreFoundation: mGBA's config.c asks for the app's bundle.)
IOS_FRAMEWORKS := UIKit Foundation CoreFoundation CoreGraphics QuartzCore OpenGLES GameController CoreHaptics \
	CoreMotion CoreBluetooth AVFoundation AudioToolbox CoreAudio Metal UniformTypeIdentifiers
# (No chained fixups: the music's byte streams hold unaligned pointers, which
# only the classic rebases take, and check_macho.py reads those.)
LDFLAGS := -g -Wl,-no_fixup_chains
LIBS := $(SDL_LIBS) -lz -lm -liconv $(IOS_FRAMEWORKS:%=-framework %)
CURL_LIBS :=
TARGET := $(BUILD)/pinballnx
LINK_FLAGS = -Wl,-map,$(BUILD)/pinballnx.map -Wl,-dead_strip

SHADER_LANG := gles30
GFX_EXCLUDE := src/nx_gfx_dk.c

# The files the .app carries: shared by the device's and the simulator's.
BUNDLE_DIR := $(IOS_PORT)/build/assets$(IMPORT:%=-%)
EXTRA_PLATFORM_SRCS := $(wildcard $(IOS_PORT)/src/*.c)
EXTRA_PLATFORM_OBJC_SRCS := $(wildcard $(IOS_PORT)/src/*.m)
# As for Android: clang knows no -fpermissive, and the decomp's old C needs
# these left as warnings; two clang-only warnings about idioms used on purpose.
GAME_CFLAGS_EXTRA := -Wno-error=int-conversion -Wno-error=incompatible-pointer-types \
	-Wno-error=implicit-int -Wno-error=return-type
WARN_EXTRA := -Wno-missing-field-initializers -Wno-string-concatenation
# (Homebrew's libpng, for the terrain's packer, a program of the build machine.)
TERRAIN_LIBS = $(shell pkg-config --cflags --libs libpng 2>/dev/null || echo -lpng) -lm

# The decomp's include/global.h takes __APPLE__ for an IDE and turns _() and
# INCBIN into nothing before preproc sees them: the game would build with its
# texts and pictures empty. The units compiled with the decomp's headers take
# this first: the C library's headers they include (bridge/'s too, with
# NX_IOS_BRIDGE), then __APPLE__ out of sight.
GAME_PRELUDE = $(BUILD)/prelude.h
GAME_PRELUDE_FLAGS = -include $(GAME_PRELUDE)
BRIDGE_FLAGS := -DNX_IOS_BRIDGE

$(BUILD)/prelude.h: $(IOS_PORT)/ios.mk
	@mkdir -p $(dir $@)
	printf '%s\n' '/* Made by ios_port/ios.mk. */' '#include <stddef.h>' '#include <stdint.h>' \
		'#include <string.h>' '#ifdef NX_IOS_BRIDGE' '#include <setjmp.h>' '#include <stdio.h>' \
		'#include <stdlib.h>' '#include <time.h>' '#endif' '#undef __APPLE__' > $@

# --wrap (macho_wrap.py): the units compiled from their source take a header...
WRAP_H = $(BUILD)/wrap.h
WRAP_FLAGS = -include $(WRAP_H)
# ...and the game's, after preproc (run from ROOT), take it with their own
# definitions left alone, and their variables in the game's sections.
GAME_FILTER = python3 ios_port/scripts/macho_wrap.py --wrap "$(WRAPPED)" --prefix _ --ram |
RAM_SYNTAX := macho

$(BUILD)/extra/%.m.o: $(ROOT)/%.m Makefile $(BUILD)/wrap.h
	@mkdir -p $(dir $@)
	$(CC) $(PLATFORM_CPPFLAGS) $(CFLAGS) $(OPT_CFLAGS) $(WARN) $(WRAP_FLAGS) -fobjc-arc -MMD -MP -c $< -o $@
