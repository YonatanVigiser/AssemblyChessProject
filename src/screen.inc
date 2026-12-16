VIDEO_MODE EQU 13h
VIDEO_SEG EQU 0A000h
SCREEN_WIDTH EQU 320
SCREEN_HIGTH EQU 200

SQUARE_SIZE EQU 16
MENU_SQUARE_SIZE EQU 16

BOARD_DRAWING_START_X EQU 96
BOARD_DRAWING_START_Y EQU 36

; Sidebar menu: MENU_ENTRY_COUNT entries of MENU_SQUARE_SIZE height, aligned with the board
MENU_DRAWING_START_X EQU 4
MENU_DRAWING_START_Y EQU BOARD_DRAWING_START_Y
MENU_WIDTH EQU 85 ; Leaves room for the rank numbers between the sidebar and the board

; BIOS 8x8 font text grid (40 x 25)
CHAR_SIZE EQU 8

CODESEG
global board_xy_from_pixel:proc, board_screen_draw_offset:proc, menu_entry_from_pixel:proc, hide_mouse:proc, show_mouse:proc
global pixel_draw_offset:proc
