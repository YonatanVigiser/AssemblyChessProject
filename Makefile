hOSBOX   ?= dosbox
SRC_DIR  ?= src
TOOL_DIR ?= tools
BUILD    ?= build
MAIN     ?= main          # module with the "END start" label — must link first

ASMS := $(notdir $(wildcard $(SRC_DIR)/*.asm))
SRCS := $(MAIN).asm $(filter-out $(MAIN).asm,$(ASMS))
OBJS := $(SRCS:.asm=.obj)
EXE  := $(shell echo $(MAIN) | tr a-z A-Z).EXE

.PHONY: all run clean

all: $(BUILD)/$(EXE)

$(BUILD)/$(EXE): $(wildcard $(SRC_DIR)/*.asm) $(wildcard $(SRC_DIR)/*.inc)
	@mkdir -p $(BUILD)
	@rm -f $(BUILD)/*.OBJ $(BUILD)/*.EXE $(BUILD)/*.MAP $(BUILD)/*.LOG
	@cp $(SRC_DIR)/* $(TOOL_DIR)/* $(BUILD)/
	@{ echo '@echo off'; \
	   for f in $(SRCS); do echo "tasm /zi $$f >> BUILD.LOG"; done; \
	   echo "tlink /v $(OBJS) >> BUILD.LOG"; } \
	 | sed 's/$$/\r/' > $(BUILD)/BUILD.BAT
	@SDL_VIDEODRIVER=dummy $(DOSBOX) -c "mount c $(BUILD)" -c "c:" \
	    -c "BUILD.BAT" -c "exit" >/dev/null 2>&1
	@cat $(BUILD)/BUILD.LOG 2>/dev/null
	@test -f $(BUILD)/$(EXE) || { echo "*** build failed"; exit 1; }

run: all
	@$(DOSBOX) -c "mount c $(BUILD)" -c "c:" -c "$(EXE)"

clean:
	@rm -rf $(BUILD)
