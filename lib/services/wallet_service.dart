import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';

/// Fake UC wallet. Everything is saved on the phone only.
class WalletService extends ChangeNotifier {
  WalletService._();
  static final instance = WalletService._();

  int coins = 0;
  int totalEarned = 0;
  int quizzesDone = 0;
  final Set<int> ownedTiers = {};

  SharedPreferences? _prefs;
  int _nextQuizAtMs = 0;
  int _nextAdAtMs = 0;
  int _adsToday = 0;
  String _adDay = '';

  static String _today() {
    final n = DateTime.now();
    return '${n.year}-${n.month}-${n.day}';
  }

  int get adsLeftToday {
    if (_adDay != _today()) return AppConfig.maxAdsPerDay;
    final left = AppConfig.maxAdsPerDay - _adsToday;
    return left > 0 ? left : 0;
  }

  // ---------------------------------------------------------- cooldowns
  Duration _left(int atMs, int maxMs) {
    var d = atMs - DateTime.now().millisecondsSinceEpoch;
    if (d > maxMs) d = maxMs; // moving the phone clock back does not help
    return Duration(milliseconds: d > 0 ? d : 0);
  }

  Duration get quizCooldownLeft =>
      _left(_nextQuizAtMs, AppConfig.quizCooldown.inMilliseconds);
  // No timer on the ad button: every ad gives UC right away.
  Duration get adCooldownLeft => Duration.zero;

  // ---------------------------------------------------------- init / save
  Future<void> init() async {
    final p = _prefs = await SharedPreferences.getInstance();
    coins = p.getInt('coins') ?? 0;
    totalEarned = p.getInt('totalEarned') ?? 0;
    quizzesDone = p.getInt('quizzesDone') ?? 0;
    _nextQuizAtMs = p.getInt('nextQuizAt') ?? 0;
    _nextAdAtMs = p.getInt('nextAdAt') ?? 0;
    _adsToday = p.getInt('adsToday') ?? 0;
    _adDay = p.getString('adDay') ?? '';
    ownedTiers
      ..clear()
      ..addAll((p.getStringList('ownedTiers') ?? <String>[])
          .map(int.tryParse)
          .whereType<int>());
    notifyListeners();
  }

  Future<void> _save() async {
    final p = _prefs;
    if (p == null) return;
    await p.setInt('coins', coins);
    await p.setInt('totalEarned', totalEarned);
    await p.setInt('quizzesDone', quizzesDone);
    await p.setInt('nextQuizAt', _nextQuizAtMs);
    await p.setInt('nextAdAt', _nextAdAtMs);
    await p.setInt('adsToday', _adsToday);
    await p.setString('adDay', _adDay);
    await p.setStringList(
        'ownedTiers', ownedTiers.map((e) => e.toString()).toList());
  }

  // ---------------------------------------------------------- rewards
  /// Called once when a quiz is finished: +1 UC and the waiting timer starts.
  Future<void> completeQuiz() async {
    _nextQuizAtMs =
        DateTime.now().add(AppConfig.quizCooldown).millisecondsSinceEpoch;
    quizzesDone++;
    coins += AppConfig.ucPerQuiz;
    totalEarned += AppConfig.ucPerQuiz;
    await _save();
    notifyListeners();
  }

  /// Rewarded ad watched completely: +1 UC.
  Future<void> claimAdReward() async {
    if (_adDay != _today()) {
      _adDay = _today();
      _adsToday = 0;
    }
    _adsToday++;
    coins += AppConfig.ucPerAd;
    totalEarned += AppConfig.ucPerAd;
    await _save();
    notifyListeners();
  }

  /// Test builds only: instantly add UC.
  Future<void> addTestCoins(int n) async {
    coins += n;
    totalEarned += n;
    await _save();
    notifyListeners();
  }

  // ---------------------------------------------------------- shop
  /// Returns true if the badge was bought.
  Future<bool> buyTier(int price) async {
    if (ownedTiers.contains(price) || coins < price) return false;
    coins -= price;
    ownedTiers.add(price);
    await _save();
    notifyListeners();
    return true;
  }

  /// Highest badge owned: (name, emoji).
  (String, String)? get topBadge {
    (String, String)? best;
    for (final t in AppConfig.shopTiers) {
      if (ownedTiers.contains(t.$1)) best = (t.$2, t.$3);
    }
    return best;
  }

  Future<void> resetAll() async {
    coins = 0;
    totalEarned = 0;
    quizzesDone = 0;
    _nextQuizAtMs = 0;
    _nextAdAtMs = 0;
    _adsToday = 0;
    _adDay = '';
    ownedTiers.clear();
    await _save();
    notifyListeners();
  }
}
