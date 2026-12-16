IDEAL
MODEL SMALL
STACK 1000h
p186
LOCALS @@
JUMPS

; Entry point: sets up the screen, the mouse and the tables, then loops opening screen -> game
; until the player quits.

include "screen.inc"
include "text.inc"
include "game.inc"
include "zobrist.inc"
include "opening.inc"

DATASEG

CODESEG

; ATTENTION: As a general rule of thumb, calling a proc might NOT save the flags.

start:
  mov ax, @data
  mov ds, ax

  ; Set video mode
  mov ah, 0
  mov al, VIDEO_MODE
  int 10h

  ; Init the mouse
  mov ax, 0
  int 33h
  mov ax, 1
  int 33h

  call text_init
  call zobrist_init

  ; Opening screen -> game -> back to the opening screen, until the player quits
app_loop:
  call opening_run
  jc exit
  call game_run
  jmp app_loop

exit:
  ; Set video mode
  mov ah, 0
  mov al, 03h ; Text mode, 80x25, 16 colors
  int 10h
  mov ax, 4c00h
  int 21h
END start
