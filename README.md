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

> [!NOTE]
> From QEMU and BOCHS, BOCHS with `clock: sync=realtime, rtc_sync=1` is more accurate to real hardware. Sometimes, `qemu` would feel too
  slow, then just change the `FPS` macro in `src/flappy16.asm` and rebuild to go on. But from v1.1.0, FPS is configurable from the game
  itself, so, this might got a little better.

## How to emulate the game

To emulate this, the most liekly going to work way would be to to:
- Grab the `flappy16.img` from the releases (or clone this repo and run `make`)
- Run on bochs with strictly `clock: sync=realtime, rtc_sync=1` (or after running `make`, `flappy16.img` will be inside `build/`, so
  running `make emulate-bochs` would most likely work)

![Building](assets/gif/building.gif)

> [!NOTE]
> As I mentioned before, since this is 16 bit real mode, the FPS would vary on different environments. Among `qemu` and `bochs`, `bochs`
  with flags like `clock: sync=realtime, rtc_sync=1`. I tested this on bare metal too, among that, I understood that bochs was more
  accurate. I am planning to bring a configurable FPS in the future, if it happens, I hope it would fix this shitty problem. But, from
  version 1.1.0, FPS is configurabe from the game itself (from 30FPS to 300FPS configurable) just by pressing keys. So, this might make
  this a little less problem against the speed.

## Credits
- Bird sprite by [ma9ici4n](https://ma9ici4n.itch.io/pixel-art-bird-16x16) on itch.io
