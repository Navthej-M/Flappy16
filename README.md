# Flappy16

This is a basic flappy bird game completely in bare metal. This runs on real
mode (16 bit)

Some screenshots:


![Home](assets/bmp/home.bmp)
![Game](assets/bmp/mid_game.bmp)
![Game Over](assets/bmp/game_over.bmp)
![Gameplay](assets/gif/gameplay.gif)

## Building

- `make` will create `build/Flappy16.img` which is bootable in real hw and emulators

- `make iso` will create `build/Flappy16.iso` which is for El Torito floppy-emulation for CD/DVD or Ventoy

- `make clean` will cleanup the compiled files

- `make emulate-qemu` (NOTE: This is just a wrapper and is not sure will work on every PC) will emulate the image via `qemu-system-i386`

- `make emulate-bochs` (NOTE: This is just a wrapper and is not sure will work on every PC) will emulate the image via `bochs`

## How to emulate the game

To emulate this, the most liekly going to work way would be to to:
- Grab the `flappy16.img` from the releases (or clone this repo and run `make`)
- Run on bochs with strictly `clock: sync=realtime, rtc_sync=1` (or after running `make`, `flappy16.img` will be inside `build/`, so
  running `make emulate-bochs` would most likely work)

![Building](assets/gif/building.gif)

## Credits
- Bird sprite by [ma9ici4n](https://ma9ici4n.itch.io/pixel-art-bird-16x16) on itch.io
