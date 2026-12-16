IDEAL
MODEL SMALL
p186
LOCALS @@
JUMPS

; Game controller: turns input actions into selections, moves, promotions, undo / redo / restart,
; and keeps the screen in sync.

include "pieces.inc"
include "move.inc"
include "actions.inc"
include "colors.inc"
include "board.inc"
include "input.inc"
include "text.inc"
include "gstate.inc"
include "rules.inc"
include "game.inc"
include "sidebar.inc"

STATUS_ROW EQU 1
STATUS_COL EQU 12 ; Above the board

DATASEG
  UI_STATE db UI_IDLE
  TIME_CONTROL db 0 ; Time control index (no timer yet)
  SELECTED_SQUARE dw 0 ; BoardCords of the selected piece (UI_PIECE_SELECTED / UI_AWAIT_PROMO)
  PROMO_MOVE dw 0 ; The pending promotion move, without flags (UI_AWAIT_PROMO)

  ; Status line messages (same width, so a message fully overwrites the previous one)
  S_WHITE_TO_MOVE db " White to move  ", 0
  S_BLACK_TO_MOVE db " Black to move  ", 0
  S_CHOOSE_PROMO  db "Choose promotion", 0
  S_GAME_OVER     db "   Game over    ", 0
CODESEG

; Runs a game until the player exits
; Input:
;   AL = Time control index
; Output: Nothing
proc game_run
  pusha
  mov [TIME_CONTROL], al
  mov al, SCREEN_BG_COLOR
  call clear_screen
  call new_game

@@loop:
  call poll_next_action
  test ax, ax
  jz @@loop

  ; BX = Action data, AX = Action type
  mov bx, ax
  and bx, MASK acData
  shr bx, acData
  and ax, MASK acType
  shr ax, acType

  cmp ax, SELECT_SQUARE_ACTION
  jne @@menu
  call on_square
  jmp @@loop
@@menu:
  cmp ax, SELECT_MENU_ACTION
  jne @@loop
  cmp bx, MENU_EXIT
  je @@exit
  call on_menu
  jmp @@loop

@@exit:
  call cancel_selection
  popa
  ret
endp

; Starts a new game (same time control)
; Input: Nothing
; Output: Nothing
proc new_game
  call board_reset
  call state_reset
  call after_position_change
  ret
endp

; Handles a square selection
; Input:
;   BX = BoardCords
; Output: Nothing
proc on_square
  pusha

  cmp [UI_STATE], UI_GAME_OVER
  je @@done ; The board is locked
  cmp [UI_STATE], UI_AWAIT_PROMO
  jne @@test_selected
  ; Any square cancels a pending promotion
  call cancel_selection
  jmp @@redraw

@@test_selected:
  cmp [UI_STATE], UI_PIECE_SELECTED
  jne @@select
  ; Selecting the selected piece again deselects it
  cmp bx, [SELECTED_SQUARE]
  jne @@try_move
  call cancel_selection
  jmp @@redraw

@@try_move:
  mov dx, bx
  push bx
  mov bx, [SELECTED_SQUARE]
  call find_legal_move
  pop bx
  jc @@select ; Not a legal target: select the square's piece instead

  ; A promotion waits for the piece selection
  mov dx, ax
  shr dx, mvFlags
  cmp dx, PROMOTE_KNIGHT
  jb @@move
  and ax, NOT MASK mvFlags
  mov [PROMO_MOVE], ax
  call board_clear_marks
  mov ax, 1
  call board_highlight ; The target square (the selected piece stays selected)
  mov bx, [SELECTED_SQUARE]
  call board_select
  mov [UI_STATE], UI_AWAIT_PROMO
  mov [INPUT_PROMOTION_MODE], 1
  jmp @@redraw

@@move:
  call make_move
  call after_position_change
  jmp @@done

@@select:
  call cancel_selection
  call select_piece

@@redraw:
  call draw_game
@@done:
  popa
  ret
endp

