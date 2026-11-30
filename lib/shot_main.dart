// Used only to take store screenshots (flutter build web -t lib/shot_main.dart).
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/question_bank.dart';
import 'main.dart';
import 'screens/main_shell.dart';
import 'screens/quiz_screen.dart';
import 'screens/result_screen.dart';
import 'services/wallet_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  (await SharedPreferences.getInstance()).setBool('noticeAccepted', true);
  await QuestionBank.init();
  await WalletService.instance.init();
  final w = WalletService.instance;
  w.coins = 128;
  w.totalEarned = 128;
  w.quizzesDone = 12;
  final screen = Uri.base.queryParameters['screen'] ?? 'home';
  final Widget home = switch (screen) {
    'quiz' => const QuizScreen(category: QuizCategory.vehicles),
    'result' => const ResultScreen(score: 8, total: 10),
    'shop' => const MainShell(),
    _ => const MainShell(),
  };
  if (screen == 'shop') mainTab.value = 1;
  runApp(BattleQuizApp(home: home));
}
