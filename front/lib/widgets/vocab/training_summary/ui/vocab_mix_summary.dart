import 'package:flutter/material.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/l10n/app_localizations.dart';
import '../../deck_card/model/vocab_deck_card_data.dart';
import '../../elements/ui/vocab_counted_name_list.dart';

/// The decks a mix is about to train, shown in the mode sheet above the
/// modes, in a card of its own: a title and the count of the decks with
/// their names, "4 decks: one, two, three, four". Their terms are not listed.
/// Under the names, at the end side, stands the shuffle button: an accented
/// icon button that asks for the decks to be drawn anew.
class LangwijVocabMixSummary extends StatelessWidget {
  const LangwijVocabMixSummary({
    super.key,
    required this.l10n,
    required this.decks,
    required this.onShuffleTap,
  });

  static const FlesselSize _paddingOfContent = FlesselSize.m;

  final AppLocalizations l10n;

  /// The decks the terms of the mix are drawn from.
  final List<VocabDeckCardData> decks;

  /// Called on a tap on the shuffle button: the learner asks for other
  /// decks to be drawn for the mix.
  final VoidCallback onShuffleTap;

  @override
  Widget build(BuildContext context) {
    final t = FlesselThemes.of(context);

    // The sheet sets the space under the summary, so the card has no
    // margin of its own.
    return FlesselCard(
      margin: FlesselSize.none,
      padding: _paddingOfContent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.vocab_mixDecksTitle,
            style: FlesselFonts.displayL.copyWith(color: t.fg),
          ),
          const FlesselGap.m(),
          LangwijVocabCountedNameList.ofDecks(
            l10n: l10n,
            deckNames: [for (final deck in decks) deck.name],
            length: VocabCountedNameListLength.full,
          ),
          const FlesselGap.s(),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              FlesselButton(
                variant: FlesselVariant.accent,
                icon: PhosphorIconsBold.shuffle,
                size: FlesselSize.s,
                onPressed: onShuffleTap,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
