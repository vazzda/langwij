import 'package:flutter/material.dart';
import 'package:flessel/flessel.dart';

/// A note in the danger mood: a text on the promo surface in its danger
/// variant. The screen sets the gaps around it, so it has no margin.
class LangwijDangerNote extends StatelessWidget {
  const LangwijDangerNote({super.key, required this.text});

  static const FlesselSurface _surface = FlesselSurface.s21;
  static const FlesselVariant _variant = FlesselVariant.danger;

  /// What the note says.
  final String text;

  @override
  Widget build(BuildContext context) {
    final t = FlesselThemes.of(context);
    final textColor = t.surfaceOf(_surface).resolve(_variant).fg;

    return FlesselCard(
      surface: _surface,
      colorVariant: _variant,
      margin: FlesselSize.none,
      child: Text(
        text,
        style: FlesselFonts.contentBody.copyWith(color: textColor),
      ),
    );
  }
}
