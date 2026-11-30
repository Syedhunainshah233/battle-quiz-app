import 'package:flutter/material.dart';

import '../config.dart';
import '../services/wallet_service.dart';
import '../widgets/ui.dart';

class WithdrawScreen extends StatefulWidget {
  const WithdrawScreen({super.key});
  @override
  State<WithdrawScreen> createState() => _WithdrawScreenState();
}

class _WithdrawScreenState extends State<WithdrawScreen> {
  final _idCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  int _amount = AppConfig.withdrawPacks.first;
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
      _snack('Enter a valid Character ID (numbers only) and your in-game name.');
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: kCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Confirm your request',
            style: TextStyle(fontWeight: FontWeight.w800)),
        content: Text(
          'Amount: $_amount UC\n'
          'Character ID: $id\n'
          'In-game name: $name\n\n'
          'UC sent to a wrong ID cannot be recovered. Please double-check.',
          style: const TextStyle(height: 1.5),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Go back')),
          GradientButton(
            label: 'Confirm',
            onPressed: () => Navigator.pop(context, true),
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          ),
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
          backgroundColor: kCard,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          icon: const Icon(Icons.check_circle_rounded, color: kGreen, size: 60),
          title: const Text('Request submitted!',
              style: TextStyle(fontWeight: FontWeight.w800)),
          content: Text(
            'Your withdrawal of $_amount UC was received.\n\n'
            'Please wait ${AppConfig.processingDays} days while we process it. '
            'You can follow its status under "My requests" below.',
            textAlign: TextAlign.center,
            style: const TextStyle(height: 1.5),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            GradientButton(
              label: 'Got it',
              onPressed: () => Navigator.pop(context),
              padding:
                  const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            ),
          ],
        ),
      );
    } catch (e) {
      _snack(e.toString().replaceFirst('Exception: ', ''));
    }
    if (mounted) setState(() => _busy = false);
  }

  Widget _packCard(int uc, int coins) {
    final locked = coins < uc;
    final selected = _amount == uc;
    return Opacity(
      opacity: locked ? 0.5 : 1,
      child: GestureDetector(
        onTap: locked ? null : () => setState(() => _amount = uc),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: selected
                ? kOrange.withValues(alpha: 0.14)
                : Colors.white.withValues(alpha: 0.06),
            border: Border.all(
              color: selected ? kOrange : Colors.white.withValues(alpha: 0.10),
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: const LinearGradient(colors: kGoldGradient),
                ),
                child: const Text('💎', style: TextStyle(fontSize: 24)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$uc UC',
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w900)),
                    if (locked)
                      Text('${uc - coins} more UC needed',
                          style: const TextStyle(
                              color: Colors.white54, fontSize: 12.5)),
                  ],
                ),
              ),
              Icon(
                locked
                    ? Icons.lock_rounded
                    : selected
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                color: selected ? kOrange : Colors.white54,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wallet = WalletService.instance;
    return GameScaffold(
      appBar: AppBar(title: const Text('Withdraw UC')),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: wallet,
          builder: (context, _) {
            final canWithdraw = wallet.coins >= _amount;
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
                          const Text('💎', style: TextStyle(fontSize: 30)),
                          const SizedBox(width: 8),
                          AnimatedCount(
                            value: wallet.coins,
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
                      const SizedBox(height: 6),
                      Text('Minimum withdrawal: ${AppConfig.minWithdraw} UC',
                          style: const TextStyle(color: Colors.white54)),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const Text('Choose an amount',
                    style:
                        TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                for (final uc in AppConfig.withdrawPacks)
                  _packCard(uc, wallet.coins),
                const SizedBox(height: 10),
                TextField(
                  controller: _idCtrl,
                  keyboardType: TextInputType.number,
                  decoration: fieldDecoration('Character ID',
                      icon: Icons.badge_rounded,
                      hint: 'Find it on your game profile'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _nameCtrl,
                  decoration:
                      fieldDecoration('In-game name', icon: Icons.person_rounded),
                ),
                const SizedBox(height: 18),
                GradientButton(
                  label: canWithdraw
                      ? 'Withdraw $_amount UC'
                      : wallet.coins < AppConfig.minWithdraw
                          ? '${AppConfig.minWithdraw - wallet.coins} more UC to unlock'
                          : 'Not enough balance',
                  icon: canWithdraw ? Icons.send_rounded : Icons.lock_rounded,
                  onPressed: (_busy || !canWithdraw) ? null : _submit,
                ),
                const SizedBox(height: 10),
                Text(
                  'Requests are processed within ${AppConfig.processingDays} days.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white54, fontSize: 13),
                ),
                const SizedBox(height: 26),
                const Text('My requests',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                StreamBuilder<List<Withdrawal>>(
                  stream: wallet.myWithdrawals(),
                  builder: (context, snap) {
                    final list = snap.data ?? [];
                    if (list.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('No requests yet.',
                            style: TextStyle(color: Colors.white54)),
                      );
                    }
                    return Column(children: [
                      for (final w in list)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: GlassCard(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 12),
                            child: Row(
                              children: [
                                const Icon(Icons.redeem_rounded, color: kOrange),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text('${w.amount} UC',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w800)),
                                      Text(
                                          'ID ${w.playerId}  •  ${w.createdAt?.toLocal().toString().substring(0, 16) ?? ''}',
                                          style: const TextStyle(
                                              color: Colors.white54,
                                              fontSize: 12)),
                                    ],
                                  ),
                                ),
                                _StatusChip(w.status),
                              ],
                            ),
                          ),
                        ),
                    ]);
                  },
                ),
              ],
            );
          },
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
      'paid' => ('Paid', kGreen),
      'rejected' => ('Rejected', kRed),
      _ => ('Processing', kOrange),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label,
          style: TextStyle(
              color: color, fontWeight: FontWeight.w800, fontSize: 12)),
    );
  }
}
