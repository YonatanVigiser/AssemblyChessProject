NO_UNPASSANT EQU 0
EN_PASSANT_LEFT EQU 1
EN_PASSANT_RIGHT EQU 2

include "pieces.inc"
include "cords.inc"

RECORD Move mvEnPassantMove:2, mvEatenPiece:WIDTH PIECE, mvPiece:WIDTH PIECE, mvTo:WIDTH BoardCords, mvFrom:WIDTH BoardCords

EMPTY_MOVE EQU 0