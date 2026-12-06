import 'dart:async';
import 'dart:collection';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/game_level.dart';
import '../models/game_theme.dart';
import '../models/memory_card.dart';

/// Memory Game-ийн сайжруулсан логик (Сэдэв, Pause, Hint, Score, Stars).
class GameProvider extends ChangeNotifier {
  GameProvider({
    Random? random,
    this.matchDelay = const Duration(milliseconds: 500),
    this.mismatchDelay = const Duration(milliseconds: 800),
    this.enablePreview = true,
    this.previewDuration,
  }) : _random = random ?? Random();

  final Random _random;
  final Duration matchDelay;
  final Duration mismatchDelay;

  /// true бол тоглоом эхлэхэд бүх карт түр нээлттэй байна (цээжлэх үе).
  final bool enablePreview;

  /// Цээжлэх хугацаа. null бол түвшнээс хамаарна (Хялбар 3, Дунд 5, Хэцүү 8 сек).
  final Duration? previewDuration;

  GameLevel _level = GameLevel.medium;
  GameTheme _theme = GameTheme.mobileTech;
  String _playerName = 'Temka';
  List<MemoryCard> _cards = [];
  final List<int> _selected = [];
  int _moves = 0;
  int _seconds = 0;
  bool _isChecking = false;
  bool _isWon = false;
  bool _isPaused = false;
  bool _isHinting = false;
  Timer? _timer;
  bool _disposed = false;
  int _round = 0;

  // Цээжлэх үе: бүх карт ил, дарах боломжгүй, цаг явахгүй.
  bool _isPreviewing = false;
  int _previewLeft = 0;
  Timer? _previewEndTimer;
  Timer? _previewTickTimer;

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
  bool get isPreviewing => _isPreviewing;
  int get previewSecondsLeft => _previewLeft;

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
    _cancelPreviewTimers();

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
    _isPreviewing = false;
    _previewLeft = 0;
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

    if (enablePreview) {
      _beginPreview();
    } else {
      _startTimer();
    }
    _notify();
  }

  Duration _defaultPreview(GameLevel level) {
    switch (level) {
      case GameLevel.easy:
        return const Duration(seconds: 3);
      case GameLevel.medium:
        return const Duration(seconds: 5);
      case GameLevel.hard:
        return const Duration(seconds: 8);
    }
  }

  /// Бүх картыг түр ил болгоно. Хугацаа дуусмагц хаагдаж, цаг эхэлнэ.
  void _beginPreview() {
    final total = previewDuration ?? _defaultPreview(_level);
    _isPreviewing = true;
    _previewLeft = (total.inMilliseconds / 1000).ceil();
    for (final c in _cards) {
      c.isHintRevealed = true; // isVisible нь үүгээр ил болно
    }
    _previewTickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_previewLeft > 1) {
        _previewLeft--;
        _notify();
      }
    });
    _previewEndTimer = Timer(total, skipPreview);
  }

  /// Цээжлэх үеийг дуусгаж (эсвэл алгасаж) картуудыг хаан, цагийг эхлүүлнэ.
  void skipPreview() {
    if (!_isPreviewing) return;
    _cancelPreviewTimers();
    _isPreviewing = false;
    _previewLeft = 0;
    for (final c in _cards) {
      c.isHintRevealed = false;
    }
    _startTimer();
    _notify();
  }

  void _cancelPreviewTimers() {
    _previewEndTimer?.cancel();
    _previewTickTimer?.cancel();
    _previewEndTimer = null;
    _previewTickTimer = null;
  }

  /// Тоглолтыг түр зогсоох / үргэлжлүүлэх
  void togglePause() {
    if (_isWon || _isPreviewing) return;
    _isPaused = !_isPaused;
    if (_isPaused) {
      _timer?.cancel();
      _timer = null;
    } else {
      _startTimer();
    }
    _notify();
  }

  /// 1.5 секундын турш бүх картыг харуулах Тусламж (Hint)
  Future<void> useHint() async {
    if (_isWon || _isChecking || _isPaused || _isHinting || _isPreviewing) return;
    _isHinting = true;
    for (final c in _cards) {
      if (!c.isMatched) c.isHintRevealed = true;
    }
    _notify();

    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (_disposed) return;

    for (final c in _cards) {
      c.isHintRevealed = false;
    }
    _isHinting = false;
    _notify();
  }

  /// [index] дугаартай картыг дарахад дуудагдана.
  Future<void> onCardTap(int index) async {
    if (_isWon || _isChecking || _isPaused || _isHinting || _isPreviewing) return;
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

  /// Нийт оноо бодох: (Хосын тоо * 200) - (Алхам * 10) - (Секунд * 5)
  int calculateScore() {
    final base = _level.pairs * 300;
    final movePenalty = _moves * 10;
    final timePenalty = _seconds * 3;
    return max(100, base - movePenalty - timePenalty);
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
    _cancelPreviewTimers();
    super.dispose();
  }
}
