AS = nasm
LD = ld

OUTPUT_TYPE = bin

BIN_DIR = bin
SRC = src/MAIN.ASM
OUTPUT = $(BIN_DIR)/flappy16

COMPILED_OUTPUTS = $(BIN_DIR)

QEMU = qemu-system-i386
QEMU_EXTRA_FLAGS = --full-screen

#
# bochs config
#

# bochs + gamescope display settings
BOCHS = bochs
GAMESCOPE = gamescope
GAME_W = 720
GAME_H = 480
OUT_W = 1920
OUT_H = 1080
SCALE = stretch
FILTER = nearest
BOCHS_GUI_OPTS = hideIPS

# Fixed heads/spt for Bochs flat ATA image; cylinders auto-scales from file size
BOCHS_HEADS = 1
BOCHS_SPT = 33
BOCHS_CYL_SIZE = $(shell echo $$(($(BOCHS_HEADS) * $(BOCHS_SPT) * 512)))

#
# bochs config end
#

.PHONY: all emulate-qemu emulate-bochs clean

all:
	@mkdir -p $(COMPILED_OUTPUTS)
	$(AS) $(SRC) -f$(OUTPUT_TYPE) -o $(OUTPUT)

emulate-qemu: all
	$(QEMU) $(QEMU_EXTRA_FLAGS) -hda $(OUTPUT)

emulate-bochs: all
	@rm -f $(OUTPUT).lock
	@size=$$(wc -c < $(OUTPUT)); \
	cyl_bytes=$(BOCHS_CYL_SIZE); \
	cyls=$$(( (size + cyl_bytes - 1) / cyl_bytes )); \
	padded=$$(( cyls * cyl_bytes )); \
	if [ "$$size" -lt "$$padded" ]; then truncate -s "$$padded" $(OUTPUT); fi; \
	$(GAMESCOPE) -f -w $(GAME_W) -h $(GAME_H) -W $(OUT_W) -H $(OUT_H) -S $(SCALE) -F $(FILTER) -- \
		env SDL_VIDEODRIVER=x11 $(BOCHS) -q -f /dev/null \
			'clock: sync=realtime, rtc_sync=1' \
			'vga: update_freq=60' \
			'display_library: sdl2, options="$(BOCHS_GUI_OPTS)"' \
			'boot: disk' \
			"ata0-master: type=disk, mode=flat, path=\"$(OUTPUT)\", cylinders=$$cyls, heads=$(BOCHS_HEADS), spt=$(BOCHS_SPT)"
clean:
	rm -fr $(COMPILED_OUTPUTS)
