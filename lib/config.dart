/// Saari settings yahan hain — reward, limits aur ad IDs yahin badlein.
class AppConfig {
  static const appName = 'Battle Quiz – Win UC';

  // ---- Quiz ----
  static const questionsPerQuiz = 10;
  static const secondsPerQuestion = 15;
  static const passScore = 6; // 10 mein se kam se kam 6 sahi hon to reward

  // ---- Reward / Wallet ----
  static const ucPerQuiz = 2; // pass karne par
  static const adBonusMultiplier = 2; // rewarded ad dekh kar double
  static const dailyQuizLimit = 10; // roz ke reward wale quiz
  static const minWithdraw = 100;
  static const withdrawOptions = [100, 325, 660];

  // ---- Ads ----
  static const interstitialEveryNQuizzes = 2;

  // AdMob: yeh Google ke TEST IDs hain. Release se pehle apne IDs lagayein.
  static const admobBannerId = 'ca-app-pub-3940256099942544/6300978111';
  static const admobInterstitialId = 'ca-app-pub-3940256099942544/1033173712';
  static const admobRewardedId = 'ca-app-pub-3940256099942544/5224354917';

  // Unity Ads (backup network jab AdMob ad na mile)
  static const unityGameId = 'YOUR_UNITY_ANDROID_GAME_ID';
  static const unityInterstitialPlacement = 'Interstitial_Android';
  static const unityRewardedPlacement = 'Rewarded_Android';
  static const unityTestMode = true; // release mein false
}
