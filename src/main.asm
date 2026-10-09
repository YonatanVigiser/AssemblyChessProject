IDEAL
MODEL SMALL
STACK 1000h
p186
LOCALS @@

DATASEG
	; Constants:
	
	PIECES_COLORS db 15, 8

	; Game data:

	COLOR db 0 ; 0 - White, 1 - Black

	SELECTED_NUMBER db 0
	SELECTED_LETTER db 0
	
	
	; Settings:

	ROTATE_ENABLE db 1 ; Should rotate board
	
CODESEG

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
