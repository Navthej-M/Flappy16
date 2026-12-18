; this code contains the whole game

%include "third-party/SCF16/SCF16/SCF16_Macros.inc"

; core game properties
%define FPS                         60
%define SCORE_FONT_WIDTH            16
%define SCORE_FONT_HEIGHT           16
%define SCORE_SHADOW_OFFSET         2

; colors
%define HOME_VERSION_COLOR          SCF_COLOR_NEUTRAL_DIM
%define HOME_TITLE_COLOR            SCF_COLOR_YELLOW_1
%define HOME_PRESSSPACE_COLOR       SCF_COLOR_GRAY_3
%define SKY_COLOR                   SCF_COLOR_LIGHT_CYAN
%define DIRT_COLOR                  SCF_COLOR_BROWN
%define GRASS_COLOR                 SCF_COLOR_LIGHT_GREEN
%define PIPE_COLOR                  SCF_COLOR_GREEN
%define PIPE_LIP_COLOR              SCF_COLOR_EMERALD_1
%define SCORE_COLOR                 SCF_COLOR_WHITE
%define SCORE_SHADOW_COLOR          SCF_COLOR_BLACK


; bird properties
%define GRAVITY_FORCE               1
%define FLAP_VELOCITY               7
%define MAX_FALL_SPEED              10
%define BIRD_ANIMATION_CHANGE_FRAME 4

; pipe propeties
%define PIPES_COUNT                 4
%define PIPES_GAP                   85 ; gap among seperate pipes
%define PIPE_WIDTH                  15
%define PIPE_SPEED                  1
%define PIPE_EDGE_THRESHOLD         20
%define PIPE_GAP                    65 ; gap in one pipe (by top and btm)
%define PIPE_LIP_WIDTH              PIPE_WIDTH + 4
%define PIPE_LIP_HEIGHT             6
%define PIPE_LIP_OFFSET             ((PIPE_LIP_WIDTH - PIPE_WIDTH) / 2)

