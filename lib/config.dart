/// All settings in one place: rewards, cooldown, shop, links and ad IDs.
class AppConfig {
  static const appName = 'UC Quiz Reward - Earn UC';
  static const version = '1.2.1';

  // ---- Contact / legal ----
  static const supportEmail = 'YOUR_EMAIL@gmail.com'; // <- put your email here
  static const pagesBase = 'https://syedhunainshah233.github.io/battle-quiz-app';
  static const privacyUrl =
      'https://syedhunainshah233.github.io/battle-quiz-app/privacy-policy.html';

  // ---- Quiz ----
  static const questionsPerQuiz = 10;
  static const secondsPerQuestion = 15;
  static const quizCooldown = Duration(minutes: 5); // wait after each quiz

  // ---- Fake UC (game points, no real value) ----
  static const ucPerQuiz = 1; // finish a quiz = 1 UC
  static const ucPerAd = 1; // watch 1 rewarded ad = 1 UC
  static const adButtonCooldownSeconds = 30; // gap between two ad rewards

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

  // Unity Ads (backup when AdMob has no ad)
  static const unityGameId = 'YOUR_UNITY_ANDROID_GAME_ID';
  static const unityInterstitialPlacement = 'Interstitial_Android';
  static const unityRewardedPlacement = 'Rewarded_Android';
  static const unityTestMode = true; // false for release
}
