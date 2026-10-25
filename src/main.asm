IDEAL
MODEL SMALL
STACK 1000h
p186
LOCALS @@

include "screen.inc"
include "pieces.inc"
include "actions.inc"

DATASEG

CODESEG
extrn draw_board:proc
extrn poll_next_action:proc
extrn board_select:proc
extrn test_mouse:proc

; ATTENTION: As a general role of thumb, calling a proc might NOT save the flags.

mainloop:
  call poll_next_action
  test ax, ax
  jz next
  mov bx, ax
  and bx, MASK acType
  shr bx, acType
  cmp bx, SELECT_SQUARE_ACTION
  jne next
  mov dx, 1
  and ax, MASK acData
  shr ax, acData
  mov bx, ax
  and ax, 00000111b
  and bx, 00111000b
  shr bx, 3
  call board_select
	call draw_board
next:
  jmp mainloop

start:
	mov ax, @data
	mov ds, ax

  call test_mouse

	; Set video mode
	mov ah, 0
	mov al, VIDEO_MODE
  int 10h
  
  ; Init the mouse
  mov ax, 0
  int 33h

	call draw_board

  jmp mainloop
	
exit:
	; Set video mode
	mov ah, 0
	mov al, 03h ; VGA graphics mode, 16 colors, 320x200, 8 pages
	int 10h
	mov 	ax, 4c00h
	int 	21h
END start
