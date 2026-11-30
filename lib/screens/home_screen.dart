import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';
import '../data/question_bank.dart';
import '../main.dart';
import '../services/ads_service.dart';
import '../services/wallet_service.dart';
import '../widgets/banner_ad_widget.dart';
import 'quiz_screen.dart';
import 'settings_screen.dart';
import 'withdraw_screen.dart';

String formatDuration(Duration d) {
  final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$m:$s';
}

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
        title: const Text('Zaroori baat'),
        content: const SingleChildScrollView(
          child: Text(
            '• Yeh sirf ek QUIZ game hai. Asli PUBG game nahi hai.\n\n'
            '• Yeh unofficial fan-made app hai. KRAFTON, PUBG Studios ya '
            'Tencent se iska koi taluq nahi.\n\n'
            '• PUBG ki guns, ammo aur gear ki maloomat sikhai jati hai. '
            'Baqi sab kuch mazaaq aur entertainment ke liye hai.\n\n'
            '• App ke "UC" reward points hain. Withdraw karne par UC app owner '
            'bhejta hai (Krafton nahi), ${AppConfig.processingDays} din mein.',
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Samajh gaya'),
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
    var msg = 'Ad abhi available nahi. Thori der baad try karein.';
    if (watched) {
      try {
        await _wallet.claimAdReward();
        msg = '+${AppConfig.ucPerAd} UC mil gaya!';
      } catch (_) {
        msg = 'Reward save nahi hua. Internet check karein.';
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
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Agla quiz ${formatDuration(wait)} baad')));
      return;
    }
    Navigator.push(
        context, MaterialPageRoute(builder: (_) => QuizScreen(category: c)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('BATTLE QUIZ',
            style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2)),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
        ],
      ),
      bottomNavigationBar: const SafeArea(
          child: Center(heightFactor: 1, child: BannerAdWidget())),
      body: AnimatedBuilder(
        animation: _wallet,
        builder: (context, _) {
          final wait = _wallet.quizCooldownLeft;
          final adWait = _wallet.adCooldownLeft;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (!_wallet.online)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      color: Colors.blueGrey.shade800,
                      borderRadius: BorderRadius.circular(10)),
                  child: const Text(
                      'TEST MODE: Firebase connect nahi, UC sirf is phone par save hain.',
                      textAlign: TextAlign.center),
                ),
              _WalletCard(coins: _wallet.coins),
              const SizedBox(height: 12),
              _AdCard(
                busy: _adBusy,
                wait: adWait,
                onTap: _watchAd,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Text('Quiz chunein',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  if (wait > Duration.zero)
                    Chip(
                      avatar: const Icon(Icons.hourglass_bottom, size: 16),
                      label: Text('Agla quiz ${formatDuration(wait)}'),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.25,
                children: [
                  for (final c in QuizCategory.values)
                    _CategoryTile(
                      category: c,
                      locked: wait > Duration.zero,
                      onTap: () => _openQuiz(c),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              const _HowItWorks(),
              const SizedBox(height: 12),
              const Text(
                'Unofficial fan-made quiz game. KRAFTON, PUBG Studios ya Tencent se koi taluq nahi. '
                'Yeh asli PUBG game nahi hai.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white38, fontSize: 12),
              ),
            ],
          );
        },
      ),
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
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFFF5A623), Color(0xFFE2711D)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Aapka Balance',
              style: TextStyle(
                  color: Colors.black87, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text('$coins UC',
              style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w900,
                  color: Colors.black)),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.black26,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  coins >= min
                      ? 'Withdraw ke liye tayyar!'
                      : '$coins / $min UC: ${min - coins} UC aur chahiye',
                  style: const TextStyle(color: Colors.black87),
                ),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                    backgroundColor: Colors.black, foregroundColor: kOrange),
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const WithdrawScreen())),
                child: const Text('Withdraw'),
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            const Text('🎁', style: TextStyle(fontSize: 32)),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Free UC: 1 ad dekho = ${AppConfig.ucPerAd} UC',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            FilledButton(
              onPressed: (busy || locked) ? null : onTap,
              style: FilledButton.styleFrom(foregroundColor: Colors.black),
              child: Text(busy
                  ? '...'
                  : locked
                      ? '${wait.inSeconds}s'
                      : 'Watch Ad'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final QuizCategory category;
  final bool locked;
  final VoidCallback onTap;
  const _CategoryTile(
      {required this.category, required this.locked, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: locked ? 0.45 : 1,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(locked ? '⏳' : category.emoji,
                  style: const TextStyle(fontSize: 36)),
              const SizedBox(height: 8),
              Text(category.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}

class _HowItWorks extends StatelessWidget {
  const _HowItWorks();
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Text(
          'Kaise kaam karta hai\n'
          '1. Quiz chunein: ${AppConfig.questionsPerQuiz} naye random sawal\n'
          '2. Quiz poora karein, phir 1 ad dekh kar ${AppConfig.ucPerAd} UC lein\n'
          '3. Agla quiz ${AppConfig.quizCooldown.inMinutes} minute baad\n'
          '4. ${AppConfig.minWithdraw} UC hone par withdraw karein '
          '(${AppConfig.processingDays} din mein process)',
          style: const TextStyle(color: Colors.white70, height: 1.5),
        ),
      ),
    );
  }
}
