import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/game_provider.dart';
import '../models/score_entry.dart';
import '../services/score_service.dart';
import '../widgets/app_background.dart';
import '../widgets/card_widget.dart';
import 'result_screen.dart';

/// Тоглоомын дэлгэц (Pause, Hint, Stats, Grid).
class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final GameProvider _game;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _game = context.read<GameProvider>();
    _game.addListener(_onGameChanged);
  }

  @override
  void dispose() {
    _game.removeListener(_onGameChanged);
    super.dispose();
  }

  void _onGameChanged() {
    if (_finished || !_game.isWon) return;
    _finished = true;

    context.read<ScoreService>().saveScore(
          ScoreEntry(
            levelName: _game.level.label,
            moves: _game.moves,
            seconds: _game.seconds,
            playedAt: DateTime.now(),
            score: _game.calculateScore(),
            stars: _game.calculateStars(),
            themeName: _game.theme.name,
            playerName: _game.playerName,
          ),
        );

    Future<void>.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const ResultScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text('${_game.theme.icon} ${_game.level.label}'),
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(Icons.lightbulb_outline),
              tooltip: 'Тусламж (Hint)',
              onPressed: () => _game.useHint(),
            ),
            IconButton(
              icon: Icon(_game.isPaused ? Icons.play_arrow : Icons.pause),
              tooltip: _game.isPaused ? 'Үргэлжлүүлэх' : 'Түр зогсоох',
              onPressed: () => _game.togglePause(),
            ),
          ],
        ),
        body: Consumer<GameProvider>(
          builder: (context, game, _) {
            if (game.isPaused) {
              return Center(
                child: Container(
                  padding: const EdgeInsets.all(28),
                  margin: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('⏸️', style: TextStyle(fontSize: 64)),
                      const SizedBox(height: 16),
                      Text('Тоглоом түр зогссон байна',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              )),
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        onPressed: () => game.togglePause(),
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('Үргэлжлүүлэх'),
                      ),
                    ],
                  ),
                ),
              );
            }

            return Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _Stat(
                            icon: Icons.timer_outlined,
                            text: formatSeconds(game.seconds)),
                        _Stat(
                            icon: Icons.touch_app_outlined,
                            text: '${game.moves} алхам'),
                        _Stat(
                            icon: Icons.star_border_rounded,
                            text: '${game.calculateScore()} pts'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (game.isPreviewing) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          vertical: 6, horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.amber.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.amberAccent),
                      ),
                      child: Row(
                        children: [
                          const Text('👀', style: TextStyle(fontSize: 22)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Картуудыг цээжилнэ үү: ${game.previewSecondsLeft}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: game.skipPreview,
                            child: const Text('Эхлэх'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Expanded(
                    child: GridView.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: game.level.cols,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 0.85,
                      ),
                      itemCount: game.cards.length,
                      itemBuilder: (context, i) => CardWidget(
                        card: game.cards[i],
                        onTap: () => game.onCardTap(i),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.cyanAccent),
        const SizedBox(width: 6),
        Text(text,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            )),
      ],
    );
  }
}
