IDEAL
MODEL SMALL
p186
LOCALS @@

; Includes 
include "pieces.inc"
include "colors.inc"
include "screen.inc"

DATASEG
  ; Bitmaps
  include "piecebmp.inc"

  ; Colors (index 0 = dark/black, 1 = light/white)
  SQUARE_COLORS db DARK_SQUARE_COLOR, LIGHT_SQUARE_COLOR
  SIDE_FILL db BLACK_PIECE_FILL_COLOR, WHITE_PIECE_FILL_COLOR
  SIDE_OUTLINE db BLACK_PIECE_OUTLINE_COLOR, WHITE_PIECE_OUTLINE_COLOR

  ; Colors LUT (0=cleared, 1=outline, 2=filled)
  COLOR_LUT db 3 dup(0)
CODESEG

public draw_square

; Draws one board square
; Input:
;   ES:DI = Screen draw offset
;   SI = Square Record
; Output: Nothing
proc draw_square
	pusha
  cld

  ; DX = Square
  mov dx, si

  ; Change SQUARE_COLORS in COLOR_LUT
  mov bx, dx
  and bx, MASK sqColor
  mov cl, sqColor
  shr bx, cl
  mov al, [SQUARE_COLORS + bx]
  mov [COLOR_LUT], al

  ; AX = Piece
  mov ax, si
  and ax, MASK sqPiece
  mov cl, sqPiece
  shr ax, cl

@@fill:
  mov bx, ax
  and bx, MASK pcColor
  mov cl, pcColor
  shr bx, cl
  mov cl, [SIDE_OUTLINE + bx]
  mov [COLOR_LUT + 1], cl
  mov cl, [SIDE_FILL + bx]
  mov [COLOR_LUT + 2], cl

  ; SI = piece bitmap
  and ax, MASK pcType
  mov cl, pcType
  shr ax, cl
  shl ax, 8 ; type * 256
  add ax, offset PIECES_BMP
  mov si, ax

  ; Paint background + piece
  push di
  mov bx, offset COLOR_LUT ; For xlat
  mov cx, SQUARE_SIZE
@@row:
  push cx
  mov cx, SQUARE_SIZE
@@pixel:
  lodsb ; AL = 0/1/2
  xlat  ; AL = COLOR_LUT[AL]
  stosb ; Store AL
  loop @@pixel
  add di, SCREEN_WIDTH - SQUARE_SIZE
  pop cx
  loop @@row
  pop di

@@highlight:
  push dx
  and dx, MASK sqHighlight
  test dx, dx
  pop dx
  push dx ; Save dx
  jz @@select
  mov si, offset HIGHLIGHT_BMP
  mov cx, SQUARE_SIZE
@@hrow:
  push cx
  mov cx, SQUARE_SIZE
@@hpixel:
  lodsb ; AL = 0/3
  test al, al
  jz @@hskip
  mov al, HIGHLIGHT_COLOR
  mov [byte es:di], al
@@hskip:
  inc di
  loop @@hpixel
  add di, SCREEN_WIDTH - SQUARE_SIZE
  pop cx
  loop @@hrow

@@select:
  pop dx ; Restore dx
  and dx, MASK sqSelect
  test dx, dx
  jz @@done
  mov si, offset SELECT_BMP
  mov cx, SQUARE_SIZE
@@srow:
  push cx
  mov cx, SQUARE_SIZE
@@spixel:
  lodsb ; AL = 0/3
  test al, al
  jz @@sskip
  mov al, SELECT_COLOR
  mov [byte es:di], al
@@sskip:
  inc di
  loop @@spixel
  add di, SCREEN_WIDTH - SQUARE_SIZE
  pop cx
  loop @@srow

@@done:
  popa
  ret
endp

END
