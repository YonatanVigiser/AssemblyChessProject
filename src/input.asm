IDEAL
MODEL SMALL
p186
LOCALS @@

include "actions.inc"
include "cords.inc"
include "input.inc"

DATASEG
    KEYBOARD_PREV_X_CORD db 0FFh

    ; Scancodes of the menu hotkeys, in MenuEntryAction order
    MENU_SCANCODES_LUT db 25h, 26h, 18h, 19h, 16h, 15h, 13h, 2Dh ; K, L, O, P, U, Y, R, X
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
  je @@select_square_key
  cmp bx, RAW_CLICK
  je @@mouse
  jmp @@no_action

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
  mov [KEYBOARD_PREV_X_CORD], 0FFh
  cld
  mov bx, ds
  mov es, bx
  mov di, offset MENU_SCANCODES_LUT
  mov cx, MENU_ENTRY_COUNT
  mov al, ah ; To compare the scancode
  repne scasb
  jne @@no_action
  mov ax, MENU_ENTRY_COUNT - 1
  sub ax, cx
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
