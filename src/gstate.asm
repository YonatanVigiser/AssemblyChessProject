IDEAL
MODEL SMALL
p186
LOCALS @@
JUMPS

include "gstate.inc"
include "move.inc"
include "pieces.inc"
include "zobrist.inc"

extrn board_place_piece:proc
extrn board_get_piece:proc
extrn is_move_legal:proc

DATASEG
    WHITE_TURN db 1

    EN_PASSANT_STATE db 0
    CASTLING_STATE db 1111b
    HALFMOVE_CLOCK db 0 ; Half moves since the last capture or pawn move
    TRIAL_MODE db 0 ; Set while moves are only tried (legality checks): skips the position hash
    INITIAL_HASH dw 0, 0 ; Hash of the position before the first move

    ; One spare entry past the end: legality trials (apply + undo) must work even when the history is full
    MOVES_HISTORY_STACK HistEntry MAX_HISTORY + 1 dup(<>)
    MOVES_HISTORY_STACK_END dw offset MOVES_HISTORY_STACK + SIZE HistEntry * MAX_HISTORY
    MOVES_HISTORY_STACK_CURRENT dw offset MOVES_HISTORY_STACK
    MOVES_HISTORY_STACK_REDO_END dw offset MOVES_HISTORY_STACK
CODESEG


; Undo a move
; Input: Nothing
; Output: Nothing
proc state_undo_move
    push ax
    push bx
    push dx
    push si

    mov si, [MOVES_HISTORY_STACK_CURRENT]
    cmp si, offset MOVES_HISTORY_STACK
    je @@no_undo_move
    
    ; Flip the turn
    call state_flip_turn

    sub si, SIZE HistEntry
    mov [MOVES_HISTORY_STACK_CURRENT], si

    ; Replace the piece at the from
    mov bx, [(HistEntry PTR si).heMove]
    and bx, MASK mvFrom
    shr bx, mvFrom
    mov al, [(HistEntry PTR si).hePiece]
    call board_place_piece

    ; Replace the piece at the to
    mov bx, [(HistEntry PTR si).heMove]
    and bx, MASK mvTo
    shr bx, mvTo
    mov dx, bx ; Save the to cords
    mov al, [(HistEntry PTR si).heEaten]
    call board_place_piece

    ; Get the move flags
    mov bx, [(HistEntry PTR si).heMove]
    and bx, MASK mvFlags
    shr bx, mvFlags

@@en_passant:
    cmp bx, EN_PASSANT
    jne @@castle_queen
    mov bx, dx ; Restore the to cords
    and bx, MASK bcX
    mov ax, [(HistEntry PTR si).heMove]
    and ax, MASK mvFrom
    shr ax, mvFrom
    and ax, MASK bcY
    or  bx, ax
    mov al, [WHITE_TURN]
    xor al, 1
    shl al, pcColor
    or  al, PAWN
    call board_place_piece
    jmp @@end_undo_move

@@castle_queen:
    cmp bx, CASTLE_QUEEN
    jne @@castle_king
    mov bx, RELATIVE_QUEEN_ROOK_CORDS
    call relative_cords
    mov al, [WHITE_TURN]
    shl al, pcColor
    or al, ROOK
    call board_place_piece
    mov bx, RELATIVE_QUEEN_ROOK_CASTLE_CORDS
    call relative_cords
    mov ax, EMPTY_PIECE
    call board_place_piece
    jmp @@end_undo_move

@@castle_king:
    cmp bx, CASTLE_KING
    jne @@end_undo_move
    mov bx, RELATIVE_KING_ROOK_CORDS
    call relative_cords
    mov al, [WHITE_TURN]
    shl al, pcColor
    or al, ROOK
    call board_place_piece
    mov bx, RELATIVE_KING_ROOK_CASTLE_CORDS
    call relative_cords
    mov ax, EMPTY_PIECE
    call board_place_piece

@@end_undo_move:
    ; Re-apply the move history flags
    mov al, [(HistEntry PTR si).heCastlingBefore]
    mov [CASTLING_STATE], al

    mov al, [(HistEntry PTR si).heEPBefore]
    mov [EN_PASSANT_STATE], al

    mov al, [(HistEntry PTR si).heHalfmoveBefore]
    mov [HALFMOVE_CLOCK], al

    pop si
    pop dx
    pop bx
    pop ax
    ret
