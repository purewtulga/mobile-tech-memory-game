import '../models/score_entry.dart';

/// Оноо хадгалах/унших интерфейс. (Purevtulga)
abstract class ScoreService {
  Future<void> saveScore(ScoreEntry entry);

  /// Түвшин тус бүрийн шилдэг үр дүн (оноогоор эрэмбэлэгдэнэ).
  Future<List<ScoreEntry>> topScores(String levelName, {int limit = 10});
}

class InMemoryScoreService implements ScoreService {
  final List<ScoreEntry> _scores = [];

  @override
  Future<void> saveScore(ScoreEntry entry) async => _scores.add(entry);

  @override
  Future<List<ScoreEntry>> topScores(String levelName, {int limit = 10}) async {
    final list = _scores.where((s) => s.levelName == levelName).toList()
      ..sort((a, b) {
        final byScore = b.score.compareTo(a.score);
        if (byScore != 0) return byScore;
        final byMoves = a.moves.compareTo(b.moves);
        return byMoves != 0 ? byMoves : a.seconds.compareTo(b.seconds);
      });
    return list.take(limit).toList();
  }
}
