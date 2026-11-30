import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../config.dart';
import '../data/legal_text.dart';
import '../services/wallet_service.dart';
import '../widgets/ui.dart';
import 'legal_screen.dart';
import 'shop_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _w = WalletService.instance;

  void _copy(String text, String what) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('$what copied')));
  }

  void _open(LegalDoc doc) => Navigator.push(
      context, MaterialPageRoute(builder: (_) => LegalScreen(doc: doc)));

  Future<void> _reset() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: kCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Reset progress?'),
        content: const Text(
            'Your UC, badges and stats on this phone will be erased. This cannot be undone.',
            style: TextStyle(height: 1.5)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Reset', style: TextStyle(color: kRed))),
        ],
      ),
    );
    if (ok != true) return;
    await _w.resetAll();
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Progress reset')));
  }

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
    final badge = _w.topBadge;
    return GameScaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            _group('Game', [
              _tile(
                icon: Icons.storefront_rounded,
                title: 'Shop',
                subtitle: 'Spend fake UC on fun badges',
                color: kGreen,
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const ShopScreen())),
              ),
              _tile(
                icon: Icons.bar_chart_rounded,
                title: 'My stats',
                subtitle:
                    'Total earned: ${_w.totalEarned} UC  •  Quizzes completed: ${_w.quizzesDone}'
                    '${badge == null ? '' : '\nRank: ${badge.$2} ${badge.$1}'}',
                color: kCyan,
              ),
              _tile(
                icon: Icons.restart_alt_rounded,
                title: 'Reset my progress',
                subtitle: 'Erase UC, badges and stats on this phone',
                color: kRed,
                onTap: _reset,
              ),
            ]),
            _group('Legal', [
              _tile(
                icon: Icons.privacy_tip_rounded,
                title: 'Privacy Policy',
                color: kCyan,
                onTap: () => _open(privacyPolicy),
              ),
              _tile(
                icon: Icons.description_rounded,
                title: 'Terms & Conditions',
                color: kCyan,
                onTap: () => _open(termsDoc),
              ),
              _tile(
                icon: Icons.info_rounded,
                title: 'Disclaimer',
                subtitle: 'This is only a quiz game. UC are fake.',
                color: kCyan,
                onTap: () => _open(disclaimerDoc),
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
                onTap: () => _copy(AppConfig.supportEmail, 'Email'),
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
              'This is only a quiz game. UC are fake points for fun, with no real value.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white38, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
