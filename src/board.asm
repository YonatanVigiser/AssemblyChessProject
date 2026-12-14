IDEAL
MODEL SMALL
p186
LOCALS @@

include "pieces.inc"
include "screen.inc"
include "board.inc"

DATASEG
  label INITIAL_BOARD byte ; Represent Square record
  db 14h, 02h, 13h, 05h, 16h, 03h, 12h, 04h	; 8
  db 01h, 11h, 01h, 11h, 01h, 11h, 01h, 11h	; 7
  db 10h, 00h, 10h, 00h, 10h, 00h, 10h, 00h	; 6
  db 00h, 10h, 00h, 10h, 00h, 10h, 00h, 10h	; 5
  db 10h, 00h, 10h, 00h, 10h, 00h, 10h, 00h	; 4
  db 00h, 10h, 00h, 10h, 00h, 10h, 00h, 10h	; 3
  db 19h, 09h, 19h, 09h, 19h, 09h, 19h, 09h	; 2
  db 0Ch, 1Ah, 0Bh, 1Dh, 0Eh, 1Bh, 0Ah, 1Ch	; 1
  ;   A    B    C    D    E    F    G    H

  BOARD db 64 dup(0) ; Represent Square record, filled by board_reset

CODESEG

extrn draw_square:proc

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

; Place a piece on the board. Keeps the square color, highlight & select flags.
; Input:
;   AL = Piece Record
;   BX = BoardCords
; Output: Nothing
; Changes: AX
proc board_place_piece
  push dx
  
  and ax, MASK sqPiece
  mov dl, [Board + bx]
  and dl, (NOT MASK sqPiece) AND 0FFh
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

; Sets or clears the Highlight flag of a square
; Input:
;   AX = Highlight (boolean)
;   BX = BoardCords
; Output: Nothing
proc board_highlight
  push ax

  and al, 1
  shl al, sqHighlight
  and [byte Board + bx], (NOT MASK sqHighlight) AND 0FFh
  or [Board + bx], al

  pop ax
  ret
endp

; Sets or clears the Select flag of a square
; Input:
;   AX = Select (boolean)
;   BX = BoardCords
; Output: Nothing
proc board_select
  push ax

  and al, 1
  shl al, sqSelect
  and [byte Board + bx], (NOT MASK sqSelect) AND 0FFh
  or [Board + bx], al

  pop ax
  ret
endp

; Clears the Highlight & Select flags of all the squares
; Input: Nothing
; Output: Nothing
proc board_clear_marks
  push bx

  xor bx, bx
@@square:
  and [byte Board + bx], (NOT (MASK sqHighlight OR MASK sqSelect)) AND 0FFh
  inc bx
  cmp bx, 64
  jb @@square

  pop bx
  ret
endp

; Resets the board to the initial position (no marks)
; Input: Nothing
; Output: Nothing
proc board_reset
  push cx
  push si
  push di
  push es

  push ds
  pop es
  cld
  mov si, offset INITIAL_BOARD
  mov di, offset BOARD
  mov cx, 64
  rep movsb

  pop es
  pop di
  pop si
  pop cx
  ret
endp

END
