import 'dart:async';

import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../config.dart';

/// AdMob (Unity Ads runs inside AdMob via mediation groups).
class AdsService {
  AdsService._();
  static final instance = AdsService._();

  InterstitialAd? _interstitial;
  RewardedAd? _rewarded;
  AppOpenAd? _appOpen;
  final Completer<void> _appOpenLoaded = Completer<void>();
  bool _appOpenShown = false;

  Future<void> init() async {
    await MobileAds.instance.initialize();
    _loadInterstitial();
    _loadRewarded();
    _loadAppOpen();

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

  void _loadAppOpen() {
    AppOpenAd.load(
      adUnitId: AppConfig.admobAppOpenId,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          _appOpen = ad;
          if (!_appOpenLoaded.isCompleted) _appOpenLoaded.complete();
        },
        onAdFailedToLoad: (_) {
          if (!_appOpenLoaded.isCompleted) _appOpenLoaded.complete();
        },
      ),
    );
  }

  /// Shown once when the app is opened (waits up to 4 seconds for the ad).
  Future<void> showAppOpen() async {
    try {
      await _showAppOpen();
    } catch (_) {}
  }

  Future<void> _showAppOpen() async {
    if (_appOpenShown) return;
    _appOpenShown = true;
    await _appOpenLoaded.future
        .timeout(const Duration(seconds: 4), onTimeout: () {});
    final ad = _appOpen;
    if (ad == null) return;
    _appOpen = null;
    final done = Completer<void>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        if (!done.isCompleted) done.complete();
      },
      onAdFailedToShowFullScreenContent: (a, _) {
        a.dispose();
        if (!done.isCompleted) done.complete();
      },
    );
    await ad.show();
    return done.future;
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

  /// Interstitial: shown when a quiz starts and when a quiz ends.
  Future<void> showInterstitial() async {
    try {
      await _showInterstitial();
    } catch (_) {}
  }

  Future<void> _showInterstitial() async {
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

  }

  /// Ad na mile to dobara load karne ki koshish.
  void refill() {
    if (_rewarded == null) _loadRewarded();
  }

  bool get rewardedAvailable => _rewarded != null;

  /// true = user ne poora ad dekha aur bonus milna chahiye.
  Future<bool> showRewarded() async {
    try {
      return await _showRewarded();
    } catch (_) {
      return false;
    }
  }

  Future<bool> _showRewarded() async {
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

    return false;
  }
}
