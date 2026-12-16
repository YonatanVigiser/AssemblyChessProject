IDEAL
MODEL SMALL
p186
LOCALS @@
JUMPS

; Chess rules: attack detection, move generation & legality checks.
; Board index = BoardCords (y * 8 + x), y = 0 is rank 8 (black's back rank), so white pawns move toward y - 1.
; Legality is checked by playing a move (apply_move), testing the mover's king, then taking it back (state_undo_move).

include "move.inc"
include "pieces.inc"
include "gstate.inc"
include "board.inc"
include "rules.inc"

DATASEG
  MOVE_LIST dw MAX_MOVES dup(0) ; Move records
  MOVE_COUNT dw 0

  GAME_STATUS db ST_ONGOING

  GEN_COLOR db 0 ; Color of the side the moves are generated for
  TRIAL_SAVE db SIZE HistEntry dup(0) ; History slot saved around a legality trial (it may hold a redo move)

  ; Direction tables: (dx, dy) byte pairs
  label ORTHO_DIRS byte
  db 1, 0, -1, 0, 0, 1, 0, -1
  label DIAG_DIRS byte ; Must follow ORTHO_DIRS: the king & queen use both (8 directions)
  db 1, 1, 1, -1, -1, 1, -1, -1
  label KNIGHT_DIRS byte
  db 1, 2, 2, 1, 2, -1, 1, -2, -1, -2, -2, -1, -2, 1, -1, 2

  ; Where a pawn attacking a square stands, relative to that square
  WHITE_PAWN_ATTACKERS db -1, 1, 1, 1   ; White pawns attack toward y - 1
  BLACK_PAWN_ATTACKERS db -1, -1, 1, -1 ; Black pawns attack toward y + 1

CODESEG

; Moves BoardCords by a (dx, dy) step
; Input:
;   BX = BoardCords
;   CL = dx (signed)
;   CH = dy (signed)
; Output:
;   BX = New BoardCords (unchanged if off the board)
;   CF = Set if the step leaves the board
proc step_cords
  push ax

  ; AL = new X
  mov al, bl
  and al, MASK bcX
  add al, cl
  cmp al, 8
  jae @@off_board ; Negative values are above 8 unsigned

  ; AH = new Y
  mov ah, bl
  shr ah, bcY
  and ah, 7
  add ah, ch
  cmp ah, 8
  jae @@off_board

  shl ah, bcY
  or al, ah
  xor bh, bh
  mov bl, al
  pop ax
  clc
  ret
@@off_board:
  pop ax
  stc
  ret
endp

; Finds the king of a side
; Input:
;   AL = Color (1 = white, 0 = black)
; Output:
;   BX = BoardCords of the king
;   CF = Set if there is no such king
proc find_king
  push ax

  ; AH = King Piece Record
  mov ah, al
  and ah, 1
  shl ah, pcColor
  or ah, KING

  xor bx, bx
@@square:
  call board_get_piece
  cmp al, ah
  je @@found
  inc bx
  cmp bx, 64
  jb @@square

  pop ax
  stc
  ret
@@found:
  pop ax
  clc
  ret
endp

; Checks if a square is attacked by a side
; Input:
;   BX = BoardCords
;   AL = Attacker color (1 = white, 0 = black)
; Output:
;   CF = Set if attacked
proc is_square_attacked
  pusha

  mov di, bx ; DI = Target

  ; BL = Attacker color, as a Piece Record color bit
  mov bl, al
  and bl, 1
  shl bl, pcColor

@@pawns:
  mov si, offset WHITE_PAWN_ATTACKERS
  test bl, bl
  jnz @@scan_pawns
  mov si, offset BLACK_PAWN_ATTACKERS
@@scan_pawns:
  mov dl, bl
  or dl, PAWN
  mov dh, dl
  mov cx, 2
  xor bp, bp
  call scan_attackers
  jc @@attacked

@@knights:
  mov dl, bl
  or dl, KNIGHT
  mov dh, dl
  mov si, offset KNIGHT_DIRS
  mov cx, 8
  call scan_attackers
  jc @@attacked

@@king:
  mov dl, bl
  or dl, KING
  mov dh, dl
  mov si, offset ORTHO_DIRS
  mov cx, 8 ; Orthogonals + diagonals
  call scan_attackers
  jc @@attacked

@@rooks_queens:
  mov dl, bl
  or dl, ROOK
  mov dh, bl
  or dh, QUEEN
  mov si, offset ORTHO_DIRS
  mov cx, 4
  mov bp, 1 ; Slide
  call scan_attackers
  jc @@attacked

@@bishops_queens:
  mov dl, bl
  or dl, BISHOP
  mov si, offset DIAG_DIRS
  mov cx, 4
  call scan_attackers
  jc @@attacked

  popa
  clc
  ret
@@attacked:
  popa
  stc
  ret
endp

; Looks for an attacker piece from a square, along directions
; Input:
;   DI = Target BoardCords
;   SI = Directions table ((dx, dy) byte pairs)
;   CX = Directions count
;   DL = Attacker Piece Record
;   DH = Second attacker Piece Record (can be the same as DL)
;   BP = Slide (boolean) - keep going in a direction while the squares are empty
; Output:
;   CF = Set if an attacker was found
proc scan_attackers
  pusha
@@direction:
  push cx
  mov bx, di
  mov cx, [si] ; CL = dx, CH = dy
@@step:
  call step_cords
  jc @@next_direction
  call board_get_piece
  test al, al
  jz @@empty
  cmp al, dl
  je @@found
  cmp al, dh
  je @@found
  jmp @@next_direction ; Blocked
@@empty:
  test bp, bp
  jnz @@step
@@next_direction:
  pop cx
  add si, 2
  loop @@direction

  popa
  clc
  ret
@@found:
  pop cx
  popa
  stc
  ret
endp

; Checks if the side to move is in check
; Input: Nothing
; Output:
;   CF = Set if in check
proc in_check
  pusha
  mov al, [WHITE_TURN]
  call find_king
  jc @@no_king
  xor al, 1
  call is_square_attacked
  popa
  ret
@@no_king:
  popa
  clc
  ret
endp

; Adds a move to MOVE_LIST
; Input:
;   SI = From BoardCords
;   DX = To BoardCords
;   AL = Move flags
; Output: Nothing
proc add_move
  push ax
  push bx
  push dx

  xor ah, ah
  shl ax, mvFlags
  shl dx, mvTo
  or ax, dx
  or ax, si

  mov bx, [MOVE_COUNT]
  cmp bx, MAX_MOVES
  jae @@full
  shl bx, 1
  mov [MOVE_LIST + bx], ax
  inc [MOVE_COUNT]
@@full:
  pop dx
  pop bx
  pop ax
  ret
endp

; Adds a pawn move, or the 4 promotion moves if it reaches the last rank
; Input:
;   SI = From BoardCords
;   DX = To BoardCords
; Output: Nothing
proc add_pawn_move
  push ax

  mov ax, dx
  shr ax, bcY
  and ax, 7
  jz @@promote
  cmp ax, 7
  je @@promote
  mov al, NORMAL_MOVE
  call add_move
  pop ax
  ret
@@promote:
  mov al, PROMOTE_KNIGHT
@@promotion:
  call add_move
  inc al
  cmp al, PROMOTE_QUEEN
  jbe @@promotion
  pop ax
  ret
endp

; Generates the step / slide moves of a piece
; Input:
;   SI = From BoardCords
;   DI = Directions table ((dx, dy) byte pairs)
;   CX = Directions count
;   BP = Slide (boolean)
; Output: Nothing
proc gen_steps
  pusha
@@direction:
  push cx
  mov bx, si
  mov cx, [di] ; CL = dx, CH = dy
@@step:
  call step_cords
  jc @@next_direction
  call board_get_piece
  test al, al
  jz @@quiet
  ; Occupied: capture if it is an enemy piece, then stop
  shr al, pcColor
  cmp al, [GEN_COLOR]
  je @@next_direction
  mov dx, bx
  mov al, NORMAL_MOVE
  call add_move
  jmp @@next_direction
@@quiet:
  mov dx, bx
  mov al, NORMAL_MOVE
  call add_move
  test bp, bp
  jnz @@step
@@next_direction:
  pop cx
  add di, 2
  loop @@direction

  popa
  ret
endp

; Generates the moves of a pawn
; Input:
;   SI = From BoardCords
; Output: Nothing
proc gen_pawn
  pusha

  ; CH = Forward dy
  mov ch, 1
  cmp [GEN_COLOR], 0
  je @@single_push
  mov ch, -1

@@single_push:
  xor cl, cl
  mov bx, si
  call step_cords
  jc @@captures
  call board_get_piece
  test al, al
  jnz @@captures
  mov dx, bx
  call add_pawn_move

@@double_push:
  ; Only from the start rank (white: y = 6, black: y = 1)
  mov ax, si
  shr ax, bcY
  and ax, 7
  mov ah, 1
  cmp [GEN_COLOR], 0
  je @@test_start_rank
  mov ah, 6
@@test_start_rank:
  cmp al, ah
  jne @@captures
  call step_cords ; From the single push square
  jc @@captures
  call board_get_piece
  test al, al
  jnz @@captures
  mov dx, bx
  mov al, DOUBLE_PUSH_PAWN
  call add_move

@@captures:
  mov cl, -1
  call gen_pawn_capture
  mov cl, 1
  call gen_pawn_capture

  popa
  ret
endp

; Generates a pawn capture (including en passant) in one diagonal direction
; Input:
;   SI = From BoardCords
;   CL = dx
;   CH = Forward dy
; Output: Nothing
proc gen_pawn_capture
  pusha

  mov bx, si
  call step_cords
  jc @@done
  call board_get_piece
  test al, al
  jz @@en_passant
  shr al, pcColor
  cmp al, [GEN_COLOR]
  je @@done
  mov dx, bx
  call add_pawn_move
  jmp @@done

@@en_passant:
  mov al, [EN_PASSANT_STATE]
  test al, MASK hasEnPassant
  jz @@done
  ; The pawn that just double pushed must stand at (target X, from Y)
  and al, MASK enPassantCords
  mov ah, bl
  and ah, MASK bcX
  mov dx, si
  and dl, MASK bcY
  or ah, dl
  cmp al, ah
  jne @@done
  mov dx, bx
  mov al, EN_PASSANT
  call add_move

@@done:
  popa
  ret
endp

; Generates the castling moves of a king
; Input:
;   SI = King BoardCords
; Output: Nothing
proc gen_castling
  pusha

  ; AH bit 1 = king side right, bit 0 = queen side right (of GEN_COLOR)
  mov cl, [GEN_COLOR]
  shl cl, 1 ; White's bits are 2 higher
  mov ah, [CASTLING_STATE]
  shr ah, cl
  test ah, 11b
  jz @@done

  ; DI = Back rank start (white: y = 7, black: y = 0)
  xor di, di
  cmp [GEN_COLOR], 0
  je @@test_king_square
  mov di, 7 SHL bcY

@@test_king_square:
  lea bx, [di + RELATIVE_KING_CORDS]
  cmp bx, si
  jne @@done

  ; DL = Attacker color, DH = Own rook Piece Record
  mov dl, [GEN_COLOR]
  mov dh, dl
  shl dh, pcColor
  or dh, ROOK
  xor dl, 1

  ; Can't castle out of check
  mov al, dl
  call is_square_attacked
  jc @@done

@@king_side:
  test ah, 10b
  jz @@queen_side
  lea bx, [di + RELATIVE_KING_ROOK_CORDS]
  call board_get_piece
  cmp al, dh
  jne @@queen_side
  lea bx, [di + RELATIVE_KING_ROOK_CASTLE_CORDS] ; F
  call board_get_piece
  test al, al
  jnz @@queen_side
  mov al, dl
  call is_square_attacked
  jc @@queen_side
  lea bx, [di + RELATIVE_KING_ROOK_CASTLE_CORDS + 1] ; G
  call board_get_piece
  test al, al
  jnz @@queen_side
  mov al, dl
  call is_square_attacked
  jc @@queen_side
  push dx
  mov dx, bx
  mov al, CASTLE_KING
  call add_move
  pop dx

@@queen_side:
  test ah, 01b
  jz @@done
  lea bx, [di + RELATIVE_QUEEN_ROOK_CORDS]
  call board_get_piece
  cmp al, dh
  jne @@done
  lea bx, [di + RELATIVE_QUEEN_ROOK_CORDS + 1] ; B
  call board_get_piece
  test al, al
  jnz @@done
  lea bx, [di + RELATIVE_QUEEN_ROOK_CASTLE_CORDS] ; D
  call board_get_piece
  test al, al
  jnz @@done
  mov al, dl
  call is_square_attacked
  jc @@done
  lea bx, [di + RELATIVE_QUEEN_ROOK_CASTLE_CORDS - 1] ; C
  call board_get_piece
  test al, al
  jnz @@done
  mov al, dl
  call is_square_attacked
  jc @@done
  mov dx, bx
  mov al, CASTLE_QUEEN
  call add_move

@@done:
  popa
  ret
endp

; Generates all the pseudo legal moves (may leave the king in check) of the side to move into MOVE_LIST
; Input: Nothing
; Output:
;   MOVE_LIST, MOVE_COUNT
proc gen_pseudo_moves
  pusha

  mov [MOVE_COUNT], 0
  mov al, [WHITE_TURN]
  mov [GEN_COLOR], al

  xor si, si ; SI = From BoardCords
@@square:
  mov bx, si
  call board_get_piece
  test al, al
  jz @@next_square
  mov ah, al
  shr ah, pcColor
  cmp ah, [GEN_COLOR]
  jne @@next_square
  and al, MASK pcType

@@pawn:
  cmp al, PAWN
  jne @@knight
  call gen_pawn
  jmp @@next_square
@@knight:
  cmp al, KNIGHT
  jne @@bishop
  mov di, offset KNIGHT_DIRS
  mov cx, 8
  xor bp, bp
  call gen_steps
  jmp @@next_square
@@bishop:
  cmp al, BISHOP
  jne @@rook
  mov di, offset DIAG_DIRS
  mov cx, 4
  mov bp, 1
  call gen_steps
  jmp @@next_square
@@rook:
  cmp al, ROOK
  jne @@queen
  mov di, offset ORTHO_DIRS
  mov cx, 4
  mov bp, 1
  call gen_steps
  jmp @@next_square
@@queen:
  cmp al, QUEEN
  jne @@king
  mov di, offset ORTHO_DIRS
  mov cx, 8 ; Orthogonals + diagonals
  mov bp, 1
  call gen_steps
  jmp @@next_square
@@king:
  cmp al, KING
  jne @@next_square
  mov di, offset ORTHO_DIRS
  mov cx, 8
  xor bp, bp
  call gen_steps
  call gen_castling

@@next_square:
  inc si
  cmp si, 64
  jb @@square

  popa
  ret
endp

; Checks if a move leaves the mover's own king attacked, by playing it and taking it back.
; The history slot the trial uses (it may hold a redo move) is restored.
; Input:
;   AX = Move (pseudo legal, of the side to move)
; Output:
;   CF = Set if the move leaves the king in check (illegal)
proc move_leaves_check
  pusha
  push es
  push ds
  pop es
  cld

  ; Save the history slot
  mov bx, ax
  mov si, [MOVES_HISTORY_STACK_CURRENT]
  mov di, offset TRIAL_SAVE
  mov cx, SIZE HistEntry
  rep movsb
  mov ax, bx

  mov dl, [WHITE_TURN] ; DL = Mover color
  mov [TRIAL_MODE], 1
  call apply_move
  mov al, dl
  call find_king
  jc @@no_king
  mov al, dl
  xor al, 1
  call is_square_attacked
  jmp @@take_back
@@no_king:
  clc
@@take_back:
  pushf
  call state_undo_move

  mov [TRIAL_MODE], 0

  ; Restore the history slot
  mov si, offset TRIAL_SAVE
  mov di, [MOVES_HISTORY_STACK_CURRENT]
  mov cx, SIZE HistEntry
  cld
  rep movsb
  popf

  pop es
  popa
  ret
endp

; Generates all the legal moves of the side to move into MOVE_LIST
; Input: Nothing
; Output:
;   MOVE_LIST, MOVE_COUNT
proc gen_legal_moves
  pusha

  call gen_pseudo_moves
  mov cx, [MOVE_COUNT]
  xor si, si ; Read index
  xor di, di ; Write index
  jcxz @@done
@@filter:
  mov ax, [MOVE_LIST + si]
  call move_leaves_check
  jc @@next
  mov [MOVE_LIST + di], ax
  add di, 2
@@next:
  add si, 2
  loop @@filter

@@done:
  shr di, 1
  mov [MOVE_COUNT], di
  popa
  ret
endp

; Checks if the side to move has at least one legal move. Overwrites MOVE_LIST.
; Input: Nothing
; Output:
;   CF = Set if there is a legal move
proc has_legal_move
  pusha

  call gen_pseudo_moves
  mov cx, [MOVE_COUNT]
  xor si, si
  jcxz @@none
@@test:
  mov ax, [MOVE_LIST + si]
  call move_leaves_check
  jnc @@found
  add si, 2
  loop @@test

@@none:
  popa
  clc
  ret
@@found:
  popa
  stc
  ret
endp

; Checks if a move is legal in the current position. Overwrites MOVE_LIST.
; Input:
;   AX = Move (with the right flags)
; Output:
;   CF = Set if not legal, else cleared
proc is_move_legal
  push bx
  push cx

  call gen_pseudo_moves
  mov cx, [MOVE_COUNT]
  xor bx, bx
  jcxz @@illegal
@@find:
  cmp [MOVE_LIST + bx], ax
  je @@found
  add bx, 2
  loop @@find

@@illegal:
  pop cx
  pop bx
  stc
  ret
@@found:
  call move_leaves_check
  pop cx
  pop bx
  ret
endp

; Finds the legal move between two squares (input only gives squares, the move gets its flags here).
; For a promotion the first promotion variant is returned: replace its flags with the chosen piece.
; Overwrites MOVE_LIST.
; Input:
;   BX = From BoardCords
;   DX = To BoardCords
; Output:
;   AX = Move (or previous if fails)
;   CF = Set if there is no legal move between the squares
proc find_legal_move
  push bx
  push cx
  push dx
  push si

  ; SI = Wanted From + To
  mov si, dx
  shl si, mvTo
  or si, bx

  call gen_pseudo_moves
  mov cx, [MOVE_COUNT]
  xor bx, bx
  jcxz @@none
@@scan:
  mov dx, [MOVE_LIST + bx]
  and dx, MASK mvTo OR MASK mvFrom
  cmp dx, si
  jne @@next
  push ax
  mov ax, [MOVE_LIST + bx]
  call move_leaves_check
  jc @@illegal
  add sp, 2 ; Drop the saved AX: AX = the found move
  clc
  jmp @@done
@@illegal:
  pop ax
@@next:
  add bx, 2
  loop @@scan

@@none:
  stc
@@done:
  pop si
  pop dx
  pop cx
  pop bx
  ret
endp

; Checks if neither side can ever checkmate: no pawns, rooks or queens, and at most one minor piece,
; or only bishops, all on squares of the same color
; Input: Nothing
; Output:
;   CF = Set if the material is insufficient
proc is_insufficient_material
  pusha

  xor cx, cx ; CL = Knights, CH = Bishops on light squares
  xor dx, dx ; DL = Bishops on dark squares
  xor bx, bx
@@square:
  call board_get_piece
  and al, MASK pcType
  cmp al, PAWN
  je @@sufficient
  cmp al, ROOK
  je @@sufficient
  cmp al, QUEEN
  je @@sufficient
  cmp al, KNIGHT
  jne @@bishop
  inc cl
  jmp @@next_square
@@bishop:
  cmp al, BISHOP
  jne @@next_square
  ; Square color = (X + Y) & 1
  mov ax, bx
  shr ax, bcY
  add ax, bx
  test al, 1
  jz @@light
  inc dl
  jmp @@next_square
@@light:
  inc ch
@@next_square:
  inc bx
  cmp bx, 64
  jb @@square

  ; At most one minor piece
  mov al, cl
  add al, ch
  add al, dl
  cmp al, 1
  jbe @@insufficient
  ; Only bishops, all on one square color
  test cl, cl
  jnz @@sufficient
  test ch, ch
  jz @@insufficient
  test dl, dl
  jz @@insufficient

@@sufficient:
  popa
  clc
  ret
@@insufficient:
  popa
  stc
  ret
endp

; Checks if a side has more than a lone king or a king and a single minor piece
; (used to decide whether a timeout loses or draws - a simplification of the FIDE rule)
; Input:
;   AL = Color (1 = white)
; Output:
;   CF = Set if the side has mating material
proc has_mating_material
  pusha

  mov ah, al ; AH = Color
  xor cl, cl ; CL = Minor pieces
  xor bx, bx
@@square:
  call board_get_piece
  test al, al
  jz @@next_square
  mov dl, al
  shr dl, pcColor
  cmp dl, ah
  jne @@next_square
  and al, MASK pcType
  cmp al, KING
  je @@next_square
  cmp al, KNIGHT
  je @@minor
  cmp al, BISHOP
  jne @@sufficient ; Pawn, rook or queen
@@minor:
  inc cl
  cmp cl, 1
  ja @@sufficient
@@next_square:
  inc bx
  cmp bx, 64
  jb @@square

  popa
  clc
  ret
@@sufficient:
  popa
  stc
  ret
endp

; Evaluates the position of the side to move into GAME_STATUS. Overwrites MOVE_LIST.
; Input: Nothing
; Output:
;   GAME_STATUS
proc evaluate_status
  pusha

  call has_legal_move
  jc @@draws
  mov al, ST_STALEMATE
  call in_check
  jnc @@set
  mov al, ST_CHECKMATE
  jmp @@set

@@draws:
  mov al, ST_DRAW_MATERIAL
  call is_insufficient_material
  jc @@set
  mov al, ST_DRAW_50
  cmp [HALFMOVE_CLOCK], FIFTY_MOVE_LIMIT
  jae @@set
  call state_repetition_count
  cmp ax, 2
  mov al, ST_DRAW_REPETITION
  jae @@set

  mov al, ST_CHECK
  call in_check
  jc @@set
  mov al, ST_ONGOING

@@set:
  mov [GAME_STATUS], al
  popa
  ret
endp

END
