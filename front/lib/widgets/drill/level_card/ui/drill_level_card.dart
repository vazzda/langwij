import 'package:flutter/material.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/shared/promo_headed_card/ui/promo_headed_card.dart';
import '../../group_card/model/drill_group_card_data.dart';
import '../../group_card/ui/drill_group_card.dart';
import '../model/drill_level_data.dart';

/// One level of the tools as a card of two grounds. On the promo ground
/// stands the header: the name of the level in capitals and a caret; a tap
/// on it folds and unfolds the level. On the card ground, while the level
/// is unfolded, stand its groups as rows, one under the other. A folded
/// level is the promo part alone.
///
/// While the vocabulary segment the level requires is not studied, the
/// header says so: a notice between the name and the caret names the
/// segment, and, while the level is unfolded, a paragraph under that row
/// recommends learning the decks up to that segment first. Neither blocks
/// anything: the level folds and unfolds, and its groups take the tap, as
/// always.
class LangwijDrillLevelCard extends StatelessWidget {
  const LangwijDrillLevelCard({
    super.key,
    required this.item,
    required this.l10n,
    required this.isExpanded,
    required this.onToggle,
    required this.onGroupTap,
  });

  static const FlesselSize _paddingOfHeader = FlesselSize.m;

  final DrillLevelData item;
  final AppLocalizations l10n;
  final bool isExpanded;
  final VoidCallback onToggle;
  final void Function(DrillGroupCardData group) onGroupTap;

  @override
  Widget build(BuildContext context) {
    return LangwijPromoHeadedCard(
      // The header pads its content itself, so that the whole promo ground
      // takes the tap.
      paddingOfPromoGround: FlesselSize.none,
      contentOnPromoGround: _buildHeader(context),
      contentOnCardGround: isExpanded ? _buildGroupRows() : null,
    );
  }

  /// The header: the row of the name, the notice and the caret and, under
  /// it, while the level is unfolded and the segment it requires is not
  /// studied, the paragraph of that segment. The whole header takes the
  /// tap.
  Widget _buildHeader(BuildContext context) {
    final t = FlesselThemes.of(context);
    final nameOfRequiredSegmentNotStudied =
        item.nameOfRequiredSegmentNotStudied;

    return GestureDetector(
      onTap: onToggle,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: EdgeInsets.all(FlesselLayout.cardPadding(_paddingOfHeader)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildRowOfNameNoticeAndCaret(t, nameOfRequiredSegmentNotStudied),
            if (isExpanded && nameOfRequiredSegmentNotStudied != null) ...[
              const FlesselGap.s(),
              _buildParagraphOfRequiredSegment(
                t,
                nameOfRequiredSegmentNotStudied,
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// The name of the level and, at the end side, the caret that tells
  /// whether the level is unfolded; between the two, while the segment the
  /// level requires is not studied, the notice that names it.
  Widget _buildRowOfNameNoticeAndCaret(
    FlesselThemeData t,
    String? nameOfRequiredSegmentNotStudied,
  ) {
    return Row(
      children: [
        Expanded(child: _buildNameOfLevel(t)),
        if (nameOfRequiredSegmentNotStudied != null) ...[
          const FlesselGap.s(),
          _buildNoticeOfRequiredSegmentInHeader(
            t,
            nameOfRequiredSegmentNotStudied,
          ),
          const FlesselGap.s(),
        ],
        _buildFoldCaret(t),
      ],
    );
  }

  /// The name of the level in capitals.
  Widget _buildNameOfLevel(FlesselThemeData t) {
    return Text(
      item.name.toUpperCase(),
      style: FlesselFonts.displayL.copyWith(color: t.fg),
    );
  }

  /// The notice of the header, in capitals: which vocabulary segment the
  /// level requires.
  Widget _buildNoticeOfRequiredSegmentInHeader(
    FlesselThemeData t,
    String nameOfRequiredSegment,
  ) {
    return Text(
      l10n.tools_requiredSegment(nameOfRequiredSegment).toUpperCase(),
      style: FlesselFonts.displayM.copyWith(color: t.fg),
    );
  }

  /// The caret that tells whether the level is unfolded.
  Widget _buildFoldCaret(FlesselThemeData t) {
    return Icon(
      isExpanded
          ? PhosphorIconsRegular.caretDown
          : PhosphorIconsRegular.caretRight,
      size: FlesselLayout.iconS,
      color: t.fg,
    );
  }

  /// The paragraph of the header that recommends learning the decks up to
  /// the vocabulary segment the level requires first.
  Widget _buildParagraphOfRequiredSegment(
    FlesselThemeData t,
    String nameOfRequiredSegment,
  ) {
    return Text(
      l10n.tools_requiredSegmentNote(nameOfRequiredSegment),
      style: FlesselFonts.contentBody.copyWith(color: t.fg),
    );
  }

  /// The groups of the level as rows, with the gap between rows under
  /// every row but the last.
  Widget _buildGroupRows() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (groupIndex, group) in item.groups.indexed)
          LangwijDrillGroupCard(
            item: group,
            l10n: l10n,
            onTap: () => onGroupTap(group),
            hasMarginUnder: groupIndex < item.groups.length - 1,
          ),
      ],
    );
  }
}
