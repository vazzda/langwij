import 'package:flutter/material.dart';
import 'package:flessel/flessel.dart';

/// One card of two parts, each on its own ground inside its own border:
/// what is given for the promo ground stands on top, and what is given for
/// the card ground stands under it, with the smallest gap between the two.
/// The corners are rounded only at the top and at the bottom of the whole
/// card; at the gap they stay square.
///
/// Without content for the card ground the promo part stands alone: a card
/// of the promo ground, rounded at all four corners.
///
/// The card brings the grounds, the borders, the radius, the shadow, the
/// gap, the paddings and the margin, and nothing else: it takes no tap and
/// knows nothing of what it holds.
class LangwijPromoHeadedCard extends StatelessWidget {
  const LangwijPromoHeadedCard({
    super.key,
    required this.contentOnPromoGround,
    this.contentOnCardGround,
    this.paddingOfPromoGround = FlesselSize.m,
    this.paddingOfCardGround = FlesselSize.m,
    this.marginBelowCard = FlesselSize.m,
  });

  /// The surface the upper part takes its ground and its border from.
  static const FlesselSurface _promoGroundSurface = FlesselSurface.s21;

  /// The surface the lower part takes its ground and its border from.
  static const FlesselSurface _cardGroundSurface = FlesselSurface.s01;

  /// What stands on the promo ground, at the top of the card.
  final Widget contentOnPromoGround;

  /// What stands on the card ground, under the promo part; none when absent.
  final Widget? contentOnCardGround;

  /// The padding between the border of the promo part and its content.
  final FlesselSize paddingOfPromoGround;

  /// The padding between the border of the card part and its content.
  final FlesselSize paddingOfCardGround;

  /// The margin under the whole card.
  final FlesselSize marginBelowCard;

  @override
  Widget build(BuildContext context) {
    final t = FlesselThemes.of(context);
    final contentOnCardGround = this.contentOnCardGround;

    return Padding(
      padding: EdgeInsets.only(
        bottom: FlesselLayout.cardMargin(marginBelowCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildGroundPart(
            t,
            groundSurface: _promoGroundSurface,
            padding: paddingOfPromoGround,
            isRoundedAtTop: true,
            isRoundedAtBottom: contentOnCardGround == null,
            content: contentOnPromoGround,
          ),
          if (contentOnCardGround != null) ...[
            const FlesselGap.xxs(),
            _buildGroundPart(
              t,
              groundSurface: _cardGroundSurface,
              padding: paddingOfCardGround,
              isRoundedAtTop: false,
              isRoundedAtBottom: true,
              content: contentOnCardGround,
            ),
          ],
        ],
      ),
    );
  }

  /// One part of the card: the ground of its surface inside the border of
  /// that surface, and its content inside its padding, cut at the inner
  /// edge of the border. The part is rounded only at the ends named.
  Widget _buildGroundPart(
    FlesselThemeData t, {
    required FlesselSurface groundSurface,
    required FlesselSize padding,
    required bool isRoundedAtTop,
    required bool isRoundedAtBottom,
    required Widget content,
  }) {
    final groundColors = t.surfaceOf(groundSurface).regular;
    final borderWidth = t.cardBorderWidth;
    final cornerRadiusInsideBorder =
        (t.cardBorderRadius - borderWidth).clamp(0.0, double.infinity);

    return Container(
      decoration: BoxDecoration(
        color: groundColors.bg.color,
        gradient: groundColors.bg.gradient,
        borderRadius: _buildRadiusOfRoundedEnds(
          t.cardBorderRadius,
          isRoundedAtTop: isRoundedAtTop,
          isRoundedAtBottom: isRoundedAtBottom,
        ),
        border: Border.all(color: groundColors.border, width: borderWidth),
        boxShadow: t.componentShadow,
      ),
      child: ClipRRect(
        borderRadius: _buildRadiusOfRoundedEnds(
          cornerRadiusInsideBorder,
          isRoundedAtTop: isRoundedAtTop,
          isRoundedAtBottom: isRoundedAtBottom,
        ),
        child: Padding(
          padding: EdgeInsets.all(FlesselLayout.cardPadding(padding)),
          child: content,
        ),
      ),
    );
  }

  /// A radius of [cornerRadius] at both corners of each end named, and
  /// square corners at an end not named.
  static BorderRadius _buildRadiusOfRoundedEnds(
    double cornerRadius, {
    required bool isRoundedAtTop,
    required bool isRoundedAtBottom,
  }) {
    final roundedCorner = Radius.circular(cornerRadius);

    return BorderRadius.vertical(
      top: isRoundedAtTop ? roundedCorner : Radius.zero,
      bottom: isRoundedAtBottom ? roundedCorner : Radius.zero,
    );
  }
}
