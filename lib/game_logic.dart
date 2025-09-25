import 'game_piece.dart';

class GameLogic {
  static const int boardSize = 8;

  // Check if a square is dark (playable)
  static bool isDarkSquare(int row, int col) {
    return (row + col) % 2 == 1;
  }

  // Check if coordinates are within board bounds
  static bool isValidPosition(int row, int col) {
    return row >= 0 && row < boardSize && col >= 0 && col < boardSize;
  }

  // Get all possible moves for a piece
  static List<Move> getPossibleMoves(
      GamePiece piece,
      Map<String, GamePiece> board,
      PieceColor currentPlayer,
      ) {
    List<Move> moves = [];

    if (piece.isKing) {
      moves.addAll(_getKingMoves(piece, board, currentPlayer));
    } else {
      moves.addAll(_getManMoves(piece, board, currentPlayer));
    }

    return moves;
  }

  // Get moves for a regular man piece
  static List<Move> _getManMoves(
      GamePiece piece,
      Map<String, GamePiece> board,
      PieceColor currentPlayer,
      ) {
    List<Move> moves = [];
    int direction = piece.color == PieceColor.dark ? 1 : -1;

    // Check diagonal moves
    List<List<int>> directions = [
      [direction, -1], // forward-left
      [direction, 1],  // forward-right
    ];

    for (var dir in directions) {
      int newRow = piece.row + dir[0];
      int newCol = piece.col + dir[1];

      if (!isValidPosition(newRow, newCol) || !isDarkSquare(newRow, newCol)) {
        continue;
      }

      String key = '$newRow,$newCol';

      if (!board.containsKey(key)) {
        // Simple move
        bool isPromotion = (piece.color == PieceColor.dark && newRow == 7) ||
            (piece.color == PieceColor.light && newRow == 0);

        moves.add(Move(
          fromRow: piece.row,
          fromCol: piece.col,
          toRow: newRow,
          toCol: newCol,
          isPromotion: isPromotion,
        ));
      } else {
        // Check for capture
        GamePiece? target = board[key];
        if (target != null && target.color != piece.color) {
          int jumpRow = newRow + dir[0];
          int jumpCol = newCol + dir[1];

          if (isValidPosition(jumpRow, jumpCol) &&
              isDarkSquare(jumpRow, jumpCol) &&
              !board.containsKey('$jumpRow,$jumpCol')) {

            bool isPromotion = (piece.color == PieceColor.dark && jumpRow == 7) ||
                (piece.color == PieceColor.light && jumpRow == 0);

            Move captureMove = Move(
              fromRow: piece.row,
              fromCol: piece.col,
              toRow: jumpRow,
              toCol: jumpCol,
              capturedPieces: [target],
              isPromotion: isPromotion,
            );

            // Check for chain captures
            _findChainCaptures(captureMove, board, piece, moves);
          }
        }
      }
    }

    return moves;
  }

  // Get moves for a king piece (flying king)
  static List<Move> _getKingMoves(
      GamePiece piece,
      Map<String, GamePiece> board,
      PieceColor currentPlayer,
      ) {
    List<Move> moves = [];

    // King can move in all diagonal directions
    List<List<int>> directions = [
      [-1, -1], [-1, 1], [1, -1], [1, 1]
    ];

    for (var dir in directions) {
      // Check all squares in this direction
      for (int distance = 1; distance < boardSize; distance++) {
        int newRow = piece.row + (dir[0] * distance);
        int newCol = piece.col + (dir[1] * distance);

        if (!isValidPosition(newRow, newCol) || !isDarkSquare(newRow, newCol)) {
          break;
        }

        String key = '$newRow,$newCol';

        if (!board.containsKey(key)) {
          // Simple move
          moves.add(Move(
            fromRow: piece.row,
            fromCol: piece.col,
            toRow: newRow,
            toCol: newCol,
          ));
        } else {
          // Found a piece - check if we can capture it
          GamePiece? target = board[key];
          if (target != null && target.color != piece.color) {
            // Look for landing squares beyond the captured piece
            for (int jumpDist = 1; jumpDist < boardSize; jumpDist++) {
              int jumpRow = newRow + (dir[0] * jumpDist);
              int jumpCol = newCol + (dir[1] * jumpDist);

              if (!isValidPosition(jumpRow, jumpCol) || !isDarkSquare(jumpRow, jumpCol)) {
                break;
              }

              if (!board.containsKey('$jumpRow,$jumpCol')) {
                moves.add(Move(
                  fromRow: piece.row,
                  fromCol: piece.col,
                  toRow: jumpRow,
                  toCol: jumpCol,
                  capturedPieces: [target],
                ));
              } else {
                break; // Another piece blocks the path
              }
            }
          }
          break; // Can't move past any piece
        }
      }
    }

    return moves;
  }

