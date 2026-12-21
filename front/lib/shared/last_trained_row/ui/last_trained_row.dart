import 'package:flutter/material.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/shared/date_format/date_format.dart';

/// The line on when something was last trained, at the end side of its
/// row: the label, a mark coloured by how fresh the last round is, and the
/// date of that round told from today, in capitals.
class LangwijLastTrainedRow extends StatelessWidget {
  const LangwijLastTrainedRow({
    super.key,
    required this.lastRoundDate,
    required this.l10n,
  });

  static const int _daysSinceLastRoundCountedAsYesterday = 1;

  /// When the last round was.
  final DateTime lastRoundDate;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final t = FlesselThemes.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          l10n.vocab_lastTrained,
          style: FlesselFonts.contentXs.copyWith(color: t.fgSecondary),
        ),
        const FlesselGap.xxs(),
        Icon(
          PhosphorIconsFill.circle,
          size: FlesselLayout.iconXxxs,
          color: _freshnessColorOfLastRound(t),
        ),
        const FlesselGap.xxs(),
        Text(
          RelativeDateFormat.format(lastRoundDate, l10n).toUpperCase(),
          style: FlesselFonts.contentXsAccent.copyWith(color: t.fg),
        ),
      ],
    );
  }

  /// Today reads as fresh, yesterday as a warning, anything older as stale.
  Color _freshnessColorOfLastRound(FlesselThemeData t) {
    final now = DateTime.now();
    final daysSinceLastRound = DateTime(now.year, now.month, now.day)
        .difference(
          DateTime(lastRoundDate.year, lastRoundDate.month, lastRoundDate.day),
        )
        .inDays;

    if (daysSinceLastRound <= 0) return t.surface21.regular.bg.colorValue;
    if (daysSinceLastRound == _daysSinceLastRoundCountedAsYesterday) {
      return t.surface21.accent.bg.colorValue;
    }
    return t.dangerColor;
  }
}
