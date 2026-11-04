NO_UNPASSANT EQU 0
EN_PASSANT_LEFT EQU 1
EN_PASSANT_RIGHT EQU 2

include "pieces.inc"
include "cords.inc"

RECORD MOVE_FLAGS mfEnPassant:2, mfPromote:3, mfCastleKing:1, mfCastleQueen:1

STRUC Move
  mFrom  db ? ; BoardCords record
  mTo    db ? ; BoardCords record
  mPiece db ? ; PIECE record
  mEaten db ? ; PIECE record
  mFlags db ? ; Flags record
ENDS Move

EMPTY_MOVE EQU 0
