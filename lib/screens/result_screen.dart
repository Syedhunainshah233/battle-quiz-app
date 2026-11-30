import 'dart:async';

import 'package:flutter/material.dart';

import '../config.dart';
import '../main.dart';
import '../services/ads_service.dart';
import '../services/wallet_service.dart';
import 'home_screen.dart' show formatDuration;

class ResultScreen extends StatefulWidget {
  final int score;
  final int total;
  const ResultScreen({super.key, required this.score, required this.total});
  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  final _wallet = WalletService.instance;
  bool _busy = false;
  bool _claimed = false;
  String? _message;
  bool _error = false;
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _wallet.startQuizCooldown(); // quiz complete: 5 minute ka intezar shuru
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _claim() async {
    setState(() => _busy = true);
    final watched = await AdsService.instance.showRewarded();
    if (watched) {
      try {
        await _wallet.claimAdReward();
        _claimed = true;
        _error = false;
        _message = '+${AppConfig.ucPerAd} UC aapke wallet mein add ho gaya!';
      } catch (_) {
        _error = true;
        _message = 'Reward save nahi hua. Internet check kar ke dobara try karein.';
      }
    } else {
      AdsService.instance.refill();
      _error = true;
      _message = 'Ad poora nahi dekha ya abhi available nahi. Thori der baad dobara try karein.';
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _goHome() async {
    setState(() => _busy = true);
    await AdsService.instance.maybeShowInterstitial();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final great = widget.score >= (widget.total * 0.7).ceil();
    final wait = _wallet.quizCooldownLeft;
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(great ? '🏆' : '🎯',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 80)),
                Text(great ? 'Winner Winner!' : 'Quiz Complete!',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 30, fontWeight: FontWeight.w900)),
                const SizedBox(height: 8),
                Text('Score: ${widget.score}/${widget.total}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 20, color: kOrange)),
                const SizedBox(height: 28),
                if (_message != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(_message!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 16,
                            color: _error ? Colors.redAccent : Colors.greenAccent)),
                  ),
                if (!_claimed)
                  FilledButton.icon(
                    onPressed: _busy ? null : _claim,
                    icon: const Icon(Icons.play_circle),
                    label: Text('Ad dekho -> ${AppConfig.ucPerAd} UC lo'),
                    style: FilledButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                        foregroundColor: Colors.black),
                  ),
                const SizedBox(height: 16),
                Text(
                  wait > Duration.zero
                      ? 'Agla quiz ${formatDuration(wait)} baad'
                      : 'Agla quiz tayyar hai!',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: _busy ? null : _goHome,
                  child: const Text('Home par jao'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
