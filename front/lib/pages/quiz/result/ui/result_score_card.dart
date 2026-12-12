import 'package:flutter/material.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/features/quiz/quiz.dart';

import 'result_deck_progress_gain_block.dart';

/// The score of the round, on the promo surface: one line with the count of
/// right answers and, where there were any, the count of wrong ones; under
/// it, one card that holds how far each deck of the round moved forward, a
/// block for each deck whose share is shown. A round without such decks
/// shows the line alone.
class ResultScoreCard extends StatelessWidget {
  const ResultScoreCard({
    super.key,
    required this.correctCount,
    required this.wrongCount,
    required this.deckProgressGains,
  });

  /// The space between the two counts along their line.
  static const FlesselSize _gapBetweenCounts = FlesselSize.m;

  /// The space between the two counts where a narrow screen breaks them
  /// into two lines.
  static const FlesselSize _gapBetweenLinesOfCounts = FlesselSize.s;

  /// How many answers of the round were right.
  final int correctCount;

  /// How many answers of the round were wrong; none shows no count of them.
  final int wrongCount;

  /// How far each deck of the round moved forward, in the order shown.
  final List<DeckProgressGain> deckProgressGains;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = FlesselThemes.of(context);

    return FlesselCard(
      surface: FlesselSurface.s21,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: FlesselLayout.gapValue(_gapBetweenCounts),
            runSpacing: FlesselLayout.gapValue(_gapBetweenLinesOfCounts),
            children: [
              Text(
                l10n.correctCount(correctCount),
                style: FlesselFonts.contentTitle.copyWith(
                  color: t.accentColor,
                ),
              ),
              if (wrongCount > 0)
                Text(
                  l10n.wrongCount(wrongCount),
                  style: FlesselFonts.contentTitle.copyWith(
                    color: t.dangerColor,
                  ),
                ),
            ],
          ),
          if (deckProgressGains.isNotEmpty) ...[
            const FlesselGap.m(),
            FlesselCard(
              margin: FlesselSize.none,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (gainIndex, gain)
                      in deckProgressGains.indexed) ...[
                    if (gainIndex > 0) const FlesselGap.m(),
                    ResultDeckProgressGainBlock(gain: gain),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
