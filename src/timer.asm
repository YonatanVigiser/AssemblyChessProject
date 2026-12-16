IDEAL
MODEL SMALL
p186
LOCALS @@
JUMPS

; Chess clocks: one countdown per player, driven by the BIOS tick counter (18.2 ticks per second).
; Only the clock of the side to move runs. The clocks are drawn in two boxes to the right of the board
; (black on top, white at the bottom, like the board).

include "move.inc"
include "colors.inc"
include "screen.inc"
include "text.inc"
include "gstate.inc"
include "timer.inc"

BIOS_DATA_SEG EQU 40h
BIOS_TICKS_OFFSET EQU 6Ch ; Ticks since midnight (dword)
MAX_TICK_STEP EQU 91 ; Larger steps (the midnight wrap) count as a single tick

CLOCK_BOX_X EQU (BOARD_DRAWING_START_X + 8 * SQUARE_SIZE + 8)
CLOCK_BOX_WIDTH EQU 72
CLOCK_BOX_HEIGHT EQU 32
BLACK_CLOCK_BOX_Y EQU BOARD_DRAWING_START_Y
WHITE_CLOCK_BOX_Y EQU (BOARD_DRAWING_START_Y + 8 * SQUARE_SIZE - CLOCK_BOX_HEIGHT)
CLOCK_TEXT_COL EQU (CLOCK_BOX_X + (CLOCK_BOX_WIDTH - 5 * CHAR_SIZE) / 2) / CHAR_SIZE
CLOCK_LABEL_Y_OFFSET EQU 4
CLOCK_TIME_Y_OFFSET EQU 20

DATASEG
  ; Ticks per player, in TimeControl order (0 = no timer)
  TIME_CONTROL_TICKS dw 0, 1092, 3276, 5460, 10920

  TIMER_ENABLED db 0
  START_TIME dw 0 ; Ticks per player at the start of the game
  TIME_LEFT dw 0, 0 ; In ticks, indexed by color (0 = black, 1 = white)
  SHOWN_SECONDS dw 0, 0 ; The seconds drawn on each clock, to redraw only on a change
  LAST_TICK dw 0

  CLOCK_LABELS dw offset S_BLACK, offset S_WHITE
  S_BLACK db "Black", 0
  S_WHITE db "White", 0
  S_NO_TIME db "--:--", 0
CODESEG

; Sets both clocks to the time control's starting time
; Input:
;   AL = Time control index (TC_NONE disables the clocks)
; Output: Nothing
proc timer_reset
  pusha

  xor bx, bx
  mov bl, al
  shl bx, 1
  mov ax, [TIME_CONTROL_TICKS + bx]
  mov [START_TIME], ax
  mov [TIME_LEFT], ax
  mov [TIME_LEFT + 2], ax
  mov [SHOWN_SECONDS], 0FFFFh
  mov [SHOWN_SECONDS + 2], 0FFFFh
  mov [TIMER_ENABLED], 0
  test bx, bx
  jz @@sync
  mov [TIMER_ENABLED], 1
@@sync:
  call read_ticks
  mov [LAST_TICK], ax

  popa
  ret
endp

; Saves the clocks into the history entry of the last move. Call right after making a move.
; Input: Nothing
; Output: Nothing
proc timer_save_to_history
  push ax
  push bx
  call state_can_undo
  jnc @@done ; No move
  mov bx, [MOVES_HISTORY_STACK_CURRENT]
  sub bx, SIZE HistEntry
  mov ax, [TIME_LEFT]
  mov [(HistEntry PTR bx).heClocks], ax
  add bx, 2 ; White's clock
  mov ax, [TIME_LEFT + 2]
  mov [(HistEntry PTR bx).heClocks], ax
@@done:
  pop bx
  pop ax
  ret
endp

; Sets the clocks to the times saved with the current position (after an undo or a redo)
; Input: Nothing
; Output: Nothing
proc timer_load_from_history
  push ax
  push bx
  push dx

  ; The starting times before the first move
  mov ax, [START_TIME]
  mov dx, ax
  call state_can_undo
  jnc @@set
  mov bx, [MOVES_HISTORY_STACK_CURRENT]
  sub bx, SIZE HistEntry
  mov ax, [(HistEntry PTR bx).heClocks]
  add bx, 2 ; White's clock
  mov dx, [(HistEntry PTR bx).heClocks]
