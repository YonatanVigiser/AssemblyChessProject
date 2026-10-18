IDEAL
MODEL SMALL
p186
LOCALS @@

include "actions.inc"

DATASEG
    KEYBOARD_PREV_X_CORD db 0FFh

    MENU_SCANDOES_LUT db 22h, 2Dh, 3Ch, 43h, 44h, 42h, 4Bh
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
@@convert_ascii_to_square_key:
  ; Digit (1 - 8)
  sub al, 31h
  cmp al, 8
  jb @@select_square_key
  ; Upper case letter (A - H)
  sub al, 10h
  cmp al, 8
  jb @@select_square_key
  ; Lower case letter (a - h)
  sub al, 20h
  cmp al, 8
  jb @@select_square_key
@@convert_scancode_to_menu_entry:
  cld
  mov bx, ds
  mov es, bx
  mov di, offset MENU_SCANDOES_LUT
  mov cx, MENU_ENTRY_COUNT
  repne scasb
  jne @@mouse
  mov ax, MENU_ENTRY_COUNT - 1
  sub ax, cx
  or ax, (SELECT_MENU_ACTION SHL acType)
  jmp @@exit
@@select_square_key:
  mov bl, [KEYBOARD_PREV_X_CORD]
  cmp bl, 0FFh
  jne @@second_select_square_key
  mov [KEYBOARD_PREV_X_CORD], al
  jmp @@no_action
@@second_select_square_key:
  shl bl, 3
  or bl, ah
  xor ax, ax
  mov al, bl
  or ax, (SELECT_SQUARE_ACTION SHL acType)
  jmp @@exit
@@mouse:
  mov ax, 5 ; get button press info
  xor bx, bx ; BX = 0: left button
  int 33h ; BX = press count since last call, CX/DX = position at last press
  test bx, bx
  jz @@no_action ; no new press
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
  jc @@exit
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
