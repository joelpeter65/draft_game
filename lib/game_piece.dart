enum PieceType { man, king }
enum PieceColor { light, dark }

class GamePiece {
  PieceType type;
  PieceColor color;
  int row;
  int col;

  GamePiece({
    required this.type,
    required this.color,
    required this.row,
    required this.col,
  });

  bool get isKing => type == PieceType.king;
  bool get canMoveBackward => isKing;

  void promoteToKing() {
    type = PieceType.king;
  }

  GamePiece copy() {
    return GamePiece(
      type: type,
      color: color,
      row: row,
      col: col,
    );
  }
}

class Move {
  final int fromRow, fromCol, toRow, toCol;
  final List<GamePiece> capturedPieces;
  final bool isPromotion;

  Move({
    required this.fromRow,
    required this.fromCol,
    required this.toRow,
    required this.toCol,
    this.capturedPieces = const [],
    this.isPromotion = false,
  });
}