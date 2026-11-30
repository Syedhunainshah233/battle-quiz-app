import 'package:flutter/material.dart';

import '../data/legal_text.dart';
import '../widgets/ui.dart';

class LegalScreen extends StatelessWidget {
  final LegalDoc doc;
  const LegalScreen({super.key, required this.doc});

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      appBar: AppBar(title: Text(doc.title)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            Text('Last updated: ${doc.updated}',
                style: const TextStyle(color: Colors.white54)),
            for (final s in doc.sections) ...[
              const SizedBox(height: 12),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.heading,
                        style: const TextStyle(
                            fontSize: 16.5, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Text(s.body,
                        style: const TextStyle(
                            height: 1.5, color: Colors.white70)),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
