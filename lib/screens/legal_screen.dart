import 'package:flutter/material.dart';

import '../data/legal_text.dart';

class LegalScreen extends StatelessWidget {
  final LegalDoc doc;
  const LegalScreen({super.key, required this.doc});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(doc.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Last updated: ${doc.updated}',
              style: const TextStyle(color: Colors.white54)),
          for (final s in doc.sections) ...[
            const SizedBox(height: 18),
            Text(s.heading,
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(s.body, style: const TextStyle(height: 1.5)),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
