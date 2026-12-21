import 'package:flutter/material.dart';

import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/shared/danger_note/ui/danger_note.dart';

/// The note under the progress of a deck that a round of cards could not
/// move: cards can take the deck no further, and it goes on by typing only.
/// It has the look of a danger note. The page sets the gaps around it.
class ResultCardsLimitNote extends StatelessWidget {
  const ResultCardsLimitNote({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return LangwijDangerNote(text: l10n.result_cardsLimitNote);
  }
}
