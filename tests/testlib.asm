IDEAL
MODEL SMALL
p186
LOCALS @@
JUMPS

; Shared test helpers: position setup from FEN, playing moves, building and writing the results.
; Results go to stdout and C:\RESULT.TXT, ending with "ALL OK" or "FAILED" (read by tests/run_tests.sh).

include "pieces.inc"
include "move.inc"
include "board.inc"
include "gstate.inc"
include "rules.inc"
include "zobrist.inc"
include "testlib.inc"

DATASEG
  PIECE_CHARS db "PNBRQKpnbrqk"
  PROMO_CHARS db "nbrq" ; PROMOTE_KNIGHT ... PROMOTE_QUEEN order

  FAILS dw 0
  RESULT_BUF db 2048 dup(0)

  S_OK db " OK", 13, 10, 0
  S_FAIL db " FAIL", 13, 10, 0
  S_ALL_OK db "ALL OK", 13, 10, 0
  S_FAILED db "FAILED", 13, 10, 0
  FILE_NAME db "C:\RESULT.TXT", 0
CODESEG

; Initializes the modules the tests need, and the direction flag
; Input: Nothing
; Output:
;   ES = DS, DI = RESULT_BUF
proc test_init
  push ds
  pop es
  cld
  call zobrist_init
  mov di, offset RESULT_BUF
  ret
endp

; Sets up a position from FEN fields: placement, side to move, castling rights,
; en passant square (ignored) and half move clock (optional)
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

  ; En passant square: skipped
@@en_passant:
  lodsb
  test al, al
  jz @@done
  cmp al, ' '
  jne @@en_passant

  ; Half move clock
  xor ah, ah
@@halfmove:
  lodsb
  sub al, '0'
  cmp al, 9
  ja @@halfmove_done
  mov bl, al
  mov al, ah
  mov cl, 10
  mul cl
  add al, bl
  mov ah, al
  jmp @@halfmove
@@halfmove_done:
  mov [HALFMOVE_CLOCK], ah

@@done:
  call state_init_hash
  popa
  ret
endp

; Plays moves given as text: "e2e4 e7e8q ...", "u" undoes a move
; Input:
;   SI = Moves (0-terminated, space separated)
; Output:
;   CF = Set if a move was illegal (the following moves are not played)
proc play_moves
  pusha

@@token:
  lodsb
  test al, al
  jz @@done
  cmp al, ' '
  je @@token
  cmp al, 'u'
  jne @@move
  call state_undo_move
  jmp @@token

@@move:
  ; BX = From, DX = To
  dec si
  call parse_square
  mov bx, ax
  call parse_square
  mov dx, ax
  call find_legal_move
  jc @@illegal

  ; Promotion piece
  mov cl, [si]
  push ax
  push di
  push cx
  mov al, cl
  mov di, offset PROMO_CHARS
  mov cx, 4
  repne scasb
  mov bx, cx
  pop cx
  pop di
  pop ax
  jne @@make
  inc si
  ; Flags = PROMOTE_QUEEN - remaining count
  and ax, NOT MASK mvFlags
  mov cx, PROMOTE_QUEEN
  sub cx, bx
  shl cx, mvFlags
  or ax, cx
@@make:
  call make_move
  jc @@illegal
  jmp @@token

@@done:
  popa
  clc
  ret
@@illegal:
  popa
  stc
  ret
endp

; Parses a square ("e2")
; Input:
;   SI = Text
; Output:
;   AX = BoardCords
;   SI = After the square
proc parse_square
  push bx
  lodsb
  sub al, 'a'
  mov bl, al ; X
  lodsb
  mov ah, '8'
  sub ah, al ; Y (rank 8 = 0)
  mov al, ah
  shl al, bcY
  or al, bl
  xor ah, ah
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

; Appends " OK" or " FAIL" (counting the failure) and a line break
; Input:
;   ZF = Set if the test passed
;   DI = Destination
; Output:
;   DI = After the appended text
proc append_result
  push si
  mov si, offset S_OK
  je @@append
  inc [FAILS]
  mov si, offset S_FAIL
@@append:
  call append_string
  pop si
  ret
endp

; Appends the summary, writes the results to stdout and C:\RESULT.TXT, and exits
; Input:
;   DI = End of the results in RESULT_BUF
; Output: Does not return
proc test_finish
  mov si, offset S_ALL_OK
  cmp [FAILS], 0
  je @@summary
  mov si, offset S_FAILED
@@summary:
  call append_string

  ; CX = Results length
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
endp

END
