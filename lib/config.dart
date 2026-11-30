/// Saari settings yahan hain: reward, limits, links aur ad IDs.
class AppConfig {
  static const appName = 'Battle Quiz';
  static const version = '1.1.0';

  // ---- Contact / legal ----
  static const supportEmail = 'YOUR_EMAIL@gmail.com'; // <- apna email likhein
  static const privacyUrl =
      'https://syedhunainshah233.github.io/battle-quiz-app/privacy-policy.html';

  // ---- Quiz ----
  static const questionsPerQuiz = 10;
  static const secondsPerQuestion = 15;
  static const quizCooldown = Duration(minutes: 5); // quiz ke baad intezar

  // ---- Reward / Wallet ----
  static const ucPerAd = 1; // 1 rewarded ad poora dekho = 1 UC
  static const adButtonCooldownSeconds = 30; // do ad-rewards ke beech
  static const minWithdraw = 660;
  static const processingDays = '3-5';

  /// (UC, approx. store price). Qeemat sirf andaza hai, mulk ke hisaab se badalti hai.
  static const withdrawPacks = <(int, String)>[
    (660, r'$9.99'),
    (1800, r'$24.99'),
    (3850, r'$49.99'),
  ];

  // ---- Ads ----
  static const interstitialEveryNQuizzes = 2;

  // AdMob: yeh Google ke TEST IDs hain. Release se pehle apne IDs lagayein.
  static const admobBannerId = 'ca-app-pub-3940256099942544/6300978111';
  static const admobInterstitialId = 'ca-app-pub-3940256099942544/1033173712';
  static const admobRewardedId = 'ca-app-pub-3940256099942544/5224354917';

  // Unity Ads (AdMob ka ad na mile to backup)
  static const unityGameId = 'YOUR_UNITY_ANDROID_GAME_ID';
  static const unityInterstitialPlacement = 'Interstitial_Android';
  static const unityRewardedPlacement = 'Rewarded_Android';
  static const unityTestMode = true; // release mein false
}