@@no_undo_move:
    pop si
    pop dx
    pop bx
    pop ax
    ret
endp

; Redo a move
; Input: Nothing
; Output: Nothing
proc state_redo_move
    push ax
    push bx

    mov bx, [MOVES_HISTORY_STACK_CURRENT]
    cmp bx, [MOVES_HISTORY_STACK_REDO_END]
    je @@no_redo_move

    mov ax, [(HistEntry PTR bx).heMove]
    call apply_move

    pop bx
    pop ax
    ret
@@no_redo_move:
    pop bx
    pop ax
    ret
endp

; Applies the given Move to the current state & push it to the move history stack. Does NOT update redo stack ptr,
; those it contains shared redo + new moves logic and is NOT intended for new moves usage!
; Input:
;   AX = Move
; Output: Nothing
proc apply_move
  pusha

  ; DX = Move
  mov dx, ax

  ; DI = HistEntry
  mov di, [MOVES_HISTORY_STACK_CURRENT]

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
  mov si, bx ; Save the from cords
  mov bx, dx
  and bx, MASK mvTo
  shr bx, mvTo
  call board_get_piece

  ; Store it
  mov [(HistEntry PTR di).heEaten], al

  ; Place the piece on the new board position
  mov al, [(HistEntry PTR di).hePiece] ; Load the moved piece
  call board_place_piece
  
  ; Set the prev position to empty piece
  mov ax, si ; Restore prev BoardCords
  mov cx, bx ; Store the to cords for later
  mov bx, ax
  mov ax, EMPTY_PIECE
  call board_place_piece

  ; Save the current en passant & castling state
  mov al, [CASTLING_STATE]
  mov [(HistEntry PTR di).heCastlingBefore], al
  mov al, [EN_PASSANT_STATE]
  mov [(HistEntry PTR di).heEPBefore], al

  ; Half move clock: reset by a capture or a pawn move
  mov al, [HALFMOVE_CLOCK]
  mov [(HistEntry PTR di).heHalfmoveBefore], al
  mov al, [(HistEntry PTR di).hePiece]
  and al, MASK pcType
  cmp al, PAWN
  je @@reset_halfmove
  cmp [(HistEntry PTR di).heEaten], EMPTY_PIECE
  jne @@reset_halfmove
  cmp [HALFMOVE_CLOCK], 0FFh
  je @@halfmove_done
  inc [HALFMOVE_CLOCK]
  jmp @@halfmove_done
@@reset_halfmove:
  mov [HALFMOVE_CLOCK], 0
@@halfmove_done:

  ; Custom behaviour

  ; Check if a rook is eaten or moved, or if the king is moved, in order to update the castle state if needed
@@king_rook_moved:
  mov bx, RELATIVE_KING_ROOK_CORDS
  call relative_cords
  cmp si, bx
  jne @@queen_rook_moved
  mov bl, 10b
  call clear_castle_rights
  jmp @@king_rook_eaten

@@queen_rook_moved:
  mov bx, RELATIVE_QUEEN_ROOK_CORDS
  call relative_cords
  cmp si, bx
  jne @@king_moved
  mov bl, 01b
  call clear_castle_rights
  jmp @@king_rook_eaten

@@king_moved:
  mov bx, RELATIVE_KING_CORDS
  call relative_cords
  cmp si, bx
  jne @@king_rook_eaten
  mov bl, 11b
  call clear_castle_rights
  jmp @@king_rook_eaten

@@king_rook_eaten:
  call state_flip_turn ; Flips the turn for the current tests
  mov bx, RELATIVE_KING_ROOK_CORDS
  call relative_cords
  cmp cx, bx
  jne @@queen_rook_eaten
  mov bl, 10b
  call clear_castle_rights
  jmp @@save_current_state

@@queen_rook_eaten:
  mov bx, RELATIVE_QUEEN_ROOK_CORDS
  call relative_cords
  cmp cx, bx
  jne @@save_current_state
  mov bl, 01b
  call clear_castle_rights
  jmp @@save_current_state

