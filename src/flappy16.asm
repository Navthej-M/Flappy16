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

; This code contains the whole game

%include "third-party/SCF16/SCF16/SCF16_Macros.inc"

; core game properties
%define DEFAULT_FPS                 60
%define SCORE_Y_POS                 5
%define SCORE_FONT_WIDTH            16
%define SCORE_FONT_HEIGHT           16
%define SCORE_SHADOW_OFFSET         2

; colors
%define HOME_VERSION_COLOR          SCF_COLOR_NEUTRAL_DIM
%define HOME_TITLE_COLOR            SCF_COLOR_YELLOW_1
%define HOME_PRESSSPACE_COLOR       SCF_COLOR_GRAY_3
%define HOME_FPS_LABEL_COLOR        SCF_COLOR_BLACK
%define HOME_FPS_VALUE_LABEL_COLOR  SCF_COLOR_BLACK
%define HOME_FPS_HINT_COLOR         SCF_COLOR_GREEN_2
%define SKY_COLOR                   SCF_COLOR_LIGHT_CYAN
%define DIRT_COLOR                  SCF_COLOR_BROWN
%define GRASS_COLOR                 SCF_COLOR_LIGHT_GREEN
%define PIPE_COLOR                  SCF_COLOR_GREEN
%define PIPE_LIP_COLOR              SCF_COLOR_EMERALD_1
%define SCORE_COLOR                 SCF_COLOR_WHITE
%define SCORE_SHADOW_COLOR          SCF_COLOR_BLACK
%define GAME_OVER_SCREEN_BG_COLOR   SCF_COLOR_RED
%define GAME_OVER_STR_COLOR         SCF_COLOR_WHITE
%define GAME_OVER_SCORE_COLOR       SCF_COLOR_GRAY_1
%define GAME_OVER_RESTARTHINT_COLOR SCF_COLOR_YELLOW_1
%define GAME_OVER_HISCORE_STR_COLOR SCF_COLOR_YELLOW_2

; home
%define HOME_FPS_LABEL_X            2
%define HOME_FPS_LABEL_Y            2
%define HOME_FPS_LABEL_FONT_H       16 ; default font
%define HOME_FPS_VALUE_LABEL_X      4
%define HOME_FPS_VALUE_LABEL_Y      HOME_FPS_LABEL_FONT_H + 2
%define HOME_VERSION_TEXT_X         2
%define HOME_VERSION_TEXT_Y         184
%define HOME_TITLE_TEXT_X           96
%define HOME_TITLE_TEXT_Y           16
%define HOME_PRESSSPACE_X           80
%define HOME_PRESSSPACE_Y           120
%define HOME_FPS_HINT_X             4
%define HOME_FPS_HINT_Y             HOME_FPS_VALUE_LABEL_Y + \
                                    HOME_FPS_LABEL_FONT_H + 4

; bird properties
%define BIRD_INITIAL_X              60
%define BIRD_INITIAL_Y              92
%define BIRD_WIDTH                  16
%define BIRD_HEIGHT                 16
%define GRAVITY_FORCE               1
%define FLAP_VELOCITY               8
%define MAX_FALL_SPEED              10
%define BIRD_ANIMATION_CHANGE_FRAME 4

; pipe propeties
%define PIPES_COUNT                 5
%define PIPES_GAP                   85 ; gap among seperate pipes
%define PIPE_WIDTH                  15
%define PIPE_SPEED                  1
%define PIPE_EDGE_THRESHOLD         20
%define PIPE_GAP                    65 ; gap in one pipe (by top and btm)
%define PIPE_LIP_WIDTH              PIPE_WIDTH + 4
%define PIPE_LIP_HEIGHT             6
%define PIPE_LIP_OFFSET             ((PIPE_LIP_WIDTH - PIPE_WIDTH) / 2)

; game over
%define GAME_OVER_FONT_WIDTH        16
%define GAME_OVER_FONT_HEIGHT       16
%define GAME_OVER_STR_Y_POS         (SCF_SCREEN_HEIGHT - GAME_OVER_FONT_HEIGHT \
                                    + 1) / 2
%define GAME_OVER_RESTARTHINT_FONTW 16
%define GAME_OVER_RESTARTHINT_FONTH 16
%define GAME_OVER_RESTARTHINT_Y     SCF_SCREEN_HEIGHT - \
                                    GAME_OVER_RESTARTHINT_FONTH - 10
