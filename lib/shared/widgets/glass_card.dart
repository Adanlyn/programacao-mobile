// lib/shared/widgets/glass_card.dart
import 'package:flutter/material.dart';
import '../../core/style/brand.dart';

enum CardLook { solidLight, solidDark, soft }

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final CardLook variant;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.variant = CardLook.solidLight, // <<< padrão: sólido claro (sem blur)
  });

  @override
  Widget build(BuildContext context) {
    final Decoration decoration;
    switch (variant) {
      case CardLook.solidDark:
        decoration = BoxDecoration(
          color: const Color(0xFF121826), // dark sólido
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withOpacity(0.06)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.35),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        );
        break;

      case CardLook.soft:
        decoration = BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(
              // “soft neumorphism”
              color: Color(0xFFE9EEF5),
              blurRadius: 20,
              offset: Offset(-6, -6),
            ),
            BoxShadow(
              color: Color(0xFFB6C1D1),
              blurRadius: 24,
              offset: Offset(8, 8),
            ),
          ],
        );
        break;

      case CardLook.solidLight:
      default:
        decoration = BoxDecoration(
          color: Colors.white, // claro sólido
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.black.withOpacity(0.06)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        );
        break;
    }

    return Container(
      margin: margin ?? EdgeInsets.zero,
      decoration: decoration,
      child: Padding(
        padding: padding ?? const EdgeInsets.all(14),
        child: child,
      ),
    );
  }
}
