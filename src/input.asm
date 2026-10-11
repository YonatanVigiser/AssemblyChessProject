IDEAL
MODEL SMALL
p186
LOCALS @@

include "actions.inc"

DATASEG
    X_SELECTED_SQUARE db 0
CODESEG

extrn xy_from_pixel:proc

public init, next_action

; Inits the input subsystem
; Input: Nothing
; Output: Nothing
proc init
    ; Init the mouse
    mov ax, 0
    int 33h
    mov ax, 2
    int 33h
endp

proc next_action
endp

END