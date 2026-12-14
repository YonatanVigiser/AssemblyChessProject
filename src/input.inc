; RawInputKind enum (poll_raw_input)
RAW_NONE EQU 0
RAW_KEY EQU 1
RAW_CLICK EQU 2

DATASEG
global INPUT_PROMOTION_MODE:byte

CODESEG
global poll_raw_input:proc, poll_next_action:proc
