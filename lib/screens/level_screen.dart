import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/game_provider.dart';
import '../models/game_level.dart';
import '../widgets/app_background.dart';
import '../widgets/player_name_dialog.dart';
import 'game_screen.dart';

/// Түвшин сонгох дэлгэц.
class LevelScreen extends StatelessWidget {
  const LevelScreen({super.key});

  void _onTapLevel(BuildContext context, GameLevel level) {
    showDialog(
      context: context,
      builder: (dialogContext) => PlayerNameDialog(
        onStart: (name) {
          Navigator.of(dialogContext).pop(); // диалогийг хаах
          context.read<GameProvider>().startGame(level, playerName: name);
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const GameScreen()),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    final theme = Theme.of(context);

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Түвшин сонгох'),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white12),
              ),
              child: Row(
                children: [
                  Text(game.theme.icon, style: const TextStyle(fontSize: 36)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Сэдэв: ${game.theme.name}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            )),
                        const SizedBox(height: 2),
                        Text(game.theme.description,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.white70,
                            )),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            for (final level in GameLevel.values)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  color: Colors.white.withOpacity(0.06),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: Colors.white12),
                  ),
                  child: ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    title: Text(level.label,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        )),
                    subtitle: Text(
                        '${level.rows} x ${level.cols} тор • ${level.pairs} хос карт',
                        style: const TextStyle(color: Colors.white70)),
                    trailing: const Icon(Icons.chevron_right_rounded,
                        color: Colors.white70),
                    onTap: () => _onTapLevel(context, level),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
