import 'package:find_pair07flu/game/game_card.dart';
import 'package:find_pair07flu/game/game_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';

class GameCubit extends Cubit<GameState> {
  static const String levelKey = 'game_level';
  static const int totalLevels = 13;
  static const int levelDurationSeconds = 60;
  Timer? _timer;

  GameCubit() : 
  super(
    GameState(
      level: 1, 
      cards: [], 
      firstSelectedIndex: null, 
      isChecking: false,
      secondsRemaining: levelDurationSeconds,
      )
      );

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }

  List<GameCard> generateCards(int level) {
    final cardsCount = 8 + (level - 1) * 2;
    final pairsCount = cardsCount ~/ 2;

    final colors = [
      Colors.red,
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.yellow,
      Colors.pink,
      Colors.teal,
      Colors.indigo,
      Colors.cyan,
      Colors.lime,
      Colors.deepOrange,
      Colors.brown,
      Colors.blueGrey,
      Colors.amber,
      Colors.deepPurple,
      Colors.lightBlue,
    ];
    final icons = [
      Icons.star,
      Icons.favorite,
      Icons.bolt,
      Icons.local_fire_department,
      Icons.diamond,
      Icons.music_note,
      Icons.lightbulb,
      Icons.rocket_launch,
      Icons.pets,
      Icons.public,
      Icons.water_drop,
      Icons.auto_awesome,
      Icons.cake,
      Icons.sports_esports,
      Icons.coffee,
      Icons.emoji_events,
    ];

    final List<GameCard> cards = [];

    for (int i = 0; i < pairsCount; i ++) {
      cards.add(GameCard(id: i, color: colors[i], icon: icons[i]));

      cards.add(GameCard(id: i, color: colors[i], icon: icons[i]));
    }

    final columns = cardsCount <= 9 ? 3 : 4;
    for (var attempt = 0; attempt < 5000; attempt++) {
      cards.shuffle();
      if (_hasNoAdjacentPairs(cards, columns)) {
        break;
      }
    }

    return cards;
  }

  bool _hasNoAdjacentPairs(List<GameCard> cards, int columns) {
    for (var index = 0; index < cards.length; index++) {
      final row = index ~/ columns;
      final column = index % columns;
      final neighbors = <int>[];

      if (column > 0) neighbors.add(index - 1);
      if (column < columns - 1 && index + 1 < cards.length) neighbors.add(index + 1);
      if (row > 0) neighbors.add(index - columns);
      if (index + columns < cards.length) neighbors.add(index + columns);

      if (neighbors.any((neighbor) => cards[neighbor].id == cards[index].id)) {
        return false;
      }
    }
    return true;
  }

  Future<void> startGame() async {
    final prefs = await SharedPreferences.getInstance();

    final savedLevel = (prefs.getInt(levelKey) ?? 1).clamp(1, totalLevels);

    final cards = generateCards(savedLevel);

    _emitPlayingLevel(savedLevel, cards);
  }

  void _emitPlayingLevel(int level, List<GameCard> cards) {
    _timer?.cancel();
    emit(GameState(
      level: level,
      cards: cards,
      firstSelectedIndex: null,
      isChecking: false,
      secondsRemaining: levelDurationSeconds,
    ));
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.status != GameStatus.playing) return;
      final remaining = state.secondsRemaining - 1;
      if (remaining <= 0) {
        _timer?.cancel();
        emit(GameState(
          level: state.level,
          cards: state.cards,
          firstSelectedIndex: null,
          isChecking: false,
          moves: state.moves,
          secondsRemaining: 0,
        ));
        return;
      }
      emit(GameState(
        level: state.level,
        cards: state.cards,
        firstSelectedIndex: state.firstSelectedIndex,
        isChecking: state.isChecking,
        moves: state.moves,
        secondsRemaining: remaining,
      ));
    });
  }

  void restartLevel() {
    _emitPlayingLevel(state.level, generateCards(state.level));
  }

  Future<void> cardTap(int index) async {
    if (state.isChecking || state.status != GameStatus.playing || state.secondsRemaining == 0) return;

    final cards = List<GameCard>.from(state.cards);
    final card = cards[index];

    if (card.isOpened == true || card.isMatched) {
      return;
    }

    card.isOpened = true;

    if (state.firstSelectedIndex == null) {
      emit(
        GameState(
        level: state.level, 
        cards: cards, 
        firstSelectedIndex: index, 
        isChecking: false,
        moves: state.moves + 1,
        secondsRemaining: state.secondsRemaining)
        );
         return;
    }

    final firstIndex = state.firstSelectedIndex!;
     final firstCard = cards[firstIndex];
     final secondCard = cards[index];
    final moveCount = state.moves + 1;

     if (firstCard.id == secondCard.id) {
      firstCard.isMatched = true;
      secondCard.isMatched = true;

      emit(
        GameState(
          level: state.level, 
          cards: cards, 
          firstSelectedIndex: null, 
          isChecking: false,
          moves: moveCount,
          secondsRemaining: state.secondsRemaining)
          );

          checkLevelComplete();
     } else {
       emit(
        GameState(
          level: state.level, 
          cards: cards, 
          firstSelectedIndex: firstIndex, 
          isChecking: true,
          moves: moveCount,
          secondsRemaining: state.secondsRemaining)
        );

        await Future.delayed(const Duration(milliseconds: 700));

        firstCard.isOpened = false;
        secondCard.isOpened = false;

        emit(
        GameState(
          level: state.level, 
          cards: cards, 
          firstSelectedIndex: null, 
          isChecking: false,
          moves: moveCount,
          secondsRemaining: state.secondsRemaining)
          );
     }
  }  

  Future<void> nextLevel() async {
    if (state.level >= totalLevels) return;
    final newLevel = state.level + 1;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt(levelKey, newLevel);

    _emitPlayingLevel(newLevel, generateCards(newLevel));
  }

  Future<void> resetProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(levelKey, 1);
    _emitPlayingLevel(1, generateCards(1));
  }

  void checkLevelComplete() {
    final isCompleted = state.cards.every( (card) => card.isMatched);

    if (isCompleted) {
      _timer?.cancel();
      emit(GameState(
        level: state.level,
        cards: state.cards,
        moves: state.moves,
        secondsRemaining: state.secondsRemaining,
        status: state.level == totalLevels
            ? GameStatus.gameWon
            : GameStatus.levelComplete,
      ));
    }
  }
  

}