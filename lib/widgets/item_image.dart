import 'package:flutter/material.dart';

import '../data/question_bank.dart';
import 'ui.dart';

/// Shows the item picture. If the asset is missing, a placeholder is shown.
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
    this.height = 160,
  });

  @override
  Widget build(BuildContext context) {
    final path = imageKey == null ? null : QuestionBank.imagePath(imageKey!);
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.10),
            Colors.white.withValues(alpha: 0.03),
          ],
        ),
        border: Border.all(color: kOrange.withValues(alpha: 0.30)),
      ),
      child: path != null
          ? Padding(
              padding: const EdgeInsets.all(10),
              child: Image.asset(path,
                  fit: BoxFit.contain,
                  cacheWidth: 600,
                  filterQuality: FilterQuality.medium,
                  errorBuilder: (_, __, ___) => _placeholder()),
            )
          : _placeholder(),
    );
  }

  Widget _placeholder() => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 46)),
          if (label != null) ...[
            const SizedBox(height: 6),
            Text(label!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontWeight: FontWeight.w800, fontSize: 16)),
          ],
          const SizedBox(height: 2),
          const Text('Image coming soon',
              style: TextStyle(fontSize: 11, color: Colors.white38)),
        ],
      );
}
