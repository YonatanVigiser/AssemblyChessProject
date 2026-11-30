IDEAL
MODEL SMALL
p186
LOCALS @@

include "move.inc"
include "gstate.inc"

DATASEG
  
CODESEG

public is_move_legal

; Checks if a move is legal using the current board + game state
; Input:
;   AX = Move
; Output:
;   CF = Set if not legal, else cleared
proc is_move_legal
  clc
  ; TEMP!!!
  ret
endp

; Finds the BoardCords of the input's side king
; Input:
;   BX = color
; Output:
;   BX = BoardCords
proc find_king
  
endp

proc get_moves_for_piece_no_check
  
endp

proc moves_for_pawn

endp

END
