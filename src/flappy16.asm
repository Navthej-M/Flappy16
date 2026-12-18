; this code contains the whole game

%include "third-party/SCF16/SCF16/SCF16_Macros.inc"

; core game properties
%define FPS                         60

; colors
%define HOME_VERSION_COLOR          SCF_COLOR_NEUTRAL_DIM
%define HOME_TITLE_COLOR            SCF_COLOR_YELLOW_1
%define HOME_PRESSSPACE_COLOR       SCF_COLOR_GRAY_3
%define SKY_COLOR                   SCF_COLOR_LIGHT_CYAN
%define DIRT_COLOR                  SCF_COLOR_BROWN
%define GRASS_COLOR                 SCF_COLOR_LIGHT_GREEN
%define PIPE_COLOR                  SCF_COLOR_GREEN
%define PIPE_LIP_COLOR              SCF_COLOR_EMERALD_1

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
        .inputs:

        call        SCF_KeyPress
        cmp         ax, 0
        je          .update

        ; managing keys

        ; ' ' -> FLAP
        cmp         al, ' '
        je          .do_flap
        jmp         .do_flap_end

        ; set game_started to true (only matters at first loop anyway) and flap
        .do_flap:
            mov         byte [game_started], 1
            call        flap
        .do_flap_end:

        .update:

        ; skipping this .update stage and going straight to .draw if game
        ; hadn't started yet to not to start updating shits
        cmp         byte [game_started], 0
        je          .draw

        ; gravity
        add         word [bird_velocity], GRAVITY_FORCE

        ; clamping the gravity
        cmp         word [bird_velocity], MAX_FALL_SPEED
        jge         .clamp_velocity
        jmp         .clamp_velocity_end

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

        .draw:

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
        ._draw_pipe_for_all_pipe;
            mov         ax, si
            call        draw_pipe
            add         si, Pipe_size
            loop        ._draw_pipe_for_all_pipe

        ; the bird
        mov         ax, bird
        mov         bx, bird_animation
        call        SCF_DrawAnimatedImg

        ; overlay text

        ; if game not started
        cmp         byte [game_started], 0
        je         .draw_game0_text
        jmp         .draw_game0_text_end

        .draw_game0_text:
            ; version
            mov         al, HOME_VERSION_COLOR
            call        SCF_SetColor
            mov         ax, 2 ; x=2 (lil margin)
            mov         bx, 184 ; y=184 (bottom)
            mov         cx, version ; str=version
            xor         dx, dx ; use default font
            call        SCF_DrawStr

            ; title
            mov         al, HOME_TITLE_COLOR
            call        SCF_SetColor
            mov         ax, 96 ; x=96
            mov         bx, 16 ; y = 0
            mov         cx, flappy16_title ; str=flappy16_title
            xor         dx, dx ; use default font
            call        SCF_DrawStr

            ; start_info (PRESS SPACE)
            mov         al, HOME_PRESSSPACE_COLOR
            call        SCF_SetColor
            mov         ax, 80 ; x=80
            mov         bx, 120 ; y=120
            mov         cx, start_info ; str=start_info
            xor         dx, dx ; use default font
            call        SCF_DrawStr
        .draw_game0_text_end:

        .render:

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

    .top: resb SCF_Rect_size
    .btm: resb SCF_Rect_size

    .top_lip: resb SCF_Rect_size
    .btm_lip: resb SCF_Rect_size
endstruc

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
    MAKE_RECT %1, 0, PIPE_WIDTH, 0
    MAKE_RECT %1, 0, PIPE_WIDTH, 0
    MAKE_RECT %1, 0, PIPE_LIP_WIDTH, PIPE_LIP_HEIGHT
    MAKE_RECT %1, 0, PIPE_LIP_WIDTH, PIPE_LIP_HEIGHT
%endmacro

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

%include "src/raw.asm" ; contains bird sprites and all
%include "third-party/SCF16/SCF16/SCF16.asm" ; SCF16 engine
