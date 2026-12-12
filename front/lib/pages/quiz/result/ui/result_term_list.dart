import 'package:flutter/material.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/widgets/term/ui/term_row.dart';

/// A list of the round's terms under its title: the title, and one card
/// that holds a row for every term. The rows bring the gap between them
/// as their own margin, so nothing is put between them here. The page
/// sets the gap above the list, so the card has no margin.
class ResultTermList extends StatelessWidget {
  const ResultTermList({
    super.key,
    required this.title,
    required this.termRows,
  });

  /// The name of the list, shown above its card.
  final String title;

  /// The rows of the list, one for each term, in the order shown.
  final List<LangwijTermRow> termRows;

  @override
  Widget build(BuildContext context) {
    final t = FlesselThemes.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: FlesselFonts.contentXxxlAccent.copyWith(color: t.fg),
        ),
        const FlesselGap.m(),
        FlesselCard(
          margin: FlesselSize.none,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: termRows,
          ),
        ),
      ],
    );
  }
}
