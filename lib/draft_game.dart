import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'game_piece.dart';
import 'game_logic.dart';

class DraftGame extends FlameGame {
  late double squareSize;
  late Vector2 boardOffset;

  Map<String, GamePiece> board = {};
  PieceColor currentPlayer = PieceColor.dark;
  GamePiece? selectedPiece;
  List<Move> possibleMoves = [];
  String? gameOverMessage;

  // Score tracking
  int player1Score = 0;
  int player2Score = 0;
  int player1Pieces = 12;
  int player2Pieces = 12;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    initializeBoard();
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);

    // Make board bigger
    double boardWidth = size.x * 0.85;
    double maxBoardHeight = size.y * 0.7;

    double boardSize = boardWidth < maxBoardHeight ? boardWidth : maxBoardHeight;
    squareSize = boardSize / 8;

    boardOffset = Vector2(
      (size.x - boardSize) / 2,
      60 + (size.y * 0.7 - boardSize) / 2,
    );
  }

  void initializeBoard() {
    board.clear();
    player1Pieces = 12;
    player2Pieces = 12;

    // Place dark pieces (Player 1)
    for (int row = 0; row < 3; row++) {
      for (int col = 0; col < 8; col++) {
        if (GameLogic.isDarkSquare(row, col)) {
          board['$row,$col'] = GamePiece(
            type: PieceType.man,
            color: PieceColor.dark,
            row: row,
            col: col,
          );
        }
      }
    }

    // Place light pieces (Player 2)
    for (int row = 5; row < 8; row++) {
      for (int col = 0; col < 8; col++) {
        if (GameLogic.isDarkSquare(row, col)) {
          board['$row,$col'] = GamePiece(
            type: PieceType.man,
            color: PieceColor.light,
            row: row,
            col: col,
          );
        }
      }
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    _drawUI(canvas);
    _drawBoard(canvas);
    _drawPieces(canvas);
    _drawPossibleMoves(canvas);

    if (gameOverMessage != null) {
      _drawGameOverMessage(canvas);
    }

    _drawInstructions(canvas);
  }

  void _drawUI(Canvas canvas) {
    // Background for UI
    Paint uiBgPaint = Paint()..color = Colors.grey[200]!;
    Rect uiRect = Rect.fromLTWH(0, 0, size.x, 120);
    canvas.drawRect(uiRect, uiBgPaint);

    Paint borderPaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRect(uiRect, borderPaint);

    // Current player
    String currentPlayerName = currentPlayer == PieceColor.dark ? "Player 1" : "Player 2";
    String currentPlayerColor = currentPlayer == PieceColor.dark ? "Black" : "Red";

    TextPainter currentPlayerPainter = TextPainter(
      text: TextSpan(
        text: '$currentPlayerName\'s Turn ($currentPlayerColor)',
        style: TextStyle(
          color: currentPlayer == PieceColor.dark ? Colors.black : Colors.red[700],
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    currentPlayerPainter.layout();
    currentPlayerPainter.paint(canvas, const Offset(20, 15));

    // Scores
    TextPainter player1Painter = TextPainter(
      text: TextSpan(
        text: 'Player 1 (Black): $player1Pieces pieces, $player1Score captured',
        style: const TextStyle(
          color: Colors.black,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    player1Painter.layout();
    player1Painter.paint(canvas, const Offset(20, 50));

    TextPainter player2Painter = TextPainter(
      text: TextSpan(
        text: 'Player 2 (Red): $player2Pieces pieces, $player2Score captured',
        style: TextStyle(
          color: Colors.red[700],
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    player2Painter.layout();
    player2Painter.paint(canvas, const Offset(20, 80));
  }

  // ... rest of the drawing methods remain the same but without timer references

  void _drawBoard(Canvas canvas) {
    Paint lightPaint = Paint()..color = Colors.white;
    Paint darkPaint = Paint()..color = Colors.brown[700]!;
    Paint borderPaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    _drawCoordinateLabels(canvas);

    for (int row = 0; row < 8; row++) {
      for (int col = 0; col < 8; col++) {
        Vector2 position = Vector2(
          boardOffset.x + col * squareSize,
          boardOffset.y + row * squareSize,
        );

        Rect rect = Rect.fromLTWH(position.x, position.y, squareSize, squareSize);
        Paint paint = (row + col) % 2 == 0 ? lightPaint : darkPaint;
        canvas.drawRect(rect, paint);
        canvas.drawRect(rect, borderPaint);
      }
    }

    Paint thickBorderPaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    Rect boardRect = Rect.fromLTWH(boardOffset.x, boardOffset.y, squareSize * 8, squareSize * 8);
    canvas.drawRect(boardRect, thickBorderPaint);
  }

  void _drawCoordinateLabels(Canvas canvas) {
    for (int col = 0; col < 8; col++) {
      String label = String.fromCharCode(65 + col);
      TextPainter textPainter = TextPainter(
        text: TextSpan(
          text: label,
          style: const TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          boardOffset.x + col * squareSize + squareSize / 2 - textPainter.width / 2,
          boardOffset.y - 25,
        ),
      );
    }

    for (int row = 0; row < 8; row++) {
      String label = '${row + 1}';
      TextPainter textPainter = TextPainter(
        text: TextSpan(
          text: label,
          style: const TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          boardOffset.x - 25,
          boardOffset.y + row * squareSize + squareSize / 2 - textPainter.height / 2,
        ),
      );
    }
  }

  void _drawPieces(Canvas canvas) {
    Paint lightPiecePaint = Paint()..color = Colors.red[600]!;
    Paint darkPiecePaint = Paint()..color = Colors.black;
    Paint selectedPaint = Paint()
      ..color = Colors.yellow
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5;
    Paint kingBorderPaint = Paint()
      ..color = Colors.amber
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;

    for (var piece in board.values) {
      Vector2 center = Vector2(
        boardOffset.x + piece.col * squareSize + squareSize / 2,
        boardOffset.y + piece.row * squareSize + squareSize / 2,
      );

      Paint piecePaint = piece.color == PieceColor.light ? lightPiecePaint : darkPiecePaint;
      double radius = squareSize * 0.35;

      // Draw piece shadow for depth
      Paint shadowPaint = Paint()..color = Colors.black26;
      canvas.drawCircle(Offset(center.x + 2, center.y + 2), radius, shadowPaint);

      // Draw piece
      canvas.drawCircle(Offset(center.x, center.y), radius, piecePaint);

      // Draw piece border
      Paint pieceBorderPaint = Paint()
        ..color = piece.color == PieceColor.light ? Colors.red[800]! : Colors.grey[300]!
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawCircle(Offset(center.x, center.y), radius, pieceBorderPaint);

      // Draw king indicator
      if (piece.isKing) {
        canvas.drawCircle(Offset(center.x, center.y), radius + 5, kingBorderPaint);
        TextPainter textPainter = TextPainter(
          text: TextSpan(
            text: '♔',
            style: TextStyle(
              color: Colors.amber[600],
              fontSize: squareSize * 0.35,
            ),
          ),
          textDirection: TextDirection.ltr,
        );
        textPainter.layout();
        textPainter.paint(
          canvas,
          Offset(
            center.x - textPainter.width / 2,
            center.y - textPainter.height / 2,
          ),
        );
      }

      // Draw selection indicator
      if (selectedPiece == piece) {
        canvas.drawCircle(Offset(center.x, center.y), radius + 10, selectedPaint);
      }
    }
  }

  void _drawPossibleMoves(Canvas canvas) {
    Paint movePaint = Paint()..color = Colors.green.withOpacity(0.8);
    Paint capturePaint = Paint()..color = Colors.red.withOpacity(0.8);

    for (var move in possibleMoves) {
      Vector2 center = Vector2(
        boardOffset.x + move.toCol * squareSize + squareSize / 2,
        boardOffset.y + move.toRow * squareSize + squareSize / 2,
      );

      Paint paint = move.capturedPieces.isNotEmpty ? capturePaint : movePaint;
      double radius = squareSize * 0.25;

      canvas.drawCircle(Offset(center.x, center.y), radius, paint);

      Paint borderPaint = Paint()
        ..color = move.capturedPieces.isNotEmpty ? Colors.red[800]! : Colors.green[800]!
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;
      canvas.drawCircle(Offset(center.x, center.y), radius, borderPaint);
    }
  }

  void _drawInstructions(Canvas canvas) {
    String instructions = selectedPiece != null
        ? 'Tap GREEN circles for normal moves, RED circles for captures'
        : 'Tap your pieces to select them, then tap the highlighted moves';

    TextPainter textPainter = TextPainter(
      text: TextSpan(
        text: instructions,
        style: const TextStyle(
          color: Colors.black87,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(20, size.y - 30));
  }

  void _drawGameOverMessage(Canvas canvas) {
    TextPainter textPainter = TextPainter(
      text: TextSpan(
        text: '🎉 ${gameOverMessage!} 🎉\n\nFinal Score:\nPlayer 1: $player1Score captures\nPlayer 2: $player2Score captures\n\nTap to restart',
        style: const TextStyle(
          color: Colors.black,
          fontSize: 24,
          fontWeight: FontWeight.bold,
          height: 1.5,
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    );
    textPainter.layout();

    Paint bgPaint = Paint()..color = Colors.white.withOpacity(0.95);
    Rect bgRect = Rect.fromLTWH(
      size.x / 2 - textPainter.width / 2 - 30,
      size.y / 2 - textPainter.height / 2 - 30,
      textPainter.width + 60,
      textPainter.height + 60,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(bgRect, const Radius.circular(15)),
      bgPaint,
    );

    Paint borderPaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawRRect(
      RRect.fromRectAndRadius(bgRect, const Radius.circular(15)),
      borderPaint,
    );

    textPainter.paint(
      canvas,
      Offset(
        size.x / 2 - textPainter.width / 2,
        size.y / 2 - textPainter.height / 2,
      ),
    );
  }

  void handleTap(Vector2 position) {
    if (gameOverMessage != null) {
      gameOverMessage = null;
      selectedPiece = null;
      possibleMoves.clear();
      currentPlayer = PieceColor.dark;
      player1Score = 0;
      player2Score = 0;
      initializeBoard();
      return;
    }

    double relativeX = position.x - boardOffset.x;
    double relativeY = position.y - boardOffset.y;

    int col = (relativeX / squareSize).floor();
    int row = (relativeY / squareSize).floor();

    if (!GameLogic.isValidPosition(row, col) || !GameLogic.isDarkSquare(row, col)) {
      return;
    }

    Move? selectedMove;
    try {
      selectedMove = possibleMoves.firstWhere(
            (move) => move.toRow == row && move.toCol == col,
      );
    } catch (e) {
      selectedMove = null;
    }

    if (selectedMove != null) {
      _executeMove(selectedMove);
      return;
    }

    String key = '$row,$col';
    GamePiece? piece = board[key];

    if (piece != null && piece.color == currentPlayer) {
      var capturingPieces = GameLogic.getPiecesWithCaptures(board, currentPlayer);

      if (capturingPieces.isNotEmpty && !capturingPieces.contains(piece)) {
        return;
      }

      selectedPiece = piece;
      possibleMoves = GameLogic.getPossibleMoves(piece, board, currentPlayer);

      if (capturingPieces.isNotEmpty) {
        possibleMoves = possibleMoves.where((move) => move.capturedPieces.isNotEmpty).toList();
      }
    } else {
      selectedPiece = null;
      possibleMoves.clear();
    }
  }

  void _executeMove(Move move) {
    if (move.capturedPieces.isNotEmpty) {
      if (currentPlayer == PieceColor.dark) {
        player1Score += move.capturedPieces.length;
        player2Pieces -= move.capturedPieces.length;
      } else {
        player2Score += move.capturedPieces.length;
        player1Pieces -= move.capturedPieces.length;
      }
    }

    for (var captured in move.capturedPieces) {
      board.remove('${captured.row},${captured.col}');
    }

    String fromKey = '${move.fromRow},${move.fromCol}';
    String toKey = '${move.toRow},${move.toCol}';

    GamePiece? piece = board.remove(fromKey);
    if (piece != null) {
      piece.row = move.toRow;
      piece.col = move.toCol;

      if (move.isPromotion) {
        piece.promoteToKing();
      }

      board[toKey] = piece;
    }

    if (move.capturedPieces.isNotEmpty && piece != null) {
      selectedPiece = piece;
      possibleMoves = GameLogic.getPossibleMoves(piece, board, currentPlayer);
      possibleMoves = possibleMoves.where((m) => m.capturedPieces.isNotEmpty).toList();

      if (possibleMoves.isEmpty) {
        _switchPlayer();
      }
    } else {
      _switchPlayer();
    }

    gameOverMessage = GameLogic.checkGameOver(board, currentPlayer);
  }

  void _switchPlayer() {
    currentPlayer = currentPlayer == PieceColor.dark ? PieceColor.light : PieceColor.dark;
    selectedPiece = null;
    possibleMoves.clear();
  }
}