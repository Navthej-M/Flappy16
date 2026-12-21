; MIT License
;
; Copyright (c) 2026 Navthej
;
; Permission is hereby granted, free of charge, to any person obtaining a copy
; of this software and associated documentation files (the "Software"), to deal
; in the Software without restriction, including without limitation the rights
; to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
; copies of the Software, and to permit persons to whom the Software is
; furnished to do so, subject to the following conditions:
;
; The above copyright notice and this permission notice shall be included in all
; copies or substantial portions of the Software.
;
; THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
; IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
; FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
; AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
; LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
; OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
; SOFTWARE.

;
; version
;

%define Flappy16_MajorVersion 1
%define Flappy16_MinorVersion 1
%define Flappy16_PatchVersion 0

%macro MAKE_VER 3
    %defstr _MAJ %1
    %defstr _MIN %2
    %defstr _PAT %3
    %strcat Flappy16_VERSION _MAJ, ".", _MIN, ".", _PAT
%endmacro
MAKE_VER Flappy16_MajorVersion, Flappy16_MinorVersion, Flappy16_PatchVersion

;
; game
;

; this have all the things from initilizing stack to far jumping to
; 0x0000:0x7e000
%include "src/boot.asm"

; right after it's padding, here, exactly at it's 0x7e00, game starts
%include "src/flappy16.asm"

; padding to fill up all sectors (sectors are stored in __SECTORS__ macro from)
; src/boot.asm
times ((__SECTORS__ + 1) * 512) - ($ - $$) db 0
