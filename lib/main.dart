import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'logic/game_provider.dart';
import 'screens/home_screen.dart';
import 'services/score_service.dart';
import 'widgets/app_background.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  ScoreService scoreService;
  try {
    scoreService = LocalScoreService(await SharedPreferences.getInstance());
  } catch (_) {
    scoreService = InMemoryScoreService();
  }
  runApp(MemoryGameApp(scoreService: scoreService));
}

class MemoryGameApp extends StatelessWidget {
  /// [scoreService] өгөөгүй бол оноо зөвхөн санах ойд хадгалагдана (тест).
  MemoryGameApp({super.key, ScoreService? scoreService})
      : scoreService = scoreService ?? InMemoryScoreService();

  final ScoreService scoreService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => GameProvider()),
        // Firebase холбохдоо энд FirestoreScoreService()-ээр солино.
        Provider<ScoreService>.value(value: scoreService),
      ],
      child: MaterialApp(
        title: 'Mobile Tech Memory',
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