%define GAME_OVER_HI_SCORE_FONTH    16
%define GAME_OVER_HI_SCORE_X        0
%define GAME_OVER_HI_SCORE_Y        0
%define GAME_OVER_HI_SCORE_VAL_X    4
%define GAME_OVER_HI_SCORE_VAL_Y    GAME_OVER_HI_SCORE_Y + \
                                    GAME_OVER_HI_SCORE_FONTH + 6
%define GAME_OVER_SCORE_Y           GAME_OVER_STR_Y_POS + GAME_OVER_FONT_HEIGHT\
                                    + 10

; the pre mainloop
main:
    ; initilizing the required stuffs
    call        SCF_Init

    ; setting up initial pipe height and positions for all pipes
    call        setup_initial_pipe_height_and_pos

    ; the mainloop
    .mainloop:
        ; runing 'GAME' if game still fine else running 'GAME_OVER'
        cmp         byte [game_over], 0
        je          .goto_GAME
        jmp         .goto_GAME_OVER

        .goto_GAME:
            call        GAME
            jmp         .RENDER
        .goto_GAME_OVER:
            call        GAME_OVER

        .RENDER:

        call        SCF_Render

        ; sleeping for reducing to FPS
        mov         ax, [fps]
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

; the main game
GAME:
    pusha

    .INPUTS:

    call        SCF_KeyPress
    cmp         ax, 0
    je          .UPDATE

    ; managing keys

    ; ' ' -> FLAP
    cmp         al, ' '
    jne          .do_flap_end
    ; set game_started to true (only matters at first loop anyway) and flap
    mov         byte [game_started], 1
    call        flap
    .do_flap_end:

    ; '1' -> 30 FPS
    cmp         al, '1'
    jne         .set_fps_30_end
    mov         word [fps], 30
    .set_fps_30_end:

    ; '2' -> 60 FPS
    cmp         al, '2'
    jne         .set_fps_60_end
    mov         word [fps], 60
    .set_fps_60_end:

    ; '3' -> 90 FPS
    cmp         al, '3'
    jne         .set_fps_90_end
    mov         word [fps], 90
    .set_fps_90_end:

    ; '4' -> 120 FPS
    cmp         al, '4'
    jne         .set_fps_120_end
    mov         word [fps], 120
    .set_fps_120_end:

    ; '5' -> 150 FPS
    cmp         al, '5'
    jne         .set_fps_150_end
    mov         word [fps], 150
    .set_fps_150_end:

    ; '6' -> 180 FPS
    cmp         al, '6'
    jne         .set_fps_180_end
    mov         word [fps], 180
    .set_fps_180_end:

    ; '7' -> 210 FPS
    cmp         al, '7'
    jne         .set_fps_210_end
    mov         word [fps], 210
    .set_fps_210_end:

    ; '8' -> 240 FPS
    cmp         al, '8'
    jne         .set_fps_240_end
    mov         word [fps], 240
    .set_fps_240_end:

    ; '9' -> 270 FPS
    cmp         al, '9'
    jne         .set_fps_270_end
    mov         word [fps], 270
    .set_fps_270_end:

    ; '0' -> 300 FPS
    cmp         al, '0'
    jne         .set_fps_300_end
    mov         word [fps], 300
    .set_fps_300_end:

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
    mov         byte [game_over], 1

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
        ; FPS label
        mov         al, HOME_FPS_LABEL_COLOR
        call        SCF_SetColor

        mov         ax, HOME_FPS_LABEL_X ; x=HOME_FPS_LABEL_X
        mov         bx, HOME_FPS_LABEL_Y ; y=HOME_FPS_LABEL_Y
        lea         cx, [.fps_label] ; str=max_FPS_label
        xor         dx, dx ; default font
        call        SCF_DrawStr

        ; FPS value label
        mov         al, HOME_FPS_VALUE_LABEL_COLOR
        call        SCF_SetColor

        mov         ax, [fps] ; num=FPS
        call        u16_to_str ; now ax=str ptr
        mov         cx, ax ; CX=str ptr
        mov         ax, HOME_FPS_VALUE_LABEL_X ; x=HOME_FPS_VALUE_LABEL_X
        mov         bx, HOME_FPS_VALUE_LABEL_Y ; y=HOME_FPS_VALUE_LABEL_Y
        xor         dx, dx ; default font
        call        SCF_DrawStr

        ; version text
        mov         al, HOME_VERSION_COLOR
        call        SCF_SetColor

        mov         ax, HOME_VERSION_TEXT_X ; x=HOME_VERSION_TEXT_X
        mov         bx, HOME_VERSION_TEXT_Y ; y=HOME_VERSION_TEXT_Y
        lea         cx, [.version] ; str=version
        xor         dx, dx ; use default font
        call        SCF_DrawStr

        ; FPS adjust hint
        mov         al, HOME_FPS_HINT_COLOR
        call        SCF_SetColor

        mov         ax, HOME_FPS_HINT_X ; x=HOME_FPS_HINT_X
        mov         bx, HOME_FPS_HINT_Y ; y=below the FPS value
        lea         cx, [.fps_adjust_hint]
        xor         dx, dx ; default font
        call        SCF_DrawStr

        ; title text
        mov         al, HOME_TITLE_COLOR
        call        SCF_SetColor

        mov         ax, HOME_TITLE_TEXT_X ; x=HOME_TITLE_TEXT_X
        mov         bx, HOME_TITLE_TEXT_Y ; y=HOME_TITLE_TEXT_Y
        lea         cx, [.flappy16_title] ; str=flappy16_title
        xor         dx, dx ; use default font
        call        SCF_DrawStr

        ; start_info (PRESS SPACE) text
        mov         al, HOME_PRESSSPACE_COLOR
        call        SCF_SetColor

        mov         ax, HOME_PRESSSPACE_X ; x=HOME_PRESSSPACE_X
        mov         bx, HOME_PRESSSPACE_Y ; y=HOME_PRESSSPACE_Y
        lea         cx, [.start_info] ; str=start_info
        xor         dx, dx ; use default font
        call        SCF_DrawStr

        ; skipping this part `only if game started` section
        jmp         .DONE

    ;
    ; only if game started
    ;

    .draw_only_while_game_started:
        ; for score shadw and score, ima draw shdow first then score after
        ; it with negative to the offset cuz shadow is the one whose drawn 
        ; first and is at the center

        ; score color
        mov         al, SCORE_SHADOW_COLOR
        call        SCF_SetColor

        ; getting position for centered x,y via `get_center_x_pos`
        mov         ax, [score]
        call        u16_to_str  ; ax = string ptr
        mov         si, ax ; saving string ptr in si
        mov         bx, SCORE_FONT_WIDTH ; bx = font width
        call        get_center_x_pos

        ; drawing score
        mov         bx, SCORE_Y_POS ; bx = y position (ax was poiting to x)
        mov         cx, si ; cx = string ptr (was saved to si before)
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

        .DONE:
            popa
            ret

    ; local variables
    .version: db "v.", Flappy16_VERSION, 0 ; macro from MAIN.ASM
    .flappy16_title: db "FLAPPY16", 0
    .start_info: db "PRESS SPACE", 0
    .fps_label: db "FPS: ", 0
    .fps_adjust_hint: db "0-9: adjust FPS", 0

