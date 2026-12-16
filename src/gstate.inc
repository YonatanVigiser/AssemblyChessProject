MAX_HISTORY equ 1024

DATASEG
global WHITE_TURN:byte, CASTLING_STATE:byte, EN_PASSANT_STATE:byte
global MOVES_HISTORY_STACK_CURRENT:word

CODESEG
global state_undo_move:proc, state_redo_move:proc, state_flip_turn:proc, make_move:proc
global apply_move:proc, state_reset:proc, state_can_undo:proc, state_can_redo:proc
