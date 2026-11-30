import 'dart:async';
import 'dart:convert';
import 'dart:math';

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

/// User ka UC wallet.
/// - Firebase setup ho (google-services.json) to Firestore par (online mode).
/// - Firebase na ho to phone par local save (TEST MODE) — sirf testing ke liye.
class WalletService extends ChangeNotifier {
  WalletService._();
  static final instance = WalletService._();

  bool online = false;
  String uid = 'local';
  int coins = 0;
  int totalEarned = 0;
  int _quizzesToday = 0;
  String _lastQuizDate = '';

  // ----- local (test) mode -----
  SharedPreferences? _prefs;
  final List<Withdrawal> _localWithdrawals = [];
  final _localStream = StreamController<List<Withdrawal>>.broadcast();

  FirebaseFirestore get _db => FirebaseFirestore.instance;
  DocumentReference<Map<String, dynamic>> get _userRef =>
      _db.collection('users').doc(uid);

  String get _today => DateTime.now().toIso8601String().substring(0, 10);

  int get quizzesLeftToday => _lastQuizDate == _today
      ? max(0, AppConfig.dailyQuizLimit - _quizzesToday)
      : AppConfig.dailyQuizLimit;

  Future<void> init({required bool firebaseReady}) async {
    if (firebaseReady) {
      try {
        await _initOnline();
        online = true;
        return;
      } catch (e) {
        debugPrint('Firebase wallet failed, local mode: $e');
      }
    }
    await _initLocal();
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
        'quizzesToday': 0,
        'lastQuizDate': '',
        'lastEarnAt': Timestamp.fromMillisecondsSinceEpoch(0),
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    _userRef.snapshots().listen((s) {
      final d = s.data();
      if (d == null) return;
      coins = (d['coins'] ?? 0) as int;
      totalEarned = (d['totalEarned'] ?? 0) as int;
      _quizzesToday = (d['quizzesToday'] ?? 0) as int;
      _lastQuizDate = (d['lastQuizDate'] ?? '') as String;
      notifyListeners();
    });
  }

  Future<void> _initLocal() async {
    _prefs = await SharedPreferences.getInstance();
    coins = _prefs!.getInt('coins') ?? 0;
    totalEarned = _prefs!.getInt('totalEarned') ?? 0;
    _quizzesToday = _prefs!.getInt('quizzesToday') ?? 0;
    _lastQuizDate = _prefs!.getString('lastQuizDate') ?? '';
    final raw = _prefs!.getStringList('withdrawals') ?? [];
    for (final s in raw) {
      final m = jsonDecode(s) as Map<String, dynamic>;
      _localWithdrawals.add(Withdrawal(m['id'] as String, m['amount'] as int,
          m['playerId'] as String, m['status'] as String,
          DateTime.tryParse(m['createdAt'] as String)));
    }
    notifyListeners();
  }

  Future<void> _saveLocal() async {
    final p = _prefs!;
    await p.setInt('coins', coins);
    await p.setInt('totalEarned', totalEarned);
    await p.setInt('quizzesToday', _quizzesToday);
    await p.setString('lastQuizDate', _lastQuizDate);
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

  /// Quiz pass karne par ek hi write mein reward (ad bonus samait).
  Future<void> claimReward(int amount) async {
    final today = _today;
    final count = _lastQuizDate == today ? _quizzesToday + 1 : 1;
    if (!online) {
      coins += amount;
      totalEarned += amount;
      _quizzesToday = count;
      _lastQuizDate = today;
      await _saveLocal();
      notifyListeners();
      return;
    }
    await _userRef.update({
      'coins': FieldValue.increment(amount),
      'totalEarned': FieldValue.increment(amount),
      'quizzesToday': count,
      'lastQuizDate': today,
      'lastEarnAt': FieldValue.serverTimestamp(),
    });
  }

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
