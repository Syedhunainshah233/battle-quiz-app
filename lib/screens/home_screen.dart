import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';
import '../data/question_bank.dart';
import '../services/ads_service.dart';
import '../services/wallet_service.dart';
import '../widgets/banner_ad_widget.dart';
import '../widgets/ui.dart';
import 'quiz_screen.dart';
import 'settings_screen.dart';
import 'withdraw_screen.dart';

String formatDuration(Duration d) {
  final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$m:$s';
}

List<Color> categoryColors(QuizCategory c) => switch (c) {
      QuizCategory.guns => const [Color(0xFFFF9A3C), Color(0xFFE5322D)],
      QuizCategory.ammo => const [Color(0xFFFFD34E), Color(0xFFFF8008)],
      QuizCategory.armor => const [Color(0xFF38BDF8), Color(0xFF4F46E5)],
      QuizCategory.items => const [Color(0xFF34D399), Color(0xFF0E9F9F)],
      QuizCategory.vehicles => const [Color(0xFFC084FC), Color(0xFFEC4899)],
      QuizCategory.mixed => const [Color(0xFFF43F5E), Color(0xFF7C3AED)],
    };

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _wallet = WalletService.instance;
  Timer? _tick;
  bool _adBusy = false;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _firstLaunchNotice());
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _firstLaunchNotice() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('noticeAccepted') ?? false) return;
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: kCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Before you start',
            style: TextStyle(fontWeight: FontWeight.w800)),
        content: const SingleChildScrollView(
          child: Text(
            '• This is only a QUIZ game. It is not the real PUBG game.\n\n'
            '• It is an unofficial fan-made app with no connection to '
            'KRAFTON, PUBG Studios or Tencent.\n\n'
            '• The quiz teaches facts about weapons, ammo and gear. '
            'Everything else is just for fun.\n\n'
            '• "UC" in this app are reward points. When you withdraw, the '
            'app owner (not Krafton) delivers the UC within '
            '${AppConfig.processingDays} days.',
            style: TextStyle(height: 1.45),
          ),
        ),
        actions: [
          GradientButton(
            label: 'I understand',
            onPressed: () => Navigator.pop(context),
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          ),
        ],
      ),
    );
    await prefs.setBool('noticeAccepted', true);
  }

  Future<void> _watchAd() async {
    if (_adBusy) return;
    setState(() => _adBusy = true);
    final watched = await AdsService.instance.showRewarded();
    var msg = 'No ad available right now. Please try again in a moment.';
    if (watched) {
      try {
        await _wallet.claimAdReward();
        msg = '+${AppConfig.ucPerAd} UC added to your wallet!';
      } catch (_) {
        msg = 'Could not save your reward. Check your internet and try again.';
      }
    } else {
      AdsService.instance.refill();
    }
    if (!mounted) return;
    setState(() => _adBusy = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _openQuiz(QuizCategory c) {
    final wait = _wallet.quizCooldownLeft;
    if (wait > Duration.zero) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Next quiz unlocks in ${formatDuration(wait)}')));
      return;
    }
    Navigator.push(
        context, MaterialPageRoute(builder: (_) => QuizScreen(category: c)));
  }

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      bottom: const SafeArea(
          child: Center(heightFactor: 1, child: BannerAdWidget())),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _wallet,
          builder: (context, _) {
            final wait = _wallet.quizCooldownLeft;
            final adWait = _wallet.adCooldownLeft;
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
              children: [
                FadeSlide(index: 0, child: _header(context)),
                if (!_wallet.online) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: kCyan.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: kCyan.withValues(alpha: 0.35)),
                    ),
                    child: const Text(
                      'TEST MODE: UC are saved on this phone only.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                FadeSlide(index: 1, child: _WalletCard(coins: _wallet.coins)),
                const SizedBox(height: 12),
                FadeSlide(
                  index: 2,
                  child: _AdCard(busy: _adBusy, wait: adWait, onTap: _watchAd),
                ),
                const SizedBox(height: 22),
                FadeSlide(
                  index: 3,
                  child: Row(
                    children: [
                      const Text('Choose a quiz',
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.w800)),
                      const Spacer(),
                      if (wait > Duration.zero)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: kOrange.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: kOrange.withValues(alpha: 0.5)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.hourglass_bottom,
                                  size: 14, color: kOrange),
                              const SizedBox(width: 6),
                              Text(formatDuration(wait),
                                  style: const TextStyle(
                                      color: kOrange,
                                      fontWeight: FontWeight.w800)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.08,
                  children: [
                    for (final (i, c) in QuizCategory.values.indexed)
                      FadeSlide(
                        index: 4 + i,
                        child: _CategoryTile(
                          category: c,
                          wait: wait,
                          onTap: () => _openQuiz(c),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                const FadeSlide(index: 8, child: _HowItWorks()),
                const SizedBox(height: 14),
                const Text(
                  'Unofficial fan-made quiz game. Not affiliated with KRAFTON, '
                  'PUBG Studios or Tencent. This is not the real PUBG game.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white38, fontSize: 11.5),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Row(
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                  color: kOrange.withValues(alpha: 0.35),
                  blurRadius: 14,
                  offset: const Offset(0, 4)),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Image.asset('assets/logo.png',
                width: 48, height: 48, fit: BoxFit.cover),
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GradientText('BATTLE QUIZ',
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.6)),
              Text('Guns • Ammo • Gear trivia',
                  style: TextStyle(color: Colors.white54, fontSize: 12)),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Settings',
          style: IconButton.styleFrom(
              backgroundColor: Colors.white.withValues(alpha: 0.08)),
          icon: const Icon(Icons.settings_rounded),
          onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const SettingsScreen())),
        ),
      ],
    );
  }
}

