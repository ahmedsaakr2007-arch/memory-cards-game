import 'package:flutter/material.dart';

import 'game/game_core.dart';
import 'ui/home_screen.dart';
import 'ui/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SoundService.instance.init();
  final scores = BestScores();
  await scores.load();
  runApp(MemoryGameApp(scores: scores));
}

class MemoryGameApp extends StatefulWidget {
  const MemoryGameApp({super.key, required this.scores});

  final BestScores scores;

  @override
  State<MemoryGameApp> createState() => _MemoryGameAppState();
}

class _MemoryGameAppState extends State<MemoryGameApp> {
  bool _soundEnabled = true;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'لعبة الذاكرة',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: HomeScreen(
        scores: widget.scores,
        soundEnabled: _soundEnabled,
        onSoundChanged: (value) => setState(() => _soundEnabled = value),
      ),
    );
  }
}
