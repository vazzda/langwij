import 'package:flutter/material.dart';
import 'package:flessel/flessel.dart';

import 'vocab_mastery_stars.dart';

/// The title of a deck, in the font the vocabulary list gives the title of
/// a deck card, and, for a fully studied deck, the practice box at the end
/// of the title's line, in the form a deck card shows. The box keeps its
/// width, so a long title goes on to further lines beside it.
class LangwijVocabDeckTitleWithMasteryStars extends StatelessWidget {
  const LangwijVocabDeckTitleWithMasteryStars({
    super.key,
    required this.title,
    required this.finishedPracticeCount,
  });

  /// The name of the deck.
  final String title;

  /// How many practices the deck has finished. Null for a deck that is not
  /// fully studied; such a deck shows no practice box.
  final int? finishedPracticeCount;

  @override
  Widget build(BuildContext context) {
    final t = FlesselThemes.of(context);
    final finishedPracticeCount = this.finishedPracticeCount;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            title,
            style: FlesselFonts.displayL.copyWith(color: t.fg),
          ),
        ),
        if (finishedPracticeCount != null) ...[
          const FlesselGap.s(),
          LangwijVocabMasteryStars(
            finishedPracticeCount: finishedPracticeCount,
            form: VocabMasteryStarsForm.collapsed,
          ),
        ],
      ],
    );
  }
}
