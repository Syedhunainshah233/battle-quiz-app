import 'dart:async';

import 'package:flutter/material.dart';

import '../config.dart';
import '../services/ads_service.dart';
import '../services/wallet_service.dart';
import '../widgets/ui.dart';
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
  bool _bonusClaimed = false;
  String _message = '+${AppConfig.ucPerQuiz} UC for finishing the quiz!';
  bool _error = false;
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _wallet.completeQuiz(); // +1 UC and the waiting timer starts
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => AdsService.instance.showInterstitial()); // ad when quiz ends
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _claimBonus() async {
    setState(() => _busy = true);
    final watched = await AdsService.instance.showRewarded();
    if (watched) {
      await _wallet.claimAdReward();
      _bonusClaimed = true;
      _error = false;
      _message = '+${AppConfig.ucPerAd} UC bonus added!';
    } else {
      AdsService.instance.refill();
      _error = true;
      _message =
          'The ad was not completed or is not available right now. Please try again in a moment.';
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _goHome() async {
    setState(() => _busy = true);
    if (mounted) Navigator.pop(context);
  }

  (String, String) get _verdict {
    final s = widget.score, t = widget.total;
    if (s == t) return ('🏆', 'Perfect Score!');
    if (s >= (t * 0.7).ceil()) return ('🥇', 'Winner Winner!');
    if (s >= (t * 0.5).ceil()) return ('🎯', 'Nice Try!');
    return ('💪', 'Keep Practicing!');
  }

  @override
  Widget build(BuildContext context) {
    final (emoji, title) = _verdict;
    final wait = _wallet.quizCooldownLeft;
    final ratio = widget.total == 0 ? 0.0 : widget.score / widget.total;

    return PopScope(
      canPop: false,
      child: GameScaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.elasticOut,
                  builder: (_, v, __) => Transform.scale(
                    scale: v,
                    child: Text(emoji,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 76)),
                  ),
                ),
                const SizedBox(height: 6),
                GradientText(title,
                    style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5)),
                const SizedBox(height: 22),
                Center(
                  child: SizedBox(
                    width: 150,
                    height: 150,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: ratio),
                          duration: const Duration(milliseconds: 1000),
                          curve: Curves.easeOutCubic,
                          builder: (_, v, __) => SizedBox.expand(
                            child: CircularProgressIndicator(
                              value: v,
                              strokeWidth: 12,
                              strokeCap: StrokeCap.round,
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.10),
                              color: ratio >= 0.7 ? kOrange : kCyan,
                            ),
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('${widget.score}/${widget.total}',
                                style: const TextStyle(
                                    fontSize: 36, fontWeight: FontWeight.w900)),
                            const Text('correct',
                                style: TextStyle(color: Colors.white54)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Text(_message,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: _error ? kRed : kGreen)),
                ),
                if (!_bonusClaimed)
                  GradientButton(
                    label: _busy
                        ? 'Loading...'
                        : 'Watch ad • Get ${AppConfig.ucPerAd} more UC',
                    icon: _busy ? null : Icons.play_circle_fill_rounded,
                    onPressed: _busy ? null : _claimBonus,
                  ),
                const SizedBox(height: 16),
                GlassCard(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                          wait > Duration.zero
                              ? Icons.hourglass_bottom_rounded
                              : Icons.check_circle_rounded,
                          size: 18,
                          color: wait > Duration.zero ? kOrange : kGreen),
                      const SizedBox(width: 8),
                      Text(
                        wait > Duration.zero
                            ? 'Next quiz in ${formatDuration(wait)}'
                            : 'Next quiz is ready!',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: _busy ? null : _goHome,
                  child: const Text('Back to home',
                      style: TextStyle(fontSize: 15)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
