; TimeControl enum (index into TIME_CONTROL_TICKS)
TC_NONE EQU 0
TC_1_MIN EQU 1
TC_3_MIN EQU 2
TC_5_MIN EQU 3
TC_10_MIN EQU 4
TIME_CONTROL_COUNT EQU 5

CODESEG
global timer_reset:proc, timer_update:proc, draw_clocks:proc
global timer_save_to_history:proc, timer_load_from_history:proc
