DATASEG
global RESULT_BUF:byte:2048, FAILS:word

CODESEG
global test_init:proc, test_finish:proc, set_fen:proc, play_moves:proc
global append_string:proc, append_number:proc, append_result:proc
