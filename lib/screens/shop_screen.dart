import 'package:flutter/material.dart';

import '../config.dart';
import '../services/wallet_service.dart';
import '../widgets/ui.dart';

class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key});

  Future<void> _buy(BuildContext context, int price, String name) async {
    final ok = await WalletService.instance.buyTier(price);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(ok ? 'Claimed: $name!' : 'Not enough UC yet.')));
  }

  @override
  Widget build(BuildContext context) {
    final w = WalletService.instance;
    return GameScaffold(
      appBar: AppBar(title: const Text('Shop'), centerTitle: true),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: w,
          builder: (context, _) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                GlassCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Text('Your balance',
                          style: TextStyle(color: Colors.white60)),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const UcIcon(size: 34),
                          const SizedBox(width: 8),
                          AnimatedCount(
                            value: w.coins,
                            style: const TextStyle(
                                fontSize: 40,
                                fontWeight: FontWeight.w900,
                                color: kOrange),
                          ),
                          const SizedBox(width: 6),
                          const Text('UC',
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: kOrange)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const Text('Badges',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                const Text('Spend your UC to unlock fun rank badges.',
                    style: TextStyle(color: Colors.white54)),
                const SizedBox(height: 12),
                for (final (price, name, emoji) in AppConfig.shopTiers)
                  _TierCard(
                    price: price,
                    name: name,
                    emoji: emoji,
                    owned: w.ownedTiers.contains(price),
                    coins: w.coins,
                    onBuy: () => _buy(context, price, name),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _TierCard extends StatelessWidget {
  final int price;
  final String name;
  final String emoji;
  final bool owned;
  final int coins;
  final VoidCallback onBuy;
  const _TierCard({
    required this.price,
    required this.name,
    required this.emoji,
    required this.owned,
    required this.coins,
    required this.onBuy,
  });

  @override
  Widget build(BuildContext context) {
    final canBuy = !owned && coins >= price;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: owned
            ? kGreen.withValues(alpha: 0.12)
            : Colors.white.withValues(alpha: 0.06),
        border: Border.all(
          color: owned ? kGreen : Colors.white.withValues(alpha: 0.10),
          width: owned ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Colors.black.withValues(alpha: 0.25),
                ),
                child: const UcIcon(size: 38),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$emoji $name',
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const UcIcon(size: 16),
                        const SizedBox(width: 6),
                        Text('$price UC',
                            style: const TextStyle(
                                color: kOrange,
                                fontWeight: FontWeight.w800,
                                fontSize: 14)),
                      ],
                    ),
                  ],
                ),
              ),
              if (owned)
                const Icon(Icons.check_circle_rounded, color: kGreen, size: 28),
            ],
          ),
          const SizedBox(height: 14),
          if (owned)
            const Text('Claimed',
                textAlign: TextAlign.center,
                style: TextStyle(color: kGreen, fontWeight: FontWeight.w800))
          else
            GradientButton(
              label: canBuy ? 'Claim' : '${price - coins} UC more needed',
              onPressed: canBuy ? onBuy : null,
              padding: const EdgeInsets.symmetric(vertical: 13),
              fontSize: 15,
            ),
        ],
      ),
    );
  }
}
