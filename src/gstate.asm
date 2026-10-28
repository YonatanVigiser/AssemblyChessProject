IDEAL
MODEL SMALL
p186
LOCALS @@

include "move.inc"

extrn board_place_piece:proc

DATASEG
    WHITE_TURN db 1
    MOVE_STACK_INDEX dw 0
    UNDO_COUNT dw 0

    MOVE_STACK_DATA db 512 dup(0)
CODESEG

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


END