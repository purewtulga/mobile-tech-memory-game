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
      child: Consumer<GameProvider>(
        builder: (context, game, _) => Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: Text('${game.theme.icon} ${game.level.label}'),
            backgroundColor: Colors.transparent,
            elevation: 0,
            actions: [
              Badge(
                isLabelVisible: game.hintsLeft > 0,
                label: Text('${game.hintsLeft}'),
                alignment: Alignment.topRight,
                offset: const Offset(-4, 4),
                child: IconButton(
                  icon: const Icon(Icons.lightbulb_outline),
                  tooltip: 'Тусламж (үлдсэн: ${game.hintsLeft}, '
                      '-${GameProvider.hintPenalty} pts)',
                  onPressed: game.hintsLeft > 0 && !game.isPaused
                      ? game.useHint
                      : null,
                ),
              ),
              IconButton(
                icon: Icon(game.isPaused ? Icons.play_arrow : Icons.pause),
                tooltip: game.isPaused ? 'Үргэлжлүүлэх' : 'Түр зогсоох',
                onPressed: game.togglePause,
              ),
            ],
          ),
          body: game.isPaused ? _PausedView(game: game) : _Board(game: game),
        ),
      ),
    );
  }
}

class _PausedView extends StatelessWidget {
  const _PausedView({required this.game});

  final GameProvider game;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(28),
        margin: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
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
              onPressed: game.togglePause,
              icon: const Icon(Icons.play_arrow),
              label: const Text('Үргэлжлүүлэх'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Board extends StatelessWidget {
  const _Board({required this.game});

  final GameProvider game;

  static const double _spacing = 10;

  @override
  Widget build(BuildContext context) {
    final cols = game.level.cols;
    final rows = game.level.rows;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.06),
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
            Expanded(
              // Тор нь дэлгэцэнд бүрэн багтана (Хэцүү түвшинд гүйлгэх шаардлагагүй).
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final cellW =
                      (constraints.maxWidth - _spacing * (cols - 1)) / cols;
                  final cellH =
                      (constraints.maxHeight - _spacing * (rows - 1)) / rows;
                  final ratio = (cellW / cellH).clamp(0.5, 1.5);
                  return GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cols,
                      mainAxisSpacing: _spacing,
                      crossAxisSpacing: _spacing,
                      childAspectRatio: ratio,
                    ),
                    itemCount: game.cards.length,
                    itemBuilder: (context, i) => CardWidget(
                      card: game.cards[i],
                      onTap: () => game.onCardTap(i),
                    ),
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
