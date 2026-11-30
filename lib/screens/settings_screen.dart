import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../config.dart';
import '../data/legal_text.dart';
import '../services/wallet_service.dart';
import 'legal_screen.dart';
import 'withdraw_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _copy(BuildContext context, String text, String what) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('$what copy ho gaya')));
  }

  void _open(BuildContext context, LegalDoc doc) => Navigator.push(
      context, MaterialPageRoute(builder: (_) => LegalScreen(doc: doc)));

  @override
  Widget build(BuildContext context) {
    final w = WalletService.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          const _Header('Account'),
          ListTile(
            leading: const Icon(Icons.badge),
            title: const Text('Mera User ID'),
            subtitle: Text(w.online ? w.uid : 'Test mode (local)'),
            trailing: w.online ? const Icon(Icons.copy, size: 18) : null,
            onTap: w.online ? () => _copy(context, w.uid, 'User ID') : null,
          ),
          ListTile(
            leading: const Icon(Icons.account_balance_wallet),
            title: const Text('Withdraw / Meri Requests'),
            subtitle: Text(
                'Minimum ${AppConfig.minWithdraw} UC  •  ${AppConfig.processingDays} din mein process'),
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const WithdrawScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.bar_chart),
            title: const Text('Meri stats'),
            subtitle: Text(
                'Total kamaye: ${w.totalEarned} UC  •  Quiz complete: ${w.quizzesDone}'),
          ),
          const _Header('Legal'),
          ListTile(
            leading: const Icon(Icons.privacy_tip),
            title: const Text('Privacy Policy'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _open(context, privacyPolicy),
          ),
          ListTile(
            leading: const Icon(Icons.description),
            title: const Text('Terms & Conditions'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _open(context, termsDoc),
          ),
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text('Disclaimer'),
            subtitle: const Text('Yeh sirf quiz game hai, asli PUBG nahi'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _open(context, disclaimerDoc),
          ),
          const _Header('Support'),
          ListTile(
            leading: const Icon(Icons.email),
            title: const Text('Contact'),
            subtitle: const Text(AppConfig.supportEmail),
            trailing: const Icon(Icons.copy, size: 18),
            onTap: () => _copy(context, AppConfig.supportEmail, 'Email'),
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: const Text('Mera data delete karwayein'),
            subtitle: const Text('Email bhejein, saath apna User ID likhein'),
            onTap: () => showDialog<void>(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text('Data delete request'),
                content: Text(
                    '${AppConfig.supportEmail} par email bhejein aur apna User ID likhein. '
                    '30 din ke andar aapka data delete kar diya jayega.'),
                actions: [
                  TextButton(
                      onPressed: () {
                        _copy(context, AppConfig.supportEmail, 'Email');
                        Navigator.pop(context);
                      },
                      child: const Text('Email copy karein')),
                  FilledButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Theek hai')),
                ],
              ),
            ),
          ),
          const _Header('About'),
          const ListTile(
            leading: Icon(Icons.quiz),
            title: Text(AppConfig.appName),
            subtitle: Text('Version ${AppConfig.version}\n'
                'Unofficial fan-made quiz game. KRAFTON / PUBG Studios / Tencent se koi taluq nahi.'),
            isThreeLine: true,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String text;
  const _Header(this.text);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
        child: Text(text.toUpperCase(),
            style: const TextStyle(
                color: Colors.white54,
                fontSize: 12,
                letterSpacing: 1.2,
                fontWeight: FontWeight.bold)),
      );
}
