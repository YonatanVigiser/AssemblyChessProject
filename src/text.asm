IDEAL
MODEL SMALL
p186
LOCALS @@
JUMPS

; Text & simple shapes drawing, using the BIOS 8x8 ROM font rendered directly to the framebuffer
; (so text can be drawn on any background, at any pixel position).

include "screen.inc"
include "colors.inc"
include "text.inc"

DATASEG
  FONT_PTR dd 0 ; Far pointer to the BIOS 8x8 font (chars 0-127, 8 bytes each)
  CLOCK_BUFFER db "00:00", 0

  ; Tiny 3x5 font for the board coordinates: '1'-'8', then 'a'-'h'. 5 rows per char, bit 2 = left pixel
  TINY_FONT db 010b, 110b, 010b, 010b, 111b ; 1
            db 110b, 001b, 010b, 100b, 111b ; 2
            db 110b, 001b, 010b, 001b, 110b ; 3
            db 101b, 101b, 111b, 001b, 001b ; 4
            db 111b, 100b, 110b, 001b, 110b ; 5
            db 011b, 100b, 110b, 101b, 010b ; 6
            db 111b, 001b, 010b, 010b, 010b ; 7
            db 010b, 101b, 010b, 101b, 010b ; 8
            db 000b, 011b, 101b, 101b, 011b ; a
            db 100b, 110b, 101b, 101b, 110b ; b
            db 000b, 011b, 100b, 100b, 011b ; c
            db 001b, 011b, 101b, 101b, 011b ; d
            db 000b, 011b, 111b, 100b, 011b ; e
            db 011b, 100b, 110b, 100b, 100b ; f
            db 011b, 101b, 011b, 001b, 110b ; g
            db 100b, 100b, 110b, 101b, 101b ; h
CODESEG

; Loads the BIOS 8x8 font pointer. Must be called once, before printing anything.
; Input: Nothing
; Output: Nothing
proc text_init
  pusha
  push es

  mov ax, 1130h ; Get font information
  mov bh, 03h   ; ROM 8x8 font (chars 0-127)
  int 10h       ; ES:BP = font table
  mov [word FONT_PTR], bp
  mov [word FONT_PTR + 2], es

  pop es
  popa
  ret
endp

; Prints a 0-terminated string at a text cell position (8x8 grid, 40 cols x 25 rows)
; Input:
;   DH = Row (0-24)
;   DL = Column (0-39)
;   CL = Foreground color
;   CH = Background color (TRANSPARENT_COLOR to keep the background)
;   SI = String offset (0-terminated)
; Output: Nothing
proc print_string
  push ax
  push bx

  xor ax, ax
  mov al, dl
  shl ax, 3 ; col * 8
  xor bx, bx
  mov bl, dh
  shl bx, 3 ; row * 8
  call print_string_px

  pop bx
  pop ax
  ret
endp

; Prints a 0-terminated string at a pixel position
; Input:
;   AX = Pixel X
;   BX = Pixel Y
;   CL = Foreground color
;   CH = Background color (TRANSPARENT_COLOR to keep the background)
;   SI = String offset (0-terminated)
; Output: Nothing
proc print_string_px
  pusha
  push es
  call hide_mouse
  cld

  call pixel_draw_offset ; ES:DI = first char offset
  mov bx, cx ; BL = Foreground, BH = Background
@@char:
  lodsb
  test al, al
  jz @@done
  call draw_char
  add di, CHAR_SIZE
  jmp @@char

@@done:
  call show_mouse
  pop es
  popa
  ret
endp

; Draws one 8x8 char
; Input:
;   AL = Char (0-127)
;   ES:DI = Screen draw offset
;   BL = Foreground color
;   BH = Background color (TRANSPARENT_COLOR to keep the background)
; Output: Nothing
proc draw_char
  pusha
  push ds
  cld

  ; DS:SI = Char bitmap
  and ax, 7Fh
  shl ax, 3 ; char * 8 bytes
  lds si, [FONT_PTR]
  add si, ax

  mov dx, CHAR_SIZE ; Rows
@@row:
  lodsb
  mov ah, al ; AH = row bits, MSB = leftmost pixel
  mov cx, CHAR_SIZE
