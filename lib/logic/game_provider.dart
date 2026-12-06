import 'dart:async';
import 'dart:collection';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/game_level.dart';
import '../models/game_theme.dart';
import '../models/memory_card.dart';

/// Memory Game-ийн логик (Сэдэв, Pause, Hint, Score, Stars).
class GameProvider extends ChangeNotifier {
  GameProvider({
    Random? random,
    this.matchDelay = const Duration(milliseconds: 500),
    this.mismatchDelay = const Duration(milliseconds: 800),
  }) : _random = random ?? Random();

  /// Нэг тоглолтод ашиглаж болох Hint-ийн дээд тоо.
  static const int maxHints = 3;

  /// Hint бүрийн оноо хасалт.
  static const int hintPenalty = 50;

  final Random _random;
  final Duration matchDelay;
  final Duration mismatchDelay;

  GameLevel _level = GameLevel.medium;
  GameTheme _theme = GameTheme.mobileTech;
  String _playerName = 'Тоглогч';
  List<MemoryCard> _cards = [];
  final List<int> _selected = [];
  int _moves = 0;
  int _seconds = 0;
  bool _isChecking = false;
  bool _isWon = false;
  bool _isPaused = false;
  bool _isHinting = false;
  int _hintsUsed = 0;
  Timer? _timer;
  bool _disposed = false;
  int _round = 0;

  GameLevel get level => _level;
  GameTheme get theme => _theme;
  String get playerName => _playerName;
  UnmodifiableListView<MemoryCard> get cards => UnmodifiableListView(_cards);
  int get moves => _moves;
  int get seconds => _seconds;
  bool get isChecking => _isChecking;
  bool get isWon => _isWon;
  bool get isPaused => _isPaused;
  bool get isHinting => _isHinting;
  int get hintsUsed => _hintsUsed;
  int get hintsLeft => maxHints - _hintsUsed;

  /// Тоглоомын сэдэв солих
  void setTheme(GameTheme theme) {
    _theme = theme;
    _notify();
  }

  /// Шинэ тоглолт эхлүүлнэ: карт хольж, тоолуурыг тэглэнэ.
  void startGame(GameLevel level, {GameTheme? customTheme, String? playerName}) {
    _round++;
    _timer?.cancel();
    _timer = null;

    _level = level;
    if (customTheme != null) {
      _theme = customTheme;
    }
    if (playerName != null) {
      _playerName = playerName;
    }
    _moves = 0;
    _seconds = 0;
    _isChecking = false;
    _isWon = false;
    _isPaused = false;
    _isHinting = false;
    _hintsUsed = 0;
    _selected.clear();

    final chosen = (List<String>.from(_theme.symbols)..shuffle(_random))
        .take(level.pairs)
        .toList();

    final cards = <MemoryCard>[];
    for (var pairId = 0; pairId < chosen.length; pairId++) {
      cards.add(MemoryCard(pairId: pairId, symbol: chosen[pairId]));
      cards.add(MemoryCard(pairId: pairId, symbol: chosen[pairId]));
    }
    cards.shuffle(_random);
    _cards = cards;

    _startTimer();
    _notify();
  }

  /// Тоглолтыг түр зогсоох / үргэлжлүүлэх
  void togglePause() {
    if (_isWon) return;
    _isPaused = !_isPaused;
    if (_isPaused) {
      _timer?.cancel();
      _timer = null;
    } else {
      _startTimer();
    }
    _notify();
  }

  /// 1.5 секундын турш бүх картыг харуулах Тусламж (Hint).
  ///
  /// Нэг тоглолтод [maxHints] удаа ашиглаж болно, бүр оноо хасна.
  Future<void> useHint() async {
    if (_isWon || _isChecking || _isPaused || _isHinting) return;
    if (_hintsUsed >= maxHints) return;
    _hintsUsed++;
    _isHinting = true;
    final round = _round;
    for (final c in _cards) {
      if (!c.isMatched) c.isHintRevealed = true;
    }
    _notify();

    await Future<void>.delayed(const Duration(milliseconds: 1500));
    // Хугацаа дундуур шинэ тоглолт эхэлсэн бол шинэ төлөвт хүрэхгүй.
    if (_disposed || round != _round) return;

    for (final c in _cards) {
      c.isHintRevealed = false;
    }
    _isHinting = false;
    _notify();
  }

  /// [index] дугаартай картыг дарахад дуудагдана.
  Future<void> onCardTap(int index) async {
    if (_isWon || _isChecking || _isPaused || _isHinting) return;
    if (index < 0 || index >= _cards.length) return;

    final card = _cards[index];
    if (card.isFaceUp || card.isMatched) return;

    card.isFaceUp = true;
    _selected.add(index);

    if (_selected.length < 2) {
      _notify();
      return;
    }

    _moves++;
    _isChecking = true;
    _notify();

    final first = _cards[_selected[0]];
    final second = _cards[_selected[1]];
    final isMatch = first.pairId == second.pairId;
    final round = _round;

    await Future<void>.delayed(isMatch ? matchDelay : mismatchDelay);
    if (_disposed || round != _round) return;

    if (isMatch) {
      first.isMatched = true;
      second.isMatched = true;
    } else {
      first.isFaceUp = false;
      second.isFaceUp = false;
    }
    _selected.clear();
    _isChecking = false;

    if (_cards.every((c) => c.isMatched)) {
      _isWon = true;
      _timer?.cancel();
      _timer = null;
    }
    _notify();
  }

  /// Нийт оноо: (Хосын тоо * 300) - (Алхам * 10) - (Секунд * 3) - (Hint * 50).
  /// Доод хязгаар нь 100.
  int calculateScore() {
    final base = _level.pairs * 300;
    final movePenalty = _moves * 10;
    final timePenalty = _seconds * 3;
    final hintCost = _hintsUsed * hintPenalty;
    return max(100, base - movePenalty - timePenalty - hintCost);
  }

  /// Оддын үнэлгээ (1-3 од)
  int calculateStars() {
    final optimalMoves = _level.pairs;
    if (_moves <= optimalMoves * 1.5) return 3;
    if (_moves <= optimalMoves * 2.2) return 2;
    return 1;
  }

  void _startTimer() {
    if (_timer != null || _isWon || _isPaused) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_isPaused && !_isWon) {
        _seconds++;
        _notify();
      }
    });
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
