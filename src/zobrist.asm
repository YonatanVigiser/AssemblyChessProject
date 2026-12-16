IDEAL
MODEL SMALL
p186
LOCALS @@
JUMPS

; Zobrist position hashing (32 bit), used to detect repeated positions.
; The random keys are generated at startup (xorshift32), so nothing is stored in the source.

include "pieces.inc"
include "move.inc"
include "board.inc"
include "gstate.inc"
include "zobrist.inc"

DATASEG
  ; Keys are dwords (low word first)
  ZOBRIST_PIECES dw 16 * 64 * 2 dup(0) ; Per (Piece Record, square): offset = Piece << 8 | square << 2
  ZOBRIST_SIDE dw 2 dup(0)             ; White to move
  ZOBRIST_CASTLING dw 16 * 2 dup(0)    ; Per CASTLING_STATE value
  ZOBRIST_EP dw 8 * 2 dup(0)           ; Per en passant file
  label ZOBRIST_END word
CODESEG

; Fills the keys with pseudo random values. Call once at startup.
; Input: Nothing
; Output: Nothing
proc zobrist_init
  pusha

  ; Fixed seed: the same keys every run
  mov ax, 8CA2h
  mov dx, 92D6h
  mov di, offset ZOBRIST_PIECES
@@key:
  call xorshift32
  mov [di], ax
  mov [di + 2], dx
  add di, 4
  cmp di, offset ZOBRIST_END
  jb @@key

  popa
  ret
endp

; Next xorshift32 value: x ^= x << 13; x ^= x >> 17; x ^= x << 5
; Input:
;   DX:AX = x (not 0)
; Output:
;   DX:AX = Next x
proc xorshift32
  push bx
  push cx
  push si

  ; x ^= x << 13
  mov bx, ax
  mov si, dx
  mov cx, 13
@@shift_left_13:
  shl bx, 1
  rcl si, 1
  loop @@shift_left_13
  xor ax, bx
  xor dx, si

  ; x ^= x >> 17
  mov bx, ax
  mov si, dx
  mov cx, 17
@@shift_right_17:
  shr si, 1
  rcr bx, 1
  loop @@shift_right_17
  xor ax, bx
  xor dx, si

  ; x ^= x << 5
  mov bx, ax
  mov si, dx
  mov cx, 5
@@shift_left_5:
  shl bx, 1
  rcl si, 1
  loop @@shift_left_5
  xor ax, bx
  xor dx, si

  pop si
  pop cx
  pop bx
  ret
endp

; Computes the hash of the current position: pieces, side to move, castling rights & en passant file
; Input: Nothing
; Output:
;   DX:AX = Hash
proc compute_hash
  push bx
  push cx
  push si

  xor ax, ax
  xor dx, dx

  xor si, si ; Square
@@square:
  mov bx, si
  push ax
  call board_get_piece
  mov cl, al
  pop ax
  test cl, cl
  jz @@next_square
  ; BX = Piece << 8 | square << 2
  shl bx, 2
  mov bh, cl
  xor ax, [ZOBRIST_PIECES + bx]
  xor dx, [ZOBRIST_PIECES + bx + 2]
@@next_square:
  inc si
  cmp si, 64
  jb @@square

@@side:
  cmp [WHITE_TURN], 0
  je @@castling
  xor ax, [ZOBRIST_SIDE]
  xor dx, [ZOBRIST_SIDE + 2]

@@castling:
  xor bh, bh
  mov bl, [CASTLING_STATE]
  and bl, 0Fh
  shl bx, 2
  xor ax, [ZOBRIST_CASTLING + bx]
  xor dx, [ZOBRIST_CASTLING + bx + 2]

@@en_passant:
  xor bh, bh
  mov bl, [EN_PASSANT_STATE]
  test bl, MASK hasEnPassant
  jz @@done
  and bl, MASK bcX ; File of the pawn that double pushed
  shl bx, 2
  xor ax, [ZOBRIST_EP + bx]
  xor dx, [ZOBRIST_EP + bx + 2]

@@done:
  pop si
  pop cx
  pop bx
  ret
endp

END
