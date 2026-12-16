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
include "screen.inc"
include "board.inc"
include "input.inc"
include "text.inc"
include "gstate.inc"
include "rules.inc"
include "game.inc"
include "sidebar.inc"
include "timer.inc"

STATUS_ROW EQU 1
STATUS_COL EQU 12 ; Above the board

; Game result box, over the center of the board
RESULT_BOX_WIDTH EQU 128
RESULT_BOX_HEIGHT EQU 56
RESULT_BOX_X EQU BOARD_DRAWING_START_X
RESULT_BOX_Y EQU BOARD_DRAWING_START_Y + (8 * SQUARE_SIZE - RESULT_BOX_HEIGHT) / 2

DATASEG
  UI_STATE db UI_IDLE
  TIME_CONTROL db TC_NONE ; Time control index (TimeControl enum)
  SELECTED_SQUARE dw 0 ; BoardCords of the selected piece (UI_PIECE_SELECTED / UI_AWAIT_PROMO)
  PROMO_MOVE dw 0 ; The pending promotion move, without flags (UI_AWAIT_PROMO)

  ; Status line messages (same width, so a message fully overwrites the previous one)
  S_WHITE_TO_MOVE db " White to move  ", 0
  S_BLACK_TO_MOVE db " Black to move  ", 0
  S_CHOOSE_PROMO  db "Choose promotion", 0
  S_GAME_OVER     db "   Game over    ", 0
  S_WHITE_IN_CHECK db "White in check! ", 0
  S_BLACK_IN_CHECK db "Black in check! ", 0

  ; Result box texts. Reasons are indexed by GAME_STATUS - ST_CHECKMATE
  S_WHITE_WINS db "White wins!", 0
  S_BLACK_WINS db "Black wins!", 0
  S_DRAW db "Draw", 0
  RESULT_REASON1 dw offset S_BY_CHECKMATE, offset S_BY_STALEMATE, offset S_INSUFFICIENT, offset S_FIFTY_MOVES, offset S_THREEFOLD
                 dw offset S_ON_TIME, offset S_ON_TIME_BUT
  RESULT_REASON2 dw offset S_EMPTY, offset S_EMPTY, offset S_MATERIAL, offset S_EMPTY, offset S_REPETITION
                 dw offset S_EMPTY, offset S_NO_MATING
  S_BY_CHECKMATE db "by checkmate", 0
  S_BY_STALEMATE db "by stalemate", 0
  S_INSUFFICIENT db "insufficient", 0
  S_MATERIAL db "material", 0
  S_FIFTY_MOVES db "50-move rule", 0
  S_THREEFOLD db "threefold", 0
  S_REPETITION db "repetition", 0
  S_ON_TIME db "on time", 0
  S_ON_TIME_BUT db "on time, but no", 0
  S_NO_MATING db "mating material", 0
  S_EMPTY db 0
  S_RESULT_HINT db "Undo or Restart", 0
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
  call draw_board_coords
  call new_game

@@loop:
  call update_clocks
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
  mov al, [TIME_CONTROL]
  call timer_reset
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
  call timer_save_to_history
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
  call timer_save_to_history
  call after_position_change
  jmp @@done

@@undo:
  cmp bx, MENU_UNDO
  jne @@redo
  ; A pending promotion is not a move yet: undo only cancels it
  cmp [UI_STATE], UI_AWAIT_PROMO
  jne @@undo_move
  call cancel_selection
  call draw_game
  jmp @@done
@@undo_move:
  call state_can_undo
  jnc @@done
  call state_undo_move
  call timer_load_from_history
  call after_position_change
  jmp @@done

@@redo:
  cmp bx, MENU_REDO
  jne @@reset
  call state_can_redo
  jnc @@done
  call state_redo_move
  call timer_load_from_history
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

; Returns whether the game is on (so the clock of the side to move runs)
; Input: Nothing
; Output:
;   AL = Running (boolean)
proc game_running
  mov al, 1
  cmp [UI_STATE], UI_GAME_OVER
  jne @@done
  xor al, al
@@done:
  ret
endp

; Runs the clock of the side to move, and ends the game when it runs out
; Input: Nothing
; Output: Nothing
proc update_clocks
  push ax
  call game_running
  call timer_update
  jnc @@done

  ; Flag fall: a loss, or a draw when the opponent can't checkmate
  call cancel_selection
  mov al, [WHITE_TURN]
  xor al, 1
  call has_mating_material
  mov al, ST_TIMEOUT
  jc @@set
  mov al, ST_TIMEOUT_DRAW
@@set:
  mov [GAME_STATUS], al
  mov [UI_STATE], UI_GAME_OVER
  call draw_game
@@done:
  pop ax
  ret
endp

