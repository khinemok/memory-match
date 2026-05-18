// lib/models/game_state.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'card_model.dart';

class GameState extends ChangeNotifier {
  static const List<String> _emojis = [
    '🐱', '🦓', '🐶', '🐸', '🐻', '🦊', '🐼', '🐨', '🦁', '🐯',
  ];

  static const List<Color> _colors = [
    Color(0xFFFF9F1C),
    Color(0xFF9B5DE5),
    Color(0xFF00BBF9),
    Color(0xFFFF5E5B),
    Color(0xFF00C49A),
    Color(0xFFF15BB5),
    Color(0xFFFF6B35),
    Color(0xFF4CC9F0),
    Color(0xFFA8E6CF),
    Color(0xFFFFAAA5),
  ];

  List<CardModel> cards = [];
  List<int> flippedIndices = [];
  int moves = 0;
  int matchedPairs = 0;
  bool isLocked = false;
  bool isGameOver = false;
  int elapsedSeconds = 0;
  Timer? _timer;

  int get pairsLeft => _emojis.length - matchedPairs;

  String get formattedTime {
    final m = elapsedSeconds ~/ 60;
    final s = elapsedSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  GameState() {
    initGame();
  }

  void initGame() {
    _timer?.cancel();
    moves = 0;
    matchedPairs = 0;
    isLocked = false;
    isGameOver = false;
    elapsedSeconds = 0;
    flippedIndices = [];

    // Create pairs and shuffle
    final pairs = List.generate(_emojis.length, (i) => i)
      ..addAll(List.generate(_emojis.length, (i) => i));
    pairs.shuffle();

    cards = pairs.asMap().entries.map((e) {
      final emojiIdx = e.value;
      return CardModel(
        id: e.key,
        emoji: _emojis[emojiIdx],
        color: _colors[emojiIdx],
      );
    }).toList();

    notifyListeners();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      elapsedSeconds++;
      notifyListeners();
    });
  }

  void flipCard(int index) {
    if (isLocked) return;
    if (cards[index].isFlipped) return;
    if (cards[index].isMatched) return;

    // Start timer on first flip
    if (moves == 0 && flippedIndices.isEmpty) {
      _startTimer();
    }

    cards[index] = cards[index].copyWith(isFlipped: true);
    flippedIndices.add(index);
    notifyListeners();

    if (flippedIndices.length == 2) {
      isLocked = true;
      moves++;
      _checkMatch();
    }
  }

  void _checkMatch() {
    final a = flippedIndices[0];
    final b = flippedIndices[1];

    if (cards[a].emoji == cards[b].emoji) {
      // Match!
      Future.delayed(const Duration(milliseconds: 300), () {
        cards[a] = cards[a].copyWith(isMatched: true);
        cards[b] = cards[b].copyWith(isMatched: true);
        matchedPairs++;
        flippedIndices = [];
        isLocked = false;

        if (matchedPairs == _emojis.length) {
          isGameOver = true;
          _timer?.cancel();
        }
        notifyListeners();
      });
    } else {
      // No match — flip back after delay
      Future.delayed(const Duration(milliseconds: 900), () {
        cards[a] = cards[a].copyWith(isFlipped: false);
        cards[b] = cards[b].copyWith(isFlipped: false);
        flippedIndices = [];
        isLocked = false;
        notifyListeners();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
