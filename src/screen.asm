IDEAL
MODEL SMALL
p186
LOCALS @@

include "screen.inc"

DATASEG
CODESEG

public board_xy_from_pixel, board_screen_draw_offset, menu_entry_from_pixel

; Returns the draw framebuffer offset from board XY
; Input:
;   AX = X (0-7)
;   BX = Y (0-7)
; Output:
;   ES:DI = Board drawing framebuffer offset
proc board_screen_draw_offset
  push ax
  push dx

  ; DI = Screen starting offset
  mov di, ax
  shl di, 4 ; col * 16
  mov ax, bx
  mov dx, SQUARE_SIZE * SCREEN_WIDTH ; row * 16 * SCREEN_WIDTH
  mul dx ; AX = AX * DX
  add di, ax
  add di, BOARD_DRAWING_START_X + SCREEN_WIDTH * BOARD_DRAWING_START_Y

  ; ES = Screen Segment
  mov ax, VIDEO_SEG
  mov es, ax

  pop dx
  pop ax
  ret
endp

; Calculates the board XY cords from pixel XY cords
; Input:
; 	AX = Pixel X
; 	BX = Pixel Y
; Output:
; 	AX = Board X (0-7) - Or previous if fails
; 	BX = Board Y (0-7) - Or previous if fails
;   CF = Out of range
proc board_xy_from_pixel
  push ax
  push bx
  clc
	sub ax, BOARD_DRAWING_START_X
	jo @@out_of_board
	cmp ax, BOARD_DRAWING_START_X + 16 * SQUARE_SIZE * 8
	jge @@out_of_board
	sub bx, BOARD_DRAWING_START_Y
	jo @@out_of_board
	cmp bx, BOARD_DRAWING_START_Y + 16 * SQUARE_SIZE * 8
	jge @@out_of_board
	shr ax, 4
	shr bx, 4
	ret
@@out_of_board:
  stc
  pop bx
  pop ax
	ret
endp

; Calculates the menu entry from pixel XY cords
; Input:
;   AX = Pixel X
;   BX = Pixel Y
; Output:
;   AX = Menu entry
;   CF = Out of range
proc menu_entry_from_pixel
  clc
	sub ax, MENU_DRAWING_START_X
	jo @@out_of_menu
	cmp ax, MENU_DRAWING_START_X + 16 * SQUARE_SIZE * 8
	jge @@out_of_menu
	sub bx, MENU_DRAWING_START_Y
	jo @@out_of_menu
	cmp bx, MENU_DRAWING_START_Y + 16 * SQUARE_SIZE * 8
	jge @@out_of_menu
	shr bx, 4
  mov ax, bx ; Entry is determined by the Y cord
	ret
@@out_of_menu:
  stc
  ret
endp

END
