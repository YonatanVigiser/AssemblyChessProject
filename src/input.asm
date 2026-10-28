IDEAL
MODEL SMALL
p186
LOCALS @@

include "actions.inc"
include "cords.inc"

DATASEG
    KEYBOARD_PREV_X_CORD db 0FFh

    MENU_SCANCODES_LUT db 2Dh, 13h, 16h, 15h, 25h, 26h, 18h, 19h ; X, R, U, Y, K, L, O, P
CODESEG

extrn board_xy_from_pixel:proc
extrn menu_entry_from_pixel:proc

public poll_next_action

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
@@keyboard:
  ; Peek next key in buffer
  mov ah, 1
  int 16h
  jz @@mouse
  ; Clear the next key in buffer
  mov ah, 0
  int 16h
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
  jne @@mouse
  mov ax, MENU_ENTRY_COUNT - 1
  sub ax, cx
  or ax, (SELECT_MENU_ACTION SHL acType)
  jmp @@exit
@@mouse:
  mov ax, 5 ; get button press info
  xor bx, bx ; BX = 0: left button
  int 33h ; BX = press count since last call, CX/DX = position at last press
  test bx, bx
  jz @@no_action ; no new press
  mov [KEYBOARD_PREV_X_CORD], 0FFh
  mov ax, cx
  shr ax, 1 ; Divide X cord by 2 - in 13h grpahics mode the returned pixel is 0-639 instead of 0-319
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
