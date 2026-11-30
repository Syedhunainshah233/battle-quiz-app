import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'config.dart';
import 'data/question_bank.dart';
import 'screens/main_shell.dart';
import 'services/ads_service.dart';
import 'services/wallet_service.dart';
import 'widgets/banner_ad_widget.dart';
import 'widgets/ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: kBg,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  await QuestionBank.init();
  await WalletService.instance.init();
  try {
    await AdsService.instance.init();
  } catch (_) {}
  FlutterError.onError = (d) => debugPrint(d.exceptionAsString());
  runApp(const BattleQuizApp());
}

class BattleQuizApp extends StatelessWidget {
  final Widget? home;
  const BattleQuizApp({super.key, this.home});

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
      builder: (context, child) => kIsWeb
          ? child ?? const SizedBox()
          : ColoredBox(
        color: kBg,
        child: Column(
          children: [
            SafeArea(
                bottom: false,
                child: const Center(heightFactor: 1, child: BannerAdWidget())),
            Expanded(
              child: MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  removeBottom: true,
                  child: child ?? const SizedBox()),
            ),
            SafeArea(
                top: false,
                child: const Center(heightFactor: 1, child: BannerAdWidget())),
          ],
        ),
      ),
      home: home ?? const MainShell(),
    );
  }
}