  // Find chain captures for men
  static void _findChainCaptures(
      Move currentMove,
      Map<String, GamePiece> board,
      GamePiece piece,
      List<Move> moves,
      ) {
    // Create temporary board state after this move
    Map<String, GamePiece> tempBoard = Map.from(board);

    // Remove captured pieces
    for (var captured in currentMove.capturedPieces) {
      tempBoard.remove('${captured.row},${captured.col}');
    }

    // Move piece to new position
    GamePiece tempPiece = piece.copy();
    tempPiece.row = currentMove.toRow;
    tempPiece.col = currentMove.toCol;

    // Look for additional captures from the new position
    bool foundAdditionalCapture = false;
    int direction = piece.color == PieceColor.dark ? 1 : -1;

    List<List<int>> directions = [
      [direction, -1], [direction, 1],
      [-direction, -1], [-direction, 1] // Men can capture backward
    ];

    for (var dir in directions) {
      int targetRow = tempPiece.row + dir[0];
      int targetCol = tempPiece.col + dir[1];
      int jumpRow = targetRow + dir[0];
      int jumpCol = targetCol + dir[1];

      if (isValidPosition(targetRow, targetCol) &&
          isValidPosition(jumpRow, jumpCol) &&
          isDarkSquare(jumpRow, jumpCol) &&
          tempBoard.containsKey('$targetRow,$targetCol') &&
          !tempBoard.containsKey('$jumpRow,$jumpCol')) {

        GamePiece? target = tempBoard['$targetRow,$targetCol'];
        if (target != null && target.color != piece.color) {
          foundAdditionalCapture = true;

          Move chainMove = Move(
            fromRow: piece.row,
            fromCol: piece.col,
            toRow: jumpRow,
            toCol: jumpCol,
            capturedPieces: [...currentMove.capturedPieces, target],
            isPromotion: currentMove.isPromotion,
          );

          _findChainCaptures(chainMove, board, piece, moves);
        }
      }
    }

    if (!foundAdditionalCapture) {
      moves.add(currentMove);
    }
  }

  // Get all pieces that can capture
  static List<GamePiece> getPiecesWithCaptures(
      Map<String, GamePiece> board,
      PieceColor currentPlayer,
      ) {
    List<GamePiece> capturingPieces = [];

    for (var piece in board.values) {
      if (piece.color == currentPlayer) {
        var moves = getPossibleMoves(piece, board, currentPlayer);
        if (moves.any((move) => move.capturedPieces.isNotEmpty)) {
          capturingPieces.add(piece);
        }
      }
    }

    return capturingPieces;
  }

  // Check if game is over
  static String? checkGameOver(Map<String, GamePiece> board, PieceColor currentPlayer) {
    int lightCount = 0;
    int darkCount = 0;
    bool currentPlayerCanMove = false;

    for (var piece in board.values) {
      if (piece.color == PieceColor.light) lightCount++;
      if (piece.color == PieceColor.dark) darkCount++;

      if (piece.color == currentPlayer) {
        var moves = getPossibleMoves(piece, board, currentPlayer);
        if (moves.isNotEmpty) {
          currentPlayerCanMove = true;
        }
      }
    }

    if (lightCount == 0) return "Dark Wins!";
    if (darkCount == 0) return "Light Wins!";
    if (!currentPlayerCanMove) {
      return currentPlayer == PieceColor.dark ? "Light Wins!" : "Dark Wins!";
    }

    return null;
  }
}