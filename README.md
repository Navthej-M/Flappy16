# Flappy16

This is a basic flappy bird game completely in bare metal. This runs on real
mode (16 bit)

Some screenshots:


![Home](assets/bmp/home.bmp)
![Game](assets/bmp/mid_game.bmp)
![Game Over](assets/bmp/game_over.bmp)
![Gameplay](assets/gif/gameplay.gif)
![Building](assets/gif/building.gif)

## Building

- `make` will create `build/Flappy16.img` which is bootable in real hw and emulators

- `make iso` will create `build/Flappy16.iso` which is for El Torito floppy-emulation for CD/DVD or Ventoy

- `make clean` will cleanup the compiled files

- `make emulate-qemu` (NOTE: This is just a wrapper and is not sure will work on every PC) will emulate the image via `qemu-system-i386`

- `make emulate-bochs` (NOTE: This is just a wrapper and is not sure will work on every PC) will emulate the image via `bochs`

> [!NOTE]
> From QEMU and BOCHS, BOCHS with `clock: sync=realtime, rtc_sync=1` is more accurate to real hardware. Sometimes, `qemu` would feel too slow, then just change the `FPS` macro in `src/flappy16.asm` and rebuild to go on.

## Credits
- Bird sprite by [ma9ici4n](https://ma9ici4n.itch.io/pixel-art-bird-16x16) on itch.io
