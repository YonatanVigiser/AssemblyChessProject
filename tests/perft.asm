IDEAL
MODEL SMALL
STACK 1000h
p186
LOCALS @@
JUMPS

; Perft test: counts the legal move tree leaves of known positions to a fixed depth and compares them
; to the published results (https://www.chessprogramming.org/Perft_Results).
; It exercises move generation, check detection and apply_move / state_undo_move.
; Built by tests/run_tests.sh in place of main.asm.

include "pieces.inc"
include "move.inc"
include "board.inc"
include "gstate.inc"
include "rules.inc"
include "testlib.inc"

MAX_DEPTH EQU 4

DATASEG
  ; Test cases: FEN (placement, side, castling - no en passant square), 0, depth, expected leaves (dword)
  label TESTS byte
  db "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq", 0, 1
  dd 20
  db "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq", 0, 2
  dd 400
  db "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq", 0, 3
  dd 8902
  db "r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq", 0, 1
  dd 48
  db "r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq", 0, 2
  dd 2039
  db "r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq", 0, 3
  dd 97862
  db "8/2p5/3p4/KP5r/1R3p1k/8/4P1P1/8 w -", 0, 4
  dd 43238
  db "r3k2r/Pppp1ppp/1b3nbN/nP6/BBP1P3/q4N2/Pp1P2PP/R2Q1RK1 w kq", 0, 3
  dd 9467
  db "rnbq1k1r/pp1Pbppp/2p5/8/2B5/8/PPP1NnPP/RNBQK2R w KQ", 0, 3
  dd 62379
  db 0 ; End

  PERFT_LISTS dw (MAX_DEPTH + 1) * MAX_MOVES dup(0) ; Move list per depth

  CASE_NUMBER dw 0
  CASE_DEPTH dw 0
  EXPECTED_LOW dw 0
  EXPECTED_HIGH dw 0

  S_CASE db "case ", 0
  S_DEPTH db " depth ", 0
  S_GOT db " got ", 0
  S_EXPECTED db " expected ", 0
CODESEG

; Counts the leaves of the legal move tree
; Input:
;   CX = Depth (1 - MAX_DEPTH)
; Output:
;   DX:AX = Leaves count
proc perft
  call gen_legal_moves
  cmp cx, 1
  ja @@recurse
  mov ax, [MOVE_COUNT]
  xor dx, dx
  ret

@@recurse:
  push bx
  push si
  push di
  push bp

  ; BP = This depth's move list
  mov ax, MAX_MOVES * 2
  mul cx
  add ax, offset PERFT_LISTS
  mov bp, ax

  ; Copy MOVE_LIST there, BX = moves count
  push cx
  mov cx, [MOVE_COUNT]
  mov bx, cx
  mov si, offset MOVE_LIST
  mov di, bp
  rep movsw
  pop cx

  xor si, si ; DI:SI = Total
  xor di, di
  test bx, bx
  jz @@done
@@move:
  mov ax, [ds:bp]
  call apply_move
  dec cx
  call perft
  inc cx
  add si, ax
  adc di, dx
  call state_undo_move
  add bp, 2
  dec bx
  jnz @@move

@@done:
  mov ax, si
  mov dx, di
  pop bp
  pop di
  pop si
  pop bx
  ret
endp

start:
  mov ax, @data
  mov ds, ax
  call test_init

  mov si, offset TESTS
@@case:
  cmp [byte si], 0
  je @@finish
  inc [CASE_NUMBER]

  call set_fen
@@skip_fen:
  lodsb
  test al, al
  jnz @@skip_fen
  lodsb
  xor ah, ah
  mov [CASE_DEPTH], ax
  lodsw
  mov [EXPECTED_LOW], ax
  lodsw
  mov [EXPECTED_HIGH], ax

  push si
  mov si, offset S_CASE
  call append_string
  mov ax, [CASE_NUMBER]
  xor dx, dx
  call append_number
  mov si, offset S_DEPTH
  call append_string
  mov ax, [CASE_DEPTH]
  call append_number

  mov cx, [CASE_DEPTH]
  call perft

  mov si, offset S_GOT
  call append_string
  call append_number
  mov si, offset S_EXPECTED
  call append_string
  push ax
  push dx
  mov ax, [EXPECTED_LOW]
  mov dx, [EXPECTED_HIGH]
  call append_number
  pop dx
  pop ax

  cmp ax, [EXPECTED_LOW]
  jne @@result
  cmp dx, [EXPECTED_HIGH]
@@result:
  call append_result
  pop si
  jmp @@case

@@finish:
  call test_finish
END start
