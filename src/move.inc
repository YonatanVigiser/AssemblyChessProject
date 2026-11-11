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
RECORD MoveFlags mvfPromote:2, mvfDoublePushPawn:1, mvfCastleKingside:1, mvfCastleQueenside:1, enPassantCapture:1 
RECORD CastlingState csWhiteK:1, csWhiteQ:1, csBlackK:1, csBlackQ:1
RECORD EnPassantState hasEnPassant:1, enPassantCords:WIDTH BoardCords

RECORD Move mvFlags:4, mvTo:WIDTH BoardCords, mvFrom:WIDTH BoardCords

STRUC HistEntry
  heMove           dw ?
  hePiece          db ?
  heEaten          db ?
  heCastlingBefore db ?
  heEPBefore       db ?
ENDS HistEntry

EMPTY_MOVE EQU 0
