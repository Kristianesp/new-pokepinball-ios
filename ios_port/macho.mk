# What any Mach-O build needs, included by ios.mk and macos_port/macos.mk
# (switch_port/Makefile tests $(MACHO) for the rest): Apple's linker has none of
# the three things the other builds use GNU ld and objcopy for, so the build
# does them otherwise:
#  - --wrap: the compiler renames (ios_port/scripts/macho_wrap.py).
#  - game_ram.py's marks in the objects: the game's variables go to sections of
#    their own (macho_wrap.py --ram, gen_ram_symbols64.py) and a table is made
#    of them (macho_ram.py).
#  - rom_split.py's ELF output: the data is assembled as ELF (ELF_CC), split as
#    always and then converted (macho_data.py).
# The one who includes it sets IOS_PORT, BUILD and CC first.

MACHO := 1
# The game's data only: no code, and nothing of a Linux system is needed.
ELF_CC ?= xcrun clang --target=aarch64-linux-gnu
DATA_CC = $(ELF_CC)
ARCH :=
PIC :=
# (No chained fixups: the music's byte streams hold unaligned pointers, which
# only the classic rebases take, and check_macho.py reads those.)
LDFLAGS := -g -Wl,-no_fixup_chains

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
# (ios.mk names itself there.)
PRELUDE_BY ?= ios_port/macho.mk

$(BUILD)/prelude.h: $(IOS_PORT)/macho.mk
	@mkdir -p $(dir $@)
	printf '%s\n' '/* Made by $(PRELUDE_BY). */' '#include <stddef.h>' '#include <stdint.h>' \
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
