import 'package:flutter/material.dart';

// ---- Palette ----
const kBg = Color(0xFF0A0E1A);
const kCard = Color(0xFF151B2E);
const kOrange = Color(0xFFFFB020);
const kCyan = Color(0xFF22D3EE);
const kGreen = Color(0xFF34D399);
const kRed = Color(0xFFF87171);

const kGoldGradient = [Color(0xFFFFC837), Color(0xFFFF8008)];

/// Dark gradient background with soft glows.
class AppBackground extends StatelessWidget {
  final Widget child;
  const AppBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF0A0E1A), Color(0xFF10172E), Color(0xFF0A0E1A)],
              ),
            ),
          ),
        ),
        Positioned(
          top: -90,
          right: -70,
          child: IgnorePointer(
              child: _Glow(color: kOrange.withValues(alpha: 0.20), size: 280)),
        ),
        Positioned(
          bottom: -110,
          left: -90,
          child: IgnorePointer(
              child: _Glow(color: kCyan.withValues(alpha: 0.14), size: 320)),
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}

class _Glow extends StatelessWidget {
  final Color color;
  final double size;
  const _Glow({required this.color, required this.size});
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
              colors: [color, color.withValues(alpha: 0)]),
        ),
      );
}

class GameScaffold extends StatelessWidget {
  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? bottom;
  const GameScaffold({super.key, this.appBar, required this.body, this.bottom});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: kBg,
        appBar: appBar,
        bottomNavigationBar: bottom,
        body: AppBackground(child: body),
      );
}

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color? borderColor;
  final Color? fill;
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.borderColor,
    this.fill,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: fill ?? Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: borderColor ?? Colors.white.withValues(alpha: 0.10)),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class GradientButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final List<Color> colors;
  final EdgeInsets padding;
  final double fontSize;
  const GradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.colors = kGoldGradient,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
    this.fontSize = 16,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final fg = enabled ? const Color(0xFF1A1000) : Colors.white38;
    return Container(
      decoration: BoxDecoration(
        gradient: enabled ? LinearGradient(colors: colors) : null,
        color: enabled ? null : Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        boxShadow: enabled
            ? [
                BoxShadow(
                  color: colors.last.withValues(alpha: 0.40),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                )
              ]
            : null,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onPressed,
          child: Padding(
            padding: padding,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: fg, size: fontSize + 4),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: fg,
                        fontSize: fontSize,
                        fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class GradientText extends StatelessWidget {
  final String text;
  final TextStyle style;
  final List<Color> colors;
  const GradientText(this.text,
      {super.key, required this.style, this.colors = kGoldGradient});

  @override
  Widget build(BuildContext context) => ShaderMask(
        shaderCallback: (rect) => LinearGradient(colors: colors).createShader(rect),
        child: Text(text, style: style.copyWith(color: Colors.white)),
      );
}

/// Number that counts up/down smoothly.
class AnimatedCount extends StatelessWidget {
  final int value;
  final TextStyle? style;
  const AnimatedCount({super.key, required this.value, this.style});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<int>(
        tween: IntTween(begin: 0, end: value),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        builder: (_, v, __) => Text('$v', style: style),
      );
}

/// Fade + slide-up entrance.
class FadeSlide extends StatelessWidget {
  final int index;
  final Widget child;
  const FadeSlide({super.key, this.index = 0, required this.child});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Duration(milliseconds: 380 + index * 90),
        curve: Curves.easeOutCubic,
        builder: (_, v, c) => Opacity(
          opacity: v.clamp(0.0, 1.0),
          child: Transform.translate(offset: Offset(0, 26 * (1 - v)), child: c),
        ),
        child: child,
      );
}

InputDecoration fieldDecoration(String label, {IconData? icon, String? hint}) {
  OutlineInputBorder border(Color c, double w) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: c, width: w),
      );
  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: icon == null ? null : Icon(icon, color: Colors.white54),
    filled: true,
    fillColor: Colors.white.withValues(alpha: 0.06),
    border: border(Colors.transparent, 0),
    enabledBorder: border(Colors.white.withValues(alpha: 0.10), 1),
    focusedBorder: border(kOrange, 1.5),
  );
}

/// Pill showing the UC balance.
class CoinChip extends StatelessWidget {
  final int coins;
  const CoinChip({super.key, required this.coins});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: kOrange.withValues(alpha: 0.5)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const UcIcon(size: 20),
            const SizedBox(width: 6),
            AnimatedCount(
                value: coins,
                style: const TextStyle(
                    fontWeight: FontWeight.w800, color: kOrange)),
            const SizedBox(width: 4),
            const Text('UC',
                style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: kOrange,
                    fontSize: 12)),
          ],
        ),
      );
}

/// Golden "UC" coin icon (replaces the diamond emoji).
class UcIcon extends StatelessWidget {
  final double size;
  const UcIcon({super.key, this.size = 20});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFE08A), Color(0xFFFFB020), Color(0xFFC77700)],
          ),
          border: Border.all(color: const Color(0xFFFFF1B8), width: size * 0.06),
          boxShadow: [
            BoxShadow(
                color: kOrange.withValues(alpha: 0.45),
                blurRadius: size * 0.35),
          ],
        ),
        child: Text('UC',
            style: TextStyle(
                fontSize: size * 0.42,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF3A2000),
                height: 1)),
      );
}
