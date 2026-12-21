import 'package:flutter/material.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/shared/last_trained_row/ui/last_trained_row.dart';
import '../model/drill_group_card_data.dart';

/// One group of a drill level, as a row on the ground of its level. It
/// looks as a deck does, without an icon and without progress: the name of
/// the group, the count of its words with a preview of them and, once the
/// group has had a round, the line on when it was last trained; a chevron
/// stands at the end side, at the middle of the row's height. The row has
/// no ground of its own. The gap between the rows of a level is the row's
/// own margin, under it, which the level turns on.
class LangwijDrillGroupCard extends StatelessWidget {
  const LangwijDrillGroupCard({
    super.key,
    required this.item,
    required this.l10n,
    required this.onTap,
    this.hasMarginUnder = false,
  });

  /// The size of the margin under a row that has one.
  static const FlesselSize _marginUnder = FlesselSize.m;

  /// How many lines the count with the preview of the words takes at most.
  static const int _previewLineCount = 2;

  /// What stands between the count of words and their preview, and between
  /// two words of the preview.
  static const String _separatorOfCountAndWords = ': ';
  static const String _separatorOfWords = ', ';

  final DrillGroupCardData item;
  final AppLocalizations l10n;
  final VoidCallback onTap;

  /// Whether the row has the gap between rows under it, as its margin. A
  /// level turns it on for every row but its last.
  final bool hasMarginUnder;

  @override
  Widget build(BuildContext context) {
    return FlesselCard(
      variant: FlesselCardVariant.transparent,
      margin: hasMarginUnder ? _marginUnder : FlesselSize.none,
      onTap: item.cardCount > 0 ? onTap : null,
      // The row measures its own height first and gives it to both parts,
      // so that the chevron can stand at the middle of it.
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: _buildNameWithDetails(context)),
            const FlesselGap.s(),
            Center(child: _buildChevron(context)),
          ],
        ),
      ),
    );
  }

  /// The chevron at the end of the row, at the middle of the row's height.
  Widget _buildChevron(BuildContext context) {
    final t = FlesselThemes.of(context);

    return Icon(
      PhosphorIconsRegular.caretRight,
      size: FlesselLayout.iconS,
      color: t.fgSecondary,
    );
  }

  /// The name of the group, the count of its words with their preview and,
  /// once the group has had a round, the line on when it was last trained.
  Widget _buildNameWithDetails(BuildContext context) {
    final lastRoundDate = item.progress?.lastRoundDate;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildGroupName(context),
        const FlesselGap.xs(),
        _buildWordCountWithPreview(context),
        if (lastRoundDate != null)
          LangwijLastTrainedRow(lastRoundDate: lastRoundDate, l10n: l10n),
      ],
    );
  }

  Widget _buildGroupName(BuildContext context) {
    final t = FlesselThemes.of(context);

    return Text(
      item.name,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: FlesselFonts.displayL.copyWith(color: t.fg),
    );
  }

  /// The count of the group's words and, after it, the preview of them, as
  /// one running text cut with an ellipsis beyond its lines.
  Widget _buildWordCountWithPreview(BuildContext context) {
    final t = FlesselThemes.of(context);

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '${l10n.wordsCount(item.cardCount)}'
                '$_separatorOfCountAndWords',
            style: FlesselFonts.contentSAccent.copyWith(color: t.fg),
          ),
          TextSpan(
            text: item.words.join(_separatorOfWords),
            style: FlesselFonts.contentCaption.copyWith(color: t.fg),
          ),
        ],
      ),
      maxLines: _previewLineCount,
      overflow: TextOverflow.ellipsis,
    );
  }
}
