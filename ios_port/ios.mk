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
# What every Mach-O build does otherwise than with GNU ld is in macho.mk.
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
BUILD := build/ios-$(IOS_SDK)$(IMPORT:%=-%)$(ONLINE_SUFFIX)

SDL_DIR := $(IOS_PORT)/build/sdl/$(IOS_SDK)
ifeq ($(wildcard $(SDL_DIR)/lib/libSDL2.a),)
$(warning no SDL2 in $(SDL_DIR): run ios_port/scripts/build_sdl.sh)
endif

PRELUDE_BY := ios_port/ios.mk
include $(IOS_PORT)/macho.mk

# NX_GLES, NX_GLES30: the GL backend on OpenGL ES 3.0. NX_PHONE: shared with
# Android.
PLATFORM_DEFS := -DNX_GLES -DNX_GLES30 -DNX_PHONE -DNX_IOS
# (deps/khronos: GLES3/gl32.h and the other headers iOS has none of.)
SDL_CFLAGS := -I$(SDL_DIR)/include/SDL2 -I$(SDL_DIR)/include -I$(IOS_PORT)/include -isystem $(IOS_PORT)/deps/khronos
SDL_LIBS := $(SDL_DIR)/lib/libSDL2main.a $(SDL_DIR)/lib/libSDL2.a
# (CoreFoundation: mGBA's config.c asks for the app's bundle.)
IOS_FRAMEWORKS := UIKit Foundation CoreFoundation CoreGraphics QuartzCore OpenGLES GameController CoreHaptics \
	CoreMotion CoreBluetooth AVFoundation AudioToolbox CoreAudio Metal UniformTypeIdentifiers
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
