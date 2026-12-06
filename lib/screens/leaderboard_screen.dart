import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/game_level.dart';
import '../models/score_entry.dart';
import '../services/score_service.dart';
import '../widgets/app_background.dart';

/// Тэргүүлэгчдийн жагсаалт (Glassmorphism + Од ба Сэдэв).
class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  GameLevel _level = GameLevel.medium;
  late Future<List<ScoreEntry>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<ScoreEntry>> _load() =>
      context.read<ScoreService>().topScores(_level.label);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Тэргүүлэгчид'),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: SegmentedButton<GameLevel>(
                segments: [
                  for (final l in GameLevel.values)
                    ButtonSegment(value: l, label: Text(l.label)),
                ],
                selected: {_level},
                onSelectionChanged: (s) => setState(() {
                  _level = s.first;
                  _future = _load();
                }),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<ScoreEntry>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(
                      child: Text('Оноог ачаалж чадсангүй',
                          style: theme.textTheme.bodyLarge
                              ?.copyWith(color: Colors.white70)),
                    );
                  }
                  final scores = snapshot.data ?? const [];
                  if (scores.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('🏆', style: TextStyle(fontSize: 54)),
                          const SizedBox(height: 12),
                          Text('Энэ түвшинд одоогоор рекорд алга',
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: Colors.white70,
                              )),
                        ],
                      ),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: scores.length,
                    itemBuilder: (context, i) {
                      final s = scores[i];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white12),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 6),
                          leading: CircleAvatar(
                            backgroundColor: i == 0
                                ? Colors.amber
                                : Colors.white24,
                            child: Text(
                              '${i + 1}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: i == 0 ? Colors.black : Colors.white,
                              ),
                            ),
                          ),
                          title: Row(
                            children: [
                              Text(s.playerName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  )),
                              const SizedBox(width: 8),
                              Text('${s.score} pts',
                                  style: const TextStyle(
                                    color: Colors.cyanAccent,
                                    fontWeight: FontWeight.bold,
                                  )),
                            ],
                          ),
                          subtitle: Text(
                              '${s.themeName} • ${s.moves} алхам • ${formatSeconds(s.seconds)}',
                              style: const TextStyle(color: Colors.white70)),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (int star = 1; star <= s.stars; star++)
                                const Icon(Icons.star_rounded,
                                    color: Colors.amber, size: 20),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
