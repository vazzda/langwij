import 'package:flutter/material.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/l10n/app_localizations.dart';

/// The note under the progress of a deck that a round of cards could not
/// move: cards can take the deck no further, and it goes on by typing only.
/// It stands on the promo surface in its danger mood. The page sets the
/// gaps around it, so it has no margin.
class ResultCardsLimitNote extends StatelessWidget {
  const ResultCardsLimitNote({super.key});

  static const FlesselSurface _surface = FlesselSurface.s21;
  static const FlesselVariant _variant = FlesselVariant.danger;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = FlesselThemes.of(context);
    final textColor = t.surfaceOf(_surface).resolve(_variant).fg;

    return FlesselCard(
      surface: _surface,
      colorVariant: _variant,
      margin: FlesselSize.none,
      child: Text(
        l10n.result_cardsLimitNote,
        style: FlesselFonts.contentBody.copyWith(color: textColor),
      ),
    );
  }
}
