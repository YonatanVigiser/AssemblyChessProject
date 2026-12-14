IDEAL
MODEL SMALL
STACK 1000h
p186
LOCALS @@

include "screen.inc"
include "pieces.inc"
include "actions.inc"
include "board.inc"
include "input.inc"
include "text.inc"

DATASEG

CODESEG

; ATTENTION: As a general role of thumb, calling a proc might NOT save the flags.

mainloop:
  call poll_next_action
  test ax, ax
  jz next
  mov bx, ax
  and ax, MASK acType
  shr ax, acType
  cmp ax, SELECT_MENU_ACTION
  je menu_action
  cmp ax, SELECT_SQUARE_ACTION
  jne next
  ; Select only the clicked square
  and bx, MASK acData
  shr bx, acData
  call board_clear_marks
  mov ax, 1
  call board_select
	call draw_board
  jmp next
menu_action:
  and bx, MASK acData
  shr bx, acData
  cmp bx, MENU_EXIT
  je exit
next:
  jmp mainloop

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
  call board_reset
	call draw_board

  jmp mainloop
	
exit:
	; Set video mode
	mov ah, 0
	mov al, 03h ; Text mode, 80x25, 16 colors
	int 10h
	mov 	ax, 4c00h
	int 	21h
END start
