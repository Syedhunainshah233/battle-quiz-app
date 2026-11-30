import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';
import '../data/legal_text.dart';
import '../widgets/ui.dart';
import 'legal_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Future<void> _open(LegalDoc doc, String page) async {
    final url = Uri.parse('${AppConfig.pagesBase}/$page');
    var ok = false;
    try {
      ok = await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (!ok && mounted) {
      Navigator.push(
          context, MaterialPageRoute(builder: (_) => LegalScreen(doc: doc)));
    }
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
    return GameScaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            _group('Legal', [
              _tile(
                icon: Icons.privacy_tip_rounded,
                title: 'Privacy Policy',
                color: kCyan,
                onTap: () => _open(privacyPolicy, 'privacy-policy.html'),
              ),
              _tile(
                icon: Icons.description_rounded,
                title: 'Terms & Conditions',
                color: kCyan,
                onTap: () => _open(termsDoc, 'terms.html'),
              ),
              _tile(
                icon: Icons.info_rounded,
                title: 'Disclaimer',
                color: kCyan,
                onTap: () => _open(disclaimerDoc, 'disclaimer.html'),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}
