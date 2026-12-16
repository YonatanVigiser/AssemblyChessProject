IDEAL
MODEL SMALL
STACK 1000h
p186
LOCALS @@
JUMPS

; Game status test: sets up a position, plays moves ("u" = undo) and checks evaluate_status:
; check, checkmate, stalemate, insufficient material, the 50-move rule and threefold repetition.
; Built by tests/run_tests.sh in place of main.asm.

include "pieces.inc"
include "move.inc"
include "board.inc"
include "gstate.inc"
include "rules.inc"
include "testlib.inc"

START_FEN EQU <"rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq">

DATASEG
  ; Test cases: FEN, 0, moves, 0, expected GAME_STATUS
  label TESTS byte
  ; Checkmate, and undo resumes the game
  db START_FEN, 0, "f2f3 e7e5 g2g4 d8h4", 0, ST_CHECKMATE
  db START_FEN, 0, "f2f3 e7e5 g2g4 d8h4 u", 0, ST_ONGOING
  db START_FEN, 0, "e2e4 f7f6 d1h5", 0, ST_CHECK
  ; Stalemate
  db "7k/5Q2/6K1/8/8/8/8/8 b -", 0, 0, ST_STALEMATE
  ; Insufficient material: K+N v K, same colored bishops; opposite colored bishops can still mate
  db "8/8/8/4k3/8/8/8/4K2N w -", 0, 0, ST_DRAW_MATERIAL
  db "8/8/8/4k3/8/8/8/2B1K1B1 w -", 0, 0, ST_DRAW_MATERIAL
  db "8/8/8/4k3/8/8/8/2B1KB2 w -", 0, 0, ST_ONGOING
  ; Promotions: check, and under promotions leaving no mating material
  db "4k3/1P6/8/8/8/8/8/4K3 w -", 0, "b7b8q", 0, ST_CHECK
  db "4k3/1P6/8/8/8/8/8/4K3 w -", 0, "b7b8r", 0, ST_CHECK
  db "4k3/1P6/8/8/8/8/8/4K3 w -", 0, "b7b8n", 0, ST_DRAW_MATERIAL
  db "4k3/1P6/8/8/8/8/8/4K3 w -", 0, "b7b8b", 0, ST_DRAW_MATERIAL
  ; 50-move rule: the 100th quiet half move draws, undo restores the clock, a pawn move resets it
  db "8/8/8/4k3/8/8/8/R3K3 w - - 99", 0, "a1a2", 0, ST_DRAW_50
  db "8/8/8/4k3/8/8/8/R3K3 w - - 99", 0, "a1a2 u", 0, ST_ONGOING
  db "4k3/4p3/8/8/8/8/8/R3K3 b - - 99", 0, "e7e6", 0, ST_ONGOING
  ; Threefold repetition: twice is not enough, the third time draws, undo resumes
  db START_FEN, 0, "g1f3 g8f6 f3g1 f6g8", 0, ST_ONGOING
  db START_FEN, 0, "g1f3 g8f6 f3g1 f6g8 g1f3 g8f6 f3g1 f6g8", 0, ST_DRAW_REPETITION
  db START_FEN, 0, "g1f3 g8f6 f3g1 f6g8 g1f3 g8f6 f3g1 f6g8 u", 0, ST_ONGOING
  ; Same pieces but castling rights lost: a different position
  db START_FEN, 0, "e2e4 e7e5 e1e2 e8e7 e2e1 e7e8 e1e2 e8e7 e2e1 e7e8", 0, ST_ONGOING
  db START_FEN, 0, "e2e4 e7e5 e1e2 e8e7 e2e1 e7e8 e1e2 e8e7 e2e1 e7e8 e1e2 e8e7 e2e1 e7e8", 0, ST_DRAW_REPETITION
  db 0 ; End

  CASE_NUMBER dw 0

  S_CASE db "case ", 0
  S_STATUS db " status ", 0
  S_EXPECTED db " expected ", 0
  S_ILLEGAL db " (illegal move)", 0
CODESEG

start:
  mov ax, @data
  mov ds, ax
  call test_init

  mov si, offset TESTS
@@case:
  cmp [byte si], 0
  je @@finish
  inc [CASE_NUMBER]

  push si
  mov si, offset S_CASE
  call append_string
  mov ax, [CASE_NUMBER]
  xor dx, dx
  call append_number
  pop si

  ; Position
  call set_fen
@@skip_fen:
  lodsb
  test al, al
  jnz @@skip_fen

  ; Moves (BP = illegal move flag)
  xor bp, bp
  call play_moves
  adc bp, 0
@@skip_moves:
  lodsb
  test al, al
  jnz @@skip_moves

  call evaluate_status

  ; Result
  lodsb ; AL = Expected status
  push si
  push ax
  mov si, offset S_STATUS
  call append_string
  xor ah, ah
  mov al, [GAME_STATUS]
  xor dx, dx
  call append_number
  mov si, offset S_EXPECTED
  call append_string
  pop ax
  push ax
  xor ah, ah
  call append_number
  test bp, bp
  jz @@legal
  mov si, offset S_ILLEGAL
  call append_string
@@legal:
  pop ax
  cmp al, [GAME_STATUS]
  jne @@result
  test bp, bp
@@result:
  call append_result
  pop si
  jmp @@case

@@finish:
  call test_finish
END start
