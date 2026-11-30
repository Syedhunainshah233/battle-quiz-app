import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';

class Withdrawal {
  final String id;
  final int amount;
  final String playerId;
  final String status; // pending / paid / rejected
  final DateTime? createdAt;
  Withdrawal(this.id, this.amount, this.playerId, this.status, this.createdAt);
}

/// UC wallet.
/// - Firebase ho (google-services.json) to Firestore par (online mode).
/// - Firebase na ho to phone par local save (TEST MODE), sirf testing ke liye.
/// Quiz cooldown aur ad cooldown phone par save hote hain.
class WalletService extends ChangeNotifier {
  WalletService._();
  static final instance = WalletService._();

  bool online = false;
  String uid = 'local';
  int coins = 0;
  int totalEarned = 0;
  int quizzesDone = 0;

  SharedPreferences? _prefs;
  int _nextQuizAtMs = 0;
  int _nextAdAtMs = 0;

  final List<Withdrawal> _localWithdrawals = [];
  final _localStream = StreamController<List<Withdrawal>>.broadcast();

  FirebaseFirestore get _db => FirebaseFirestore.instance;
  DocumentReference<Map<String, dynamic>> get _userRef =>
      _db.collection('users').doc(uid);

  // ---------------------------------------------------------- cooldowns
  Duration _left(int atMs, int maxMs) {
    var d = atMs - DateTime.now().millisecondsSinceEpoch;
    if (d > maxMs) d = maxMs; // phone ki clock peeche karne se faida nahi
    return Duration(milliseconds: d > 0 ? d : 0);
  }

  Duration get quizCooldownLeft =>
      _left(_nextQuizAtMs, AppConfig.quizCooldown.inMilliseconds);
  Duration get adCooldownLeft =>
      _left(_nextAdAtMs, AppConfig.adButtonCooldownSeconds * 1000);
  bool get quizReady => quizCooldownLeft == Duration.zero;
  bool get adReady => adCooldownLeft == Duration.zero;

  /// Quiz poora hone par call hota hai: 5 minute ka intezar shuru.
  Future<void> startQuizCooldown() async {
    _nextQuizAtMs = DateTime.now()
        .add(AppConfig.quizCooldown)
        .millisecondsSinceEpoch;
    quizzesDone++;
    await _prefs?.setInt('nextQuizAt', _nextQuizAtMs);
    await _prefs?.setInt('quizzesDone', quizzesDone);
    notifyListeners();
  }

  // ---------------------------------------------------------- init
  Future<void> init({required bool firebaseReady}) async {
    _prefs = await SharedPreferences.getInstance();
    _nextQuizAtMs = _prefs!.getInt('nextQuizAt') ?? 0;
    _nextAdAtMs = _prefs!.getInt('nextAdAt') ?? 0;
    quizzesDone = _prefs!.getInt('quizzesDone') ?? 0;

    if (firebaseReady) {
      try {
        await _initOnline();
        online = true;
        return;
      } catch (e) {
        debugPrint('Firebase wallet failed, local mode: $e');
      }
    }
    _initLocal();
  }

  Future<void> _initOnline() async {
    final auth = FirebaseAuth.instance;
    if (auth.currentUser == null) await auth.signInAnonymously();
    uid = auth.currentUser!.uid;

    final snap = await _userRef.get();
    if (!snap.exists) {
      await _userRef.set({
        'coins': 0,
        'totalEarned': 0,
        'lastEarnAt': Timestamp.fromMillisecondsSinceEpoch(0),
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    _userRef.snapshots().listen((s) {
      final d = s.data();
      if (d == null) return;
      coins = (d['coins'] ?? 0) as int;
      totalEarned = (d['totalEarned'] ?? 0) as int;
      notifyListeners();
    });
  }

  void _initLocal() {
    final p = _prefs!;
    coins = p.getInt('coins') ?? 0;
    totalEarned = p.getInt('totalEarned') ?? 0;
    for (final s in p.getStringList('withdrawals') ?? <String>[]) {
      final m = jsonDecode(s) as Map<String, dynamic>;
      _localWithdrawals.add(Withdrawal(
          m['id'] as String,
          m['amount'] as int,
          m['playerId'] as String,
          m['status'] as String,
          DateTime.tryParse(m['createdAt'] as String)));
    }
    notifyListeners();
  }

  Future<void> _saveLocal() async {
    final p = _prefs!;
    await p.setInt('coins', coins);
    await p.setInt('totalEarned', totalEarned);
    await p.setStringList('withdrawals', [
      for (final w in _localWithdrawals)
        jsonEncode({
          'id': w.id,
          'amount': w.amount,
          'playerId': w.playerId,
          'status': w.status,
          'createdAt': (w.createdAt ?? DateTime.now()).toIso8601String(),
        })
    ]);
  }

  // ---------------------------------------------------------- rewards
  /// Rewarded ad poora dekhne par 1 UC.
  Future<void> claimAdReward() async {
    const amount = AppConfig.ucPerAd;
    _nextAdAtMs = DateTime.now()
        .add(const Duration(seconds: AppConfig.adButtonCooldownSeconds))
        .millisecondsSinceEpoch;
    await _prefs?.setInt('nextAdAt', _nextAdAtMs);

    if (!online) {
      coins += amount;
      totalEarned += amount;
      await _saveLocal();
      notifyListeners();
      return;
    }
    await _userRef.update({
      'coins': FieldValue.increment(amount),
      'totalEarned': FieldValue.increment(amount),
      'lastEarnAt': FieldValue.serverTimestamp(),
    });
    notifyListeners();
  }

  // ---------------------------------------------------------- withdraw
  Future<void> requestWithdraw({
    required int amount,
    required String playerId,
    required String playerName,
  }) async {
    if (amount < AppConfig.minWithdraw) {
      throw Exception('Minimum withdrawal ${AppConfig.minWithdraw} UC hai');
    }
    if (!online) {
      if (coins < amount) throw Exception('Balance kaafi nahi hai');
      coins -= amount;
      _localWithdrawals.insert(
          0,
          Withdrawal(DateTime.now().millisecondsSinceEpoch.toString(), amount,
              playerId, 'pending', DateTime.now()));
      await _saveLocal();
      _localStream.add(List.of(_localWithdrawals));
      notifyListeners();
      return;
    }
    await _db.runTransaction((tx) async {
      final snap = await tx.get(_userRef);
      final current = (snap.data()?['coins'] ?? 0) as int;
      if (current < amount) throw Exception('Balance kaafi nahi hai');
      tx.update(_userRef, {'coins': current - amount});
      tx.set(_db.collection('withdrawals').doc(), {
        'uid': uid,
        'amount': amount,
        'playerId': playerId,
        'playerName': playerName,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Stream<List<Withdrawal>> myWithdrawals() {
    if (!online) {
      return Stream<List<Withdrawal>>.multi((c) {
        c.add(List.of(_localWithdrawals));
        final sub = _localStream.stream.listen(c.add);
        c.onCancel = sub.cancel;
      });
    }
    return _db
        .collection('withdrawals')
        .where('uid', isEqualTo: uid)
        .snapshots()
        .map((s) {
      final list = s.docs.map((d) {
        final m = d.data();
        return Withdrawal(
          d.id,
          (m['amount'] ?? 0) as int,
          (m['playerId'] ?? '') as String,
          (m['status'] ?? 'pending') as String,
          (m['createdAt'] as Timestamp?)?.toDate(),
        );
      }).toList();
      list.sort((a, b) => (b.createdAt ?? DateTime.now())
          .compareTo(a.createdAt ?? DateTime.now()));
      return list;
    });
  }
}
