AS = nasm
LD = ld

OUTPUT_TYPE = bin

BIN_DIR = bin
SRC = src/MAIN.ASM
OUTPUT = $(BIN_DIR)/flappy16

COMPILED_OUTPUTS = $(BIN_DIR)

QEMU = qemu-system-i386
QEMU_EXTRA_FLAGS = --full-screen

all:
	@mkdir -p $(COMPILED_OUTPUTS)

	$(AS) $(SRC) -f$(OUTPUT_TYPE) -o $(OUTPUT)

emulate-qemu:
	$(QEMU) $(QEMU_EXTRA_FLAGS) -hda $(OUTPUT)

clean:
	rm -fr $(COMPILED_OUTPUTS)
