/// Нэг тоглолтын үр дүн. (Dulguun)
class ScoreEntry {
  const ScoreEntry({
    required this.levelName,
    required this.moves,
    required this.seconds,
    required this.playedAt,
    this.score = 0,
    this.stars = 1,
    this.themeName = 'Mobile Tech',
    this.playerName = 'Player',
  });

  final String levelName;
  final int moves;
  final int seconds;
  final DateTime playedAt;
  final int score;
  final int stars; // 1-3 од
  final String themeName;
  final String playerName;

  Map<String, dynamic> toMap() => {
        'levelName': levelName,
        'moves': moves,
        'seconds': seconds,
        'playedAt': playedAt.toIso8601String(),
        'score': score,
        'stars': stars,
        'themeName': themeName,
        'playerName': playerName,
      };

  factory ScoreEntry.fromMap(Map<String, dynamic> map) => ScoreEntry(
        levelName: map['levelName'] as String,
        moves: map['moves'] as int,
        seconds: map['seconds'] as int,
        playedAt: DateTime.parse(map['playedAt'] as String),
        score: (map['score'] as int?) ?? 0,
        stars: (map['stars'] as int?) ?? 1,
        themeName: (map['themeName'] as String?) ?? 'Mobile Tech',
        playerName: (map['playerName'] as String?) ?? 'Player',
      );
}

/// 75 -> "01:15"
String formatSeconds(int totalSeconds) {
  final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
  final s = (totalSeconds % 60).toString().padLeft(2, '0');
  return '$m:$s';
}