@@set:
  mov [TIME_LEFT], ax
  mov [TIME_LEFT + 2], dx

  pop dx
  pop bx
  pop ax
  ret
endp

; Returns the low word of the BIOS tick counter
; Input: Nothing
; Output:
;   AX = Ticks
proc read_ticks
  push es
  mov ax, BIOS_DATA_SEG
  mov es, ax
  mov ax, [es:BIOS_TICKS_OFFSET]
  pop es
  ret
endp

; Counts the time passed since the last call against the side to move, and redraws its clock when
; the shown seconds change. Call it in the game loop.
; Input:
;   AL = Running (boolean) - the game is on, so the clock of the side to move runs
; Output:
;   CF = Set if the side to move just ran out of time
proc timer_update
  pusha

  ; CX = Ticks since the last call
  mov dx, ax ; DL = Running
  call read_ticks
  mov cx, ax
  sub cx, [LAST_TICK]
  mov [LAST_TICK], ax
  cmp cx, MAX_TICK_STEP
  jbe @@count
  mov cx, 1

@@count:
  test dl, dl
  jz @@no_timeout
  cmp [TIMER_ENABLED], 0
  je @@no_timeout
  jcxz @@no_timeout

  ; BX = Side to move offset
  xor bx, bx
  mov bl, [WHITE_TURN]
  shl bx, 1
  mov ax, [TIME_LEFT + bx]
  sub ax, cx
  jnc @@store
  xor ax, ax
@@store:
  mov [TIME_LEFT + bx], ax
  mov si, ax ; SI = Time left

  call ticks_to_seconds
  cmp ax, [SHOWN_SECONDS + bx]
  je @@test_timeout
  mov al, 1
  call draw_clocks

@@test_timeout:
  test si, si
  jnz @@no_timeout
  popa
  stc
  ret
@@no_timeout:
  popa
  clc
  ret
endp

; Draws both clock boxes. The box of the side to move is highlighted while the game is on.
; Input:
;   AL = Running (boolean)
; Output: Nothing
proc draw_clocks
  pusha
  mov ah, al
  xor bx, bx ; Black
  call draw_clock_box
  inc bx ; White
  call draw_clock_box
  popa
  ret
endp

; Draws one clock box: the player's name and the time left
; Input:
;   BX = Color (0 = black, 1 = white)
;   AH = Running (boolean)
; Output: Nothing
proc draw_clock_box
  pusha

  ; SI = Box color, DL = Label color, DH = Time color
  mov si, BUTTON_DISABLED_BG_COLOR
  mov dx, (INACTIVE_CLOCK_COLOR SHL 8) OR INACTIVE_CLOCK_COLOR
  test ah, ah
  jz @@box_y
  cmp bl, [WHITE_TURN]
  jne @@box_y
  mov si, BUTTON_BG_COLOR
  mov dx, (ACTIVE_CLOCK_COLOR SHL 8) OR TEXT_COLOR
@@box_y:
  ; BP = Box Y
  mov bp, BLACK_CLOCK_BOX_Y
  test bx, bx
  jz @@fill
  mov bp, WHITE_CLOCK_BOX_Y
@@fill:
  pusha
  mov ax, CLOCK_BOX_X
  mov bx, bp
  mov cx, CLOCK_BOX_WIDTH
  mov dx, CLOCK_BOX_HEIGHT
  call fill_rect
  popa

  ; Label, on the box color
  mov cx, si
  mov ch, cl
  mov cl, dl
  push dx
  mov ax, bp
  add ax, CLOCK_LABEL_Y_OFFSET
  shr ax, 3
  mov dh, al
  mov dl, CLOCK_TEXT_COL
  shl bx, 1 ; BX = Word index
  mov si, [CLOCK_LABELS + bx]
  call print_string

  ; Time
  pop ax
  mov cl, ah
  mov ax, bp
  add ax, CLOCK_TIME_Y_OFFSET
  shr ax, 3
  mov dh, al
  mov dl, CLOCK_TEXT_COL
  cmp [TIMER_ENABLED], 0
  jne @@time
  mov si, offset S_NO_TIME
  call print_string
  jmp @@done
@@time:
  mov ax, [TIME_LEFT + bx]
  call print_clock
  call ticks_to_seconds
  mov [SHOWN_SECONDS + bx], ax

@@done:
  popa
  ret
endp

END
