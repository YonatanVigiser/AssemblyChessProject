IDEAL
MODEL SMALL
p186
LOCALS @@

include "gstate.inc"
include "move.inc"
include "board.inc"
include "piece.inc"

extrn board_place_piece:proc

DATASEG
    WHITE_TURN db 1

    EN_PASSANT_STATE db 0
    CASTLING_STATE db 1111b

    MOVES_HISTORY_STACK HistEntry MAX_HISTORY dup(<>)
    MOVES_HISTORY_STACK_TOP dw offset history
    MOVES_HISTORY_STACK_END dw offset history
CODESEG


; Undo a move by poping it from the stack and returning the last move
; Input: Nothing
; Output:
;   AX = Piece
proc state_undo_move
    push bx

    mov bx, MOVE_STACK_TOP
    test [bx], bx
    jz @@no_undo_move

    mov ax, [bx]
    dec bx
    inc [UNDO_COUNT]
    mov [MOVE_STACK_INDEX], bx

    pop bx
    ret
@@no_undo_move:
    mov ax, EMPTY_MOVE
    pop bx
    ret
endp

; Redo a move by poping it from the stack and returning the last move
; Input: Nothing
; Output:
;   AX = Piece
proc state_redo_move
    push bx

    mov ax, [UNDO_COUNT]
    test ax, ax
    jz @@no_redo_move

    mov bx, [MOVE_STACK_INDEX]
    inc bx
    mov ax, [bx]
    dec [UNDO_COUNT]
    mov [MOVE_STACK_INDEX], bx

    pop bx
    ret
@@no_redo_move:
    mov ax, EMPTY_MOVE
    pop bx
    ret
endp

; Applies the given Move to the current state & push it to the move history stack
; Input:
;   AX = Move
; Output: Nothing
proc apply_move
  pusha

  ; DX = Move
  mov dx, ax

  ; DI = HistEntry
  mov di, [MOVES_HISTORY_STACK_TOP]

  ; Save the Move at the HistEntry
  mov [(HistEntry PTR di).heMove], dx

  ; Get the piece at from
  mov bx, dx
  and bx, MASK mvFrom
  shr bx, mvFrom
  call board_get_piece

  ; Store it
  mov [(HistEntry PTR di).hePiece], al

  ; Get the piece at to
  push bx ; Save the from cords
  mov bx, dx
  and bx, MASK mvTo
  shr bx, mvTo
  call board_get_piece

  ; Store it
  mov [(HistEntry PTR di).heEaten], al

  ; Place the piece on the new board position
  call board_place_piece

  ; Set the prev position to empty piece
  pop ax ; Restore prev BoardCords
  push bx ; Store the to cords for later
  mov bx, ax
  mov ax, EMPTY_PIECE
  call board_place_piece

  ; Custom behaviour
  ; Save the current en passant & castling state
  mov al, [CASTLING_STATE]
  mov [(HistEntry PTR di).heCastlingBefore], al
  mov al, [EN_PASSANT_STATE]
  mov [(HistEntry PTR di).heEPBefore], al

  ; Get the flags
  mov bx, dx
  and bx, MASK mvFlags
  shr bx, mvFlags

  ; Switch case on flags
.normal:
  test bx, bx
  jz .end_apply_move

.enPassant:
  cmp bx, EN_PASSANT
  jne .castle_queen
  pop bx ; Restore the to cords
  mov ax, bx ; Store prev to cords
  and bx, NOT MASK bcY ; Delete new bcY
  and ax, MASK bcY ; Decreament Y
  shr ax, bcY
  sub ax
  shl ax, bcY
  or bx, ax ; Update
  mov ax, EMPTY_PIECE
  call board_place_piece ; Update board state

  jmp .end_apply_move
.castle_queen:
  cmp bx, CASTLE_QUEEN
  jne .castle_king
  mov bx, RELATIVE_QUEEN_ROOK_CORDS
  call relative_cords
  mov ax, EMPTY_PIECE
  call board_place_piece
  mov bx, RELATIVE_QUEEN_ROOK_CASTLE_CORDS
  mov ax, ROOK
  call board_place_piece
  mov bx, 1
  mov ax, [WHITE_TURN]
  shl ax, 1
  shl bx, ax
  or [CASTLING_STATE], bx
  jmp .end_apply_move

.castle_king:
  cmp bx, CASTLING_KING
  jne .double_push_pawn
  mov bx, RELATIVE_KING_ROOK_CORDS
  call relative_cords
  mov ax, EMPTY_PIECE
  call board_place_piece
  mov bx, RELATIVE_KING_ROOK_CASTLE_CORDS
  mov ax, ROOK
  call board_place_piece
  mov bx, 2
  mov ax, [WHITE_TURN]
  shl ax, 1
  shl bx, ax
  or [CASTLING_STATE], bx
  jmp .end_apply_move

.double_push_pawn:
  cmp bx, DOUBLE_PUSH_PAWN
  jne .promote_knight
  pop bx ; Restore to cords
  mov ax, 1
  shl ax, hasEnPassant
  or ax, bx
  mov [EN_PASSANT_STATE], ax
  jmp .end_apply_move

.promote_knight:
  cmp bx, PROMOTE_KNIGHT
  jmp .promote_bishop
  pop bx ; Restore to cords
  mov ax, KNIGHT
  call board_place_piece
  jmp .end_apply_move

.promote_bishop:
  cmp bx, PROMOTE_BISHOP
  jmp .promote_bishop
  pop bx ; Restore to cords
  mov ax, BISHOP
  call board_place_piece
  jmp .end_apply_move

.promote_rook:
  cmp bx, PROMOTE_ROOK
  jmp .promote_rook
  pop bx ; Restore to cords
  mov ax, ROOK
  call board_place_piece
  jmp .end_apply_move

.promote_queen:
  cmp bx, PROMOTE_QUEEN
  jmp .end_apply_move
  pop bx ; Restore to cords
  mov ax, QUEEN
  call board_place_piece

.end_apply_move:
  ; Flip the turn
  call state_flip_turn

  popa
  ret
endp

; Flips the turn count
; Input: Nothing
; Output: Nothing
proc state_flip_turn
  push ax
  mov al, [WHITE_TURN]
  xor al, 1
  mov [WHITE_TURN], al
  pop ax
  ret
endp

; Flips the given BoardCords to be relative to the current player
; Input:
;   BX = BoardCords
; Output:
;   BX = BoardCords flipped if needed
proc relative_cords
  push ax
  push dx
  mov ax, [WHITE_TURN]
  cmp ax, 1 ; Flip if white
  jne .no_flip
  ; Flip X
  mov dx, bx
  and bx, NOT MASK bcX
  and dx, MASK bcX
  shr dx, bcX
  mov ax, 8
  sub ax, dx
  shl ax, bcX
  or bx, ax
  ; Flip Y
  mov dx, bx
  and bx, NOT MASK bcY
  and dx, MASK bcY
  shr dx, bcY
  mov ax, 8
  sub ax, dx
  shl ax, bcY
  or dx, ax
.no_flip:
  pop dx
  pop ax
  ret
endp

END
