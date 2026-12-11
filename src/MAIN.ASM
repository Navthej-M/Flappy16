;
; version
;

%define Flappy16_MajorVersion 0
%define Flappy16_MinorVersion 1
%define Flappy16_PatchVersion 2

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
