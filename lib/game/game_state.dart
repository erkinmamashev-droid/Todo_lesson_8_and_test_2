
import 'package:find_pair07flu/game/game_card.dart';

enum GameStatus { playing, levelComplete, gameWon }

class GameState {
  final int level;
  final List<GameCard> cards;
  final int? firstSelectedIndex;
  final bool isChecking;
  final int moves;
  final int secondsRemaining;
  final GameStatus status;

  GameState({
    required this.level,
    required this.cards,
    this.firstSelectedIndex,
    this.isChecking = false,
    this.moves = 0,
    this.secondsRemaining = 60,
    this.status = GameStatus.playing,
  });
}