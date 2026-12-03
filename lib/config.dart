/// All settings in one place: rewards, cooldown, shop, links and ad IDs.
class AppConfig {
  static const appName = 'Battle Quiz – UC Game';
  static const version = '1.0.1';

  // ---- Contact / legal ----
  static const supportEmail = 'syedhunainshah120@gmail.com'; // <- put your email here
  static const pagesBase = 'https://syedhunainshah233.github.io/uc-quiz';
  static const privacyUrl =
      'https://syedhunainshah233.github.io/uc-quiz/privacy.html';

  // ---- Quiz ----
  /// TEST BUILD ONLY (flutter build --dart-define=TEST_MODE=true): shows a "+1000 UC" button.
  static const testMode = bool.fromEnvironment('TEST_MODE');
  static const questionsPerQuiz = 10;
  static const secondsPerQuestion = 15;
  static const quizCooldown = Duration(minutes: 5); // wait after each quiz

  // ---- Fake UC (game points, no real value) ----
  static const ucPerQuiz = 1; // finish a quiz = 1 UC
  static const ucPerAd = 1; // watch 1 rewarded ad = 1 UC
  static const maxAdsPerDay = 5; // optional bonus ads per day
  static const interstitialEveryNQuizzes = 2; // full-screen ad after every 2nd quiz

  /// Shop: (price in UC, badge name, emoji)
  static const shopTiers = <(int, String, String)>[
    (660, 'Silver Soldier', '🥈'),
    (1500, 'Gold Commander', '🥇'),
    (5000, 'Legend', '👑'),
  ];

  // ---- Ads ----

  // AdMob: these are Google TEST IDs. Put your own IDs before release.
  static const admobBannerId = 'ca-app-pub-8064134362670148/9156376578';
  static const admobInterstitialId = 'ca-app-pub-8064134362670148/3649286063';
  static const admobAppOpenId = 'ca-app-pub-8064134362670148/2336204393';
  static const admobRewardedId = 'ca-app-pub-8064134362670148/8462629041';

  // Unity Ads: temporarily off (adapter removed while checking an ad-close crash).
  // Unity Game ID 800460854, placements BP_Rewarded_Android / BP_Interstitial_Android / BP_Banner_Android.
}
