import 'package:flutter/material.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/features/quiz/model/vocab_card.dart';

/// The two verbs of an aspect pair, each behind the name of its aspect, one
/// line under the other with no gap between them.
class TermAspectPairLines extends StatelessWidget {
  const TermAspectPairLines({super.key, required this.card});

  static const String _labelValueSeparator = ' ';

  final PairVocabCard card;

  @override
  Widget build(BuildContext context) {
    final t = FlesselThemes.of(context);
    final l10n = AppLocalizations.of(context)!;
    final lineStyle = FlesselFonts.contentCaption.copyWith(color: t.fg);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${l10n.quiz_aspectImperfective}$_labelValueSeparator'
          '${card.imperfectiveText}',
          style: lineStyle,
        ),
        Text(
          '${l10n.quiz_aspectPerfective}$_labelValueSeparator'
          '${card.perfectiveText}',
          style: lineStyle,
        ),
      ],
    );
  }
}
