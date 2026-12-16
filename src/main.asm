IDEAL
MODEL SMALL
STACK 1000h
p186
LOCALS @@
JUMPS

include "screen.inc"
include "pieces.inc"
include "actions.inc"
include "move.inc"
include "board.inc"
include "input.inc"
include "text.inc"
include "gstate.inc"
include "rules.inc"

; Minimal play loop to exercise the rules engine (to be replaced by the game controller):
; select a piece to highlight its legal moves, select a highlighted square to move (promotes to a queen),
; U / Y undo / redo, R restarts, Esc exits.

DATASEG
  SELECTED_SQUARE dw 0FFFFh ; BoardCords of the selected piece, 0FFFFh = none

CODESEG

; ATTENTION: As a general role of thumb, calling a proc might NOT save the flags.

; Selects a square: moves the selected piece there if legal, otherwise selects the square's piece
; Input:
;   BX = BoardCords
; Output: Nothing
proc select_square
  pusha

  mov si, [SELECTED_SQUARE]
  cmp si, 0FFFFh
  je @@select_piece

  ; Try to move the selected piece
  mov dx, bx
  push bx
  mov bx, si
  call find_legal_move
  pop bx
  jc @@select_piece

  ; Auto queen promotions for now
  mov dx, ax
  shr dx, mvFlags
  cmp dx, PROMOTE_KNIGHT
  jb @@make_move
  and ax, NOT MASK mvFlags
  or ax, PROMOTE_QUEEN SHL mvFlags
@@make_move:
  call make_move
  call deselect
  jmp @@done

@@select_piece:
  call deselect
  ; Only a piece of the side to move
  call board_get_piece
  test al, al
  jz @@done
  shr al, pcColor
  cmp al, [WHITE_TURN]
  jne @@done
  mov [SELECTED_SQUARE], bx
  mov ax, 1
  call board_select

  ; Highlight the legal destinations
  call gen_legal_moves
  mov cx, [MOVE_COUNT]
  xor si, si
  jcxz @@done
@@highlight:
  mov ax, [MOVE_LIST + si]
  mov dx, ax
  and dx, MASK mvFrom
  cmp dx, bx
  jne @@next
  push bx
  mov bx, ax
  and bx, MASK mvTo
  shr bx, mvTo
  mov ax, 1
  call board_highlight
  pop bx
@@next:
  add si, 2
  loop @@highlight

@@done:
  call draw_board
  popa
  ret
endp

; Clears the selection
; Input: Nothing
; Output: Nothing
proc deselect
  mov [SELECTED_SQUARE], 0FFFFh
  call board_clear_marks
  ret
endp

mainloop:
  call poll_next_action
  test ax, ax
  jz next
  mov bx, ax
  and ax, MASK acType
  shr ax, acType
  and bx, MASK acData
  shr bx, acData
  cmp ax, SELECT_MENU_ACTION
  je menu_action
  cmp ax, SELECT_SQUARE_ACTION
  jne next
  call select_square
  jmp next
menu_action:
  cmp bx, MENU_EXIT
  je exit
  call deselect
  cmp bx, MENU_UNDO
  jne @@redo
  call state_undo_move
@@redo:
  cmp bx, MENU_REDO
  jne @@reset
  call state_redo_move
@@reset:
  cmp bx, MENU_RESET
  jne @@draw
  call board_reset
  call state_reset
@@draw:
  call draw_board
next:
  jmp mainloop

start:
	mov ax, @data
	mov ds, ax

	; Set video mode
	mov ah, 0
	mov al, VIDEO_MODE
  int 10h

  ; Init the mouse
  mov ax, 0
  int 33h
  mov ax, 1
  int 33h

  call text_init
  call board_reset
  call state_reset
	call draw_board

  jmp mainloop

exit:
	; Set video mode
	mov ah, 0
	mov al, 03h ; Text mode, 80x25, 16 colors
	int 10h
	mov 	ax, 4c00h
	int 	21h
END start
