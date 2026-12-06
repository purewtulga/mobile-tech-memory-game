import 'package:flutter_test/flutter_test.dart';
import 'package:memory_game/models/score_entry.dart';
import 'package:memory_game/services/score_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

ScoreEntry entry(String level, int score, {int moves = 10, int seconds = 30}) =>
    ScoreEntry(
      levelName: level,
      moves: moves,
      seconds: seconds,
      playedAt: DateTime(2026, 1, 1),
      score: score,
    );

void main() {
  test('InMemory: түвшингээр шүүж, оноогоор эрэмбэлнэ', () async {
    final s = InMemoryScoreService();
    await s.saveScore(entry('Дунд', 100));
    await s.saveScore(entry('Дунд', 300));
    await s.saveScore(entry('Хялбар', 999));
    final top = await s.topScores('Дунд');
    expect(top.map((e) => e.score), [300, 100]);
  });

  test('оноо тэнцвэл цөөн алхамтай нь дээр', () async {
    final s = InMemoryScoreService();
    await s.saveScore(entry('Дунд', 200, moves: 20));
    await s.saveScore(entry('Дунд', 200, moves: 12));
    final top = await s.topScores('Дунд');
    expect(top.first.moves, 12);
  });

  test('Local: хадгалсан оноо шинэ service дээр ч үлдэнэ', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await LocalScoreService(prefs).saveScore(entry('Дунд', 250));

    final reopened = LocalScoreService(await SharedPreferences.getInstance());
    final top = await reopened.topScores('Дунд');
    expect(top.single.score, 250);
  });

  test('Local: эвдэрсэн өгөгдөл унагахгүй', () async {
    SharedPreferences.setMockInitialValues({'scores_v1': 'not json'});
    final prefs = await SharedPreferences.getInstance();
    expect(await LocalScoreService(prefs).topScores('Дунд'), isEmpty);
  });
}