; the pre mainloop
main:
    ; initilizing the required stuffs
    call        SCF_Init

    ; setting up initial pipe height for all pipes
    mov         cx, PIPES_COUNT ; to repeat PIPES_COUNT times
    mov         si, pipes ; si is the chosen one to point to the pipes
    ._initial_reset_pipe_height_for_all_pipes:
        mov         ax, si ; ax now pointing the pipe which si was
        call        reset_pipe_height ; needed ax to point ONE pipe and it is
        add         si, Pipe_size ; moving si to next pipe so next loop, next
        loop        ._initial_reset_pipe_height_for_all_pipes ; loop ts

    ; the mainloop
    .mainloop:
        .INPUTS:

        call        SCF_KeyPress
        cmp         ax, 0
        je          .UPDATE

        ; managing keys

        ; ' ' -> FLAP
        cmp         al, ' '
        jne          .do_flap

        ; set game_started to true (only matters at first loop anyway) and flap
        .do_flap:
            mov         byte [game_started], 1
            call        flap
        .do_flap_end:

        .UPDATE:

        ; skipping this .update stage and going straight to .draw if game
        ; hadn't started yet to not to start updating shits
        cmp         byte [game_started], 0
        je          .DRAW

        ; gravity
        add         word [bird_velocity], GRAVITY_FORCE

        ; clamping the gravity
        cmp         word [bird_velocity], MAX_FALL_SPEED
        jle         .clamp_velocity_end

        .clamp_velocity:
            mov         word [bird_velocity], MAX_FALL_SPEED
        .clamp_velocity_end:

        ; applying gravity
        mov         ax, [bird_velocity]
        add         word [bird + SCF_Rect.y], ax

        ; setting up pipe positions (same logic used before the mainloop for 
        ; initial height for all pipes)
        mov         cx, PIPES_COUNT
        mov         si, pipes
        ._manage_pipe_for_all_pipe:
            mov         ax, si
            call        manage_pipe
            add         si, Pipe_size
            loop        ._manage_pipe_for_all_pipe

        ; collision and score
        call        is_bird_good ; ax = 1 if true and 0 if not
        cmp         ax, 1
        je          .bird_alive
        call        game_over

        .bird_alive:
            call        update_score

        .DRAW:

        ;
        ; always
        ;

        ; clearing backdround with a good color for sky
        mov         al, SKY_COLOR
        call        SCF_SetColor
        call        SCF_ClearScreen


        ; dirt
        mov         al, DIRT_COLOR
        call        SCF_SetColor
        mov         ax, dirt
        call        SCF_DrawFilledRect

        ; grass
        mov         al, GRASS_COLOR
        call        SCF_SetColor
        mov         ax, grass
        call        SCF_DrawFilledRect

        ; the pipes
        mov         cx, PIPES_COUNT
        mov         si, pipes
        ._draw_pipe_for_all_pipe:
            mov         ax, si
            call        draw_pipe
            add         si, Pipe_size
            loop        ._draw_pipe_for_all_pipe

        ; the bird
        mov         ax, bird
        mov         bx, bird_animation
        call        SCF_DrawAnimatedImg

        ;
        ; only if game not started
        ;
        cmp         byte [game_started], 0
        jne         .draw_only_while_game_started

        .draw_only_while_game_not_started:
            ; version text
            mov         al, HOME_VERSION_COLOR
            call        SCF_SetColor
            mov         ax, 2 ; x=2 (lil margin)
            mov         bx, 184 ; y=184 (bottom)
            mov         cx, version ; str=version
            xor         dx, dx ; use default font
            call        SCF_DrawStr

            ; title text
            mov         al, HOME_TITLE_COLOR
            call        SCF_SetColor
            mov         ax, 96 ; x=96
            mov         bx, 16 ; y = 0
            mov         cx, flappy16_title ; str=flappy16_title
            xor         dx, dx ; use default font
            call        SCF_DrawStr

            ; start_info (PRESS SPACE) text
            mov         al, HOME_PRESSSPACE_COLOR
            call        SCF_SetColor
            mov         ax, 80 ; x=80
            mov         bx, 120 ; y=120
            mov         cx, start_info ; str=start_info
            xor         dx, dx ; use default font
            call        SCF_DrawStr

            ; skipping part to RESPECT `only if game started` section
            jmp         .RENDER

        ;
        ; only if game started
        ;

        .draw_only_while_game_started:
            ; for score shadw and score, ima draw shdow first then score after
            ; it with negative to the offset cuz shadow is the one whose drawn 
            ; first and is at the center

            ; score
            mov         al, SCORE_SHADOW_COLOR
            call        SCF_SetColor

            mov         ax, [score]
            call        u16_to_str  ; ax = str ptr, bx = len in digits
            mov         cx, ax ; cx = string

            mov         ax, bx ; ax = length (digits)
            imul        ax, SCORE_FONT_WIDTH ; ax = length * 16 = pixel width

            mov         bx, SCF_SCREEN_WIDTH ; bx = screen_width
            sub         bx, ax  ; bx = screen_width - pixel_width
            shr         bx, 1 ; bx = (screen_width - pixel_width) / 2 = x

            mov         ax, bx ; ax = x (for SCF_DrawStr)
            mov         bx, 8 ; bx = y
            mov         dx, score_font
            call        SCF_DrawStr

            ; score shadow
            mov         si, ax ; saving x in si
            mov         al, SCORE_COLOR
            call        SCF_SetColor

            mov         ax, si ; ax is back
            add         ax, -SCORE_SHADOW_OFFSET
            add         bx, -SCORE_SHADOW_OFFSET ; new position for the text
            call        SCF_DrawStr ; other all are fine

        .RENDER:

        call        SCF_Render

        ; sleeping for reducing to FPS
        mov         ax, FPS
        call        SCF_DelayForFPS

        jmp         .mainloop

;
; struc def
;

struc Pipe
    .color: resb 1
    .passed: resb 1

    .top: resb SCF_Rect_size
    .btm: resb SCF_Rect_size

    .top_lip: resb SCF_Rect_size
    .btm_lip: resb SCF_Rect_size
endstruc

;
; functions
;

