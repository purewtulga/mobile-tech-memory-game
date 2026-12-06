import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'logic/game_provider.dart';
import 'screens/home_screen.dart';
import 'services/score_service.dart';
import 'widgets/app_background.dart';

void main() {
  runApp(const MemoryGameApp());
}

class MemoryGameApp extends StatelessWidget {
  const MemoryGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => GameProvider()),
        // Firebase холбохдоо энд FirestoreScoreService()-ээр солино.
        Provider<ScoreService>(create: (_) => InMemoryScoreService()),
      ],
      child: MaterialApp(
        title: 'Memory Game',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.indigo,
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
          scaffoldBackgroundColor: Colors.transparent,
        ),
        home: const AppBackground(child: HomeScreen()),
      ),
    );
  }
}