; Selects a piece of the side to move that has legal moves, and highlights its targets
; Input:
;   BX = BoardCords
; Output: Nothing
proc select_piece
  pusha

  call board_get_piece
  test al, al
  jz @@done
  shr al, pcColor
  cmp al, [WHITE_TURN]
  jne @@done

  ; Highlight the targets of the piece's legal moves
  call gen_legal_moves
  mov cx, [MOVE_COUNT]
  xor si, si
  xor di, di ; DI = Targets count
  jcxz @@done
@@move:
  mov ax, [MOVE_LIST + si]
  mov dx, ax
  and dx, MASK mvFrom
  cmp dx, bx
  jne @@next
  inc di
  push bx
  mov bx, ax
  and bx, MASK mvTo
  shr bx, mvTo
  mov ax, 1
  call board_highlight
  pop bx
@@next:
  add si, 2
  loop @@move

  test di, di
  jz @@done ; No legal moves: not selectable
  mov [SELECTED_SQUARE], bx
  mov ax, 1
  call board_select
  mov [UI_STATE], UI_PIECE_SELECTED

@@done:
  popa
  ret
endp

; Handles a menu entry selection (except exit)
; Input:
;   BX = Menu entry
; Output: Nothing
proc on_menu
  pusha

@@promote:
  cmp bx, MENU_PROMOTE_KNIGHT
  jb @@undo
  cmp [UI_STATE], UI_AWAIT_PROMO
  jne @@done
  ; AX = Pending move + the chosen promotion flags
  sub bx, MENU_PROMOTE_KNIGHT - PROMOTE_KNIGHT
  shl bx, mvFlags
  mov ax, [PROMO_MOVE]
  or ax, bx
  call make_move
  call after_position_change
  jmp @@done

@@undo:
  cmp bx, MENU_UNDO
  jne @@redo
  call state_undo_move
  call after_position_change
  jmp @@done

@@redo:
  cmp bx, MENU_REDO
  jne @@reset
  call state_redo_move
  call after_position_change
  jmp @@done

@@reset:
  cmp bx, MENU_RESET
  jne @@done
  call new_game

@@done:
  popa
  ret
endp

; Clears the selection & any pending promotion
; Input: Nothing
; Output: Nothing
proc cancel_selection
  call board_clear_marks
  mov [INPUT_PROMOTION_MODE], 0
  cmp [UI_STATE], UI_GAME_OVER
  je @@done
  mov [UI_STATE], UI_IDLE
@@done:
  ret
endp

; Updates the UI after the position changed (move, undo, redo, restart) and redraws
; Input: Nothing
; Output: Nothing
proc after_position_change
  mov [UI_STATE], UI_IDLE
  call cancel_selection
  call update_game_status
  call draw_game
  ret
endp

; Ends the game when the side to move has no legal move (checkmate / stalemate).
; The full end of game detection & messages come with the game status evaluation.
; Input: Nothing
; Output: Nothing
proc update_game_status
  call has_legal_move
  jc @@done
  mov [UI_STATE], UI_GAME_OVER
@@done:
  ret
endp

; Draws the board, the sidebar & the status line
; Input: Nothing
; Output: Nothing
proc draw_game
  pusha

  call draw_board
  call draw_sidebar

  ; SI = Status message
  mov si, offset S_GAME_OVER
  cmp [UI_STATE], UI_GAME_OVER
  je @@status
  mov si, offset S_CHOOSE_PROMO
  cmp [UI_STATE], UI_AWAIT_PROMO
  je @@status
  mov si, offset S_WHITE_TO_MOVE
  cmp [WHITE_TURN], 1
  je @@status
  mov si, offset S_BLACK_TO_MOVE
@@status:
  mov cx, (SCREEN_BG_COLOR SHL 8) OR TEXT_COLOR
  cmp [UI_STATE], UI_AWAIT_PROMO
  jne @@print
  mov cx, (SCREEN_BG_COLOR SHL 8) OR MESSAGE_COLOR
@@print:
  mov dh, STATUS_ROW
  mov dl, STATUS_COL
  call print_string

  popa
  ret
endp

END
