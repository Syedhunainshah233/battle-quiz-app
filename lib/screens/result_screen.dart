import 'package:flutter/material.dart';

import '../config.dart';
import '../main.dart';
import '../services/ads_service.dart';
import '../services/wallet_service.dart';

class ResultScreen extends StatefulWidget {
  final int score;
  final int total;
  const ResultScreen({super.key, required this.score, required this.total});
  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _busy = false;
  bool _claimed = false;
  String? _message;

  bool get _passed => widget.score >= AppConfig.passScore;
  bool get _hasQuota => WalletService.instance.quizzesLeftToday > 0;

  Future<void> _claim({required bool withAd}) async {
    setState(() => _busy = true);
    var amount = AppConfig.ucPerQuiz;
    if (withAd) {
      final watched = await AdsService.instance.showRewarded();
      if (watched) amount *= AppConfig.adBonusMultiplier;
    }
    try {
      await WalletService.instance.claimReward(amount);
      setState(() {
        _claimed = true;
        _message = '+$amount UC aapke wallet mein add ho gaye!';
      });
    } catch (_) {
      setState(() => _message = 'Thora ruk kar dobara try karein.');
    }
    setState(() => _busy = false);
  }

  Future<void> _goHome() async {
    await AdsService.instance.maybeShowInterstitial();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(_passed ? '🏆' : '💀',
                  textAlign: TextAlign.center, style: const TextStyle(fontSize: 80)),
              Text(_passed ? 'Winner Winner!' : 'Dobara Try Karo!',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              Text('Score: ${widget.score}/${widget.total}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 20, color: kOrange)),
              const SizedBox(height: 32),
              if (_message != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(_message!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16, color: Colors.greenAccent)),
                ),
              if (_passed && _hasQuota && !_claimed) ...[
                FilledButton.icon(
                  onPressed: _busy ? null : () => _claim(withAd: true),
                  icon: const Icon(Icons.play_circle),
                  label: Text(
                      'Ad dekho → ${AppConfig.ucPerQuiz * AppConfig.adBonusMultiplier} UC lo'),
                  style: FilledButton.styleFrom(
                      padding: const EdgeInsets.all(16), foregroundColor: Colors.black),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: _busy ? null : () => _claim(withAd: false),
                  style: OutlinedButton.styleFrom(padding: const EdgeInsets.all(16)),
                  child: Text('Sirf ${AppConfig.ucPerQuiz} UC claim karo'),
                ),
              ],
              if (_passed && !_hasQuota && !_claimed)
                const Text('Aaj ke reward quiz khatam. Kal phir aayein!',
                    textAlign: TextAlign.center),
              if (!_passed)
                Text('Reward ke liye ${AppConfig.passScore}+ sahi jawab chahiye.',
                    textAlign: TextAlign.center),
              const SizedBox(height: 24),
              TextButton(
                onPressed: _busy ? null : _goHome,
                child: const Text('Home par jao'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
