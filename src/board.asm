IDEAL
MODEL SMALL
p186
LOCALS @@

include "pieces.inc"

DATASEG
	label BOARD byte ; Represent Square record
		db 0Ch, 1Ah, 0Bh, 1Dh, 0Eh, 1Bh, 0Ah, 1Ch	; 8
		db 19h, 09h, 19h, 09h, 19h, 09h, 19h, 09h	; 7
		db 00h, 10h, 00h, 10h, 00h, 10h, 00h, 10h	; 6
		db 10h, 00h, 10h, 00h, 10h, 00h, 10h, 00h	; 5
		db 00h, 10h, 00h, 10h, 00h, 10h, 00h, 10h	; 4
		db 10h, 00h, 10h, 00h, 10h, 00h, 10h, 00h	; 3
		db 01h, 11h, 01h, 11h, 01h, 11h, 01h, 11h	; 2
		db 14h, 02h, 13h, 05h, 16h, 03h, 12h, 04h	; 1
		;   A  	  B     C     D     E     F     G     H

CODESEG

extrn draw_square:proc
extrn board_screen_draw_offset:proc
extrn hide_mouse:proc
extrn show_mouse:proc

public draw_board, board_place_piece, board_get_piece, board_highlight, board_select

; Draws the board
; Input: Nothing
; Output: Nothing
proc draw_board
  pusha
  call hide_mouse
  xor di, di ; DI = board index (0-63)
  xor bx, bx ; BX = row
@@row:
  xor ax, ax ; AX = column
@@col:
  mov dl, [Board + di]
  xor dh, dh
  mov si, dx ; SI = Square record
  push di
  call board_screen_draw_offset
  call draw_square
  pop di
  inc di
  inc ax
  cmp ax, 8
  jb @@col
  inc bx
  cmp bx, 8
  jb @@row
  call show_mouse 
  popa
  ret
endp

; Place a piece on the board
; Input:
;   AX = Piece Record
;   BX = BoardCords
; Output: Nothing
proc board_place_piece
  push dx
  
  and ax, MASK sqPiece
  mov dl, [Board + bx]
  and dl, MASK sqColor
  or al, dl
  
  ; Write
  mov [Board + bx], al

  pop dx
  ret
endp

; Returns the Piece Record from the board
; Input:
;   BX = BoardCords
; Output:
;   AL = Piece Record
proc board_get_piece
  push bx

  mov al, [Board + bx]
  and al, MASK sqPiece
  shr al, sqPiece

  pop bx
  ret
endp

; Sets the Highlight flag of a square
; Input:
;   AX = Highlight (boolean)
;   BX = BoardCords
; Output: Nothing
proc board_highlight
  push ax
  push dx

  mov dl, [Board + bx]
  and al, 1
  shl al, sqHighlight
  or al, dl
  mov [Board + bx], al

  pop ax
  pop dx
  ret
endp

; Sets the Select flag of a square
; Input:
;   AX = Select (boolean)
;   BX = BoardCords
; Output: Nothing
proc board_select
  push dx

  mov dl, [Board + bx]
  and al, 1
  shl al, sqSelect
  or al, dl
  mov [Board + bx], al

  pop dx
  ret
endp

END
