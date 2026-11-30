import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'config.dart';
import 'data/question_bank.dart';
import 'screens/home_screen.dart';
import 'services/ads_service.dart';
import 'services/wallet_service.dart';
import 'widgets/ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: kBg,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  var firebaseReady = false;
  try {
    await Firebase.initializeApp(); // android/app/google-services.json se
    firebaseReady = true;
  } catch (_) {
    // Firebase setup nahi: app TEST MODE (local wallet) mein chalegi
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
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          surfaceTintColor: Colors.transparent,
          centerTitle: true,
        ),
        snackBarTheme: const SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          backgroundColor: kCard,
          contentTextStyle: TextStyle(color: Colors.white),
        ),
        pageTransitionsTheme: const PageTransitionsTheme(builders: {
          TargetPlatform.android: ZoomPageTransitionsBuilder(),
        }),
      ),
      home: const HomeScreen(),
    );
  }
}
