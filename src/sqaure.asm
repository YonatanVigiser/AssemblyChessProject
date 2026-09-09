IDEAL
MODEL SMALL
STACK 1000h
p186
LOCALS @@

; Includes 
INCLUDE piece_type.inc
INCLUDE square_color.inc

; Contansts
BOARD_DRAWING_START_X EQU 50
BOARD_DRAWING_START_Y EQU 50

DATASEG
	; Bitmaps
  BITMAPS_START:

  EMPTY:
    db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0

	PAWN:
		db 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0
		db 0, 0, 0, 0, 1, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0
		db 0, 0, 0, 1, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0
		db 0, 0, 0, 1, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0
		db 0, 0, 0, 1, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0
		db 0, 0, 0, 0, 1, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0
		db 0, 0, 0, 0, 0, 1, 2, 2, 2, 1, 0, 0, 0, 0, 0, 0
		db 0, 0, 0, 0, 1, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0
		db 0, 0, 0, 1, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0
		db 0, 0, 0, 0, 1, 1, 2, 2, 2, 1, 1, 0, 0, 0, 0, 0
		db 0, 0, 0, 0, 0, 1, 2, 2, 2, 1, 0, 0, 0, 0, 0, 0
		db 0, 0, 0, 1, 1, 2, 2, 2, 2, 2, 1, 1, 0, 0, 0, 0
		db 0, 0, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0
		db 0, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0
		db 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0
		db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	
	KNIGHT:
		db 0, 0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0
		db 0, 0, 0, 0, 0, 1, 2, 2, 2, 1, 0, 0, 0, 0, 0, 0
		db 0, 0, 0, 0, 1, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0
		db 0, 0, 0, 1, 2, 2, 1, 2, 2, 2, 2, 1, 0, 0, 0, 0
		db 0, 0, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0
		db 0, 1, 2, 2, 2, 2, 1, 2, 2, 2, 2, 2, 1, 0, 0, 0
		db 0, 1, 2, 2, 1, 1, 0, 1, 2, 2, 2, 2, 1, 0, 0, 0
		db 0, 0, 1, 1, 0, 0, 0, 1, 2, 2, 2, 2, 1, 0, 0, 0
		db 0, 0, 0, 0, 0, 0, 1, 2, 2, 2, 2, 2, 1, 0, 0, 0
		db 0, 0, 0, 0, 0, 1, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0
		db 0, 0, 0, 0, 1, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0
		db 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0
		db 0, 0, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0
		db 0, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0
		db 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0
		db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0

	
	BISHOP:
		db 0, 0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0
		db 0, 0, 0, 0, 0, 1, 2, 2, 2, 1, 0, 0, 0, 0, 0, 0
		db 0, 0, 0, 0, 0, 1, 2, 2, 2, 1, 0, 0, 0, 0, 0, 0
		db 0, 0, 0, 0, 1, 2, 2, 2, 2, 1, 1, 0, 0, 0, 0, 0
		db 0, 0, 0, 1, 2, 2, 2, 2, 1, 1, 2, 1, 0, 0, 0, 0
		db 0, 0, 0, 1, 2, 2, 2, 2, 1, 2, 2, 1, 0, 0, 0, 0
		db 0, 0, 0, 1, 2, 2, 2, 1, 1, 2, 2, 1, 0, 0, 0, 0
		db 0, 0, 0, 1, 2, 2, 2, 1, 2, 2, 2, 1, 0, 0, 0, 0
		db 0, 0, 0, 1, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0
		db 0, 0, 0, 0, 1, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0
		db 0, 0, 0, 0, 0, 1, 2, 2, 2, 1, 0, 0, 0, 0, 0, 0
		db 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0
		db 0, 0, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0
		db 0, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0
		db 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0
		db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	
	ROOK:
		db 0, 0, 1, 1, 0, 0, 1, 1, 1, 0, 0, 1, 1, 0, 0, 0
		db 0, 1, 2, 2, 1, 1, 2, 2, 2, 1, 1, 2, 2, 1, 0, 0
		db 0, 1, 2, 2, 1, 1, 2, 2, 2, 1, 1, 2, 2, 1, 0, 0
		db 0, 0, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0
		db 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0
		db 0, 0, 0, 0, 1, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0
		db 0, 0, 0, 0, 1, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0
		db 0, 0, 0, 0, 1, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0
		db 0, 0, 0, 0, 1, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0
		db 0, 0, 0, 0, 1, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0
		db 0, 0, 0, 0, 1, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0
		db 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0
		db 0, 0, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0
		db 0, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0
		db 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0
		db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0


	QUEEN:
		db 0, 0, 0, 0, 1, 1, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0
		db 0, 0, 0, 1, 2, 2, 1, 0, 1, 2, 2, 1, 0, 0, 0, 0
		db 0, 0, 0, 1, 2, 2, 1, 0, 1, 2, 2, 1, 0, 0, 0, 0
		db 0, 1, 1, 0, 1, 2, 1, 0, 1, 2, 1, 0, 1, 1, 0, 0
		db 1, 2, 2, 1, 1, 2, 1, 0, 1, 2, 1, 1, 2, 2, 1, 0
		db 1, 2, 2, 1, 1, 2, 2, 1, 2, 2, 1, 1, 2, 2, 1, 0
		db 0, 1, 2, 2, 1, 1, 2, 1, 2, 1, 1, 2, 2, 1, 0, 0
		db 0, 0, 1, 2, 2, 1, 2, 1, 2, 1, 2, 2, 1, 0, 0, 0
		db 0, 0, 0, 1, 2, 1, 2, 1, 2, 1, 2, 1, 0, 0, 0, 0
		db 0, 0, 0, 1, 2, 2, 2, 1, 2, 2, 2, 1, 0, 0, 0, 0
		db 0, 0, 0, 0, 1, 2, 1, 1, 1, 2, 1, 0, 0, 0, 0, 0
		db 0, 0, 0, 1, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0
		db 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0
		db 0, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0
		db 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0
		db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	

	KING:
		db 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0
		db 0, 0, 0, 0, 0, 0, 1, 2, 1, 0, 0, 0, 0, 0, 0, 0
		db 0, 0, 0, 0, 1, 1, 2, 2, 2, 1, 1, 0, 0, 0, 0, 0
		db 0, 0, 0, 1, 2, 2, 1, 2, 1, 2, 2, 1, 0, 0, 0, 0
		db 0, 0, 1, 2, 2, 1, 1, 1, 1, 1, 2, 2, 1, 0, 0, 0
		db 0, 1, 2, 2, 1, 0, 1, 2, 1, 0, 1, 2, 2, 1, 0, 0
		db 0, 1, 2, 2, 1, 0, 1, 2, 1, 0, 1, 2, 2, 1, 0, 0
		db 0, 1, 2, 2, 1, 0, 1, 2, 1, 0, 1, 2, 2, 1, 0, 0
		db 0, 1, 2, 2, 1, 0, 1, 2, 1, 0, 1, 2, 2, 1, 0, 0
		db 0, 0, 1, 2, 2, 1, 1, 2, 1, 1, 2, 2, 1, 0, 0, 0
		db 0, 0, 0, 1, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0
		db 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0
		db 0, 0, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0
		db 0, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0
		db 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0
		db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0

	
	HIGHLIGHT:
		db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
		db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
		db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
		db 0, 0, 0, 0, 0, 0, 3, 3, 3, 0, 0, 0, 0, 0, 0, 0
		db 0, 0, 0, 0, 0, 3, 3, 3, 3, 3, 0, 0, 0, 0, 0, 0
		db 0, 0, 0, 0, 3, 3, 3, 3, 3, 3, 3, 0, 0, 0, 0, 0
		db 0, 0, 0, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0, 0, 0, 0
		db 0, 0, 0, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0, 0, 0, 0
		db 0, 0, 0, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0, 0, 0, 0
		db 0, 0, 0, 0, 3, 3, 3, 3, 3, 3, 3, 0, 0, 0, 0, 0
		db 0, 0, 0, 0, 0, 3, 3, 3, 3, 3, 0, 0, 0, 0, 0, 0
		db 0, 0, 0, 0, 0, 0, 3, 3, 3, 0, 0, 0, 0, 0, 0, 0
		db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
		db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
		db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
		db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0

  ; Local vars:
	DRAW_SQUARE_ENTER_X dw 0
	DRAW_SQUARE_ENTER_Y dw 0