; game over mode
GAME_OVER:
    pusha

    .INPUTS:
    call        SCF_KeyPress
    cmp         ax, 0
    je          .UPDATE

    ; managing keys

    ; return -> restart
    cmp         al, 0x0D ; return key
    jne         .restart_end
    call        reset_game
    .restart_end:

    .UPDATE:

    .DRAW:
        ; clearing the bg with game over screen bg color
        mov         al, GAME_OVER_SCREEN_BG_COLOR
        call        SCF_SetColor
        call        SCF_ClearScreen

        ; high score label
        mov         al, GAME_OVER_HISCORE_STR_COLOR
        call        SCF_SetColor

        mov         ax, GAME_OVER_HI_SCORE_X ; ax = x
        mov         bx, GAME_OVER_HI_SCORE_Y ; bx = y
        lea         cx, [.hi_score_str] ; cx = str ptr
        xor         dx, dx ; default font
        call        SCF_DrawStr

        ; actual high score
        mov         ax, [hi_score]
        call        u16_to_str ; ax = str ptr

        mov         si, ax ; saving str ptr in si
        mov         ax, GAME_OVER_HI_SCORE_VAL_X ; ax = x
        mov         bx, GAME_OVER_HI_SCORE_VAL_Y ; bx = y
        mov         cx, si ; str ptr was saved in si
        mov         dx, score_font ; score font
        call        SCF_DrawStr

        ; GAME OVER string
        mov         al, GAME_OVER_STR_COLOR
        call        SCF_SetColor

        lea         ax, [.game_over_str] ; ax = str ptr
        mov         bx, GAME_OVER_FONT_WIDTH
        call        get_center_x_pos ; now ax is centered pos for the str

        mov         bx, GAME_OVER_STR_Y_POS ; bx = y
        lea         cx, [.game_over_str] ; cx = str ptr
        xor         dx, dx ; default font
        call        SCF_DrawStr

        ; score
        mov         al, GAME_OVER_SCORE_COLOR
        call        SCF_SetColor

        mov         ax, [score]
        call        u16_to_str ; ax = str ptr
        mov         si, ax ; saving str ptr in si

        mov         bx, SCORE_FONT_WIDTH
        call        get_center_x_pos ; now ax is centered

        mov         bx, GAME_OVER_SCORE_Y ; bx=y
        mov         cx, si ; str pre was saved in ax
        mov         dx, score_font ; score font
        call        SCF_DrawStr

        ; hint
        mov         al, GAME_OVER_RESTARTHINT_COLOR
        call        SCF_SetColor

        lea         ax, [.hint] ; ax = str ptr
        mov         bx, GAME_OVER_RESTARTHINT_FONTW
        call        get_center_x_pos ; now ax is centered pos for the str

        mov         bx, GAME_OVER_RESTARTHINT_Y ; bx = y
        lea         cx, [.hint] ; cx = str ptr
        xor         dx, dx ; default font
        call        SCF_DrawStr

    .DONE:
        popa
        ret

    ; local variables
    .game_over_str: db "GAME OVER", 0
    .hint: db "Press Return", 0
    .hi_score_str: db "High Score:", 0

