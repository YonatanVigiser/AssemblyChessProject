IDEAL
MODEL SMALL
p186
LOCALS @@

; Includes 
INCLUDE pieces.inc
INCLUDE colors.inc
INCLUDE screen.inc

DATASEG
  ; Colors
  SQUARE_COLORS db LIGTH_SQUARE_COLOR, LIGTH_SQUARE_COLOR
  SIDE_FILL db WHITE_PIECE_COLOR, BLACK_PIECE_COLOR

  ; Colors LUT (0=cleared, 1=outline, 2=filled, 3=highlight)
  COLOR_LUT db 0, db OUTLINE_COLOR, db 0, db HIGHLIGHT_COLOR
CODESEG

Piece RECORD color:1, type:PIECES_TYPE_BITS
Square RECORD color:1, highlighted:1, piece:WIDTH Piece

; Draws one board square
; Input:
;   AX = X (0-7)
;   BX = Y (0-7)
;   SI = Square Record
;   DS = Data segment
; Output: Nothing
proc draw_square
	pusha
  cld

  ; DI = Screen starting offset
  shl ax, 4
  shl bx, 4

  mul bx, 16 * SCREEN_WIDTH

  mov ax, VIDEO_SEQ
  mov es, ax

  ; Update the COLOR_LUT based on the sqaure color and piece color
  popa
  ret
endp
