IDEAL
MODEL SMALL
p186
LOCALS @@

include "screen.inc"
include "actions.inc"

DATASEG
CODESEG

public board_xy_from_pixel, board_screen_draw_offset, menu_entry_from_pixel, hide_mouse, show_mouse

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
	sub ax, BOARD_DRAWING_START_X
	jb @@out_of_board
	cmp ax, SQUARE_SIZE * 8
	jae @@out_of_board
	sub bx, BOARD_DRAWING_START_Y
	jb @@out_of_board
	cmp bx, SQUARE_SIZE * 8
	jae @@out_of_board
	shr ax, 4
	shr bx, 4
  add sp, 4 ; drop saved AX/BX
  clc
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
;   AX = Menu entry (Or previous if fail)
;   BX = Previous
;   CF = Out of range
proc menu_entry_from_pixel
  push ax
  push bx
	sub ax, MENU_DRAWING_START_X
	jb @@out_of_menu
	cmp ax, MENU_SQUARE_SIZE
	jae @@out_of_menu
	sub bx, MENU_DRAWING_START_Y
	jb @@out_of_menu
	cmp bx, MENU_ENTRY_COUNT * MENU_SQUARE_SIZE
	jae @@out_of_menu
	shr bx, 4
  mov ax, bx ; Entry is determined by the Y cord
  add sp, 4 ; drop saved AX/BX 
  clc
	ret
@@out_of_menu:
  pop bx
  pop ax
  stc
  ret
endp

proc hide_mouse
    push ax
    mov ax, 2
    int 33h
    pop ax
    ret
endp

proc show_mouse
    push ax
    mov ax, 1
    int 33h
    pop ax
    ret
endp show_mouse

END
