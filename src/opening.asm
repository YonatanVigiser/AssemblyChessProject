IDEAL
MODEL SMALL
p186
LOCALS @@
JUMPS

; Opening screen: the title and the time control selection (keys 0-4 or a mouse click, Esc quits).

include "pieces.inc"
include "colors.inc"
include "screen.inc"
include "text.inc"
include "square.inc"
include "input.inc"
include "timer.inc"
include "opening.inc"

ESC_SCANCODE EQU 01h

TITLE_ROW EQU 3
TITLE_COL EQU 13 ; "ASSEMBLY CHESS" is 14 chars, centered in 40
TITLE_ICON_Y EQU (TITLE_ROW * CHAR_SIZE - 4)
WHITE_KING_ICON_X EQU (TITLE_COL * CHAR_SIZE - 24)
BLACK_KING_ICON_X EQU ((TITLE_COL + 14) * CHAR_SIZE + 8)
PROMPT_ROW EQU 7
PROMPT_COL EQU 10 ; "Select time control:" is 20 chars
HINT_ROW EQU 22
HINT_COL EQU 5 ; "Press a key or click a button" is 29 chars

; Buttons: one per time control, then Quit
BUTTON_COUNT EQU (TIME_CONTROL_COUNT + 1)
BUTTON_X EQU 100
BUTTON_Y EQU 72
BUTTON_WIDTH EQU 120
BUTTON_HEIGHT EQU 14
BUTTON_STEP EQU 16
BUTTON_LABEL_X_OFFSET EQU 8
BUTTON_LABEL_Y_OFFSET EQU 3

DATASEG
  S_TITLE db "ASSEMBLY CHESS", 0
  S_PROMPT db "Select time control:", 0
  S_HINT db "Press a key or click a button", 0
  BUTTON_LABELS dw offset S_NO_TIMER, offset S_1_MIN, offset S_3_MIN, offset S_5_MIN, offset S_10_MIN, offset S_QUIT
  S_NO_TIMER db "0  No timer", 0
  S_1_MIN db "1  1 minute", 0
  S_3_MIN db "2  3 minutes", 0
  S_5_MIN db "3  5 minutes", 0
  S_10_MIN db "4  10 minutes", 0
  S_QUIT db "Esc  Quit", 0
CODESEG

; Shows the opening screen until the player picks a time control or quits
; Input: Nothing
; Output:
;   AL = Time control index (TimeControl enum)
;   CF = Set if the player chose to quit
proc opening_run
  push bx
  push cx
  push dx

  call draw_opening

@@poll:
  call poll_raw_input
  cmp bx, RAW_KEY
  je @@key
  cmp bx, RAW_CLICK
  jne @@poll

  ; Click: AX = Button
  mov ax, cx
  mov bx, dx
  call button_from_pixel
  jc @@poll
  jmp @@chosen

@@key:
  cmp ah, ESC_SCANCODE
  je @@quit
  sub al, '0'
  cmp al, TIME_CONTROL_COUNT
  jae @@poll
  xor ah, ah

@@chosen:
  cmp ax, TIME_CONTROL_COUNT
  jae @@quit ; The Quit button
  clc
  jmp @@done
@@quit:
  stc
@@done:
  pop dx
  pop cx
  pop bx
  ret
endp

; Converts a pixel to an opening screen button
; Input:
;   AX = Pixel X
;   BX = Pixel Y
; Output:
;   AX = Button (time control index, or TIME_CONTROL_COUNT for Quit)
;   CF = Set if not on a button
proc button_from_pixel
  push bx
  push dx

  cmp ax, BUTTON_X
  jb @@miss
  cmp ax, BUTTON_X + BUTTON_WIDTH
  jae @@miss
  sub bx, BUTTON_Y
  jb @@miss
  mov ax, bx
  mov bl, BUTTON_STEP
  div bl ; AL = Button, AH = Y within the step
  cmp ah, BUTTON_HEIGHT
  jae @@miss ; In the gap between buttons
  xor ah, ah
  cmp ax, BUTTON_COUNT
  jae @@miss
  clc
  jmp @@done
@@miss:
  stc
@@done:
  pop dx
  pop bx
  ret
endp

; Draws the opening screen
; Input: Nothing
; Output: Nothing
proc draw_opening
  pusha
  push es

  mov al, SCREEN_BG_COLOR
  call clear_screen

  ; Title between two kings
  mov dh, TITLE_ROW
  mov dl, TITLE_COL
  mov cx, (SCREEN_BG_COLOR SHL 8) OR MESSAGE_COLOR
  mov si, offset S_TITLE
  call print_string

  mov ax, WHITE_KING_ICON_X
  mov bx, TITLE_ICON_Y
  call pixel_draw_offset
  mov al, (1 SHL pcColor) OR KING
  mov bx, SCREEN_BG_COLOR ; BH = 0: not dimmed
  call draw_piece_icon
  mov ax, BLACK_KING_ICON_X
  mov bx, TITLE_ICON_Y
  call pixel_draw_offset
  mov al, KING
  mov bx, SCREEN_BG_COLOR
  call draw_piece_icon

  mov dh, PROMPT_ROW
  mov dl, PROMPT_COL
  mov cx, (SCREEN_BG_COLOR SHL 8) OR TEXT_COLOR
  mov si, offset S_PROMPT
  call print_string

  ; Buttons
  xor di, di ; DI = Button index * 2
  mov bx, BUTTON_Y
@@button:
  mov ax, BUTTON_X
  mov cx, BUTTON_WIDTH
  mov dx, BUTTON_HEIGHT
  mov si, BUTTON_BG_COLOR
  call fill_rect
  push bx
  add ax, BUTTON_LABEL_X_OFFSET
  add bx, BUTTON_LABEL_Y_OFFSET
  mov cx, (TRANSPARENT_COLOR SHL 8) OR BUTTON_TEXT_COLOR
  mov si, [BUTTON_LABELS + di]
  call print_string_px
  pop bx
  add bx, BUTTON_STEP
  add di, 2
  cmp di, BUTTON_COUNT * 2
  jb @@button

  mov dh, HINT_ROW
  mov dl, HINT_COL
  mov cx, (SCREEN_BG_COLOR SHL 8) OR INACTIVE_CLOCK_COLOR
  mov si, offset S_HINT
  call print_string

  pop es
  popa
  ret
endp

END
