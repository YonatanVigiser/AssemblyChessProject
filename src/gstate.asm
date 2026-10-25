IDEAL
MODEL SMALL
p186
LOCALS @@

include "move.inc"

DATASEG
    WHITE_TURN db 1
    MOVE_STACK_INDEX db 0

    ;MOVE_STACK_DATA db 0 dup(MOVES_STACK_CAP)
CODESEG

proc undo_move

endp

END