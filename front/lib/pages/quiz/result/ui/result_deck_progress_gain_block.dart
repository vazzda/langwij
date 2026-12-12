import 'package:flutter/material.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/features/quiz/quiz.dart';
import 'package:langwij/widgets/vocab/elements/ui/vocab_deck_title_with_mastery_stars.dart';

/// How far one deck moved forward in the round, as a block inside the score
/// card: the title of the deck as the sheet of a deck shows it, with the
/// practice box beside it for a fully studied deck, and under it one row
/// with the bar of the share as it stands now and, at the end side, what
/// the round added.
///
/// The bar has one look for the studied share and for the practice share.
/// The block has no ground and no margin of its own: the card that holds it
/// gives the ground and sets the gaps around it.
class ResultDeckProgressGainBlock extends StatelessWidget {
  const ResultDeckProgressGainBlock({super.key, required this.gain});

  static const double _fullPercent = 100.0;

  /// The motion of the bar: it starts empty, stands so for a moment after
  /// the result appears, then fills to where the share stands now.
  static const double _barValueAtStart = 0.0;
  static const Duration _waitBeforeBarFills = Duration(milliseconds: 500);
  static const Duration _durationOfBarFill = Duration(seconds: 2);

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

    return Column(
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
                fromValue: _barValueAtStart,
                fillDelay: _waitBeforeBarFills,
                fillDuration: _durationOfBarFill,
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
    );
  }
}
