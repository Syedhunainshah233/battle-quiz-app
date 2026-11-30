import 'package:flutter/material.dart';

import '../config.dart';
import '../data/questions.dart';
import '../main.dart';
import '../services/wallet_service.dart';
import '../widgets/banner_ad_widget.dart';
import 'quiz_screen.dart';
import 'withdraw_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final wallet = WalletService.instance;
    return Scaffold(
      appBar: AppBar(
        title: const Text('BATTLE QUIZ',
            style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2)),
      ),
      bottomNavigationBar: const SafeArea(
          child: Center(heightFactor: 1, child: BannerAdWidget())),
      body: AnimatedBuilder(
        animation: wallet,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (!wallet.online)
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
            _WalletCard(coins: wallet.coins, left: wallet.quizzesLeftToday),
            const SizedBox(height: 20),
            const Text('Category chunein',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
                  _CategoryTile(category: c),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Har quiz: ${AppConfig.questionsPerQuiz} sawal • '
              '${AppConfig.passScore}+ sahi = ${AppConfig.ucPerQuiz} UC • '
              'Ad dekh kar double',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white60),
            ),
          ],
        ),
      ),
    );
  }
}

class _WalletCard extends StatelessWidget {
  final int coins;
  final int left;
  const _WalletCard({required this.coins, required this.left});

  @override
  Widget build(BuildContext context) {
    final progress = (coins / AppConfig.minWithdraw).clamp(0.0, 1.0);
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
              style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text('$coins UC',
              style: const TextStyle(
                  fontSize: 40, fontWeight: FontWeight.w900, color: Colors.black)),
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
          Text(
            coins >= AppConfig.minWithdraw
                ? 'Withdraw ke liye tayyar!'
                : '${AppConfig.minWithdraw - coins} UC aur — phir withdraw',
            style: const TextStyle(color: Colors.black87),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text('Aaj ke reward quiz baqi: $left',
                  style: const TextStyle(color: Colors.black87)),
              const Spacer(),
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

class _CategoryTile extends StatelessWidget {
  final QuizCategory category;
  const _CategoryTile({required this.category});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => QuizScreen(category: category))),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(category.emoji, style: const TextStyle(fontSize: 36)),
            const SizedBox(height: 8),
            Text(category.title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