; Decreases the bird y position by FLAP_VELOCITY to make it flap
flap:
    mov         word [bird_velocity], -FLAP_VELOCITY
    ret


; Will reset the pipe's height
;
; Args:
;   ax: piep
reset_pipe_height:
    pusha

    mov         word  [.pipe], ax
    mov         si, [.pipe]

    ; pipe,top.h in position
    ; (PIPE_EDGE_THRESHOLD, (SCREEN_HEIGHT - PIPE_GAP - PIPE_EDGE_THRESHOLD))
    ;
    ; With repseting threhold in top and btm from top and btm and leaving a gap
    ; with PIPE_GAP

    mov         ax, SCF_SCREEN_HEIGHT - PIPE_GAP - PIPE_EDGE_THRESHOLD
    call        SCF_Random  ; ax = random 0..(SCREEN_HEIGHT - PIPE_GAP -
                            ;                 PIPE_EDGE_THRESHOLD)

    cmp         ax, PIPE_EDGE_THRESHOLD
    jge         .clamp_done
    ; ax=rand PIPE_EDGE_THRESHOLD..(SCREEN_HEIGHT-PIPE_GAP-PIPE_EDGE_THRESHOLD)
    mov         ax, PIPE_EDGE_THRESHOLD

    .clamp_done:

    mov         word [si + Pipe.top + SCF_Rect.h], ax ; pipe.top.h = ax
    add         ax, PIPE_GAP
    ; pipe.btm.y = pipe.top.h + PIPE_GAP
    mov         word [si + Pipe.btm + SCF_Rect.y], ax
    mov         ax, SCF_SCREEN_HEIGHT
    sub         ax, [si + Pipe.btm + SCF_Rect.y]
    ; pipe,btm.h = SCREEN_HEIGHT - pipe.btm.y
    mov         word [si + Pipe.btm + SCF_Rect.h], ax

    ; lips y
    mov         di, [si + Pipe.top + SCF_Rect.h]
    ; pipe.top_lip.y = pipe.top.h
    mov         word [si + Pipe.top_lip + SCF_Rect.y], di
    mov         di, [si + Pipe.btm + SCF_Rect.y]
    ; pipe.btm_lip.y = pipe.btm.y
    mov         word [si + Pipe.btm_lip + SCF_Rect.y], di

    popa
    ret

    ; local variables
    .pipe: dw 0

; Will edit top_pipe and btm_pipe with new shits
;
; Args:
;  ax: pipe
manage_pipe:
    pusha

    mov         word [.pipe], ax
    mov         si, [.pipe]

    ; if (pipe.top.x + pipe.top.w <= 0, new iteration)
    mov         ax, [si + Pipe.top + SCF_Rect.x]
    add         ax, [si + Pipe.top + SCF_Rect.w]
    jg         .just_move
    mov         word [si + Pipe.top + SCF_Rect.x], SCF_SCREEN_WIDTH
    mov         byte [si + Pipe.passed], 0 ; passed=false

    ; new height for the pipe
    mov         ax, si
    call        reset_pipe_height

    .just_move:

    ; pipe
    mov         di, [si + Pipe.top + SCF_Rect.x]
    sub         di, PIPE_SPEED
    mov         word [si + Pipe.top + SCF_Rect.x], di
    mov         word [si + Pipe.btm + SCF_Rect.x], di

    ; lips
    mov         di, [si + Pipe.top + SCF_Rect.x]
    sub         di, PIPE_LIP_OFFSET
    mov         word [si + Pipe.top_lip + SCF_Rect.x], di
    mov         word [si + Pipe.btm_lip + SCF_Rect.x], di

    popa
    ret

    ; local variables
    .pipe: dw 0

