IDEAL
MODEL SMALL
p186
LOCALS @@

include "move.inc"

extrn board_place_piece:proc

DATASEG

public WHITE_TURN, CAN_EN_PASSANT, KING_MOVED, KING_ROOK_MOVED, QUEEN_ROOK_MOVED

    WHITE_TURN db 1

    CAN_EN_PASSANT db 0

    KING_MOVED db 0, 0
    KING_ROOK_MOVED db 0, 0
    QUEEN_ROOK_MOVED db 0, 0

    MOVE_STACK_INDEX dw 0
    UNDO_COUNT dw 0
    MOVE_STACK_DATA db 512 dup(0)
CODESEG

public state_undo_move, state_redo_move, state_flip_turn

; Undo a move by poping it from the stack and returning the last move
; Input: Nothing
; Output:
;   AX = Piece
proc state_undo_move
    push bx

    mov bx, [MOVE_STACK_INDEX]
    test bx, bx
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

; Flips the turn count
; Input: Nothing
; Output: Nothing
proc state_flip_turn
  push ax
  mov ax, [WHITE_TURN]
  xor ax, 1
  mov [WHITE_TURN], ax
  pop ax
  ret
endp


END
