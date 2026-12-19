import 'package:flutter/material.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/features/quiz/quiz.dart';
import 'package:langwij/shared/promo_headed_card/ui/promo_headed_card.dart';

import 'result_deck_progress_gain_block.dart';

/// The score of the round, as one card of two parts. On the promo ground,
/// one row with the count of right answers at its start and, where there
/// were any, the count of wrong ones at its end. Under it, on the card
/// ground, how far each deck of
/// the round moved forward, a block for each deck whose share is shown. A
/// round without such decks shows the promo part alone.
///
/// The page sets the gap under the card, so it has no margin of its own.
class ResultScoreCard extends StatelessWidget {
  const ResultScoreCard({
    super.key,
    required this.correctCount,
    required this.wrongCount,
    required this.deckProgressGains,
  });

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

    return LangwijPromoHeadedCard(
      marginBelowCard: FlesselSize.none,
      contentOnPromoGround: _buildCountsOfAnswers(l10n, t),
      contentOnCardGround: deckProgressGains.isEmpty
          ? null
          : _buildGainsOfDecks(),
    );
  }

  /// The count of right answers from the start of the row and, where there
  /// were any, the count of wrong ones at its end. On a row too narrow for
  /// both, the count of right answers goes on to a further line and the
  /// count of wrong ones keeps its place.
  Widget _buildCountsOfAnswers(AppLocalizations l10n, FlesselThemeData t) {
    return Row(
      children: [
        Expanded(
          child: Text(
            l10n.correctCount(correctCount),
            style: FlesselFonts.displayL.copyWith(color: t.accentColor),
          ),
        ),
        if (wrongCount > 0) ...[
          const FlesselGap.m(),
          Text(
            l10n.wrongCount(wrongCount),
            style: FlesselFonts.displayL.copyWith(color: t.dangerColor),
          ),
        ],
      ],
    );
  }

  /// A block for each deck of the round whose share is shown, one under
  /// the other.
  Widget _buildGainsOfDecks() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (gainIndex, gain) in deckProgressGains.indexed) ...[
          if (gainIndex > 0) const FlesselGap.m(),
          ResultDeckProgressGainBlock(gain: gain),
        ],
      ],
    );
  }
}