; Will reset the whole game
reset_game:
    pusha

    ; flags
    mov         byte [game_over], 0 ; game_over=false
    mov         byte [game_started], 0 ; game_started=false

    ; score
    mov         byte [score], 0 ; score=0

    ; bird
    mov         si, bird
    mov         word [si + SCF_Rect.x], BIRD_INITIAL_X ; bird.x=BIRD_INITIAL_X
    mov         word [si + SCF_Rect.y], BIRD_INITIAL_Y ; bird.y=BIRD_INITIAL_Y
    mov         word [bird_velocity], 0 ; bird_velocity=0

    ; pipes
    call        setup_initial_pipe_height_and_pos

    popa
    ret

; Will setup  initial pipe position and height for the game to start fresh
setup_initial_pipe_height_and_pos:
    pusha

    mov         cx, PIPES_COUNT ; to repeat PIPES_COUNT times
    mov         si, pipes ; si is the chosen one to point to the pipes
    xor         bx, bx ; pipe index

    ._initial_reset_pipe_height_and_maybe_pos_also_for_all_pipes:
        mov         ax, si ; ax now pointing the pipe which si was

        ; saving cx for `reset_pipe_height_and_maybe_pos_also` need cx
        mov         dx, cx
        mov         cx, 1 ; setting `wanna change pipe position also` true for
                          ; `reset_pipe_height_and_maybe_pos_also`

        ; ax is fine (pointing to pipe) and bx is fine (pipe index) and cx is
        ; fine (true to change pos too)
        call        reset_pipe_height_and_maybe_pos_also

        add         si, Pipe_size ; moving si to next pipe so next loop, next
        inc         bx

        ; looping ts
        mov         cx, dx ; recovering cx back
        loop        ._initial_reset_pipe_height_and_maybe_pos_also_for_all_pipes

    popa
    ret

