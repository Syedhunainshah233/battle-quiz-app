import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../config.dart';
import '../data/legal_text.dart';
import '../services/wallet_service.dart';
import '../widgets/ui.dart';
import 'legal_screen.dart';
import 'withdraw_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _copy(BuildContext context, String text, String what) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('$what copied')));
  }

  void _open(BuildContext context, LegalDoc doc) => Navigator.push(
      context, MaterialPageRoute(builder: (_) => LegalScreen(doc: doc)));

  Widget _tile({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
    Color color = kOrange,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: color, size: 22),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: subtitle == null
          ? null
          : Text(subtitle,
              style: const TextStyle(color: Colors.white54, fontSize: 12.5)),
      trailing: trailing ??
          (onTap != null
              ? const Icon(Icons.chevron_right_rounded, color: Colors.white38)
              : null),
    );
  }

  Widget _group(String title, List<Widget> children) => Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 0, 6, 8),
              child: Text(title.toUpperCase(),
                  style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                      letterSpacing: 1.3,
                      fontWeight: FontWeight.w800)),
            ),
            GlassCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(children: children),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final w = WalletService.instance;
    return GameScaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            _group('Account', [
              _tile(
                icon: Icons.badge_rounded,
                title: 'My User ID',
                subtitle: w.online ? w.uid : 'Test mode (saved on this phone)',
                trailing: w.online
                    ? const Icon(Icons.copy_rounded,
                        size: 18, color: Colors.white54)
                    : null,
                onTap: w.online ? () => _copy(context, w.uid, 'User ID') : null,
              ),
              _tile(
                icon: Icons.account_balance_wallet_rounded,
                title: 'Withdraw & my requests',
                subtitle:
                    'Minimum ${AppConfig.minWithdraw} UC  •  ${AppConfig.processingDays} days to process',
                color: kGreen,
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const WithdrawScreen())),
              ),
              _tile(
                icon: Icons.bar_chart_rounded,
                title: 'My stats',
                subtitle:
                    'Total earned: ${w.totalEarned} UC  •  Quizzes completed: ${w.quizzesDone}',
                color: kCyan,
              ),
            ]),
            _group('Legal', [
              _tile(
                icon: Icons.privacy_tip_rounded,
                title: 'Privacy Policy',
                color: kCyan,
                onTap: () => _open(context, privacyPolicy),
              ),
              _tile(
                icon: Icons.description_rounded,
                title: 'Terms & Conditions',
                color: kCyan,
                onTap: () => _open(context, termsDoc),
              ),
              _tile(
                icon: Icons.info_rounded,
                title: 'Disclaimer',
                subtitle: 'This is only a quiz game, not the real PUBG',
                color: kCyan,
                onTap: () => _open(context, disclaimerDoc),
              ),
            ]),
            _group('Support', [
              _tile(
                icon: Icons.email_rounded,
                title: 'Contact us',
                subtitle: AppConfig.supportEmail,
                trailing: const Icon(Icons.copy_rounded,
                    size: 18, color: Colors.white54),
                color: kGreen,
                onTap: () => _copy(context, AppConfig.supportEmail, 'Email'),
              ),
              _tile(
                icon: Icons.delete_outline_rounded,
                title: 'Delete my data',
                subtitle: 'Email us with your User ID',
                color: kRed,
                onTap: () => showDialog<void>(
                  context: context,
                  builder: (_) => AlertDialog(
                    backgroundColor: kCard,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24)),
                    title: const Text('Data deletion request'),
                    content: Text(
                      'Send an email to ${AppConfig.supportEmail} and include your '
                      'User ID. We will delete your data within 30 days.',
                      style: const TextStyle(height: 1.5),
                    ),
                    actions: [
                      TextButton(
                          onPressed: () {
                            _copy(context, AppConfig.supportEmail, 'Email');
                            Navigator.pop(context);
                          },
                          child: const Text('Copy email')),
                      TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Close')),
                    ],
                  ),
                ),
              ),
            ]),
            _group('About', [
              _tile(
                icon: Icons.quiz_rounded,
                title: AppConfig.appName,
                subtitle: 'Version ${AppConfig.version}',
              ),
            ]),
            const Text(
              'Unofficial fan-made quiz game. Not affiliated with KRAFTON, '
              'PUBG Studios or Tencent.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white38, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
