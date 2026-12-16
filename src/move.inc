; mvFlags:
NORMAL_MOVE EQU 0
EN_PASSANT EQU 1
CASTLE_QUEEN EQU 2
CASTLE_KING EQU 3
DOUBLE_PUSH_PAWN EQU 4
PROMOTE_KNIGHT EQU 5
PROMOTE_BISHOP EQU 6
PROMOTE_ROOK EQU 7
PROMOTE_QUEEN EQU 8

include "cords.inc"

; Bitfield flags
RECORD CastlingState csWhiteK:1, csWhiteQ:1, csBlackK:1, csBlackQ:1
RECORD EnPassantState hasEnPassant:1, enPassantCords:WIDTH BoardCords

RECORD Move mvFlags:4, mvTo:WIDTH BoardCords, mvFrom:WIDTH BoardCords

STRUC HistEntry
  heMove           dw ?
  hePiece          db ?
  heEaten          db ?
  heCastlingBefore db ?
  heEPBefore       db ?
  heHalfmoveBefore db ? ; HALFMOVE_CLOCK before the move
  heHashLow        dw ? ; Position hash after the move (for repetition detection)
  heHashHigh       dw ?
  heClocks         dw 2 dup (?) ; Time left after the move, by color (0 = black, 1 = white). Set by the game
ENDS HistEntry

EMPTY_MOVE EQU 0