@@save_current_state:
  call state_flip_turn ; Restore the current turn

  ; Clear en_passant state
  mov [EN_PASSANT_STATE], 0 ; No-enpassant

  ; Get the flags
  mov bx, dx
  and bx, MASK mvFlags
  shr bx, mvFlags

  ; Switch case on flags
@@normal:
  test bx, bx
  jz @@end_apply_move

@@en_passant:
  cmp bx, EN_PASSANT
  jne @@castle_queen
  mov bx, cx
  and bx, MASK bcX
  mov ax, si
  and ax, MASK bcY
  or  bx, ax
  mov al, EMPTY_PIECE
  call board_place_piece

  jmp @@end_apply_move

@@castle_queen:
  cmp bx, CASTLE_QUEEN
  jne @@castle_king
  mov bx, RELATIVE_QUEEN_ROOK_CORDS
  call relative_cords
  mov ax, EMPTY_PIECE
  call board_place_piece
  mov bx, RELATIVE_QUEEN_ROOK_CASTLE_CORDS
  call relative_cords
  mov al, [WHITE_TURN]
  shl al, pcColor
  or al, ROOK
  call board_place_piece
  mov bl, 11b
  call clear_castle_rights
  jmp @@end_apply_move

@@castle_king:
  cmp bx, CASTLE_KING
  jne @@double_push_pawn
  mov bx, RELATIVE_KING_ROOK_CORDS
  call relative_cords
  mov ax, EMPTY_PIECE
  call board_place_piece
  mov bx, RELATIVE_KING_ROOK_CASTLE_CORDS
  call relative_cords
  mov al, [WHITE_TURN]
  shl al, pcColor
  or al, ROOK
  call board_place_piece
  mov bl, 11b
  call clear_castle_rights
  jmp @@end_apply_move

@@double_push_pawn:
  cmp bx, DOUBLE_PUSH_PAWN
  jne @@promote_knight
  mov bl, cl ; Restore to cords
  shl bl, enPassantCords
  mov al, 1
  shl al, hasEnPassant
  or al, bl
  mov [EN_PASSANT_STATE], al
  jmp @@end_apply_move

@@promote_knight:
  cmp bx, PROMOTE_KNIGHT
  jne @@promote_bishop
  mov bx, cx ; Restore to cords
  mov al, [WHITE_TURN]
  shl al, pcColor
  or al, KNIGHT
  call board_place_piece
  jmp @@end_apply_move

@@promote_bishop:
  cmp bx, PROMOTE_BISHOP
  jne @@promote_rook
  mov bx, cx ; Restore to cords
  mov al, [WHITE_TURN]
  shl al, pcColor
  or al, BISHOP
  call board_place_piece
  jmp @@end_apply_move

@@promote_rook:
  cmp bx, PROMOTE_ROOK
  jne @@promote_queen
  mov bx, cx ; Restore to cords
  mov al, [WHITE_TURN]
  shl al, pcColor
  or al, ROOK
  call board_place_piece
  jmp @@end_apply_move

@@promote_queen:
  cmp bx, PROMOTE_QUEEN
  jne @@end_apply_move
  mov bx, cx ; Restore to cords
  mov al, [WHITE_TURN]
  shl al, pcColor
  or al, QUEEN
  call board_place_piece

@@end_apply_move:
  ; Flip the turn
  call state_flip_turn

  ; Hash of the new position
  cmp [TRIAL_MODE], 0
  jne @@hash_done
  call compute_hash
  mov [(HistEntry PTR di).heHashLow], ax
  mov [(HistEntry PTR di).heHashHigh], dx
@@hash_done:
  add [MOVES_HISTORY_STACK_CURRENT], SIZE HistEntry
  popa
  ret
endp

; Make a new move, returning error if move is not legal, and update the state overwise
; Input:
;   AX = Move
; Output:
;   CF = Set if move not legal
proc make_move
  push bx
  mov bx, [MOVES_HISTORY_STACK_END]
  cmp [MOVES_HISTORY_STACK_CURRENT], bx
  je @@not_legal ; Move out of bounds
  call is_move_legal
  jc @@not_legal
  call apply_move
  mov bx, [MOVES_HISTORY_STACK_CURRENT]
  mov [MOVES_HISTORY_STACK_REDO_END], bx
@@done:
  clc
  pop bx
  ret
@@not_legal:
  stc
  pop bx
  ret
endp

