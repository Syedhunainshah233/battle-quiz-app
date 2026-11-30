import 'package:flutter/material.dart';

import '../config.dart';
import '../main.dart';
import '../services/wallet_service.dart';

class WithdrawScreen extends StatefulWidget {
  const WithdrawScreen({super.key});
  @override
  State<WithdrawScreen> createState() => _WithdrawScreenState();
}

class _WithdrawScreenState extends State<WithdrawScreen> {
  final _idCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  int _amount = AppConfig.withdrawOptions.first;
  bool _busy = false;

  Future<void> _submit() async {
    final id = _idCtrl.text.trim();
    final name = _nameCtrl.text.trim();
    if (id.length < 6 || name.isEmpty) {
      _snack('Sahi Character ID aur in-game naam likhein');
      return;
    }
    setState(() => _busy = true);
    try {
      await WalletService.instance
          .requestWithdraw(amount: _amount, playerId: id, playerName: name);
      _snack('Request bhej di gayi! 24–72 ghante mein UC aa jayenge.');
      _idCtrl.clear();
    } catch (e) {
      _snack(e.toString().replaceFirst('Exception: ', ''));
    }
    if (mounted) setState(() => _busy = false);
  }

  void _snack(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  @override
  Widget build(BuildContext context) {
    final wallet = WalletService.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('Withdraw UC')),
      body: AnimatedBuilder(
        animation: wallet,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(children: [
                  const Text('Balance'),
                  Text('${wallet.coins} UC',
                      style: const TextStyle(
                          fontSize: 34, fontWeight: FontWeight.w900, color: kOrange)),
                  Text('Minimum withdrawal: ${AppConfig.minWithdraw} UC',
                      style: const TextStyle(color: Colors.white60)),
                ]),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              children: [
                for (final a in AppConfig.withdrawOptions)
                  ChoiceChip(
                    label: Text('$a UC'),
                    selected: _amount == a,
                    onSelected: wallet.coins >= a
                        ? (_) => setState(() => _amount = a)
                        : null,
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _idCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                  labelText: 'Character ID (game profile se)',
                  border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                  labelText: 'In-game naam', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed:
                  _busy || wallet.coins < _amount ? null : _submit,
              style: FilledButton.styleFrom(
                  padding: const EdgeInsets.all(16), foregroundColor: Colors.black),
              child: Text(wallet.coins < AppConfig.minWithdraw
                  ? '${AppConfig.minWithdraw - wallet.coins} UC aur kamaein'
                  : 'Withdraw $_amount UC'),
            ),
            const SizedBox(height: 24),
            const Text('Meri Requests',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            StreamBuilder<List<Withdrawal>>(
              stream: wallet.myWithdrawals(),
              builder: (context, snap) {
                final list = snap.data ?? [];
                if (list.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Abhi koi request nahi.',
                        style: TextStyle(color: Colors.white60)),
                  );
                }
                return Column(children: [
                  for (final w in list)
                    ListTile(
                      leading: const Icon(Icons.redeem, color: kOrange),
                      title: Text('${w.amount} UC → ${w.playerId}'),
                      subtitle: Text(w.createdAt?.toLocal().toString().substring(0, 16) ?? ''),
                      trailing: _StatusChip(w.status),
                    ),
                ]);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;
  const _StatusChip(this.status);
  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      'paid' => ('Paid ✓', Colors.green),
      'rejected' => ('Rejected', Colors.red),
      _ => ('Pending', Colors.orange),
    };
    return Chip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      backgroundColor: color.withOpacity(0.25),
    );
  }
}
