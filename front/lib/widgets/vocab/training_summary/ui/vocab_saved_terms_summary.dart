import 'package:flutter/material.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/l10n/app_localizations.dart';
import '../../deck_card/model/vocab_deck_card_data.dart';
import '../../elements/ui/vocab_counted_name_list.dart';
import '../../elements/ui/vocab_deck_title_with_mastery_stars.dart';

/// The deck of the learner's saved terms that is about to be trained,
/// shown in the mode sheet above the modes, in a card of its own: its
/// title, the count of its terms with a preview of their names, since the
/// deck has no limit of size, and under them, at the end side, the button
/// that opens the list of the terms, where that list is offered. No
/// progress is stored for the deck, so none is shown.
class LangwijVocabSavedTermsSummary extends StatelessWidget {
  const LangwijVocabSavedTermsSummary({
    super.key,
    required this.l10n,
    required this.deck,
    required this.onListTap,
  });

  static const FlesselSize _paddingOfContent = FlesselSize.m;

  final AppLocalizations l10n;

  /// The deck of saved terms.
  final VocabDeckCardData deck;

  /// Opens the list of the saved terms; null when no list is offered.
  final VoidCallback? onListTap;

  @override
  Widget build(BuildContext context) {
    final onListTap = this.onListTap;

    // The sheet sets the space under the summary, so the card has no
    // margin of its own.
    return FlesselCard(
      margin: FlesselSize.none,
      padding: _paddingOfContent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          LangwijVocabDeckTitleWithMasteryStars(
            title: deck.name,
            finishedPracticeCount: null,
          ),
          const FlesselGap.m(),
          LangwijVocabCountedNameList(
            l10n: l10n,
            termCount: deck.cardCount,
            names: deck.words,
            length: VocabCountedNameListLength.preview,
          ),
          if (onListTap != null) ...[
            const FlesselGap.s(),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                FlesselButton(
                  label: l10n.vocab_termList,
                  size: FlesselSize.s,
                  onPressed: onListTap,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
