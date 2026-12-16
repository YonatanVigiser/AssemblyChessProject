IDEAL
MODEL SMALL
p186
LOCALS @@
JUMPS

; Drawing of 16x16 bitmaps: board squares (background, piece, highlight & select overlays)
; and piece icons.

; Includes
include "pieces.inc"
include "colors.inc"
include "screen.inc"
include "square.inc"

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

; Draws one board square
; Input:
;   ES:DI = Screen draw offset
;   SI = Square Record
;   CL = Background color (0FFh = by the square color)
; Output: Nothing
proc draw_square
  pusha

  ; DX = Square
  mov dx, si

  ; BL = Background color
  mov bl, cl
  cmp bl, 0FFh
  jne @@piece
  mov bx, dx
  and bx, MASK sqColor
  mov cl, sqColor
  shr bx, cl
  mov bl, [SQUARE_COLORS + bx]
@@piece:

  ; AL = Piece
  mov ax, dx
  and ax, MASK sqPiece
  mov cl, sqPiece
  shr ax, cl

  ; Paint background + piece
  xor bh, bh ; Not dimmed
  call piece_icon

@@highlight:
  test dx, MASK sqHighlight
  jz @@select
  mov si, offset HIGHLIGHT_BMP
  mov al, HIGHLIGHT_COLOR
  call draw_overlay16

@@select:
  test dx, MASK sqSelect
  jz @@done
  mov si, offset SELECT_BMP
  mov al, SELECT_COLOR
  call draw_overlay16

@@done:
  popa
  ret
endp

; Draws a piece icon (16x16) with a background color. Hides the mouse while drawing.
; Input:
;   ES:DI = Screen draw offset
;   AL = Piece Record (EMPTY_PIECE draws just the background)
;   BL = Background color
;   BH = Dimmed (boolean) - draw the piece in disabled (gray) colors
; Output: Nothing
proc draw_piece_icon
  call hide_mouse
  call piece_icon
  call show_mouse
  ret
endp

; draw_piece_icon without hiding the mouse
; Input & Output: same as draw_piece_icon
proc piece_icon
  pusha

  mov [COLOR_LUT], bl
  xor ah, ah

  test bh, bh
  jz @@side_colors
  mov [COLOR_LUT + 1], DISABLED_OUTLINE_COLOR
  mov [COLOR_LUT + 2], DISABLED_FILL_COLOR
  jmp @@bitmap

@@side_colors:
  mov bx, ax
  and bx, MASK pcColor
  mov cl, pcColor
  shr bx, cl
  mov cl, [SIDE_OUTLINE + bx]
  mov [COLOR_LUT + 1], cl
  mov cl, [SIDE_FILL + bx]
  mov [COLOR_LUT + 2], cl

@@bitmap:
  ; SI = piece bitmap
  and ax, MASK pcType
  mov cl, pcType
  shr ax, cl
  shl ax, 8 ; type * 256
  add ax, offset PIECES_BMP
  mov si, ax
  call draw_bitmap16

  popa
  ret
endp

; Draws a 16x16 bitmap of COLOR_LUT indices (0-2)
; Input:
;   ES:DI = Screen draw offset
;   SI = Bitmap
; Output: Nothing
proc draw_bitmap16
  pusha
  cld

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

  popa
  ret
endp

; Draws a 16x16 overlay bitmap: non zero pixels are painted with a single color
; Input:
;   ES:DI = Screen draw offset
;   SI = Bitmap
;   AL = Color
; Output: Nothing
proc draw_overlay16
  pusha
  cld

  mov cx, SQUARE_SIZE
@@row:
  push cx
  mov cx, SQUARE_SIZE
@@pixel:
  mov ah, [si]
  inc si
  test ah, ah
  jz @@skip
  mov [byte es:di], al
@@skip:
  inc di
  loop @@pixel
  add di, SCREEN_WIDTH - SQUARE_SIZE
  pop cx
  loop @@row

  popa
  ret
endp

END
