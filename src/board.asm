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
;   AX = X (0-7)
;   BX = Y (0-7)
;   SI = Piece Record
; Output: Nothing
proc board_place_piece
  push di
  push ax
  push bx

  ; DI = board offset
  mov di, ax
  shl bx, 3
  add di, bx
  
  ; BL = Square Record
  mov bx, si
  and bx, MASK sqPiece
  mov al, [Board + di]
  and al, MASK sqColor
  or bl, al
  
  ; Write
  mov [Board + di], bl

  pop bx
  pop ax
  pop di
  ret
endp

; Returns the Piece Record from the board
; Input:
;   AX = X (0-7)
;   BX = Y (0-7)
; Output:
;   AL = Piece Record
proc board_get_piece
  push bx

  shl bx, 3
  add bx, ax
  mov al, [Board + bx]
  and al, MASK sqPiece
  shr al, sqPiece

  pop bx
  ret
endp

; Sets the Highlight flag of a square
; Input:
;   AX = X (0-7)
;   BX = Y (0-7)
;   DX = Highlight (boolean)
; Output: Nothing
proc board_highlight
  push dx
  push bx
  push ax

  shl bx, 3
  add bx, ax
  mov al, [Board + bx]
  shl dl, sqHighlight
  or al, dl
  mov [Board + bx], al

  pop ax
  pop bx
  pop dx
  ret
endp

; Sets the Select flag of a square
; Input:
;   AX = X (0-7)
;   BX = Y (0-7)
;   DX = Select (boolean)
; Output: Nothing
proc board_select
  push dx
  push bx
  push ax

  shl bx, 3
  add bx, ax
  mov al, [Board + bx]
  shl dl, sqSelect
  or al, dl
  mov [Board + bx], al

  pop ax
  pop bx
  pop dx
  ret
endp

END
