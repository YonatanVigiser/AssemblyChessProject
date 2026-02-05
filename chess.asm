IDEAL
MODEL SMALL
STACK 1000h
p186
LOCALS @@

DATASEG
	; Bitmaps:

	PAWN: ; 1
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
	
	KNIGHT: ; 2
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

	
	BISHOP: ; 3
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
	
	ROOK: ; 4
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


	QUEEN: ; 5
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
	

	KING: ; 6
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

	; Constants:

	PIECE_COLOR_MAP:
		db 0  ; Either brown or light gray - Should'nt be used
		db 0  ; Black
		db 0  ; Special
		db 9  ; Light Blue
		db 12 ; Light red
	
	PIECES_COLORS db 15, 8

	BOARD_DRAWING_START_X db 50
	BOARD_DRAWING_START_Y db 50

	; Game data:

	COLOR db 0 ; 0 - White, 1 - Black

	SELECTED_NUMBER db -1
	SELECTED_LETTER db -1
	
	SELECTED_START_NUMBER db -1
	SELECTED_START_LETTER db -1
	SELECTED_TARGET_NUMBER db -1
	SELECTED_TARGET_LETTER db -1
	
	BOARD: ; Upper half - square color, Lower half - is_black << 3 | piece type (7 is RESERVED, 0 means no piece, no need for is_black)
		db 0Ch, 1Ah, 0Bh, 1Dh, 0Eh, 1Bh, 0Ah, 1Ch	; 8
		db 19h, 09h, 19h, 09h, 19h, 09h, 19h, 09h	; 7
		db 00h, 10h, 00h, 10h, 00h, 10h, 00h, 10h	; 6
		db 10h, 00h, 10h, 00h, 10h, 00h, 10h, 00h	; 5
		db 00h, 10h, 00h, 10h, 00h, 10h, 00h, 10h	; 4
		db 10h, 00h, 10h, 00h, 10h, 00h, 10h, 00h	; 3
		db 01h, 11h, 01h, 11h, 01h, 11h, 01h, 11h	; 2
		db 14h, 02h, 13h, 05h, 16h, 03h, 12h, 04h	; 1
		;   A  	  B     C     D     E     F     G     H
	
	; Settings:

	ROTATE_ENABLE db 1 ; Should rotate board
	
	; Local function variables:

	DRAW_SQUARE_ENTER_X dw 0
	DRAW_SQUARE_ENTER_Y dw 0
	
CODESEG

;proc illigal_square_value_exception ; AX: illigal value
;	jmp exit ; TEMP!!!!
;endp

; Draw
proc draw_square ; AX: X, BX: Y, DI: Page, SI: VALUE
	pusha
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
			
			; Check the color with piece type
			mov bx, si
			and bx, 07h ; piece type indicator
			jnz @@non_empty_square
			@@empty_sqaure:
				; Test square color
				mov bx, si
				and bx, 10h
				shr bx, 4
				test bx, bx
				jz @@light
				cmp bx, 1
				je @@dark
				cmp bx, 2
				je @@yellow
				jmp @@red
				@@light:
					mov al, 7
					jmp @@bios_call
				@@dark:
					mov al, 6
					jmp @@bios_call
				@@yellow:
					mov al, 14
					jmp @@bios_call
				@@red:
					mov al, 4
					jmp @@bios_call
			@@non_empty_square:
				@@bitmap_offset:
					dec bx ; No need to move for pawn - piece value 1
					shl bx, 8 ; mul by 256 = 16 * 16
					mov ax, offset PAWN ; Start offset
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
					test al, al ; Color 0 - empty_sqaure
					jz @@empty_sqaure
					cmp al, 2 ; Piece
					je @@inner_piece
					mov bx, offset PIECE_COLOR_MAP
					add bl, al
					mov al, [bx]
					jmp @@bios_call
				@@inner_piece:
					mov bx, offset PIECES_COLORS
					mov ax, si
					and ax, 08h ; Only color indicator
					shr ax, 3
					add bx, ax
					mov al, [bx]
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

proc draw_board ; DI: Page, DX: Direction (0 - White side down, 1 - Black side down)
	pusha
	;shl dx, 3 ; Multiply DX by 8
	mov bx, 0 ; Y cord
	@@outer:
		mov ax, 0 ; X cord
		@@inner:
			; Find piece value in BOARD array
			push ax
			push bx
			test dx, dx ; Test if DX is 0
			jz add_offset
			; Flip X:
			mov cx, 7
			sub cx, ax
			mov ax, cx
			; Flip Y:
			mov cx, 7
			sub cx, bx
			mov bx, cx
			add_offset:
			shl bx, 3 ; Multiply Y by 8
			add bx, ax ; Add X
			add bx, offset BOARD ; Add board offset
			mov cx, 0
			mov cl, [bx]
			mov si, cx
			pop bx
			pop ax
			; Calculate cords
			push ax
			push bx
			shl ax, 4 ; Multiply AX by 16
			add ax, [offset BOARD_DRAWING_START_X]
			shl bx, 4 ; Multiply BX by 16
			; IDK why this breaks the board, but for some odd reason it does,
			; and it works perfectly without this for some other unknown reason:
			;add bx, [offset BOARD_DRAWING_START_Y]
			; Call draw func
			call draw_square
			pop bx
			pop ax
			inc ax
			cmp ax, 8
			jne @@inner
		inc bx
		cmp bx, 8
		jne @@outer
	popa
	ret