@@pixel:
  shl ah, 1
  jnc @@background
  mov [es:di], bl
  jmp @@next
@@background:
  cmp bh, TRANSPARENT_COLOR
  je @@next
  mov [es:di], bh
@@next:
  inc di
  loop @@pixel
  add di, SCREEN_WIDTH - CHAR_SIZE
  dec dx
  jnz @@row

  pop ds
  popa
  ret
endp

; Prints a clock value as MM:SS (seconds rounded up, minutes capped at 99)
; Input:
;   AX = Time in BIOS ticks (18.2 per second)
;   DH = Row
;   DL = Column
;   CL = Foreground color
;   CH = Background color (TRANSPARENT_COLOR to keep the background)
; Output: Nothing
proc print_clock
  pusha
  push dx ; Save row/column

  call ticks_to_seconds

  ; AX = Minutes, DX = Seconds
  xor dx, dx
  mov bx, 60
  div bx
  cmp ax, 99
  jbe @@format
  mov ax, 99
@@format:
  mov bl, 10
  div bl ; AL = Tens, AH = Units
  add ax, 3030h ; To ASCII digits
  mov [CLOCK_BUFFER], al
  mov [CLOCK_BUFFER + 1], ah
  mov ax, dx
  div bl
  add ax, 3030h
  mov [CLOCK_BUFFER + 3], al
  mov [CLOCK_BUFFER + 4], ah

  pop dx ; Restore row/column
  mov si, offset CLOCK_BUFFER
  call print_string

  popa
  ret
endp

; Draws a char of the tiny 3x5 font, on a transparent background
; Input:
;   DL = Char ('1'-'8' or 'a'-'h')
;   AX = Pixel X
;   BX = Pixel Y
;   CL = Color
; Output: Nothing
proc print_tiny_char
  pusha
  push es
  call hide_mouse

  call pixel_draw_offset ; ES:DI = Top left

  ; SI = Glyph
  xor dh, dh
  sub dl, '1'
  cmp dl, 8
  jb @@glyph
  sub dl, 'a' - '1' - 8
@@glyph:
  mov si, dx
  shl si, 2
  add si, dx ; * 5
  add si, offset TINY_FONT

  mov dx, 5 ; Rows
@@row:
  mov ah, [si]
  shl ah, 5 ; Bit 2 -> bit 7
  mov bx, 3 ; Pixels
@@pixel:
  shl ah, 1
  jnc @@next
  mov [es:di], cl
@@next:
  inc di
  dec bx
  jnz @@pixel
  add di, SCREEN_WIDTH - 3
  inc si
  dec dx
  jnz @@row

  call show_mouse
  pop es
  popa
  ret
endp

; Converts BIOS ticks to whole seconds, rounded up
; Input:
;   AX = Time in BIOS ticks (18.2 per second)
; Output:
;   AX = Seconds
proc ticks_to_seconds
  push bx
  push dx
  ; AX = (ticks * 10 + 181) / 182
  mov bx, 10
  mul bx ; DX:AX = ticks * 10
  add ax, 181
  adc dx, 0
  mov bx, 182
  div bx
  pop dx
  pop bx
  ret
endp

; Fills a rectangle with a color
; Input:
;   AX = Pixel X
;   BX = Pixel Y
;   CX = Width
;   DX = Height
;   SI = Color (low byte)
; Output: Nothing
proc fill_rect
  pusha
  push es
  call hide_mouse
  cld

  test cx, cx
  jz @@done
  test dx, dx
  jz @@done

  call pixel_draw_offset ; ES:DI = top left
  mov ax, si ; AL = Color
@@row:
  push cx
  push di
  rep stosb
  pop di
  pop cx
  add di, SCREEN_WIDTH
  dec dx
  jnz @@row

@@done:
  call show_mouse
  pop es
  popa
  ret
endp

; Fills the whole screen with a color
; Input:
;   AL = Color
; Output: Nothing
proc clear_screen
  pusha
  push es
  call hide_mouse
  cld

  mov ah, al
  mov bx, VIDEO_SEG
  mov es, bx
  xor di, di
  mov cx, SCREEN_WIDTH * SCREEN_HIGTH / 2
  rep stosw

  call show_mouse
  pop es
  popa
  ret
endp

END