; will draw a pipe
;
; Args:
;  ax: Pipe
draw_pipe:
    pusha

    mov         word [.pipe], ax
    mov         si, [.pipe]

    ; top
    mov         al, PIPE_COLOR
    call        SCF_SetColor
    lea         ax, [si + Pipe.top]
    call        SCF_DrawFilledRect

    ; btm
    mov         al, PIPE_COLOR
    call        SCF_SetColor
    lea         ax, [si + Pipe.btm]
    call        SCF_DrawFilledRect

    ; top lip
    mov         al, PIPE_LIP_COLOR
    call        SCF_SetColor
    lea         ax, [si + Pipe.top_lip]
    call        SCF_DrawFilledRect

    ; btm lip
    mov         al, PIPE_LIP_COLOR
    call        SCF_SetColor
    lea         ax, [si + Pipe.btm_lip]
    call        SCF_DrawFilledRect

    popa
    ret

    ; local variables
    .pipe: dw 0

; Will convert number into a bykk terminated string
;
; Args:
;   ax: number
;
; Return:
;   ax: pointer to the string
;   bx: length of string with no null terminator counted
u16_to_str:
    push        cx
    push        dx
    push        di

    mov         di, .num_buf + 5 ; pointing to the last byte the buffer
    mov         byte [di], 0 ; null-terminating it
    mov         bx, 10  ; base 10 divisor
    mov         word [.len], 0 ; len = 0
    .loop:
        inc         word [.len] ; ++(length of string with no null terminator)
        xor         dx, dx   ; clearing high word for 32-bit DX:AX / 10
        div         bx       ; AX = quotient, DX = remainder (0..9)
        add         dl, '0'  ; converting remainder to ASCII digit
        dec         di       ; moving backward in buffer
        mov         [di], dl ; storing digit
        test        ax, ax  ; quotient == 0?
        jnz         .loop    ; keep going if digits remain

    mov         ax, di ; returning pointer to first digit in AX
    mov         bx, [.len]

    pop         di
    pop         dx
    pop         cx
    ret

    ; local variables
    .num_buf: times 6 db 0       ; max 5 digits ("65535") + 1 null byte
    .len: dw 0

; Will return true if the bird is on the screen and is not touching the pipe
; and vice versa
;
; Return:
;  ax: 1/0
is_bird_good:
    push        bx
    push        si
    push        cx

    ; bird in screen bounds?
    mov         si, bird
    cmp         word [si + SCF_Rect.y], 0
    jl          .false                    ; above top of screen
    mov         ax, [si + SCF_Rect.y]
    add         ax, [si + SCF_Rect.h]     ; bird.y + bird.h (bottom edge)
    cmp         ax, SCF_SCREEN_HEIGHT
    jg          .false                    ; below bottom of screen

    ; bird vs every pipe
    mov         si, pipes
    mov         cx, PIPES_COUNT
    .check_pipes:
        ; bird vs this pipe's top rect
        mov         ax, bird
        lea         bx, [si + Pipe.top]
        call        SCF_CheckRectCollision
        cmp         ax, 0
        jne         .false

        ; bird vs this pipe's btm rect
        mov         ax, bird
        lea         bx, [si + Pipe.btm]
        call        SCF_CheckRectCollision
        cmp         ax, 0
        jne         .false

        add         si, Pipe_size
        loop        .check_pipes

    ; all good
    mov         ax, 1
    jmp         .done

    .false:
        xor         ax, ax

    .done:
    pop         cx
    pop         si
    pop         bx
    ret

;TODO: change to an actual game over function
game_over:
    pusha
    mov         ax, 0
    mov         word [bird_animation + SCF_Animation.playing], ax
    popa
    ret

; Check all the pipe: if a pipe's right edge is behind the bird and hasn't been
; scored yet, score.
update_score:
    push        di
    push        si
    push        ax

    mov         cx, PIPES_COUNT
    mov         si, pipes
    .loop:
        cmp         byte [si + Pipe.passed], 1
        je          .next ; if already scored from this pipe, skippin'

        ; pipe.right >= bird.x?
        mov         ax, [si + Pipe.top + SCF_Rect.x]
        add         ax, [si + Pipe.top + SCF_Rect.w] ; pipe.right
        cmp         ax, [bird + SCF_Rect.x]
        jg          .next ; >=, still in front, fuk score

        ; bird passed it: score
        mov         byte [si + Pipe.passed], 1 ; marking this pipe passed
        inc         word [score]

    .next:
        add         si, Pipe_size
        loop        .loop ; check next pipe

    .done:

    pop         ax
    pop         si
    pop         di
    ret
