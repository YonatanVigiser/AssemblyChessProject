IDEAL
MODEL SMALL
p186
LOCALS @@

; Includes 
INCLUDE "pieces.inc"
INCLUDE "colors.inc"
INCLUDE "screen.inc"

DATASEG
  ; Bitmaps
  label PIECES_BMP byte
  label EMPTY_BMP byte
    db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0

  label PAWN_BMP byte
	db 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0
	db 0, 0, 0, 0, 1, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0
	db 0, 0, 0, 1, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0
	db 0, 0, 0, 1, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0
	db 0, 0, 0, 1, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0
	db 0, 0, 0, 0, 1, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0
	db 0, 0, 0, 0, 0, 1, 2, 2, 2, 1, 0, 0, 0, 0, 0, 0
	db 0, 0, 0, 0, 1, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0
	db 0, 0, 0, 1, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0
	db 0, 0, 0, 0, 1, 1, 2, 2, 2, 1, 1, 0, 0, 0, 0, 0
	db 0, 0, 0, 0, 0, 1, 2, 2, 2, 1, 0, 0, 0, 0, 0, 0
	db 0, 0, 0, 1, 1, 2, 2, 2, 2, 2, 1, 1, 0, 0, 0, 0
	db 0, 0, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0
	db 0, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0
	db 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0
	db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0

  label KNIGHT_BMP byte
	db 0, 0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0
	db 0, 0, 0, 0, 0, 1, 2, 2, 2, 1, 0, 0, 0, 0, 0, 0
	db 0, 0, 0, 0, 1, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0
	db 0, 0, 0, 1, 2, 2, 1, 2, 2, 2, 2, 1, 0, 0, 0, 0
	db 0, 0, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0
	db 0, 1, 2, 2, 2, 2, 1, 2, 2, 2, 2, 2, 1, 0, 0, 0
	db 0, 1, 2, 2, 1, 1, 0, 1, 2, 2, 2, 2, 1, 0, 0, 0
	db 0, 0, 1, 1, 0, 0, 0, 1, 2, 2, 2, 2, 1, 0, 0, 0
	db 0, 0, 0, 0, 0, 0, 1, 2, 2, 2, 2, 2, 1, 0, 0, 0
	db 0, 0, 0, 0, 0, 1, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0
	db 0, 0, 0, 0, 1, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0
	db 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0
	db 0, 0, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0
	db 0, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0
	db 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0
	db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0

  label BISHOP_BMP byte
	db 0, 0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0
	db 0, 0, 0, 0, 0, 1, 2, 2, 2, 1, 0, 0, 0, 0, 0, 0
	db 0, 0, 0, 0, 0, 1, 2, 2, 2, 1, 0, 0, 0, 0, 0, 0
	db 0, 0, 0, 0, 1, 2, 2, 2, 2, 1, 1, 0, 0, 0, 0, 0
	db 0, 0, 0, 1, 2, 2, 2, 2, 1, 1, 2, 1, 0, 0, 0, 0
	db 0, 0, 0, 1, 2, 2, 2, 2, 1, 2, 2, 1, 0, 0, 0, 0
	db 0, 0, 0, 1, 2, 2, 2, 1, 1, 2, 2, 1, 0, 0, 0, 0
	db 0, 0, 0, 1, 2, 2, 2, 1, 2, 2, 2, 1, 0, 0, 0, 0
	db 0, 0, 0, 1, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0
	db 0, 0, 0, 0, 1, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0
	db 0, 0, 0, 0, 0, 1, 2, 2, 2, 1, 0, 0, 0, 0, 0, 0
	db 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0
	db 0, 0, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0
	db 0, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0
	db 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0
	db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0

  label ROOK_BMP byte
	db 0, 0, 1, 1, 0, 0, 1, 1, 1, 0, 0, 1, 1, 0, 0, 0
	db 0, 1, 2, 2, 1, 1, 2, 2, 2, 1, 1, 2, 2, 1, 0, 0
	db 0, 1, 2, 2, 1, 1, 2, 2, 2, 1, 1, 2, 2, 1, 0, 0
	db 0, 0, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0
	db 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0
	db 0, 0, 0, 0, 1, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0
	db 0, 0, 0, 0, 1, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0
	db 0, 0, 0, 0, 1, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0
	db 0, 0, 0, 0, 1, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0
	db 0, 0, 0, 0, 1, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0
	db 0, 0, 0, 0, 1, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0
	db 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0
	db 0, 0, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0
	db 0, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0
	db 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0
	db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0

  label QUEEN_BMP byte
	db 0, 0, 0, 0, 1, 1, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0
	db 0, 0, 0, 1, 2, 2, 1, 0, 1, 2, 2, 1, 0, 0, 0, 0
	db 0, 0, 0, 1, 2, 2, 1, 0, 1, 2, 2, 1, 0, 0, 0, 0
	db 0, 1, 1, 0, 1, 2, 1, 0, 1, 2, 1, 0, 1, 1, 0, 0
	db 1, 2, 2, 1, 1, 2, 1, 0, 1, 2, 1, 1, 2, 2, 1, 0
	db 1, 2, 2, 1, 1, 2, 2, 1, 2, 2, 1, 1, 2, 2, 1, 0
	db 0, 1, 2, 2, 1, 1, 2, 1, 2, 1, 1, 2, 2, 1, 0, 0
	db 0, 0, 1, 2, 2, 1, 2, 1, 2, 1, 2, 2, 1, 0, 0, 0
	db 0, 0, 0, 1, 2, 1, 2, 1, 2, 1, 2, 1, 0, 0, 0, 0
	db 0, 0, 0, 1, 2, 2, 2, 1, 2, 2, 2, 1, 0, 0, 0, 0
	db 0, 0, 0, 0, 1, 2, 1, 1, 1, 2, 1, 0, 0, 0, 0, 0
	db 0, 0, 0, 1, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0
	db 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0
	db 0, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0
	db 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0
	db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0

  label KING_BMP byte
	db 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0
	db 0, 0, 0, 0, 0, 0, 1, 2, 1, 0, 0, 0, 0, 0, 0, 0
	db 0, 0, 0, 0, 1, 1, 2, 2, 2, 1, 1, 0, 0, 0, 0, 0
	db 0, 0, 0, 1, 2, 2, 1, 2, 1, 2, 2, 1, 0, 0, 0, 0
	db 0, 0, 1, 2, 2, 1, 1, 1, 1, 1, 2, 2, 1, 0, 0, 0
	db 0, 1, 2, 2, 1, 0, 1, 2, 1, 0, 1, 2, 2, 1, 0, 0
	db 0, 1, 2, 2, 1, 0, 1, 2, 1, 0, 1, 2, 2, 1, 0, 0
	db 0, 1, 2, 2, 1, 0, 1, 2, 1, 0, 1, 2, 2, 1, 0, 0
	db 0, 1, 2, 2, 1, 0, 1, 2, 1, 0, 1, 2, 2, 1, 0, 0
	db 0, 0, 1, 2, 2, 1, 1, 2, 1, 1, 2, 2, 1, 0, 0, 0
	db 0, 0, 0, 1, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0
	db 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0
	db 0, 0, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0
	db 0, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0
	db 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0
	db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0

  label HIGHLIGHT_BMP byte
	db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db 0, 0, 0, 0, 0, 0, 3, 3, 3, 0, 0, 0, 0, 0, 0, 0
	db 0, 0, 0, 0, 0, 3, 3, 3, 3, 3, 0, 0, 0, 0, 0, 0
	db 0, 0, 0, 0, 3, 3, 3, 3, 3, 3, 3, 0, 0, 0, 0, 0
	db 0, 0, 0, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0, 0, 0, 0
	db 0, 0, 0, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0, 0, 0, 0
	db 0, 0, 0, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0, 0, 0, 0
	db 0, 0, 0, 0, 3, 3, 3, 3, 3, 3, 3, 0, 0, 0, 0, 0
	db 0, 0, 0, 0, 0, 3, 3, 3, 3, 3, 0, 0, 0, 0, 0, 0
	db 0, 0, 0, 0, 0, 0, 3, 3, 3, 0, 0, 0, 0, 0, 0, 0
	db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0

  ; Colors
  SQUARE_COLORS db LIGHT_SQUARE_COLOR, DARK_SQUARE_COLOR
  SIDE_FILL db WHITE_PIECE_FILL_COLOR, BLACK_PIECE_FILL_COLOR
  SIDE_OUTLINE db WHITE_PIECE_OUTLINE_COLOR, BLACK_PIECE_OUTLINE_COLOR

  ; Colors LUT (0=cleared, 1=outline, 2=filled)
  COLOR_LUT db 3 dup(0)