endp

; Settings changes:
proc switch_rotation
	push ax
	mov al, [offset ROTATE_ENABLE]
	not al
	mov [offset ROTATE_ENABLE], al
	pop ax
	ret
endp

proc test_and_apply_input_numbers ; Input: AX: keyboard input, Output: AX: Is successfull
	cmp al, 30h
	jl @@exit_fail
	cmp al, 39h
	jg @@exit_fail
	sub ax, 30h
	mov [offset SELECTED_NUMBER], al
	mov ax, 0
	ret
	@@exit_fail:
	mov ax, 1
	ret
endp

proc test_and_apply_input_letters ; Input: AX: keyboard input, Output: AX: Is successfull
	cmp al, 5ah
	jng @@upper_case
	sub al, 20h
	@@upper_case:
	cmp al, 41h
	jl @@exit_fail
	cmp al, 48h
	jg @@exit_fail
	sub ax, 41h
	mov [offset SELECTED_LETTER], al
	mov ax, 0
	ret
	@@exit_fail:
	mov ax, 1
	ret
endp

proc keyboard_input ; Output: AX = 0: Nothing should be done, AX = 1: Should quit mainloop
	; Get keyboard input syscall
	mov ah, 0
	int 16h
	; Exit if needed
	cmp al, 03h ; CTRL-C
	je @@should_quit
	cmp al, 1Bh ; ESC
	je @@should_quit
	; Change settings
	; Rotation:
	cmp ah, 52h
	je switch_rotation
	cmp ah, 72h
	je switch_rotation
	; Test inputs
	call test_and_apply_input_numbers
	test ax, ax
	je @@exit
	call test_and_apply_input_letters
	test ax, ax
	je @@exit
	; Nothing meaningful - clear selected targets and starts:
	mov al, -1
	mov [offset SELECTED_START_LETTER], al
	mov [offset SELECTED_START_NUMBER], al
	mov [offset SELECTED_TARGET_LETTER], al
	mov [offset SELECTED_TARGET_LETTER], al
	@@exit:
	xor ax, ax
	ret
	@@should_quit:
	mov ax, 1
	ret
endp

proc move_piece ; Input: AX: From X, BX: From Y, CX: To X, DX: To Y. Cords are from 0 - 7, (0, 0) being black.
	; Save regs
	push dx
	push cx
	; Calculate cords
	mov cx, 8
	sub cx, bx
	sub cx, 1
	mov dx, cx
	shl dl, 3
	add dl, al
	add dx, offset BOARD
	; Get piece info (low 4 bits)
	mov bx, dx
	mov al, [bx]
	shl al, 4
	xor ah, ah
	shr al, 4
	; Restore & save regs 
	pop cx
	pop dx
	push ax
	; Calculate cords
	mov bx, 8
	sub bx, dx
	sub bx, 1
	mov ax, bx
	shl al, 3
	add al, cl
	add ax, offset BOARD
	mov bx, ax
	; Get the piece info at destination (high 4 bits), and or it with the previous
	pop ax
	mov cl, [bx]
	shr cl, 4
	shl cl, 4
	or cl, al
	mov [bx], cl
	ret
endp

proc action_selector ; Selects what should be done, and update things. AX = 0 means nothing, AX = 1 means make_move, AX

endp

proc make_move ; Inputs: None, Outputs: CF set if error. Moves a piece according to selected number and letter, if possible
endp

proc main_game_loop
	game_loop:
		; Set active page to player - if rotate enabled
		;mov ax, [offset ROTATE_ENABLE]
		;test ax, ax
		;mov ah, 05h
		;mov al, [offset COLOR]
		;int 10h
		call keyboard_input
		call make_move
		cmp ax, 1
		je exit_mainloop
		jmp game_loop
	exit_mainloop:
	ret
endp

start:
	mov 	ax, @data
	mov 	ds, ax
	
	; Set video mode
	mov ah, 0
	mov al, 0Dh ; VGA graphics mode, 16 colors, 320x200, 8 pages
	int 10h
	
	; Set active page to 0
	mov ah, 05h
	mov al, 0
	int 10h
		
	; Draw inital board:
	mov dx, 0
	mov di, 0
	call draw_board
	
	mov dx, -1
	mov di, 1
	call draw_board
	
	call main_game_loop
	
exit:
	; Set video mode
	mov ah, 0
	mov al, 03h ; VGA graphics mode, 16 colors, 320x200, 8 pages
	int 10h
	mov 	ax, 4c00h
	int 	21h
END start
