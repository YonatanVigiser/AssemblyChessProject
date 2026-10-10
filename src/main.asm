IDEAL
MODEL SMALL
STACK 1000h
p186
LOCALS @@

include "screen.inc"
include "pieces.inc"

DATASEG

CODESEG
extrn draw_board:proc

; ATTENTION: As a general role of thumb, calling a proc might NOT save the flags.

mainloop:
  jmp mainloop

start:
	mov 	ax, @data
	mov 	ds, ax
	
	; Set video mode
	mov ah, 0
	mov al, VIDEO_MODE
  int 10h
  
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