; Resets the game state to a new game (does NOT reset the board)
; Input: Nothing
; Output: Nothing
proc state_reset
  mov [WHITE_TURN], 1
  mov [CASTLING_STATE], 1111b
  mov [EN_PASSANT_STATE], 0
  mov [MOVES_HISTORY_STACK_CURRENT], offset MOVES_HISTORY_STACK
  mov [MOVES_HISTORY_STACK_REDO_END], offset MOVES_HISTORY_STACK
  mov [HALFMOVE_CLOCK], 0
  call state_init_hash
  ret
endp

; Stores the hash of the current position as the position before the first move.
; Call after setting up a position (state_reset does it).
; Input: Nothing
; Output: Nothing
proc state_init_hash
  push ax
  push dx
  call compute_hash
  mov [INITIAL_HASH], ax
  mov [INITIAL_HASH + 2], dx
  pop dx
  pop ax
  ret
endp

; Returns the hash of a position of the game
; Input:
;   AX = Ply (0 = the position before the first move)
; Output:
;   DX:AX = Hash
proc position_hash
  test ax, ax
  jnz @@entry
  mov ax, [INITIAL_HASH]
  mov dx, [INITIAL_HASH + 2]
  ret
@@entry:
  push bx
  dec ax
  mov bx, SIZE HistEntry
  mul bx
  add ax, offset MOVES_HISTORY_STACK
  mov bx, ax
  mov ax, [(HistEntry PTR bx).heHashLow]
  mov dx, [(HistEntry PTR bx).heHashHigh]
  pop bx
  ret
endp

; Counts the earlier occurrences of the current position (same side to move), since the last
; irreversible move. 2 means the position appears for the third time.
; Input: Nothing
; Output:
;   AX = Count
proc state_repetition_count
  push bx
  push cx
  push dx
  push si
  push di
  push bp

  ; BP = Current ply
  mov ax, [MOVES_HISTORY_STACK_CURRENT]
  sub ax, offset MOVES_HISTORY_STACK
  xor dx, dx
  mov bx, SIZE HistEntry
  div bx
  mov bp, ax

  ; DI:SI = Current position hash
  call position_hash
  mov si, ax
  mov di, dx

  xor bx, bx ; Count
  mov cl, [HALFMOVE_CLOCK]
  xor ch, ch ; CX = Plies that may repeat
@@back:
  cmp cx, 2
  jb @@done
  sub cx, 2
  cmp bp, 2
  jb @@done
  sub bp, 2 ; Same side to move
  mov ax, bp
  call position_hash
  cmp ax, si
  jne @@back
  cmp dx, di
  jne @@back
  inc bx
  jmp @@back

@@done:
  mov ax, bx
  pop bp
  pop di
  pop si
  pop dx
  pop cx
  pop bx
  ret
endp

; Checks if there is a move to undo
; Input: Nothing
; Output:
;   CF = Set if a move can be undone
proc state_can_undo
  push ax
  mov ax, [MOVES_HISTORY_STACK_CURRENT]
  cmp ax, offset MOVES_HISTORY_STACK
  pop ax
  je @@no
  stc
  ret
@@no:
  clc
  ret
endp

; Checks if there is a move to redo
; Input: Nothing
; Output:
;   CF = Set if a move can be redone
proc state_can_redo
  push ax
  mov ax, [MOVES_HISTORY_STACK_CURRENT]
  cmp ax, [MOVES_HISTORY_STACK_REDO_END]
  pop ax
  je @@no
  stc
  ret
@@no:
  clc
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

; Clear castling rights for the side in WHITE_TURN
; Input:
;   BL = 10b (king side), 01b (queen side), 11b (both)
; Output: Nothing
; Changes: BL
proc clear_castle_rights
  push cx
  mov cl, [WHITE_TURN]
  shl cl, 1 ; white's bits are 2 higher
  shl bl, cl
  not bl
  and [CASTLING_STATE], bl
  pop cx
  ret
endp

; Flips the given BoardCords to be relative to the current player
; Input:
;   BX = BoardCords
; Output:
;   BX = BoardCords flipped if needed
proc relative_cords
  cmp [WHITE_TURN], 1
  jne @@done
  xor bx, MASK bcY   ; Flip
@@done:
  ret
endp

END
