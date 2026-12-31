TARGET = xbox_ps5_x1_psp
OBJS = src/main.o src/psp_input.o src/psp_keymap.o

INCDIR = include
CFLAGS = -O2 -G0 -Wall -Wextra -std=c11
CXXFLAGS = $(CFLAGS) -fno-exceptions
ASFLAGS = $(CFLAGS)

LIBS = -lpspdebug -lpspdisplay -lpspctrl -lpspkernel

EXTRA_TARGETS = EBOOT.PBP
PSP_EBOOT_TITLE = Xbox PS5 X1 PSP Dashboard

# Separate from the root CMake build.
include $(PSPSDK)/lib/build.mak
