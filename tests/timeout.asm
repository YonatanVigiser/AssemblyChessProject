IDEAL
MODEL SMALL
STACK 1000h
p186
LOCALS @@
JUMPS

; Timeout test: checks has_mating_material, which decides whether running out of time loses
; (the opponent has mating material) or draws. Built by tests/run_tests.sh in place of main.asm.

include "rules.inc"
include "testlib.inc"

DATASEG
  ; Test cases: FEN, 0, color (1 = white), expected (1 = has mating material)
  label TESTS byte
  db "4k3/8/8/8/8/8/8/4K3 w -", 0, 1, 0 ; Lone king
  db "4k3/8/8/8/8/8/8/4K1N1 w -", 0, 1, 0 ; King + knight
  db "4k3/8/8/8/8/8/8/4KB2 w -", 0, 1, 0 ; King + bishop
  db "4k3/8/8/8/8/8/8/3NKB2 w -", 0, 1, 1 ; King + 2 minor pieces
  db "4k3/8/8/8/8/8/P7/4K3 w -", 0, 1, 1 ; King + pawn
  db "4k3/8/8/8/8/8/8/R3K3 w -", 0, 1, 1 ; King + rook
  db "3qk3/8/8/8/8/8/8/4K1N1 w -", 0, 1, 0 ; Only the opponent's pieces count
  db "3qk3/8/8/8/8/8/8/4K1N1 w -", 0, 0, 1 ; Black: king + queen
  db "4kn2/8/8/8/8/8/8/R3K3 w -", 0, 0, 0 ; Black: king + knight
  db 0 ; End

  CASE_NUMBER dw 0

  S_CASE db "case ", 0
  S_RESULT db " mating material ", 0
  S_EXPECTED db " expected ", 0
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

  ; BX = Result
  lodsb ; AL = Color
  call has_mating_material
  mov bx, 0
  adc bx, 0

  lodsb ; AL = Expected
  push si
  push ax
  mov si, offset S_RESULT
  call append_string
  mov ax, bx
  xor dx, dx
  call append_number
  mov si, offset S_EXPECTED
  call append_string
  pop ax
  push ax
  xor ah, ah
  call append_number
  pop ax
  cmp al, bl
  call append_result
  pop si
  jmp @@case

@@finish:
  call test_finish
END start