; Will return (ax, bx) where the string with the font width and height will be
; centered
;
; Args:
;   ax: string pointer (null-terminated)
;   bx: font width
;
; Return:
;   ax: x position (screen_width - string_width) / 2
get_center_x_pos:
    push        si
    push        bx
    push        cx

    mov         si, ax ; si gonna point the string
    mov         cx, bx ; cx = font width
    xor         bx, bx ; bx = length counter

    ; finding length
    .len_loop:
        cmp         byte [si], 0
        je          .len_done
        inc         bx
        inc         si
        jmp         .len_loop

    .len_done:

    ; string_width = length * font_width (length in bx, font_width in cx)
    mov         ax, bx
    mul         cx          ; AX = AX * CX, result in DX:AX

    ; x = (SCREEN_WIDTH - string_width) / 2
    mov         bx, SCF_SCREEN_WIDTH
    sub         bx, ax ; bx = screen_width - string_width
    shr         bx, 1  ; bx /= 2
    mov         ax, bx ; ax = centered x

    pop         cx
    pop         bx
    pop         si
    ret

; Decreases the bird y position by FLAP_VELOCITY to make it flap
flap:
    mov         word [bird_velocity], -FLAP_VELOCITY
    ret


; Will reset the pipe's height
;
; Args:
;   ax: pipe
;   bx: pipe index
;   cx: wanna change pipe position also? 1 or 0 (true or calse)
reset_pipe_height_and_maybe_pos_also:
    pusha

    mov         word  [.pipe], ax
    mov         si, [.pipe]

    mov         bp, bx ; saving the pipe index in bp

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

    ; pipe.passed
    mov         byte [si + Pipe.passed], 0

    ; lips y
    mov         di, [si + Pipe.top + SCF_Rect.h] 
    ; pipe.top_lip.y = pipe.top.h
    mov         word [si + Pipe.top_lip + SCF_Rect.y], di
    mov         di, [si + Pipe.btm + SCF_Rect.y]
    ; pipe.btm_lip.y = pipe.btm.y
    mov         word [si + Pipe.btm_lip + SCF_Rect.y], di

    ; pipe x if cx is true
    cmp         cx, 1
    jne         .done

    ; x = SCREEN_WIDTH + pipe_index * PIPE_GAP
    imul        ax, bp, PIPE_GAP ; ax = bp * PIPE_GAP
    add         ax, SCF_SCREEN_WIDTH

    mov         word [si + Pipe.top + SCF_Rect.x], ax
    mov         word [si + Pipe.btm + SCF_Rect.x], ax
    mov         word [si + Pipe.top_lip + SCF_Rect.x], ax
    mov         word [si + Pipe.btm_lip + SCF_Rect.x], ax

    .done:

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
    mov         byte [si + Pipe.passed], 0
    mov         ax, si
    xor         cx, cx ; not to touch the position
    call        reset_pipe_height_and_maybe_pos_also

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
u16_to_str:
    push        bx
    push        cx
    push        dx
    push        di

    mov         di, .num_buf + 5 ; pointing to the last byte the buffer
    mov         byte [di], 0 ; null-terminating it
    mov         bx, 10  ; base 10 divisor
    .loop:
        xor         dx, dx   ; clearing high word for 32-bit DX:AX / 10
        div         bx       ; AX = quotient, DX = remainder (0..9)
        add         dl, '0'  ; converting remainder to ASCII digit
        dec         di       ; moving backward in buffer
        mov         [di], dl ; storing digit
        test        ax, ax  ; quotient == 0?
        jnz         .loop    ; keep going if digits remain

    mov         ax, di ; returning pointer to first digit in AX

    pop         di
    pop         dx
    pop         cx
    pop         bx
    ret

    ; local variables
    .num_buf: times 6 db 0       ; max 5 digits ("65535") + 1 null byte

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

        ; bird passed it: score inc IF not game over
        mov         byte [si + Pipe.passed], 1 ; marking this pipe passed
        cmp         byte [game_over], 0
        jne         .update_score_end
        inc         word [score]
        .update_score_end:

        ; updating hi score
        mov         ax, [score]
        cmp         word [hi_score], ax
        jge         .update_hi_score_end
        mov         word [hi_score], ax
        .update_hi_score_end:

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

game_started: db 0 ; made ts to make the game start only after a flap.
                   ; If flase, the loop will not go through .update
game_over: db 0

fps: dw DEFAULT_FPS
bird_velocity: dw 0
score: dw 0
hi_score: dw 0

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
        at SCF_Rect.x, dw BIRD_INITIAL_X
        at SCF_Rect.y, dw BIRD_INITIAL_Y
        at SCF_Rect.w, dw BIRD_WIDTH
        at SCF_Rect.h, dw BIRD_HEIGHT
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
