; PieceType enum
EMPTY_PIECE EQU 0
PAWN EQU 1
KNIGHT EQU 2
BISHOP EQU 3
ROOK EQU 4
QUEEN EQU 5
KING EQU 6

; Color: 0 = black/dark, 1 = white/light
RECORD Piece pcColor:1, pcType:3
RECORD Square sqSelect:1, sqHighlight:1, sqColor:1, sqPiece:WIDTH Piece
