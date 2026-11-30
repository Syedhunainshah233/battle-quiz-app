import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'config.dart';
import 'data/question_bank.dart';
import 'screens/home_screen.dart';
import 'services/ads_service.dart';
import 'services/wallet_service.dart';

const kOrange = Color(0xFFF5A623);
const kBg = Color(0xFF12151C);
const kCard = Color(0xFF1E232E);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var firebaseReady = false;
  try {
    await Firebase.initializeApp(); // android/app/google-services.json se
    firebaseReady = true;
  } catch (_) {
    // Firebase setup nahi — app TEST MODE (local wallet) mein chalegi
  }
  await QuestionBank.init();
  await WalletService.instance.init(firebaseReady: firebaseReady);
  try {
    await AdsService.instance.init();
  } catch (_) {}
  runApp(const BattleQuizApp());
}

class BattleQuizApp extends StatelessWidget {
  const BattleQuizApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: kBg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: kOrange,
          brightness: Brightness.dark,
          primary: kOrange,
        ),
        appBarTheme: const AppBarTheme(backgroundColor: kBg, centerTitle: true),
        cardTheme: CardThemeData(
          color: kCard,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
