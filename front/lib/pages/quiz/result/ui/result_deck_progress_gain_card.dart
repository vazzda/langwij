import 'package:flutter/material.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/features/quiz/quiz.dart';
import 'package:langwij/widgets/vocab/elements/ui/vocab_deck_title_with_mastery_stars.dart';

/// How far one deck moved forward in the round, in a card of its own: the
/// title of the deck as the sheet of a deck shows it, with the practice box
/// beside it for a fully studied deck, and under it one row with the bar of
/// the share as it stands now and, at the end side, what the round added.
///
/// The bar has one look for the studied share and for the practice share.
/// The page sets the gaps around the cards, so a card has no margin.
class ResultDeckProgressGainCard extends StatelessWidget {
  const ResultDeckProgressGainCard({super.key, required this.gain});

  static const double _fullPercent = 100.0;

  final DeckProgressGain gain;

  /// The practices the deck has finished, for a gain of the practice share;
  /// null where the studied share is shown, whose deck has no practice box
  /// yet.
  int? get _finishedPracticeCountOrNull => switch (gain) {
        PracticeShareGain(:final finishedPracticeCount) =>
          finishedPracticeCount,
        StudiedShareGain() || StudiedShareHeldAtPickLimit() => null,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = FlesselThemes.of(context);

    return FlesselCard(
      margin: FlesselSize.none,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LangwijVocabDeckTitleWithMasteryStars(
            title: gain.deckName,
            finishedPracticeCount: _finishedPracticeCountOrNull,
          ),
          const FlesselGap.m(),
          Row(
            children: [
              Expanded(
                child: FlesselProgressBar(
                  value: (gain.endPercent / _fullPercent).clamp(0.0, 1.0),
                  mode: FlesselProgressBarMode.detailed,
                  variant: FlesselProgressBarVariant.regular,
                ),
              ),
              const FlesselGap.s(),
              // The font of the labels in the sheet of a deck.
              Text(
                l10n.result_deckProgressGain(gain.gainedPercent),
                style: FlesselFonts.contentSAccent.copyWith(color: t.fg),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
