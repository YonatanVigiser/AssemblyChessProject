IDEAL
MODEL SMALL
p186
LOCALS @@

INCLUDE sqaure.asm

DATASEG
	BOARD ; Represent Square record
		db 0Ch, 1Ah, 0Bh, 1Dh, 0Eh, 1Bh, 0Ah, 1Ch	; 8
		db 19h, 09h, 19h, 09h, 19h, 09h, 19h, 09h	; 7
		db 00h, 10h, 00h, 10h, 00h, 10h, 00h, 10h	; 6
		db 10h, 00h, 10h, 00h, 10h, 00h, 10h, 00h	; 5
		db 00h, 10h, 00h, 10h, 00h, 10h, 00h, 10h	; 4
		db 10h, 00h, 10h, 00h, 10h, 00h, 10h, 00h	; 3
		db 01h, 11h, 01h, 11h, 01h, 11h, 01h, 11h	; 2
		db 14h, 02h, 13h, 05h, 16h, 03h, 12h, 04h	; 1
		;   A  	  B     C     D     E     F     G     H

CODESEG

proc draw_board ; DX: Direction (0: White side up, 1: Black side up), DI: page
	pusha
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
			@@add_offset:
			shl bx, 3 ; Multiply Y by 8
			add bx, ax ; Add X
			add bx, offset BOARD ; Add board offset
      xor cx, cx
			mov cl, [bx]
			mov si, cx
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

END
