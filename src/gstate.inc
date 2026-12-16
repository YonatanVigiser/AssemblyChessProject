MAX_HISTORY equ 1024
FIFTY_MOVE_LIMIT equ 100 ; Half moves without a capture or a pawn move

DATASEG
global WHITE_TURN:byte, CASTLING_STATE:byte, EN_PASSANT_STATE:byte
global MOVES_HISTORY_STACK_CURRENT:word, HALFMOVE_CLOCK:byte, TRIAL_MODE:byte

CODESEG
global state_undo_move:proc, state_redo_move:proc, state_flip_turn:proc, make_move:proc
global apply_move:proc, state_reset:proc, state_can_undo:proc, state_can_redo:proc
global state_init_hash:proc, state_repetition_count:proc
