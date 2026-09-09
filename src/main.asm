IDEAL
MODEL SMALL
STACK 1000h
p186
LOCALS @@

DATASEG
	; Bitmaps:

	; Constants:
	
	PIECES_COLORS db 15, 8

	; Game data:

	COLOR db 0 ; 0 - White, 1 - Black

	SELECTED_NUMBER db 0
	SELECTED_LETTER db 0
	
	BOARD: ; Upper half - square color | highlighted << 2, Lower half - is_black << 3 | piece type (7 is RESERVED, 0 means no piece, no need for is_black)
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

	
CODESEG

;proc illigal_square_value_exception ; AX: illigal value
;	jmp exit ; TEMP!!!!
;endp

; Draw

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
	; Nothing meaningful - clear selected:
	xor ax, ax
	mov [offset SELECTED_NUMBER], al
	mov [offset SELECTED_LETTER], al
	@@exit:
	xor ax, ax
	ret
	@@should_quit:
	mov ax, 1
	ret

endp

proc main_game_loop
	pusha
	game_loop:
		; Set active page to player - if rotate enabled
		mov ax, [offset ROTATE_ENABLE]
		test ax, ax
		jz keyboard_input
		mov ah, 05h
		mov al, [offset COLOR]
		int 10h
		call keyboard_input
		cmp ax, 1
		je exit_mainloop
		jmp game_loop
	exit_mainloop:
	popa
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
	
	; Test draw square function:
	mov dx, 0
	mov di, 0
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
