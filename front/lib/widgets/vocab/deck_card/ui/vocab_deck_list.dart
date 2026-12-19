import 'package:flutter/material.dart';

import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/shared/app/layout/layout.dart';
import '../model/vocab_deck_card_data.dart';
import 'vocab_deck_card.dart';

/// A list of vocabulary decks that share the ground they are placed on:
/// each deck is drawn without a ground of its own, one under the other,
/// with the gap between decks under every deck but the last. The decks sit
/// indented from the left, to read as nested in what stands above them.
class LangwijVocabDeckList extends StatelessWidget {
  const LangwijVocabDeckList({
    super.key,
    required this.decks,
    required this.l10n,
    required this.onDeckTap,
  });

  final List<VocabDeckCardData> decks;
  final AppLocalizations l10n;
  final void Function(VocabDeckCardData deckCard) onDeckTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: LangwijLayout.vocabDeckIndentLeft),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (deckIndex, deckCard) in decks.indexed)
            LangwijVocabDeckCard(
              item: deckCard,
              l10n: l10n,
              onTap: () => onDeckTap(deckCard),
              hasMarginUnder: deckIndex < decks.length - 1,
            ),
        ],
      ),
    );
  }
}