;
; variables
;

; strings
version: db "v.", Flappy16_VERSION, 0 ; Flappy16_VERSION is macro from MAIN.ASM
flappy16_title: db "FLAPPY16", 0
start_info: db "PRESS SPACE", 0

; bools
game_started: db 0 ; made ts to make the game start only after a flap.
                   ; If flase, the loop will not go through .update

; words
bird_velocity: dw 0
score: dw 0

;
; struc
;

; the dirt in the background
dirt:
    istruc SCF_Rect
        at SCF_Rect.x, dw 0
        at SCF_Rect.y, dw 184
        at SCF_Rect.w, dw SCF_SCREEN_WIDTH
        at SCF_Rect.h, dw 16
    iend

; the grass in the background
grass:
    istruc SCF_Rect
        at SCF_Rect.x, dw 0
        at SCF_Rect.y, dw 180
        at SCF_Rect.w, dw SCF_SCREEN_WIDTH
        at SCF_Rect.h, dw 4
    iend

; the flappy bird
bird:
    istruc SCF_Rect
        at SCF_Rect.x, dw 60
        at SCF_Rect.y, dw 92
        at SCF_Rect.w, dw 16
        at SCF_Rect.h, dw 16
    iend


; the pipes
pipes:
    ; will emit a fresh SCF_Rect anywhere
    %macro MAKE_RECT 4
        istruc SCF_Rect
            at SCF_Rect.x, dw %1
            at SCF_Rect.y, dw %2
            at SCF_Rect.w, dw %3
            at SCF_Rect.h, dw %4
        iend
    %endmacro

    %macro INIT_PIPE 1
        db  PIPE_COLOR
        db  0
        MAKE_RECT %1, 0, PIPE_WIDTH, 0
        MAKE_RECT %1, 0, PIPE_WIDTH, 0
        MAKE_RECT %1, 0, PIPE_LIP_WIDTH, PIPE_LIP_HEIGHT
        MAKE_RECT %1, 0, PIPE_LIP_WIDTH, PIPE_LIP_HEIGHT
    %endmacro

    ; tthis macro will make $(PIPES_COUNT) pipes and initilize each with
    ; default values. I am forced to use macro cuz other ways are even brutal;
    %assign _i 0 ; i = 0
    %rep PIPES_COUNT ; repeat PIPES_COUNT times
        INIT_PIPE (SCF_SCREEN_WIDTH + PIPES_GAP * _i) ; initilize that pipe
                                                      ; with respect to the gap
        %assign _i (_i + 1) ; ++_i
    %endrep
    %undef _i ; fuck _i

;
; MISC
;

; animation for bird
bird_animation:
    istruc SCF_Animation
        at SCF_Animation.change_frame, dw BIRD_ANIMATION_CHANGE_FRAME
        at SCF_Animation.total_frames, dw bird_flying_frames_count
        at SCF_Animation.frames_org,   dw bird_flying_frames
        at SCF_Animation.playing,      db 1
    iend

    ; filling private shits with 0
    times (SCF_Animation_size - ($ - bird_animation)) db 0

; score font
score_font:
    istruc SCF_Font
        at SCF_Font.w,          dw SCORE_FONT_WIDTH
        at SCF_Font.h,          dw SCORE_FONT_HEIGHT
        at SCF_Font.font_table, dw _score_font_table
    iend

; score font table
_score_font_table:
    times 32 dw _score_16x16_unknown ; 0-31

    dw _score_16x16_blank ; space

    times 15 dw _score_16x16_unknown ; 33-47

    dw _score_16x16_0
    dw _score_16x16_1
    dw _score_16x16_2
    dw _score_16x16_3
    dw _score_16x16_4
    dw _score_16x16_5
    dw _score_16x16_6
    dw _score_16x16_7
    dw _score_16x16_8
    dw _score_16x16_9

    times 70 dw _score_16x16_unknown ; 58-127

%include "src/raw.asm" ; contains bird sprites and all
%include "third-party/SCF16/SCF16/SCF16.asm" ; SCF16 engine
