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
  int _amount = AppConfig.withdrawPacks.first.$1;
  bool _busy = false;

  @override
  void dispose() {
    _idCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  void _snack(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _submit() async {
    final id = _idCtrl.text.trim();
    final name = _nameCtrl.text.trim();
    if (!RegExp(r'^\d{7,12}$').hasMatch(id) || name.isEmpty) {
      _snack('Sahi Character ID (sirf number) aur in-game naam likhein');
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Request confirm karein'),
        content: Text(
          'Amount: $_amount UC\n'
          'Character ID: $id\n'
          'In-game naam: $name\n\n'
          'Galat ID par UC chale gaye to wapas nahi aa sakte. Ek dafa dobara check kar lein.',
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Wapas')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Confirm')),
        ],
      ),
    );
    if (ok != true) return;

    setState(() => _busy = true);
    try {
      await WalletService.instance
          .requestWithdraw(amount: _amount, playerId: id, playerName: name);
      _idCtrl.clear();
      _nameCtrl.clear();
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          icon: const Icon(Icons.check_circle, color: Colors.green, size: 56),
          title: const Text('Withdrawal request submit ho gayi!'),
          content: Text(
            '$_amount UC ki request mil gayi.\n\n'
            'Please ${AppConfig.processingDays} din intezar karein, request process ho rahi hai. '
            'Status neeche "Meri Requests" mein dekh sakte hain.',
          ),
          actions: [
            FilledButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Theek hai')),
          ],
        ),
      );
    } catch (e) {
      _snack(e.toString().replaceFirst('Exception: ', ''));
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final wallet = WalletService.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('Withdraw UC')),
      body: AnimatedBuilder(
        animation: wallet,
        builder: (context, _) {
          final canWithdraw = wallet.coins >= _amount;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(children: [
                    const Text('Balance'),
                    Text('${wallet.coins} UC',
                        style: const TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w900,
                            color: kOrange)),
                    Text('Minimum withdrawal: ${AppConfig.minWithdraw} UC',
                        style: const TextStyle(color: Colors.white60)),
                  ]),
                ),
              ),
              const SizedBox(height: 16),
              const Text('UC pack chunein',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              for (final (uc, price) in AppConfig.withdrawPacks)
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                        color: _amount == uc ? kOrange : Colors.transparent,
                        width: 2),
                  ),
                  child: ListTile(
                    enabled: wallet.coins >= uc,
                    onTap: () => setState(() => _amount = uc),
                    leading: const Text('💎', style: TextStyle(fontSize: 26)),
                    title: Text('$uc UC'),
                    subtitle: Text(wallet.coins >= uc
                        ? 'Store qeemat andaza: $price'
                        : '${uc - wallet.coins} UC aur chahiye  •  Store qeemat andaza: $price'),
                    trailing: Icon(_amount == uc
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked),
                  ),
                ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  'Qeemat sirf andaza hai (USD, official store list), mulk ke hisaab se badalti hai.',
                  style: TextStyle(color: Colors.white38, fontSize: 12),
                ),
              ),
              const SizedBox(height: 10),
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
                onPressed: (_busy || !canWithdraw) ? null : _submit,
                style: FilledButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                    foregroundColor: Colors.black),
                child: Text(canWithdraw
                    ? 'Withdraw $_amount UC'
                    : wallet.coins < AppConfig.minWithdraw
                        ? '${AppConfig.minWithdraw - wallet.coins} UC aur kamaein'
                        : 'Balance kam hai'),
              ),
              const SizedBox(height: 8),
              Text(
                'Request ke baad ${AppConfig.processingDays} din mein process hoti hai.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white54),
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
                        title: Text('${w.amount} UC  ->  ${w.playerId}'),
                        subtitle: Text(
                            w.createdAt?.toLocal().toString().substring(0, 16) ??
                                ''),
                        trailing: _StatusChip(w.status),
                      ),
                  ]);
                },
              ),
            ],
          );
        },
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
      'paid' => ('Paid', Colors.green),
      'rejected' => ('Rejected', Colors.red),
      _ => ('Processing', Colors.orange),
    };
    return Chip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      backgroundColor: color.withValues(alpha: 0.25),
    );
  }
}
