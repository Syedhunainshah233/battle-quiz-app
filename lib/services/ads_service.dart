import 'dart:async';

import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:unity_ads_plugin/unity_ads_plugin.dart';

import '../config.dart';

/// AdMob pehle; agar AdMob ka ad ready na ho to Unity Ads backup.
class AdsService {
  AdsService._();
  static final instance = AdsService._();

  InterstitialAd? _interstitial;
  RewardedAd? _rewarded;
  bool _unityInterstitialReady = false;
  bool _unityRewardedReady = false;
  int _quizCount = 0;

  Future<void> init() async {
    await MobileAds.instance.initialize();
    _loadInterstitial();
    _loadRewarded();

    UnityAds.init(
      gameId: AppConfig.unityGameId,
      testMode: AppConfig.unityTestMode,
      onComplete: () {
        _loadUnityInterstitial();
        _loadUnityRewarded();
      },
      onFailed: (error, message) {},
    );
  }

  // ---------- AdMob loaders ----------
  void _loadInterstitial() {
    InterstitialAd.load(
      adUnitId: AppConfig.admobInterstitialId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitial = ad,
        onAdFailedToLoad: (_) => _interstitial = null,
      ),
    );
  }

  void _loadRewarded() {
    RewardedAd.load(
      adUnitId: AppConfig.admobRewardedId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) => _rewarded = ad,
        onAdFailedToLoad: (_) => _rewarded = null,
      ),
    );
  }

  // ---------- Unity loaders ----------
  void _loadUnityInterstitial() => UnityAds.load(
        placementId: AppConfig.unityInterstitialPlacement,
        onComplete: (_) => _unityInterstitialReady = true,
        onFailed: (_, __, ___) => _unityInterstitialReady = false,
      );

  void _loadUnityRewarded() => UnityAds.load(
        placementId: AppConfig.unityRewardedPlacement,
        onComplete: (_) => _unityRewardedReady = true,
        onFailed: (_, __, ___) => _unityRewardedReady = false,
      );

  /// Har N quiz ke baad interstitial.
  Future<void> maybeShowInterstitial() async {
    _quizCount++;
    if (_quizCount % AppConfig.interstitialEveryNQuizzes != 0) return;

    final done = Completer<void>();
    void finish() {
      if (!done.isCompleted) done.complete();
    }

    final ad = _interstitial;
    if (ad != null) {
      _interstitial = null;
      ad.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (a) {
          a.dispose();
          _loadInterstitial();
          finish();
        },
        onAdFailedToShowFullScreenContent: (a, _) {
          a.dispose();
          _loadInterstitial();
          finish();
        },
      );
      await ad.show();
      return done.future;
    }

    if (_unityInterstitialReady) {
      _unityInterstitialReady = false;
      UnityAds.showVideoAd(
        placementId: AppConfig.unityInterstitialPlacement,
        onComplete: (_) => finish(),
        onSkipped: (_) => finish(),
        onFailed: (_, __, ___) => finish(),
      );
      await done.future;
      _loadUnityInterstitial();
    }
  }

  /// Ad na mile to dobara load karne ki koshish.
  void refill() {
    if (_rewarded == null) _loadRewarded();
    if (!_unityRewardedReady) _loadUnityRewarded();
  }

  bool get rewardedAvailable => _rewarded != null || _unityRewardedReady;

  /// true = user ne poora ad dekha aur bonus milna chahiye.
  Future<bool> showRewarded() async {
    final done = Completer<bool>();
    var earned = false;
    void finish(bool v) {
      if (!done.isCompleted) done.complete(v);
    }

    final ad = _rewarded;
    if (ad != null) {
      _rewarded = null;
      ad.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (a) {
          a.dispose();
          _loadRewarded();
          finish(earned);
        },
        onAdFailedToShowFullScreenContent: (a, _) {
          a.dispose();
          _loadRewarded();
          finish(false);
        },
      );
      await ad.show(onUserEarnedReward: (_, __) => earned = true);
      return done.future;
    }

    if (_unityRewardedReady) {
      _unityRewardedReady = false;
      UnityAds.showVideoAd(
        placementId: AppConfig.unityRewardedPlacement,
        onComplete: (_) => finish(true),
        onSkipped: (_) => finish(false),
        onFailed: (_, __, ___) => finish(false),
      );
      final result = await done.future;
      _loadUnityRewarded();
      return result;
    }
    return false;
  }
}