CODESEG

Piece RECORD color:1, type:PIECES_TYPE_BITS

Square RECORD color:1, highlighted:1, piece:WIDTH Piece

proc draw_square ; AX: X: 0-7, BX: 0-7, DI: Page, SI: Square
	pusha
  ; Each square is 16 bits, so multiply cords by 16
  shl ax, 4
  shl bx, 4
  add ax, BOARD_DRAWING_START_X
  add bx, BOARD_DRAWING_START_Y
	mov [offset DRAW_SQUARE_ENTER_X], ax
	mov [offset DRAW_SQUARE_ENTER_Y], bx
	mov cx, 16
	@@row_drawing_loop:
		push cx
		mov cx, 16
		@@column_drawing_loop:
			push cx
			push ax
			push bx
			mov cx, ax ; X cord for BIOS call
			mov dx, bx ; Y cord for BIOS call
      @@bitmap_offset:
        ; Get the piece type:
        mov bx, si
        and bx, MASK Piece.type
        shl bx, 8 ; mul by 256 = 16 * 16
        mov ax, offset BITMAPS_START ; Start offset
        add ax, bx
      @@offset_in_bitmap:
        add ax, cx ; Add x value offset
        sub ax, [offset DRAW_SQUARE_ENTER_X] ; Subtruct starting X to get relative
        mov bx, dx ; Y value
        sub bx, [offset DRAW_SQUARE_ENTER_Y] ; Subtruct starting Y to get relative
        shl bx, 4 ; mul by 16 the Y value
        add ax, bx
        ; Now move to ax the current color value
        mov bx, ax
        mov al, [bx]
      @@set_color:
        ; Switch based on color value
        test al, al ; Color 0 - empty pixel
        jz @@empty_pixel
        cmp al, 1
        je @@outline_pixel
        jmp @@piece_pixel
      @@empty_pixel:
        mov ax, si
        ; Switch based on highlight / square color
        and ax, MASK Square.color
        shr ax, Square.color

        @@highlight:
          mov al, HIGHLIGHT_COLOR
          jmp @@bios_call
        @@dark_empty:
          mov al, DARK_SQUARE_COLOR
          jmp @@bios_call
        @@light_empty:
          mov al, LIGHT_SQUARE_COLOR
          jmp @@bios_call
      @@outline_pixel:
        mov al, PIECE_OUTLINE_COLOR
        jmp @@bios_call
      @@piece_pixel:
        mov bx, offset PIECES_COLORS
        mov ax, si
        and ax, 08h ; Only color indicator
        shr ax, 3
        add bx, ax
        mov al, [bx]
        @@black_piece:

        @@white_piece:
			@@bios_call:
			mov bx, di ; Page number
			shl bx, 8  ; Shift to BH
			mov ah, 0Ch ; Function code
			int 10h	; Call BIOS write graphics
			; Restore x, y cords:
			pop bx
			pop ax
			inc ax ; Increament X val
			; Loop:
			pop cx ; Restore loop counter
			dec cx
			jz @@exit_inner
			jmp @@column_drawing_loop
		@@exit_inner:
		inc bx ; Increament Y val
		sub ax, 16 ; Restore original X value
		; Loop:
		pop cx ; Restore loop counter
		dec cx
		jz @@exit_outer
		jmp @@row_drawing_loop
	@@exit_outer:
	popa
	ret
endp
