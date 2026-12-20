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

[org 0x7c00]
[bits 16]

%define __SECTORS__ 98

_start:
    ; setting up the stack RIGHT below this "bootloader" (0x00 -> 0x7C00)
    xor         ax, ax
    mov         ss, ax
    mov         sp, 0x7c00

    ; ds should be initilized cuz, apparently, CPU use ts read/write local and
    ; global variables
    mov         ds, ax

    ; loading sectors to get past 512 byte limit (512 not enough baby)
    ; let's do it by int 0x13! It's ezz asf

    ; apparently, destination is supposed to be es:bx and Ig, loading this
    ; sector right after the bootloader is lowk a safe choice
    ; ig, traditionally, 0x0000:0x7e00 be best cuz it's right after 0x7c00
    ; + 512 byte
    xor         ax, ax
    mov         es, ax      ; es = 0 (extra segment)
    mov         bx, 0x7e00  ; bx = 0x7e00

    mov         ah, 0x02        ; BIOS sector read fn
    mov         al, __SECTORS__ ; Number of sectors to read (al*512)bytes
    xor         ch, ch          ; cylender = 0
    xor         dh, dh          ; head = 0
    mov         cl, 2           ; starting to read from sector 2 since sector 1
                                ; is bootloader
    ; dl have boot drive already loaded by the BIOS, so, it's spot on

    int         0x13 ; the intrrupt.... it's called!!!!!!!!!!
    jc          boot_read_error ; jc flag set? read error

    ; since that we now reached here with no error, let's goooo to the game by
    ; ffar jumping to the destination!!!
    jmp         0x0000:0x7e00

; this will hang the cpu forever
boot_hang:
    cli
    hlt
    jmp         boot_hang

boot_read_error:
    ; this will just print 'Read Error: Unable to load sectors' using VGA
    ; text buffer, let's also make it RED... it'll look cool!

    ; saving the error code
    mov         byte [.error_code], ah

    ; clearing the screen by resetting video mode by int 0x10
    mov         ax, 0x0003
    int         0x10

    ; pointing es to the VGA TEXT BUFFER
    mov         ax, 0xb800
    mov         es, ax

    ; now let's make a loop and all to print the whole string

    mov         bl,1   ; this will track row
    xor         di, di ; i'ma use di for index for the msg
    mov         cx, 47 ; since the msg size is 34, looping for 34 times
    mov         si, .errmsg
    .loop:
        mov         al, [si]

        ; checking if new line
        cmp         al, 0xA
        je          .print_new_line
        jmp         .print_new_line_end

        .print_new_line:
            mov         al, 160
            mul         bl
            mov         di, ax

            inc         si ; moving to the next charactor
            inc         bl ; next row
            dec         cx ; since this also counts as an iteration

            jmp         .loop

        .print_new_line_end:

        mov         byte [es:di], al
        mov         byte [es:di+1], 0x0C ; for red color
        add         di, 2 ; for the next CHAR,COLOR pair for next letter

        inc         si ; next charactor

        loop        .loop

    ; now wanna print the error code after converting .error_code into redable
    ; decimal by it's ASCII index
    xor         ah, ah ; clearing ah, so ax = error code
    mov         al, [.error_code]
    mov         bl, 10
    div         bl ; al = tens digit, ah = ones digit

    ; printing tens digit
    add         al, '0'
    mov         byte [es:di], al
    mov         byte [es:di+1], 0x0C
    add         di, 2

    ; printing ones digit
    add         ah, '0'
    mov         byte [es:di], ah
    mov         byte [es:di+1], 0x0C

    jmp         boot_hang ; hanging forever

    .error_code: db 0

    ; the message
    .errmsg: db "Disk Error: Unable to load sectors", 0xA, "Error code: "

; padding till 510byte and adding AA55 to satisfy BIOS bootloader requirements
times 510 - ($ - $$) db 0
dw 0xAA55
