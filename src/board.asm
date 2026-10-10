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

public draw_board, board_place_piece, board_get_piece, board_highlight

; Draws the board
; Input: Nothing
; Output: Nothing
proc draw_board
  pusha
  xor di, di ; DI = board index (0-63)
  xor dx, dx ; DX = row
@@row:
  xor cx, cx ; CX = column
@@col:
  mov al, [Board + di]
  xor ah, ah
  mov si, ax ; SI = Square record
  mov ax, cx ; AX = column
  mov bx, dx ; BX = row
  call draw_square
  inc di
  inc cx
  cmp cx, 8
  jb @@col
  inc dx
  cmp dx, 8
  jb @@row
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

END
