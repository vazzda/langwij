import 'package:flutter/material.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/shared/text_case/model/text_case.dart';

/// One of the answers offered in a pick round: its text, with a capital
/// first letter, on its part of a ground that it shares with the other
/// answers. The ground, the text colour and the border are those of the
/// promo surface in the given [variant].
class LangwijAnswerTile extends StatelessWidget {
  const LangwijAnswerTile({
    super.key,
    required this.label,
    required this.variant,
    required this.sharedGroundRect,
    this.onTap,
  });

  final String label;

  /// The mood of the promo surface the tile takes its colours from.
  final FlesselVariant variant;

  /// The rectangle the shared ground is spread over, in the tile's own
  /// coordinates. The tile shows the part of that ground that lies under it.
  final Rect sharedGroundRect;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = FlesselThemes.of(context);
    final colors = t.surface21.resolve(variant);
    final radius = BorderRadius.circular(t.tileBorderRadius);

    return CustomPaint(
      painter: _SharedGroundSlicePainter(
        ground: colors.bg,
        sharedGroundRect: sharedGroundRect,
        radius: radius,
      ),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: colors.border, width: t.tileBorderWidth),
          borderRadius: radius,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Padding(
              padding: const EdgeInsets.all(FlesselLayout.gapS),
              child: Center(
                child: Text(
                  LangwijTextCase.capitalizeFirstLetter(label),
                  style: FlesselFonts.contentXxlAccent.copyWith(
                    color: colors.fg,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Paints the part of a shared ground that lies under one tile: the ground
/// is laid over its whole rectangle and cut to the tile's rounded shape.
class _SharedGroundSlicePainter extends CustomPainter {
  const _SharedGroundSlicePainter({
    required this.ground,
    required this.sharedGroundRect,
    required this.radius,
  });

  final FlesselFill ground;
  final Rect sharedGroundRect;
  final BorderRadius radius;

  @override
  void paint(Canvas canvas, Size size) {
    final groundPaint = Paint();
    ground.applyTo(groundPaint, sharedGroundRect);
    canvas.drawRRect(radius.toRRect(Offset.zero & size), groundPaint);
  }

  @override
  bool shouldRepaint(_SharedGroundSlicePainter oldPainter) =>
      oldPainter.ground != ground ||
      oldPainter.sharedGroundRect != sharedGroundRect ||
      oldPainter.radius != radius;
}
