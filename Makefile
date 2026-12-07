# Copyright (C) 2019 Javier Iglesias
#
# This program is free software; you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation; either version 2 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program; if not, write to the Free Software
# Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA  02111-1307  USA
#
#
CC=gcc
RM=rm -rf
MKDIR=mkdir -p
BUILD=build

SRCS := $(shell find . -name '*.c')
OBJS := $(addsuffix .o,$(basename $(SRCS)))
LIBS := m X32
DIRS := X32lib

CFLAGS=-O0 -g3 -Wall $(addprefix -I,$(DIRS))
LDFLAGS=$(addprefix -L,$(DIRS)) $(addprefix -l,$(LIBS))

# Tools built by default (the X32 emulator plus the main command-line tools)
TARGETS := X32lib \
	$(addprefix $(BUILD)/,X32_Command X32Wav_Xlive X32Xlive_Wav X32)
# Extra utilities built by the 'lots' target
MORE_TARGETS := \
	$(addprefix $(BUILD)/,GetSceneName X32DeskRestore X32DeskSave X32GEQ2cpy \
	X32GetScene X32Replay X32SetScene X32Tap X32USB XAirGetScene XAirSetScene \
	XAir_Command)

all:	dirs $(TARGETS)

lots:	dirs $(TARGETS) $(MORE_TARGETS)

dirs:
	@$(MKDIR) $(BUILD)

# Plain tools: <tool>.c -> build/<tool>
$(BUILD)/%: %.c X32lib
	$(CC) $(CFLAGS) -o $@ $< $(LDFLAGS)

# Tools with extra source files
$(BUILD)/X32SetScene: X32lib
	$(CC) $(CFLAGS) -o $@ X32SetScene.c $(LDFLAGS) SetSceneParse.c fxparse1.c fxparse5.c fxparse.c

$(BUILD)/XAirSetScene: X32lib
	$(CC) $(CFLAGS) -o $@ XAirSetScene.c $(LDFLAGS) XAirSetSceneParse.c fxparse1.c fxparse5.c fxparse.c

$(DIRS):
	@$(MAKE) -C $@ all

%.o: 	%.c
	$(CC) $(CFLAGS) -c $< -o $@

clean:
	$(RM) $(OBJS) $(BUILD)
	$(MKDIR) $(BUILD)
	$(MAKE) -C $(DIRS) clean

.PHONY: all lots dirs clean $(DIRS)
