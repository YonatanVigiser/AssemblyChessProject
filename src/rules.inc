MAX_MOVES EQU 320 ; Max pseudo legal moves in a position (legal max is 218)

; GameStatus enum (GAME_STATUS). From ST_CHECKMATE on, the game is over.
ST_ONGOING EQU 0
ST_CHECK EQU 1
ST_CHECKMATE EQU 2
ST_STALEMATE EQU 3
ST_DRAW_MATERIAL EQU 4
ST_DRAW_50 EQU 5
ST_DRAW_REPETITION EQU 6
ST_TIMEOUT EQU 7 ; The side to move ran out of time and lost (from here on, undo / redo are locked)
ST_TIMEOUT_DRAW EQU 8 ; The side to move ran out of time, but the opponent can't checkmate

DATASEG
global MOVE_LIST:word:MAX_MOVES, MOVE_COUNT:word, GAME_STATUS:byte

CODESEG
global is_move_legal:proc, find_legal_move:proc
global gen_pseudo_moves:proc, gen_legal_moves:proc, has_legal_move:proc, move_leaves_check:proc
global evaluate_status:proc, is_insufficient_material:proc, has_mating_material:proc
global is_square_attacked:proc, in_check:proc, find_king:proc, step_cords:proc