; Evaluates the position and ends the game on checkmate or a draw
; Input: Nothing
; Output: Nothing
proc update_game_status
  call evaluate_status
  cmp [GAME_STATUS], ST_CHECKMATE
  jb @@done
  mov [UI_STATE], UI_GAME_OVER
@@done:
  ret
endp

; Draws the board, the sidebar & the status line
; Input: Nothing
; Output: Nothing
proc draw_game
  pusha

  call mark_check
  call draw_board
  call draw_sidebar
  call game_running
  call draw_clocks

  ; SI = Status message
  mov si, offset S_GAME_OVER
  mov cx, (SCREEN_BG_COLOR SHL 8) OR MESSAGE_COLOR
  cmp [UI_STATE], UI_GAME_OVER
  je @@print
  mov si, offset S_CHOOSE_PROMO
  cmp [UI_STATE], UI_AWAIT_PROMO
  je @@print
  ; Side to move, in check or not
  mov cx, (SCREEN_BG_COLOR SHL 8) OR CHECK_COLOR
  mov si, offset S_WHITE_IN_CHECK
  mov di, offset S_BLACK_IN_CHECK
  cmp [GAME_STATUS], ST_CHECK
  je @@side
  mov cx, (SCREEN_BG_COLOR SHL 8) OR TEXT_COLOR
  mov si, offset S_WHITE_TO_MOVE
  mov di, offset S_BLACK_TO_MOVE
@@side:
  cmp [WHITE_TURN], 1
  je @@print
  mov si, di
@@print:
  mov dh, STATUS_ROW
  mov dl, STATUS_COL
  call print_string

  cmp [UI_STATE], UI_GAME_OVER
  jne @@done
  call draw_result_box
@@done:
  popa
  ret
endp

; Marks the king of the side to move when it's in check (or checkmated)
; Input: Nothing
; Output: Nothing
proc mark_check
  push ax
  push bx
  mov [CHECK_SQUARE], 0FFh
  cmp [GAME_STATUS], ST_CHECK
  je @@king
  cmp [GAME_STATUS], ST_CHECKMATE
  jne @@done
@@king:
  mov al, [WHITE_TURN]
  call find_king
  jc @@done
  mov [CHECK_SQUARE], bl
@@done:
  pop bx
  pop ax
  ret
endp

; Draws the game result box over the center of the board
; Input: Nothing
; Output: Nothing
proc draw_result_box
  pusha

  ; Frame + background
  mov ax, RESULT_BOX_X
  mov bx, RESULT_BOX_Y
  mov cx, RESULT_BOX_WIDTH
  mov dx, RESULT_BOX_HEIGHT
  mov si, MESSAGE_COLOR
  call fill_rect
  inc ax
  inc bx
  sub cx, 2
  sub dx, 2
  mov si, BUTTON_BG_COLOR
  call fill_rect

  ; Title: the winner (the side NOT to move), or draw
  mov si, offset S_DRAW
  cmp [GAME_STATUS], ST_CHECKMATE
  je @@winner
  cmp [GAME_STATUS], ST_TIMEOUT
  jne @@title
@@winner:
  mov si, offset S_WHITE_WINS
  cmp [WHITE_TURN], 0
  je @@title
  mov si, offset S_BLACK_WINS
@@title:
  mov bx, RESULT_BOX_Y + 6
  mov cl, MESSAGE_COLOR
  call print_centered

  ; Reason (up to 2 lines)
  xor bh, bh
  mov bl, [GAME_STATUS]
  sub bl, ST_CHECKMATE
  shl bx, 1
  push bx
  mov si, [RESULT_REASON1 + bx]
  mov bx, RESULT_BOX_Y + 20
  mov cl, TEXT_COLOR
  call print_centered
  pop bx
  mov si, [RESULT_REASON2 + bx]
  mov bx, RESULT_BOX_Y + 30
  call print_centered

  ; Hint
  mov si, offset S_RESULT_HINT
  mov bx, RESULT_BOX_Y + RESULT_BOX_HEIGHT - 14
  mov cl, BUTTON_DISABLED_TEXT_COLOR
  call print_centered

  popa
  ret
endp

; Prints a string centered in the result box, on a transparent background
; Input:
;   SI = String (0-terminated)
;   BX = Pixel Y
;   CL = Color
; Output: Nothing
proc print_centered
  pusha

  ; AX = Length
  xor ax, ax
  mov di, si
@@length:
  cmp [byte di], 0
  je @@x
  inc ax
  inc di
  jmp @@length
@@x:
  ; AX = Box X + (Box width - length * 8) / 2
  shl ax, 3
  neg ax
  add ax, RESULT_BOX_WIDTH
  shr ax, 1
  add ax, RESULT_BOX_X
  mov ch, TRANSPARENT_COLOR
  call print_string_px

  popa
  ret
endp

END
