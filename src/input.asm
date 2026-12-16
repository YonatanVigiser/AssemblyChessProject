IDEAL
MODEL SMALL
p186
LOCALS @@
JUMPS

; Input: polls the keyboard and the mouse, and turns them into actions (a board square or a menu entry).
; Squares can be typed as a file letter then a rank digit (e.g. e2).

include "actions.inc"
include "cords.inc"
include "input.inc"

DATASEG
  KEYBOARD_PREV_X_CORD db 0FFh

  ; When set, menu hotkeys are checked before square keys, so B selects the bishop promotion
  ; instead of the B file. Set by the game while waiting for a promotion selection.
  INPUT_PROMOTION_MODE db 0

  ; Scancodes of the menu hotkeys, in MenuEntryAction order
  MENU_SCANCODES_LUT db 16h, 15h, 13h, 01h, 25h, 30h, 18h, 10h ; U, Y, R, Esc, K, B, O, Q
CODESEG

extrn board_xy_from_pixel:proc
extrn menu_entry_from_pixel:proc

; Polls the next raw input: a key press, or a left mouse button click
; Input: Nothing
; Output:
;   BX = RawInputKind (RAW_NONE / RAW_KEY / RAW_CLICK)
;   AX = Key (AL = ASCII, AH = Scancode) - for RAW_KEY
;   CX = Pixel X (0-319), DX = Pixel Y (0-199) - for RAW_CLICK
proc poll_raw_input
@@keyboard:
  ; Peek next key in buffer
  mov ah, 1
  int 16h
  jz @@mouse
  ; Clear the next key in buffer
  mov ah, 0
  int 16h
  mov bx, RAW_KEY
  ret
@@mouse:
  push ax
  mov ax, 5 ; get button press info
  xor bx, bx ; BX = 0: left button
  int 33h ; BX = press count since last call, CX/DX = position at last press
  pop ax
  test bx, bx
  jz @@none ; no new press
  shr cx, 1 ; Divide X cord by 2 - in 13h graphics mode the returned pixel is 0-639 instead of 0-319
  mov bx, RAW_CLICK
  ret
@@none:
  mov bx, RAW_NONE
  ret
endp

; Converts a key scancode to a menu entry
; Input:
;   AH = Scancode
; Output:
;   AX = Menu entry (Or previous if fail)
;   CF = Not a menu hotkey
proc menu_entry_from_scancode
  push cx
  push di
  push es

  cld
  mov cx, ds
  mov es, cx
  mov di, offset MENU_SCANCODES_LUT
  mov cx, MENU_ENTRY_COUNT
  push ax
  mov al, ah ; To compare the scancode
  repne scasb
  pop ax
  jne @@not_menu
  mov ax, MENU_ENTRY_COUNT - 1
  sub ax, cx
  clc
  jmp @@done
@@not_menu:
  stc
@@done:
  pop es
  pop di
  pop cx
  ret
endp

; Polls the next action. Return NOTHING_ACTION if there is no current action
; Input: Nothing
; Output:
;   AX = Action Record
proc poll_next_action
  push bx
  push cx
  push dx
  push di
  push es

  call poll_raw_input
  cmp bx, RAW_KEY
  je @@key
  cmp bx, RAW_CLICK
  je @@mouse
  jmp @@no_action

@@key:
  ; While waiting for a promotion, menu hotkeys win over square keys (B = bishop, not the B file)
  cmp [INPUT_PROMOTION_MODE], 0
  je @@select_square_key
  call menu_entry_from_scancode
  jnc @@menu_key
@@select_square_key:
@@test_first_square_key:
  ; Upper case letter (A - H)
  sub al, 41h
  cmp al, 8
  jb @@select_first_square_key
  ; Lower case letter (a - h)
  sub al, 20h
  cmp al, 8
  jb @@select_first_square_key
  ; Test second square key
  mov bl, [KEYBOARD_PREV_X_CORD]
  cmp bl, 0FFh
  jne @@test_second_square_key
  jmp @@convert_scancode_to_menu_entry
@@test_second_square_key:
  ; Digit (1 - 8)
  add al, 30h
  cmp al, 8
  jb @@select_second_square_key
  jmp @@convert_scancode_to_menu_entry
@@select_first_square_key:
  mov [KEYBOARD_PREV_X_CORD], al
  jmp @@no_action
@@select_second_square_key:
  xor al, 7 ; flip Y
  shl al, bcY
  shl bl, bcX
  or al, bl
  xor ah, ah
  or ax, (SELECT_SQUARE_ACTION SHL acType)
  mov [KEYBOARD_PREV_X_CORD], 0FFh
  jmp @@exit
@@convert_scancode_to_menu_entry:
  call menu_entry_from_scancode
  jc @@no_action
@@menu_key:
  mov [KEYBOARD_PREV_X_CORD], 0FFh
  or ax, (SELECT_MENU_ACTION SHL acType)
  jmp @@exit
@@mouse:
  mov [KEYBOARD_PREV_X_CORD], 0FFh
  mov ax, cx
  mov bx, dx
@@mouse_square_selection:
  call board_xy_from_pixel
  jc @@mouse_menu_selection
  shl bx, 3
  or ax, bx
  or ax, (SELECT_SQUARE_ACTION SHL acType)
  jmp @@exit
@@mouse_menu_selection:
  call menu_entry_from_pixel
  jc @@no_action
  or ax, (SELECT_MENU_ACTION SHL acType)
  jmp @@exit
@@no_action:
  mov ax, (NOTHING_ACTION SHL acType)
@@exit:
  pop es
  pop di
  pop dx
  pop cx
  pop bx
  ret
endp

END
