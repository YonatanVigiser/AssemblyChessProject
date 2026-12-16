IDEAL
MODEL SMALL
p186
LOCALS @@
JUMPS

; Sidebar to the left of the board: the Undo / Redo / Restart / Exit buttons, then the promotion pieces.
; Entry i is at y = MENU_DRAWING_START_Y + i * MENU_SQUARE_SIZE, in MenuEntryAction order (see actions.inc),
; so menu_entry_from_pixel maps clicks to the same entries. Disabled entries are grayed.

include "pieces.inc"
include "actions.inc"
include "colors.inc"
include "screen.inc"
include "text.inc"
include "square.inc"
include "gstate.inc"
include "game.inc"
include "rules.inc"
include "sidebar.inc"

BUTTON_HEIGHT EQU MENU_SQUARE_SIZE - 2 ; A 1 pixel gap above and below each button
LABEL_X EQU MENU_DRAWING_START_X + 6
PROMO_ICON_X EQU MENU_DRAWING_START_X + 2
PROMO_LABEL_X EQU MENU_DRAWING_START_X + 20
LABEL_Y_OFFSET EQU (MENU_SQUARE_SIZE - CHAR_SIZE) / 2
PROMPT_ROW EQU (MENU_DRAWING_START_Y + MENU_ENTRY_COUNT * MENU_SQUARE_SIZE) / CHAR_SIZE + 1
PROMPT_COL EQU MENU_DRAWING_START_X / CHAR_SIZE + 1

DATASEG
  ; Labels, in MenuEntryAction order
  ENTRY_LABELS dw offset S_UNDO, offset S_REDO, offset S_RESTART, offset S_EXIT
               dw offset S_KNIGHT, offset S_BISHOP, offset S_ROOK, offset S_QUEEN
  S_UNDO db "U Undo", 0
  S_REDO db "Y Redo", 0
  S_RESTART db "R Restart", 0
  S_EXIT db "Esc Exit", 0
  S_KNIGHT db "K Knight", 0
  S_BISHOP db "B Bishop", 0
  S_ROOK db "O Rook", 0
  S_QUEEN db "Q Queen", 0

  ; Piece types of the promotion entries
  PROMO_TYPES db KNIGHT, BISHOP, ROOK, QUEEN

  S_PROMPT db "Promote!", 0
  S_NO_PROMPT db "        ", 0
CODESEG

; Draws the whole sidebar & the promotion prompt below it
; Input: Nothing
; Output: Nothing
proc draw_sidebar
  pusha

  xor bx, bx
@@entry:
  call draw_entry
  inc bx
  cmp bx, MENU_ENTRY_COUNT
  jb @@entry

  ; Promotion prompt
  mov si, offset S_NO_PROMPT
  cmp [UI_STATE], UI_AWAIT_PROMO
  jne @@prompt
  mov si, offset S_PROMPT
@@prompt:
  mov dh, PROMPT_ROW
  mov dl, PROMPT_COL
  mov cx, (SCREEN_BG_COLOR SHL 8) OR MESSAGE_COLOR
  call print_string

  popa
  ret
endp

; Checks if a menu entry is currently available
; Input:
;   BX = Menu entry
; Output:
;   CF = Set if enabled
proc entry_enabled
  cmp bx, MENU_REDO
  ja @@promote
  ; Undo / Redo: locked after a timeout
  cmp [GAME_STATUS], ST_TIMEOUT
  jae @@disabled
  cmp bx, MENU_UNDO
  jne @@redo
  call state_can_undo
  ret
@@redo:
  call state_can_redo
  ret
@@disabled:
  clc
  ret
@@promote:
  cmp bx, MENU_PROMOTE_KNIGHT
  jb @@always
  cmp [UI_STATE], UI_AWAIT_PROMO
  je @@always
  clc
  ret
@@always:
  stc
  ret
endp

; Draws one sidebar entry
; Input:
;   BX = Menu entry
; Output: Nothing
proc draw_entry
  pusha
  push es

  ; DI = Enabled (boolean)
  xor di, di
  call entry_enabled
  adc di, 0

  ; BP = Entry top Y
  mov bp, bx
  shl bp, 4 ; * MENU_SQUARE_SIZE
  add bp, MENU_DRAWING_START_Y

  ; SI = Background color, DX = Text color
  mov si, BUTTON_DISABLED_BG_COLOR
  mov dx, BUTTON_DISABLED_TEXT_COLOR
  test di, di
  jz @@colors_set
  mov si, BUTTON_BG_COLOR
  mov dx, BUTTON_TEXT_COLOR
@@colors_set:

  ; Label string
  push bx
  shl bx, 1
  mov ax, [ENTRY_LABELS + bx]
  pop bx
  push ax ; Label

  cmp bx, MENU_PROMOTE_KNIGHT
  jae @@promotion

@@button:
  push bx
  push dx
  mov ax, MENU_DRAWING_START_X
  lea bx, [bp + 1]
  mov cx, MENU_WIDTH
  mov dx, BUTTON_HEIGHT
  call fill_rect
  pop dx
  pop bx
  mov ax, LABEL_X
  jmp @@label

@@promotion:
  ; Full height background, so the pieces form one panel
  push bx
  push dx
  mov ax, MENU_DRAWING_START_X
  mov bx, bp
  mov cx, MENU_WIDTH
  mov dx, MENU_SQUARE_SIZE
  call fill_rect
  pop dx
  pop bx

  ; Piece icon in the color of the side to move
  push bx
  push dx
  mov al, [PROMO_TYPES + bx - MENU_PROMOTE_KNIGHT]
  mov ah, [WHITE_TURN]
  shl ah, pcColor
  or al, ah
  push ax
  mov ax, PROMO_ICON_X
  mov bx, bp
  call pixel_draw_offset ; ES:DI
  pop ax
  mov bx, si ; BL = Background
  mov bh, 1  ; Dimmed
  cmp si, BUTTON_BG_COLOR
  jne @@icon
  xor bh, bh
@@icon:
  call draw_piece_icon
  pop dx
  pop bx
  mov ax, PROMO_LABEL_X

@@label:
  ; AX = X, label Y = entry top + offset
  lea bx, [bp + LABEL_Y_OFFSET]
  mov cl, dl
  mov ch, TRANSPARENT_COLOR
  pop si ; Label
  call print_string_px

  pop es
  popa
  ret
endp

END