CODESEG

SQUARE_SIZE EQU 16

public draw_square, xy_from_pixel

; Draws one board square
; Input:
;   AX = X (0-7)
;   BX = Y (0-7)
;   SI = Square Record
; Output: Nothing
proc draw_square
	pusha
  cld

  ; DI = Screen starting offset, ES: Screen Segment
  mov di, ax
  shl di, 4 ; col * 16
  mov ax, bx
  mov dx, SQUARE_SIZE * SCREEN_WIDTH ; row * 16 * SCREEN_WIDTH
  mul dx ; AX = AX * DX
  add di, ax
  add di, BOARD_DRAWING_START_X + SCREEN_WIDTH * BOARD_DRAWING_START_Y

  mov ax, VIDEO_SEG
  mov es, ax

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

  ; Change SIDE_FILL & SIDE_OUTLINE in COLOR_LUT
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

  ; DX = highlight
  and dx, MASK sqHighlight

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

  test dx, dx
  jz @@done
  mov si, offset HIGHLIGHT_BMP
  mov cx, SQUARE_SIZE
@@hrow:
  push cx
  mov cx, SQUARE_SIZE
@@hpixel:
  lodsb ; AL = 0/3
  test al, al
  jz @@skip
  mov al, HIGHLIGHT_COLOR
  mov [byte es:di], al
@@skip:
  inc di
  loop @@hpixel
  add di, SCREEN_WIDTH - SQUARE_SIZE
  pop cx
  loop @@hrow

@@done:
  popa
  ret
endp

; Calculates the board XY cords from pixel XY cords
; Input:
; 	AX = Pixel X
; 	BX = Pixel Y
; Output:
; 	AX = Board X (0-7) (-1 if out of board)
; 	BX = Board Y (0-7) (-1 if out of board)
proc xy_from_pixel
	sub ax, BOARD_DRAWING_START_X
	jo @@out_of_board
	cmp ax, BOARD_DRAWING_START_X + 16 * SQUARE_SIZE * 8
	jge @@out_of_board
	sub bx, BOARD_DRAWING_START_Y
	jo @@out_of_board
	cmp bx, BOARD_DRAWING_START_Y + 16 * SQUARE_SIZE * 8
	jge @@out_of_board
@@ok:
	shr ax, 4
	shr bx, 4
	ret
@@out_of_board:
	mov ax, -1
	mov bx, -1
	ret
endp

END
