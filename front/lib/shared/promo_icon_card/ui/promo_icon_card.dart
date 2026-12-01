import 'package:flutter/material.dart';
import 'package:flessel/flessel.dart';

/// Where along the height of its card a background icon is hung.
enum PromoCardIconAnchor { top, center, bottom }

/// One icon drawn behind the content of a [LangwijPromoIconCard], with all
/// that sets its look. Each value is set by hand and nothing scales it.
class PromoCardBackgroundIcon {
  const PromoCardBackgroundIcon({
    required this.iconData,
    required this.size,
    required this.opacity,
    this.color,
    this.anchor = PromoCardIconAnchor.bottom,
    this.shiftPastSideEdge = 0.0,
    this.shiftVertical = 0.0,
    this.contentClearance = 0.0,
  });

  final IconData iconData;

  /// The size of the icon in pixels, whatever the size of its card.
  final double size;

  /// How much of the icon's colour is seen over the card.
  final double opacity;

  /// The colour of the icon, a colour of the theme. Without it the icon
  /// takes the colour the card's ground begins with.
  final Color? color;

  final PromoCardIconAnchor anchor;

  /// How far the icon lies past the side edge of the card it stands at.
  final double shiftPastSideEdge;

  /// How far the icon is moved from its anchor: past the top edge when it
  /// hangs at the top, past the bottom edge when it hangs at the bottom,
  /// and downwards when it hangs at the center.
  final double shiftVertical;

  /// The room the content keeps on the icon's side, beyond the card's own
  /// padding.
  final double contentClearance;
}

/// A promo card that draws an icon behind its content, at its start side,
/// at its end side or at both. An icon keeps its own size and is cut by the
/// card's edges. The [child] is laid inside the card's padding, widened on
/// the side of an icon by that icon's content clearance.
class LangwijPromoIconCard extends StatelessWidget {
  const LangwijPromoIconCard({
    super.key,
    required this.child,
    this.variant = FlesselVariant.regular,
    this.startIcon,
    this.endIcon,
    this.margin = FlesselSize.m,
    this.onTap,
  });

  final Widget child;

  /// The mood of the promo surface: regular for a note, danger for a warning.
  final FlesselVariant variant;

  /// The icon behind the start side of the content; none when absent.
  final PromoCardBackgroundIcon? startIcon;

  /// The icon behind the end side of the content; none when absent.
  final PromoCardBackgroundIcon? endIcon;

  final FlesselSize margin;

  /// Called on a tap anywhere on the card; without it the card takes no tap.
  final VoidCallback? onTap;

  /// The share of an icon's box that the icon set leaves empty on each side.
  /// A background icon is moved out by it, so that its drawing reaches the
  /// edge of the card before its own shifts are added.
  static const double _emptyMarginShareOfIconBox = 0.125;

  @override
  Widget build(BuildContext context) {
    final t = FlesselThemes.of(context);
    final groundColor = t.surface21.resolve(variant).bg.colorValue;
    final cardPadding = FlesselLayout.cardPadding(FlesselSize.m);
    final startIcon = this.startIcon;
    final endIcon = this.endIcon;

    return FlesselCard(
      surface: FlesselSurface.s21,
      colorVariant: variant,
      padding: FlesselSize.none,
      margin: margin,
      onTap: onTap,
      child: Stack(
        children: [
          if (startIcon != null)
            _buildBackgroundIcon(startIcon, groundColor, isAtStartSide: true),
          if (endIcon != null)
            _buildBackgroundIcon(endIcon, groundColor, isAtStartSide: false),
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: cardPadding + (startIcon?.contentClearance ?? 0.0),
              top: cardPadding,
              end: cardPadding + (endIcon?.contentClearance ?? 0.0),
              bottom: cardPadding,
            ),
            child: child,
          ),
        ],
      ),
    );
  }

  Widget _buildBackgroundIcon(
    PromoCardBackgroundIcon icon,
    Color groundColor, {
    required bool isAtStartSide,
  }) {
    final emptyMarginOfIconBox = icon.size * _emptyMarginShareOfIconBox;
    final distancePastSideEdge = emptyMarginOfIconBox + icon.shiftPastSideEdge;
    final distancePastAnchoredEdge = emptyMarginOfIconBox + icon.shiftVertical;
    final drawnIcon = Opacity(
      opacity: icon.opacity,
      child: Icon(
        icon.iconData,
        size: icon.size,
        color: icon.color ?? groundColor,
      ),
    );

    return switch (icon.anchor) {
      PromoCardIconAnchor.top => PositionedDirectional(
          start: isAtStartSide ? -distancePastSideEdge : null,
          end: isAtStartSide ? null : -distancePastSideEdge,
          top: -distancePastAnchoredEdge,
          child: drawnIcon,
        ),
      PromoCardIconAnchor.bottom => PositionedDirectional(
          start: isAtStartSide ? -distancePastSideEdge : null,
          end: isAtStartSide ? null : -distancePastSideEdge,
          bottom: -distancePastAnchoredEdge,
          child: drawnIcon,
        ),
      // The icon keeps its own height even where the card is lower, and
      // stands centred on the card's height before its shift is added.
      PromoCardIconAnchor.center => PositionedDirectional(
          start: isAtStartSide ? -distancePastSideEdge : null,
          end: isAtStartSide ? null : -distancePastSideEdge,
          top: 0.0,
          bottom: 0.0,
          width: icon.size,
          child: OverflowBox(
            minHeight: icon.size,
            maxHeight: icon.size,
            child: Transform.translate(
              offset: Offset(0.0, icon.shiftVertical),
              child: drawnIcon,
            ),
          ),
        ),
    };
  }
}
