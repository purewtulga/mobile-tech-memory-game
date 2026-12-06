import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/score_entry.dart';

/// Оноо хадгалах/унших интерфейс. (Purevtulga)
abstract class ScoreService {
  Future<void> saveScore(ScoreEntry entry);

  /// Түвшин тус бүрийн шилдэг үр дүн (оноогоор эрэмбэлэгдэнэ).
  Future<List<ScoreEntry>> topScores(String levelName, {int limit = 10});
}

/// Оноо, алхам, хугацаагаар эрэмбэлэх харьцуулагч (өндөр оноо түрүүлнэ).
int compareScores(ScoreEntry a, ScoreEntry b) {
  final byScore = b.score.compareTo(a.score);
  if (byScore != 0) return byScore;
  final byMoves = a.moves.compareTo(b.moves);
  return byMoves != 0 ? byMoves : a.seconds.compareTo(b.seconds);
}

List<ScoreEntry> _topFor(Iterable<ScoreEntry> all, String levelName, int limit) {
  final list = all.where((s) => s.levelName == levelName).toList()
    ..sort(compareScores);
  return list.take(limit).toList();
}

/// Зөвхөн санах ойд хадгална (тест болон fallback-д).
class InMemoryScoreService implements ScoreService {
  final List<ScoreEntry> _scores = [];

  @override
  Future<void> saveScore(ScoreEntry entry) async => _scores.add(entry);

  @override
  Future<List<ScoreEntry>> topScores(String levelName, {int limit = 10}) async =>
      _topFor(_scores, levelName, limit);
}

/// Төхөөрөмж дээр (shared_preferences) хадгалдаг тул апп хаагдсан ч оноо үлдэнэ.
class LocalScoreService implements ScoreService {
  LocalScoreService(this._prefs);

  static const _key = 'scores_v1';

  /// Хадгалах бичлэгийн дээд тоо (хамгийн сайнаас нь үлдээнэ).
  static const _maxStored = 200;

  final SharedPreferences _prefs;

  List<ScoreEntry> _readAll() {
    final raw = _prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return [
        for (final item in decoded)
          ScoreEntry.fromMap(Map<String, dynamic>.from(item as Map)),
      ];
    } catch (_) {
      // Эвдэрсэн өгөгдөл тоглоомыг унагаах ёсгүй.
      return [];
    }
  }

  @override
  Future<void> saveScore(ScoreEntry entry) async {
    final all = _readAll()..add(entry);
    all.sort(compareScores);
    final kept = all.take(_maxStored).map((e) => e.toMap()).toList();
    await _prefs.setString(_key, jsonEncode(kept));
  }

  @override
  Future<List<ScoreEntry>> topScores(String levelName, {int limit = 10}) async =>
      _topFor(_readAll(), levelName, limit);
}
