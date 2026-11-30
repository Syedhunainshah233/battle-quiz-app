import 'package:flutter/material.dart';

import '../data/question_bank.dart';
import '../main.dart';

/// Tasveer dikhata hai. Asset na ho to placeholder.
class ItemImage extends StatelessWidget {
  final String? imageKey;
  final String? label;
  final String emoji;
  final double height;

  const ItemImage({
    super.key,
    required this.imageKey,
    required this.label,
    required this.emoji,
    this.height = 150,
  });

  @override
  Widget build(BuildContext context) {
    final path = imageKey == null ? null : QuestionBank.imagePath(imageKey!);
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: path != null
          ? Padding(
              padding: const EdgeInsets.all(8),
              child: Image.asset(path,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => _placeholder()),
            )
          : _placeholder(),
    );
  }

  Widget _placeholder() => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 44)),
          if (label != null) ...[
            const SizedBox(height: 6),
            Text(label!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
          const SizedBox(height: 2),
          const Text('Image jald aayegi',
              style: TextStyle(fontSize: 11, color: Colors.white38)),
        ],
      );
}
