AS = nasm
OUTPUT_TYPE = bin

BUILD_DIR = build
ISO_ROOT = $(BUILD_DIR)/iso_root
SRC = src/MAIN.ASM

RAW_BIN = $(BUILD_DIR)/flappy16.bin
DISK_IMG = $(BUILD_DIR)/flappy16.img
ISO_IMG = $(BUILD_DIR)/flappy16.iso

QEMU = qemu-system-i386
QEMU_EXTRA_FLAGS = --full-screen

#
# Bochs config
#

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
# Bochs config end
#

.PHONY: all image iso emulate-qemu emulate-bochs clean

all: image

# assembling flat binary
$(RAW_BIN): $(SRC)
	@mkdir -p $(BUILD_DIR)
	$(AS) $(SRC) -f $(OUTPUT_TYPE) -o $(RAW_BIN)

# building a standard 1.44 MB floppy/disk image (apparently, works for QEMU, Bochs, USB dd, and El Torito)
image: $(DISK_IMG)

$(DISK_IMG): $(RAW_BIN)
	@mkdir -p $(BUILD_DIR)
	dd if=/dev/zero of=$(DISK_IMG) bs=1024 count=1440 status=none
	dd if=$(RAW_BIN) of=$(DISK_IMG) conv=notrunc status=none

# building a real El Torito floppy-emulation ISO for CD/DVD or Ventoy
iso: $(ISO_IMG)

$(ISO_IMG): $(DISK_IMG)
	@rm -rf $(ISO_ROOT)
	@mkdir -p $(ISO_ROOT)
	cp $(DISK_IMG) $(ISO_ROOT)/flappy16.img
	xorriso -as mkisofs -b flappy16.img -o $(ISO_IMG) $(ISO_ROOT)

emulate-qemu: image
	$(QEMU) $(QEMU_EXTRA_FLAGS) -drive format=raw,file=$(DISK_IMG)

emulate-bochs: image
	@rm -f $(DISK_IMG).lock
	@size=$$(wc -c < $(DISK_IMG)); \
	cyl_bytes=$(BOCHS_CYL_SIZE); \
	cyls=$$(( (size + cyl_bytes - 1) / cyl_bytes )); \
	padded=$$(( cyls * cyl_bytes )); \
	if [ "$$size" -lt "$$padded" ]; then truncate -s "$$padded" $(DISK_IMG); fi; \
	$(GAMESCOPE) -f -w $(GAME_W) -h $(GAME_H) -W $(OUT_W) -H $(OUT_H) -S $(SCALE) -F $(FILTER) -- \
		env SDL_VIDEODRIVER=x11 $(BOCHS) -q -f /dev/null \
			'clock: sync=realtime, rtc_sync=1' \
			'vga: update_freq=60' \
			'display_library: sdl2, options="$(BOCHS_GUI_OPTS)"' \
			'boot: disk' \
			"ata0-master: type=disk, mode=flat, path=\"$(DISK_IMG)\", cylinders=$$cyls, heads=$(BOCHS_HEADS), spt=$(BOCHS_SPT)"

clean:
	rm -rf $(BUILD_DIR)
