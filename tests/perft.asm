IDEAL
MODEL SMALL
STACK 1000h
p186
LOCALS @@
JUMPS

; Perft test: counts the legal move tree leaves of known positions to a fixed depth and compares them
; to the published results (https://www.chessprogramming.org/Perft_Results).
; It exercises move generation, check detection and apply_move / state_undo_move.
; Built by tests/run_tests.sh in place of main.asm. Writes the results to stdout and C:\PERFT.TXT.

include "pieces.inc"
include "move.inc"
include "board.inc"
include "gstate.inc"
include "rules.inc"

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

  PIECE_CHARS db "PNBRQKpnbrqk"

  PERFT_LISTS dw (MAX_DEPTH + 1) * MAX_MOVES dup(0) ; Move list per depth

  FAILS dw 0
  CASE_NUMBER dw 0
  CASE_DEPTH dw 0
  EXPECTED_LOW dw 0
  EXPECTED_HIGH dw 0

  S_CASE db "case ", 0
  S_DEPTH db " depth ", 0
  S_GOT db " got ", 0
  S_EXPECTED db " expected ", 0
  S_OK db " OK", 13, 10, 0
  S_FAIL db " FAIL", 13, 10, 0
  S_ALL_OK db "ALL OK", 13, 10, 0
  S_FAILED db "FAILED", 13, 10, 0
  FILE_NAME db "C:\PERFT.TXT", 0

  RESULT_BUF db 1024 dup(0)
CODESEG

; Sets up a position from a FEN prefix (placement, side to move, castling rights)
; Input:
;   SI = FEN (0-terminated)
; Output: Nothing
proc set_fen
  pusha

  ; Empty board, fresh state
  call board_reset
  xor bx, bx
@@clear:
  mov al, EMPTY_PIECE
  call board_place_piece
  inc bx
  cmp bx, 64
  jb @@clear
  call state_reset
  mov [CASTLING_STATE], 0

  xor dx, dx ; DL = X, DH = Y
@@placement:
  lodsb
  cmp al, ' '
  je @@side
  cmp al, '/'
  jne @@digit
  inc dh
  xor dl, dl
  jmp @@placement
@@digit:
  cmp al, '1'
  jb @@piece
  cmp al, '8'
  ja @@piece
  sub al, '0'
  add dl, al
  jmp @@placement
@@piece:
  mov di, offset PIECE_CHARS
  mov cx, 12
  repne scasb
  jne @@placement ; Unknown char
  ; AX = index (0-11): type = index % 6 + 1, color = index < 6 (white)
  mov ax, 11
  sub ax, cx
  mov bl, 6
  div bl ; AL = 0 white / 1 black, AH = type - 1
  xor al, 1
  shl al, pcColor
  inc ah
  or al, ah
  ; BX = Y * 8 + X
  xor bx, bx
  mov bl, dh
  shl bl, bcY
  or bl, dl
  call board_place_piece
  inc dl
  jmp @@placement

@@side:
  lodsb
  mov [WHITE_TURN], 1
  cmp al, 'w'
  je @@castling
  mov [WHITE_TURN], 0
@@castling:
  lodsb ; Space
@@castling_char:
  lodsb
  cmp al, 'K'
  jne @@white_queen
  or [CASTLING_STATE], MASK csWhiteK
@@white_queen:
  cmp al, 'Q'
  jne @@black_king
  or [CASTLING_STATE], MASK csWhiteQ
@@black_king:
  cmp al, 'k'
  jne @@black_queen
  or [CASTLING_STATE], MASK csBlackK
@@black_queen:
  cmp al, 'q'
  jne @@next_castling_char
  or [CASTLING_STATE], MASK csBlackQ
@@next_castling_char:
  test al, al
  jz @@done
  cmp al, ' '
  jne @@castling_char

@@done:
  popa
  ret
endp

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

; Appends a 0-terminated string
; Input:
;   SI = String
;   DI = Destination
; Output:
;   DI = After the appended string
proc append_string
  push ax
  push si
@@char:
  lodsb
  test al, al
  jz @@done
  stosb
  jmp @@char
@@done:
  pop si
  pop ax
  ret
endp

; Appends an unsigned 32 bit number in decimal
; Input:
;   DX:AX = Number
;   DI = Destination
; Output:
;   DI = After the appended number
proc append_number
  push ax
  push bx
  push cx
  push dx
  push si

  mov bx, 10
  xor cx, cx
@@divide:
  ; DX:AX /= 10, the remainder is the next digit
  mov si, ax
  mov ax, dx
  xor dx, dx
  div bx
  xchg ax, si
  div bx
  push dx
  inc cx
  mov dx, si
  mov si, ax
  or si, dx
  jnz @@divide
@@digit:
  pop ax
  add al, '0'
  stosb
  loop @@digit

  pop si
  pop dx
  pop cx
  pop bx
  pop ax
  ret
endp

start:
  mov ax, @data
  mov ds, ax
  mov es, ax
  cld

  mov di, offset RESULT_BUF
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

  mov si, offset S_OK
  cmp ax, [EXPECTED_LOW]
  jne @@failed
  cmp dx, [EXPECTED_HIGH]
  je @@result
@@failed:
  inc [FAILS]
  mov si, offset S_FAIL
@@result:
  call append_string
  pop si
  jmp @@case

@@finish:
  mov si, offset S_ALL_OK
  cmp [FAILS], 0
  je @@summary
  mov si, offset S_FAILED
@@summary:
  call append_string

  ; CX = Result length
  mov cx, di
  sub cx, offset RESULT_BUF

  ; Write to stdout
  mov ah, 40h
  mov bx, 1
  mov dx, offset RESULT_BUF
  push cx
  int 21h
  pop cx

  ; Write to the result file
  push cx
  mov ah, 3Ch ; Create
  xor cx, cx
  mov dx, offset FILE_NAME
  int 21h
  pop cx
  jc @@exit
  mov bx, ax
  mov ah, 40h
  mov dx, offset RESULT_BUF
  int 21h
  mov ah, 3Eh ; Close
  int 21h

@@exit:
  mov ax, [FAILS]
  mov ah, 4Ch
  int 21h
END start
