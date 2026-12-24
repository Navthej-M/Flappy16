# Flappy16

This is a basic Flappy Bird clone that **self-boots**, written from scratch in **bare-metal 16-bit x86 real-mode assembly** (NASM).

## Gameplay

> [!NOTE]
> The gameplay video looks a little laggy; it is because my PC is soo shi and old.

![Gameplay](assets/gif/gameplay.gif)

## Screenshots

![Home](assets/bmp/home.bmp)

![Game](assets/bmp/mid_game.bmp)

![Game Over](assets/bmp/game_over.bmp)

## Emulation

- Download the prebuilt `flappy16.img` from the [releases](../../releases/latest)
- Run it in an emulator, eg., QEMU: `qemu-system-i386 -display sdl -hda flappy16.img` *(works without `-display sdl`, though fullscreen can look laggy)*

## Building

- `make` will create `build/Flappy16.img` which is bootable in real hw and emulators

- `make iso` will create `build/Flappy16.iso` which is for El Torito floppy-emulation for CD/DVD or Ventoy

- `make clean` will cleanup the compiled files

- `make emulate-qemu` (NOTE: This is just a wrapper and is not sure will work on every PC) will emulate the image via `qemu-system-i386`

- `make emulate-bochs` (NOTE: This is just a wrapper and is not sure will work on every PC) will emulate the image via `bochs`

![Building](assets/gif/building.gif)

## Extra Credits
- Bird sprite by [ma9ici4n](https://ma9ici4n.itch.io/pixel-art-bird-16x16) on itch.io