class _WalletCard extends StatelessWidget {
  final int coins;
  const _WalletCard({required this.coins});

  @override
  Widget build(BuildContext context) {
    const min = AppConfig.minWithdraw;
    final progress = (coins / min).clamp(0.0, 1.0);
    const ink = Color(0xFF2B1400);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFC837), Color(0xFFFF8008), Color(0xFFE5322D)],
        ),
        boxShadow: [
          BoxShadow(
              color: const Color(0xFFFF8008).withValues(alpha: 0.35),
              blurRadius: 28,
              offset: const Offset(0, 12)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('YOUR BALANCE',
                  style: TextStyle(
                      color: ink,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                      letterSpacing: 1.4)),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text('Min. withdraw $min UC',
                    style: TextStyle(
                        color: ink, fontSize: 11, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              const Text('💎', style: TextStyle(fontSize: 32)),
              const SizedBox(width: 8),
              AnimatedCount(
                value: coins,
                style: const TextStyle(
                    fontSize: 52,
                    height: 1.05,
                    fontWeight: FontWeight.w900,
                    color: ink),
              ),
              const SizedBox(width: 6),
              const Text('UC',
                  style: TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w800, color: ink)),
            ],
          ),
          const SizedBox(height: 14),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: progress),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (_, v, __) => ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: v,
                minHeight: 10,
                backgroundColor: Colors.black.withValues(alpha: 0.22),
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  coins >= min
                      ? 'Ready to withdraw!'
                      : '${min - coins} UC to go  ($coins / $min)',
                  style: const TextStyle(
                      color: ink, fontWeight: FontWeight.w700),
                ),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: ink,
                  foregroundColor: const Color(0xFFFFC837),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                ),
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const WithdrawScreen())),
                child: const Text('Withdraw',
                    style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AdCard extends StatelessWidget {
  final bool busy;
  final Duration wait;
  final VoidCallback onTap;
  const _AdCard({required this.busy, required this.wait, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final locked = wait > Duration.zero;
    return GlassCard(
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                  colors: [Color(0xFF34D399), Color(0xFF0E9F9F)]),
            ),
            child: const Text('🎁', style: TextStyle(fontSize: 26)),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Free UC',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                SizedBox(height: 2),
                Text('Watch 1 ad = ${AppConfig.ucPerAd} UC',
                    style: TextStyle(color: Colors.white60, fontSize: 13)),
              ],
            ),
          ),
          GradientButton(
            label: busy
                ? 'Loading'
                : locked
                    ? '${wait.inSeconds}s'
                    : 'Watch',
            icon: (busy || locked) ? null : Icons.play_arrow_rounded,
            onPressed: (busy || locked) ? null : onTap,
            colors: const [Color(0xFF34D399), Color(0xFF0E9F9F)],
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            fontSize: 14,
          ),
        ],
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final QuizCategory category;
  final Duration wait;
  final VoidCallback onTap;
  const _CategoryTile(
      {required this.category, required this.wait, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = categoryColors(category);
    final locked = wait > Duration.zero;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ),
          boxShadow: [
            BoxShadow(
                color: colors.last.withValues(alpha: locked ? 0.0 : 0.30),
                blurRadius: 16,
                offset: const Offset(0, 8)),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              Positioned(
                right: -8,
                bottom: -10,
                child: Text(category.emoji,
                    style: TextStyle(
                        fontSize: 78,
                        color: Colors.white.withValues(alpha: 0.35))),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(category.emoji, style: const TextStyle(fontSize: 30)),
                    const Spacer(),
                    Text(category.title,
                        style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                            color: Colors.white)),
                    const SizedBox(height: 2),
                    Text(category.subtitle,
                        style: TextStyle(
                            fontSize: 11.5,
                            color: Colors.white.withValues(alpha: 0.85))),
                  ],
                ),
              ),
              if (locked)
                Positioned.fill(
                  child: Container(
                    color: Colors.black.withValues(alpha: 0.62),
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.lock_rounded,
                            color: Colors.white70, size: 26),
                        const SizedBox(height: 4),
                        Text(formatDuration(wait),
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HowItWorks extends StatelessWidget {
  const _HowItWorks();

  Widget _step(int n, String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(colors: kGoldGradient),
              ),
              child: Text('$n',
                  style: const TextStyle(
                      color: Color(0xFF1A1000),
                      fontWeight: FontWeight.w900,
                      fontSize: 13)),
            ),
            const SizedBox(width: 12),
            Expanded(
                child: Text(text,
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 13.5))),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('How it works',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          _step(1,
              'Pick a quiz: ${AppConfig.questionsPerQuiz} fresh random questions every time.'),
          _step(2,
              'Finish it, then watch 1 ad to earn ${AppConfig.ucPerAd} UC.'),
          _step(3,
              'The next quiz unlocks after ${AppConfig.quizCooldown.inMinutes} minutes.'),
          _step(4,
              'Reach ${AppConfig.minWithdraw} UC and withdraw. Requests take ${AppConfig.processingDays} days.'),
        ],
      ),
    );
  }
}
