MAX_MOVES EQU 320 ; Max pseudo legal moves in a position (legal max is 218)

DATASEG
global MOVE_LIST:word:MAX_MOVES, MOVE_COUNT:word

CODESEG
global is_move_legal:proc, find_legal_move:proc
global gen_pseudo_moves:proc, gen_legal_moves:proc, has_legal_move:proc, move_leaves_check:proc
global is_square_attacked:proc, in_check:proc, find_king:proc, step_cords:proc
